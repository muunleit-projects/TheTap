import BrewCheck
import Foundation
import Observation
import os

/// Single source of truth for the user interface.
@MainActor
@Observable
final class AppState {
    /// State and rules of checks and upgrades. This class only runs what the
    /// machine decides.
    private var machine = CheckStateMachine()

    var phase: CheckPhase { machine.phase }
    var packages: [OutdatedPackage] { machine.packages }
    var lastSuccess: Date? { machine.lastSuccess }
    var upgradeRunning: Bool { machine.upgradeRunning }

    /// Sends the "new updates" notification after a successful check.
    let notifier = Notifier()

    /// Error details for the developer (`~/Library/Logs/TheTap/thetap.log`).
    let logFile = LogFile()

    /// Called when the user changes the check interval in the settings.
    /// The app delegate points it at the scheduler.
    @ObservationIgnored var onCheckIntervalChange: (@MainActor () -> Void)?

    private let checker = BrewChecker()
    private let logger = Logger(
        subsystem: AppIdentity.bundleID, category: "scheduler")
    private var upgradeTimeout: Task<Void, Never>?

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
    var badgeCount: Int { machine.badgeCount }

    var isChecking: Bool { machine.isChecking }

    /// Whether "Alles aktualisieren" can be used right now.
    var canUpgrade: Bool { machine.canUpgrade }

    /// Hint for the panel when the last upgrade ended with an error.
    var upgradeFailureMessage: String? {
        guard let code = machine.lastUpgradeFailureCode else { return nil }
        return String(
            localized:
                "brew meldet beim Upgrade einen Fehler (Exit-Code \(String(code))). Details im Terminal-Fenster und im Log."
        )
    }

    /// Header text of the panel.
    var statusText: String {
        switch phase {
        case .notChecked:
            return String(localized: "Noch nicht geprüft")
        case .checking:
            return String(localized: "Prüfe auf Updates …")
        case .upToDate:
            return String(localized: "Alles aktuell")
        case .updatesAvailable:
            return badgeCount == 1
                ? String(localized: "1 Update verfügbar")
                : String(localized: "\(badgeCount) Updates verfügbar")
        case .offline:
            return String(localized: "Offline – Prüfung folgt, sobald das Netz da ist")
        case .failed:
            return machine.lastErrorMessage ?? String(localized: "Prüfung fehlgeschlagen")
        }
    }

    /// Tells the scheduler that the check interval changed (called by the settings).
    func checkIntervalChanged() {
        logger.notice("Check interval changed to \(self.checkInterval, privacy: .public) s")
        onCheckIntervalChange?()
    }

    /// Called by the settings when "include casks with their own updater" is
    /// switched. Checks at once so the list matches the new setting: without
    /// `brew update` (the data is fresh) and as a manual check, because the user
    /// asked for it. Not during an upgrade, which would collide with brew in
    /// Terminal; the recheck after the upgrade uses the new setting anyway. If a
    /// check is running, the new one is queued and runs right after it.
    func includeGreedyChanged() async {
        logger.notice("Include greedy changed to \(self.includeGreedy, privacy: .public)")
        guard !machine.upgradeRunning else {
            logger.notice("No check after the change: an upgrade is running")
            return
        }
        if machine.requestRecheck() {
            await checkNow(runUpdate: false, manual: true)
        } else {
            logger.notice("Check after the change queued: a check is running")
        }
    }

    /// Entry point for all automatic triggers. Starts a check with `brew update`
    /// only if no check is running, no upgrade is running, the network is up and
    /// a check is due. Every decision is logged.
    func checkIfDue() async {
        let interval = checkInterval
        switch machine.automaticCheckDecision(interval: interval, now: Date()) {
        case .start:
            logger.notice("Starting check")
            await checkNow()
        case .alreadyChecking:
            logger.notice("Skipped: a check is already running")
        case .upgradeRunning:
            logger.notice("Skipped: an upgrade is running")
        case .offline:
            logger.notice("Skipped: offline")
        case .notDue:
            logger.notice("Skipped: not due yet (interval \(interval, privacy: .public) s)")
        }
    }

    /// Runs `brew outdated`, preceded by `brew update` unless `runUpdate` is false.
    /// Ignored while a check is running. A recheck that arrived meanwhile runs
    /// right afterwards, without `brew update`. A manual check (the "Jetzt prüfen"
    /// button) resets the failure counter and shows an error at once; an
    /// automatic one shows it only after repeated failures.
    func checkNow(runUpdate: Bool = true, manual: Bool = false) async {
        await performCheck(runUpdate: runUpdate, manual: manual)
        while machine.takePendingRecheck() {
            logger.notice("Running queued recheck")
            await performCheck(runUpdate: false, manual: false)
        }
    }

    /// Called by the network monitor whenever reachability changes.
    func networkChanged(isOnline online: Bool) {
        guard machine.networkChanged(isOnline: online) else { return }
        Task {
            await checkIfDue()
            // Nothing was due: go back to the phase of the last known result.
            machine.leaveOfflinePhase()
        }
    }

    /// Opens Terminal with the upgrade script and enters the "upgrade running" state.
    /// Uses `--greedy` according to the setting. Clears the hint about an earlier
    /// failed upgrade.
    func startUpgrade() {
        guard canUpgrade else { return }
        launchUpgrade(package: nil)
    }

    /// Whether the context menu entry "Nur dieses aktualisieren" is enabled.
    func canUpgradeSingle(_ package: OutdatedPackage) -> Bool {
        machine.canUpgradePackage(package)
    }

    /// Like `startUpgrade()`, but for one package. Without `--greedy`: brew
    /// upgrades a named cask anyway.
    func startUpgrade(of package: OutdatedPackage) {
        guard machine.canUpgradePackage(package) else { return }
        logger.notice(
            "Upgrading one package: \(package.name, privacy: .public) (\(package.kind.rawValue, privacy: .public))"
        )
        launchUpgrade(package: package)
    }

    private func launchUpgrade(package: OutdatedPackage?) {
        do {
            try UpgradeLauncher.start(greedy: includeGreedy, package: package)
            machine.upgradeStarted()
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
        machine.upgradeFinished()
    }

    /// Called when Terminal reports the upgrade is done (`thetap://recheck`).
    /// `outcome` is what brew reported: a failed upgrade is remembered for the
    /// panel and written to the log file; a successful one is written to the log
    /// file too; a successful or unknown one clears the hint. Brew data is fresh then, so `brew update` is skipped. If a
    /// check is running right now, the recheck is queued and runs right after
    /// it. It counts as an automatic check: the user does not trigger it directly.
    func recheckAfterUpgrade(outcome: UpgradeOutcome = .unknown) async {
        finishUpgrade()
        let runNow = machine.recheckRequested(outcome: outcome)
        logUpgradeOutcome(outcome)
        guard runNow else {
            logger.notice("Recheck queued: a check is running")
            return
        }
        await checkNow(runUpdate: false)
    }

    private func logUpgradeOutcome(_ outcome: UpgradeOutcome) {
        switch outcome {
        case .failed(let exitCode):
            logger.notice("Upgrade failed with exit code \(exitCode, privacy: .public)")
            logFile.write("Upgrade failed\n`brew upgrade` exited with code \(exitCode)")
        case .succeeded:
            logger.notice("Upgrade finished successfully")
            logFile.write("Upgrade finished")
        case .unknown:
            logger.notice("Upgrade ended without a status (aborted?)")
        }
    }

    private func performCheck(runUpdate: Bool, manual: Bool) async {
        guard machine.beginCheck(manual: manual) else { return }
        do {
            let result = try await checker.outdated(runUpdate: runUpdate, greedy: includeGreedy)
            machine.checkSucceeded(result, at: Date())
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

    /// Counted failures are logged and written to the log file. Without a
    /// network the failure is not counted ("offline" is not an error).
    private func failCheck(with message: String, details: String, manual: Bool) {
        guard let failure = machine.checkFailed(message: message, manual: manual) else { return }
        let count = failure.consecutiveFailures
        let shown = failure.shown
        logger.notice(
            "Check failed (\(count, privacy: .public) in a row, manual: \(manual, privacy: .public), shown: \(shown, privacy: .public)): \(message, privacy: .public)"
        )
        logFile.write(
            "Check failed (\(count) in a row, manual: \(manual), shown: \(shown))\n\(details)"
        )
    }

    private func fail(with message: String, details: String) {
        machine.upgradeCouldNotStart(message: message)
        logFile.write("Upgrade could not be started\n\(details)")
    }
}
