import Foundation

/// Where the app currently stands.
public enum CheckPhase: Sendable, Equatable {
    case notChecked
    case checking
    case upToDate
    case updatesAvailable
    case offline
    case failed
}

/// Whether an automatic trigger may start a check, and if not, why.
public enum AutomaticCheckDecision: Sendable, Equatable {
    case start
    case alreadyChecking
    case upgradeRunning
    case offline
    case notDue
}

/// How a failed check was counted.
public struct CheckFailure: Sendable, Equatable {
    /// Failures in a row, including this one.
    public let consecutiveFailures: Int
    /// Whether the user sees the error.
    public let shown: Bool

    public init(consecutiveFailures: Int, shown: Bool) {
        self.consecutiveFailures = consecutiveFailures
        self.shown = shown
    }
}

/// The state of checks and upgrades and the rules for changing it. It runs
/// nothing itself: the app reports what happened and acts on the answer.
public struct CheckStateMachine: Sendable, Equatable {
    public private(set) var phase: CheckPhase = .notChecked
    public private(set) var packages: [OutdatedPackage] = []
    public private(set) var lastSuccess: Date?
    public private(set) var lastErrorMessage: String?
    public private(set) var consecutiveFailures = 0
    public private(set) var upgradeRunning = false
    public private(set) var isOnline = true

    /// Exit code of the last `brew upgrade` if it failed; nil otherwise.
    public private(set) var lastUpgradeFailureCode: Int32?

    /// A recheck arrived while a check was running and has not run yet.
    public private(set) var recheckPending = false

    public init() {}

    /// Number shown next to the menu bar icon (pinned packages do not count).
    public var badgeCount: Int { Policies.badgeCount(packages) }

    public var isChecking: Bool { phase == .checking }

    /// Whether an upgrade can be started right now.
    public var canUpgrade: Bool { badgeCount > 0 && !upgradeRunning && !isChecking }

    /// Whether this one package can be upgraded right now. Pinned packages
    /// are skipped by `brew upgrade`.
    public func canUpgradePackage(_ package: OutdatedPackage) -> Bool {
        !package.pinned && !upgradeRunning && !isChecking
    }

    // MARK: Checks

    /// Asked by every automatic trigger. Being offline switches to the offline phase.
    public mutating func automaticCheckDecision(
        interval: TimeInterval, now: Date
    ) -> AutomaticCheckDecision {
        if isChecking { return .alreadyChecking }
        if upgradeRunning { return .upgradeRunning }
        if !isOnline {
            phase = .offline
            return .offline
        }
        let due = Policies.isCheckDue(lastSuccess: lastSuccess, interval: interval, now: now)
        return due ? .start : .notDue
    }

    /// Enters the checking phase. Returns false if no check may start, because
    /// one is running or the network is gone. A manual check resets the
    /// failure counter.
    public mutating func beginCheck(manual: Bool) -> Bool {
        guard !isChecking else { return false }
        guard isOnline else {
            phase = .offline
            return false
        }
        if manual { consecutiveFailures = 0 }
        phase = .checking
        lastErrorMessage = nil
        return true
    }

    public mutating func checkSucceeded(_ result: [OutdatedPackage], at date: Date) {
        packages = result
        lastSuccess = date
        consecutiveFailures = 0
        phase = Policies.badgeCount(result) > 0 ? .updatesAvailable : .upToDate
    }

    /// A failed check while the network is gone is "offline", not an error:
    /// it returns nil and is not counted. A failure that is not shown keeps
    /// the last list and goes back to the matching phase.
    public mutating func checkFailed(message: String, manual: Bool) -> CheckFailure? {
        guard isOnline else {
            phase = .offline
            return nil
        }
        consecutiveFailures += 1
        let shown = Policies.showsFailure(
            consecutiveFailures: consecutiveFailures, manual: manual)
        if shown {
            lastErrorMessage = message
            phase = .failed
        } else {
            restorePhase()
        }
        return CheckFailure(consecutiveFailures: consecutiveFailures, shown: shown)
    }

    // MARK: Network

    /// Returns true if the network came back while the app showed "offline";
    /// the caller then asks for an automatic check.
    public mutating func networkChanged(isOnline online: Bool) -> Bool {
        guard online != isOnline else { return false }
        isOnline = online
        if !online {
            // A running check ends by itself and then lands in the offline phase.
            if !isChecking { phase = .offline }
            return false
        }
        return phase == .offline
    }

    /// Leaves the offline phase if the network is back and no check changed it,
    /// i.e. nothing was due.
    public mutating func leaveOfflinePhase() {
        if isOnline, phase == .offline { restorePhase() }
    }

    // MARK: Upgrade

    /// Clears the hint about an earlier failed upgrade.
    public mutating func upgradeStarted() {
        lastUpgradeFailureCode = nil
        upgradeRunning = true
    }

    public mutating func upgradeCouldNotStart(message: String) {
        consecutiveFailures += 1
        lastErrorMessage = message
        phase = .failed
    }

    /// Ends the "upgrade running" state without checking.
    public mutating func upgradeFinished() {
        upgradeRunning = false
    }

    /// Terminal reports the upgrade is done. Returns true if the recheck can
    /// run now; while a check is running it is queued instead.
    public mutating func recheckRequested(outcome: UpgradeOutcome) -> Bool {
        upgradeRunning = false
        if case .failed(let exitCode) = outcome {
            lastUpgradeFailureCode = exitCode
        } else {
            lastUpgradeFailureCode = nil
        }
        return requestRecheck()
    }

    /// Asks for a check without `brew update` that must not get lost. Returns
    /// true if it can run now; while a check is running it is queued instead.
    public mutating func requestRecheck() -> Bool {
        if isChecking {
            recheckPending = true
            return false
        }
        return true
    }

    /// Returns true once for a queued recheck, as soon as no check is running.
    public mutating func takePendingRecheck() -> Bool {
        guard recheckPending, !isChecking else { return false }
        recheckPending = false
        return true
    }

    // MARK: Private

    /// Goes back to the phase that matches the last known result.
    private mutating func restorePhase() {
        if badgeCount > 0 {
            phase = .updatesAvailable
        } else if lastSuccess != nil {
            phase = .upToDate
        } else {
            phase = .notChecked
        }
    }
}
