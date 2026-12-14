import Foundation
import Testing
@testable import BrewCheck

// Mutating methods are called outside of #expect, which cannot call them.
@Suite struct CheckStateMachineTests {
    private let now = Date(timeIntervalSince1970: 1_000_000)
    private let sixHours: TimeInterval = 6 * 3600

    private func pkg(_ name: String, pinned: Bool = false) -> OutdatedPackage {
        OutdatedPackage(
            name: name, kind: .formula, installedVersions: ["1.0"],
            currentVersion: "2.0", pinned: pinned)
    }

    /// A machine after one successful check with these packages.
    private func checked(_ packages: [OutdatedPackage]) -> CheckStateMachine {
        var machine = CheckStateMachine()
        _ = machine.beginCheck(manual: false)
        machine.checkSucceeded(packages, at: now)
        return machine
    }

    // MARK: Successful checks

    @Test func startsNotChecked() {
        let machine = CheckStateMachine()
        #expect(machine.phase == .notChecked)
        #expect(!machine.canUpgrade)
    }

    @Test func successWithPackagesShowsUpdates() {
        let machine = checked([pkg("git")])
        #expect(machine.phase == .updatesAvailable)
        #expect(machine.badgeCount == 1)
        #expect(machine.lastSuccess == now)
        #expect(machine.canUpgrade)
    }

    @Test func onlyPinnedPackagesCountAsUpToDate() {
        let machine = checked([pkg("git", pinned: true)])
        #expect(machine.phase == .upToDate)
        #expect(machine.packages.count == 1)
        #expect(!machine.canUpgrade)
    }

    @Test func noSecondCheckWhileOneIsRunning() {
        var machine = CheckStateMachine()
        let first = machine.beginCheck(manual: false)
        let second = machine.beginCheck(manual: true)
        #expect(first)
        #expect(!second)
        #expect(machine.isChecking)
    }

    // MARK: Automatic triggers

    @Test func automaticCheckStartsWhenDue() {
        var machine = CheckStateMachine()
        let decision = machine.automaticCheckDecision(interval: sixHours, now: now)
        #expect(decision == .start)
    }

    @Test func automaticCheckWaitsForTheInterval() {
        var machine = checked([])
        let early = machine.automaticCheckDecision(
            interval: sixHours, now: now.addingTimeInterval(60))
        let later = machine.automaticCheckDecision(
            interval: sixHours, now: now.addingTimeInterval(sixHours))
        #expect(early == .notDue)
        #expect(later == .start)
    }

    @Test func automaticCheckSkipsWhileChecking() {
        var machine = CheckStateMachine()
        _ = machine.beginCheck(manual: false)
        let decision = machine.automaticCheckDecision(interval: sixHours, now: now)
        #expect(decision == .alreadyChecking)
    }

    @Test func automaticCheckSkipsDuringUpgrade() {
        var machine = checked([pkg("git")])
        machine.upgradeStarted()
        let decision = machine.automaticCheckDecision(
            interval: sixHours, now: now.addingTimeInterval(sixHours))
        #expect(decision == .upgradeRunning)
    }

    // MARK: Failures

    @Test func automaticFailuresShowOnlyAtTheThird() {
        var machine = checked([pkg("git")])
        for count in 1...3 {
            _ = machine.beginCheck(manual: false)
            let failure = machine.checkFailed(message: "kaputt", manual: false)
            #expect(failure == CheckFailure(consecutiveFailures: count, shown: count == 3))
            #expect(machine.phase == (count == 3 ? .failed : .updatesAvailable))
        }
        #expect(machine.lastErrorMessage == "kaputt")
        #expect(machine.packages.count == 1)
    }

    @Test func manualFailureShowsAtOnceAndResetsTheCounter() {
        var machine = CheckStateMachine()
        _ = machine.beginCheck(manual: false)
        _ = machine.checkFailed(message: "eins", manual: false)
        _ = machine.beginCheck(manual: true)
        let failure = machine.checkFailed(message: "zwei", manual: true)
        #expect(failure == CheckFailure(consecutiveFailures: 1, shown: true))
        #expect(machine.phase == .failed)
    }

    @Test func silentFirstFailureStaysNotChecked() {
        var machine = CheckStateMachine()
        _ = machine.beginCheck(manual: false)
        _ = machine.checkFailed(message: "kaputt", manual: false)
        #expect(machine.phase == .notChecked)
        #expect(machine.lastErrorMessage == nil)
    }

    @Test func successResetsTheFailureCounter() {
        var machine = CheckStateMachine()
        _ = machine.beginCheck(manual: false)
        _ = machine.checkFailed(message: "kaputt", manual: false)
        _ = machine.beginCheck(manual: false)
        machine.checkSucceeded([], at: now)
        #expect(machine.consecutiveFailures == 0)
        #expect(machine.phase == .upToDate)
    }

    // MARK: Network

    @Test func losingTheNetworkShowsOffline() {
        var machine = checked([])
        let shouldCheck = machine.networkChanged(isOnline: false)
        let started = machine.beginCheck(manual: true)
        #expect(!shouldCheck)
        #expect(!started)
        #expect(machine.phase == .offline)
    }

    @Test func failureWithoutNetworkIsNotCounted() {
        var machine = CheckStateMachine()
        _ = machine.beginCheck(manual: false)
        _ = machine.networkChanged(isOnline: false)
        #expect(machine.phase == .checking)
        let failure = machine.checkFailed(message: "kaputt", manual: false)
        #expect(failure == nil)
        #expect(machine.consecutiveFailures == 0)
        #expect(machine.phase == .offline)
    }

    @Test func networkBackAsksForACheckAndRestoresThePhase() {
        var machine = checked([pkg("git")])
        _ = machine.networkChanged(isOnline: false)
        let shouldCheck = machine.networkChanged(isOnline: true)
        #expect(shouldCheck)
        machine.leaveOfflinePhase()
        #expect(machine.phase == .updatesAvailable)
    }

    @Test func repeatedNetworkReportIsIgnored() {
        var machine = CheckStateMachine()
        let shouldCheck = machine.networkChanged(isOnline: true)
        #expect(!shouldCheck)
        #expect(machine.phase == .notChecked)
    }

    // MARK: Upgrade

    @Test func startingAnUpgradeBlocksTheNextOne() {
        var machine = checked([pkg("git")])
        machine.upgradeStarted()
        #expect(machine.upgradeRunning)
        #expect(!machine.canUpgrade)
        machine.upgradeFinished()
        #expect(machine.canUpgrade)
    }

    @Test func failedLaunchShowsTheError() {
        var machine = checked([pkg("git")])
        machine.upgradeCouldNotStart(message: "kein Terminal")
        #expect(machine.phase == .failed)
        #expect(machine.lastErrorMessage == "kein Terminal")
        #expect(!machine.upgradeRunning)
    }

    @Test func failedUpgradeIsRememberedUntilTheNextStart() {
        var machine = checked([pkg("git")])
        machine.upgradeStarted()
        let runNow = machine.recheckRequested(outcome: .failed(exitCode: 3))
        #expect(runNow)
        #expect(!machine.upgradeRunning)
        #expect(machine.lastUpgradeFailureCode == 3)
        machine.upgradeStarted()
        #expect(machine.lastUpgradeFailureCode == nil)
    }

    @Test func successOrUnknownOutcomeClearsTheHint() {
        for outcome in [UpgradeOutcome.succeeded, .unknown] {
            var machine = CheckStateMachine()
            _ = machine.recheckRequested(outcome: .failed(exitCode: 1))
            _ = machine.recheckRequested(outcome: outcome)
            #expect(machine.lastUpgradeFailureCode == nil)
        }
    }

    @Test func singlePackageCanBeUpgradedWhenIdle() {
        let machine = checked([pkg("git")])
        #expect(machine.canUpgradePackage(pkg("git")))
    }

    @Test func pinnedPackageCannotBeUpgradedAlone() {
        let machine = checked([pkg("git", pinned: true)])
        #expect(!machine.canUpgradePackage(pkg("git", pinned: true)))
    }

    @Test func singlePackageNotDuringCheckOrUpgrade() {
        var checking = CheckStateMachine()
        _ = checking.beginCheck(manual: false)
        var upgrading = checked([pkg("git")])
        upgrading.upgradeStarted()
        #expect(!checking.canUpgradePackage(pkg("git")))
        #expect(!upgrading.canUpgradePackage(pkg("git")))
    }

    @Test func requestRecheckRunsAtOnceWhenIdle() {
        var machine = checked([pkg("git")])
        let runNow = machine.requestRecheck()
        let pending = machine.takePendingRecheck()
        #expect(runNow)
        #expect(!pending)
    }

    @Test func requestRecheckDuringACheckIsQueued() {
        var machine = CheckStateMachine()
        _ = machine.beginCheck(manual: false)
        let runNow = machine.requestRecheck()
        machine.checkSucceeded([], at: now)
        let afterwards = machine.takePendingRecheck()
        #expect(!runNow)
        #expect(afterwards)
    }

    @Test func requestRecheckKeepsTheFailedUpgradeHint() {
        var machine = CheckStateMachine()
        _ = machine.recheckRequested(outcome: .failed(exitCode: 3))
        _ = machine.requestRecheck()
        #expect(machine.lastUpgradeFailureCode == 3)
    }

    @Test func recheckDuringACheckIsQueuedAndRunsOnce() {
        var machine = CheckStateMachine()
        _ = machine.beginCheck(manual: false)
        let runNow = machine.recheckRequested(outcome: .succeeded)
        let whileChecking = machine.takePendingRecheck()
        machine.checkSucceeded([], at: now)
        let afterwards = machine.takePendingRecheck()
        let again = machine.takePendingRecheck()
        #expect(!runNow)
        #expect(!whileChecking)
        #expect(afterwards)
        #expect(!again)
    }
}
