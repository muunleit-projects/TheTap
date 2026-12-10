import BrewCheck
import Foundation
import Observation
import os

/// Where the app currently stands. Drives the menu bar icon and the panel header.
enum CheckPhase: Equatable {
    case notChecked
    case checking
    case upToDate
    case updatesAvailable
    case offline
    case failed
}

/// Single source of truth for the user interface.
@MainActor
@Observable
final class AppState {
    private(set) var phase: CheckPhase = .notChecked
    private(set) var packages: [OutdatedPackage] = []
    private(set) var lastSuccess: Date?
    private(set) var lastErrorMessage: String?
    private(set) var consecutiveFailures = 0
    private(set) var upgradeRunning = false
    private(set) var isOnline = true

    /// Exit code of the last `brew upgrade` if it failed; nil otherwise.
    /// Cleared when the next upgrade starts or ends without an error.
    private(set) var lastUpgradeFailureCode: Int32?

    /// Sends the "new updates" notification after a successful check.
    let notifier = Notifier()

    /// Error details for the developer (`~/Library/Logs/TheTap/thetap.log`).
    let logFile = LogFile()

    /// Called when the user changes the check interval in the settings.
    /// The app delegate points it at the scheduler.
    @ObservationIgnored var onCheckIntervalChange: (@MainActor () -> Void)?

    private let checker = BrewChecker()
    private let logger = Logger(
        subsystem: "io.github.muunleit-projects.thetap", category: "scheduler")
    private var upgradeTimeout: Task<Void, Never>?
    private var recheckPending = false

    /// If no recheck arrives (Terminal window closed early), the upgrade state ends after this.
    private static let upgradeTimeoutDuration: Duration = .seconds(2 * 60 * 60)

    /// `UserDefaults` key for the check interval in seconds (written by the settings window).
    nonisolated static let checkIntervalKey = "checkInterval"

    /// `UserDefaults` key for "include casks with their own updater" (`--greedy`).
    nonisolated static let includeGreedyKey = "includeGreedy"

    /// Default check interval: 6 hours.
    nonisolated static let defaultCheckInterval: TimeInterval = 21600

    /// Check interval in seconds. Read on every access, so a changed value applies at once.
    var checkInterval: TimeInterval {
        let value = UserDefaults.standard.double(forKey: Self.checkIntervalKey)
        return value > 0 ? value : Self.defaultCheckInterval
    }

    /// Whether `--greedy` is used for checks and upgrades. Default: on.
    var includeGreedy: Bool {
        UserDefaults.standard.object(forKey: Self.includeGreedyKey) as? Bool ?? true
    }

    /// Number shown next to the menu bar icon (pinned packages do not count).
    var badgeCount: Int { Policies.badgeCount(packages) }

    var isChecking: Bool { phase == .checking }

    /// Whether "Alles aktualisieren" can be used right now.
    var canUpgrade: Bool { badgeCount > 0 && !upgradeRunning && !isChecking }

    /// Hint for the panel when the last upgrade ended with an error.
    var upgradeFailureMessage: String? {
        guard let code = lastUpgradeFailureCode else { return nil }
        return "brew meldet beim Upgrade einen Fehler (Exit-Code \(code)). Details im Terminal-Fenster und im Log."
    }

    /// Header text of the panel.
    var statusText: String {
        switch phase {
        case .notChecked:
            return "Noch nicht geprüft"
        case .checking:
            return "Prüfe auf Updates …"
        case .upToDate:
            return "Alles aktuell"
        case .updatesAvailable:
            return badgeCount == 1 ? "1 Update verfügbar" : "\(badgeCount) Updates verfügbar"
        case .offline:
            return "Offline – Prüfung folgt, sobald das Netz da ist"
        case .failed:
            return lastErrorMessage ?? "Prüfung fehlgeschlagen"
        }
    }

    /// Tells the scheduler that the check interval changed (called by the settings).
    func checkIntervalChanged() {
        logger.notice("Check interval changed to \(self.checkInterval, privacy: .public) s")
        onCheckIntervalChange?()
    }

    /// Entry point for all automatic triggers. Starts a check with `brew update`
    /// only if no check is running, no upgrade is running, the network is up and
    /// a check is due. Every decision is logged.
    func checkIfDue() async {
        guard phase != .checking else {
            logger.notice("Skipped: a check is already running")
            return
        }
        guard !upgradeRunning else {
            logger.notice("Skipped: an upgrade is running")
            return
        }
        guard isOnline else {
            logger.notice("Skipped: offline")
            phase = .offline
            return
        }
        let interval = checkInterval
        guard Policies.isCheckDue(lastSuccess: lastSuccess, interval: interval, now: Date()) else {
            logger.notice("Skipped: not due yet (interval \(interval, privacy: .public) s)")
            return
        }
        logger.notice("Starting check")
        await checkNow()
    }

    /// Runs `brew outdated`, preceded by `brew update` unless `runUpdate` is false.
    /// Ignored while a check is running. A recheck that arrived meanwhile runs
    /// right afterwards, without `brew update`. A manual check (the "Jetzt prüfen"
    /// button) resets the failure counter and shows an error at once; an
    /// automatic one shows it only after repeated failures.
    func checkNow(runUpdate: Bool = true, manual: Bool = false) async {
        await performCheck(runUpdate: runUpdate, manual: manual)
        while recheckPending {
            recheckPending = false
            logger.notice("Running queued recheck")
            await performCheck(runUpdate: false, manual: false)
        }
    }

    /// Called by the network monitor whenever reachability changes.
    func networkChanged(isOnline online: Bool) {
        guard online != isOnline else { return }
        isOnline = online
        if !online {
            // A running check ends by itself and then lands in the offline phase.
            if phase != .checking { phase = .offline }
            return
        }
        guard phase == .offline else { return }
        Task {
            await checkIfDue()
            // Nothing was due: go back to the phase of the last known result.
            if isOnline, phase == .offline { restorePhase() }
        }
    }

    /// Opens Terminal with the upgrade script and enters the "upgrade running" state.
    /// Uses `--greedy` according to the setting. Clears the hint about an earlier
    /// failed upgrade.
    func startUpgrade() {
        guard canUpgrade else { return }
        do {
            try UpgradeLauncher.start(greedy: includeGreedy)
            lastUpgradeFailureCode = nil
            upgradeRunning = true
            scheduleUpgradeTimeout()
        } catch let error as BrewCheckError {
            fail(with: error.userMessage, details: error.logDetails)
        } catch let error as UpgradeLaunchError {
            fail(with: error.userMessage, details: "Upgrade launch failed: \(error)")
        } catch {
            fail(with: error.localizedDescription, details: "Upgrade launch failed: \(error)")
        }
    }

    /// Ends the "upgrade running" state without checking.
    func finishUpgrade() {
        upgradeTimeout?.cancel()
        upgradeTimeout = nil
        upgradeRunning = false
    }

    /// Called when Terminal reports the upgrade is done (`thetap://recheck`).
    /// `outcome` is what brew reported: a failed upgrade is remembered for the
    /// panel and written to the log file; a successful or unknown one clears
    /// the hint. Brew data is fresh then, so `brew update` is skipped. If a
    /// check is running right now, the recheck is queued and runs right after
    /// it. It counts as an automatic check: the user does not trigger it directly.
    func recheckAfterUpgrade(outcome: UpgradeOutcome = .unknown) async {
        finishUpgrade()
        recordUpgradeOutcome(outcome)
        if isChecking {
            logger.notice("Recheck queued: a check is running")
            recheckPending = true
            return
        }
        await checkNow(runUpdate: false)
    }

    private func recordUpgradeOutcome(_ outcome: UpgradeOutcome) {
        switch outcome {
        case .failed(let exitCode):
            lastUpgradeFailureCode = exitCode
            logger.notice("Upgrade failed with exit code \(exitCode, privacy: .public)")
            logFile.write("Upgrade failed\n`brew upgrade` exited with code \(exitCode)")
        case .succeeded:
            lastUpgradeFailureCode = nil
            logger.notice("Upgrade finished successfully")
        case .unknown:
            lastUpgradeFailureCode = nil
            logger.notice("Upgrade ended without a status (aborted?)")
        }
    }

    private func performCheck(runUpdate: Bool, manual: Bool) async {
        guard phase != .checking else { return }
        guard isOnline else {
            phase = .offline
            return
        }
        if manual { consecutiveFailures = 0 }
        phase = .checking
        lastErrorMessage = nil
        do {
            let result = try await checker.outdated(runUpdate: runUpdate, greedy: includeGreedy)
            packages = result
            lastSuccess = Date()
            consecutiveFailures = 0
            phase = Policies.badgeCount(result) > 0 ? .updatesAvailable : .upToDate
            await notifier.handle(result)
        } catch let error as BrewCheckError {
            failCheck(with: error.userMessage, details: error.logDetails, manual: manual)
        } catch {
            failCheck(
                with: error.localizedDescription, details: "Unexpected error: \(error)",
                manual: manual)
        }
    }

    private func scheduleUpgradeTimeout() {
        upgradeTimeout?.cancel()
        upgradeTimeout = Task { [weak self] in
            try? await Task.sleep(for: Self.upgradeTimeoutDuration)
            guard !Task.isCancelled else { return }
            self?.finishUpgrade()
        }
    }

    /// A failed check while the network is gone is "offline", not an error.
    /// Otherwise the failure is counted and written to the log file;
    /// `Policies.showsFailure` decides whether the user sees it. A silent
    /// failure keeps the last list and the previous phase.
    private func failCheck(with message: String, details: String, manual: Bool) {
        guard isOnline else {
            phase = .offline
            return
        }
        consecutiveFailures += 1
        let shown = Policies.showsFailure(consecutiveFailures: consecutiveFailures, manual: manual)
        logger.notice(
            "Check failed (\(self.consecutiveFailures, privacy: .public) in a row, manual: \(manual, privacy: .public), shown: \(shown, privacy: .public)): \(message, privacy: .public)"
        )
        logFile.write(
            "Check failed (\(consecutiveFailures) in a row, manual: \(manual), shown: \(shown))\n\(details)"
        )
        if shown {
            lastErrorMessage = message
            phase = .failed
        } else {
            restorePhase()
        }
    }

    private func fail(with message: String, details: String) {
        consecutiveFailures += 1
        lastErrorMessage = message
        phase = .failed
        logFile.write("Upgrade could not be started\n\(details)")
    }

    /// Goes back to the phase that matches the last known result.
    private func restorePhase() {
        if badgeCount > 0 {
            phase = .updatesAvailable
        } else if lastSuccess != nil {
            phase = .upToDate
        } else {
            phase = .notChecked
        }
    }
}
