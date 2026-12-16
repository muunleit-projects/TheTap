import Foundation
import Testing

@testable import BrewCheck

@Suite("UpgradeScript")
struct UpgradeScriptTests {
    private let brew = "/opt/homebrew/bin/brew"

    @Test func startsWithShebang() {
        let script = UpgradeScript.content(brewPath: brew, greedy: true)
        #expect(script.hasPrefix("#!/bin/zsh\n"))
    }

    @Test func greedyAddsFlag() {
        let script = UpgradeScript.content(brewPath: brew, greedy: true)
        #expect(script.contains("upgrade --greedy --no-ask"))
    }

    @Test func nonGreedyOmitsFlag() {
        let script = UpgradeScript.content(brewPath: brew, greedy: false)
        #expect(script.contains("upgrade --no-ask"))
        #expect(!script.contains("--greedy"))
    }

    private func package(_ name: String, _ kind: PackageKind) -> OutdatedPackage {
        OutdatedPackage(
            name: name, kind: kind, installedVersions: ["1.0"], currentVersion: "2.0",
            pinned: false)
    }

    @Test func singleFormulaNamesTheFormula() {
        let script = UpgradeScript.content(
            brewPath: brew, greedy: true, package: package("flyctl", .formula))
        #expect(script.contains("upgrade --formula 'flyctl' --no-ask"))
    }

    @Test func singleCaskNamesTheCask() {
        let script = UpgradeScript.content(
            brewPath: brew, greedy: false, package: package("tailscale-app", .cask))
        #expect(script.contains("upgrade --cask 'tailscale-app' --no-ask"))
    }

    @Test func singlePackageIgnoresGreedy() {
        let script = UpgradeScript.content(
            brewPath: brew, greedy: true, package: package("tailscale-app", .cask))
        #expect(!script.contains("--greedy"))
    }

    @Test func singlePackageNameIsQuoted() {
        let script = UpgradeScript.content(
            brewPath: brew, greedy: true, package: package("o'brien", .formula))
        #expect(script.contains(#"upgrade --formula 'o'\''brien' --no-ask"#))
    }

    @Test func singlePackageKeepsTrapsAndRecheck() throws {
        let script = UpgradeScript.content(
            brewPath: brew, greedy: true, package: package("flyctl", .formula))
        let exitTrap = try #require(script.range(of: "trap recheck EXIT"))
        let upgrade = try #require(script.range(of: "upgrade --formula"))
        #expect(exitTrap.lowerBound < upgrade.lowerBound)
        #expect(script.contains("open -g \"thetap://recheck?status=$upgrade_status\""))
    }

    @Test func quotesPathWithSpaceAndApostrophe() {
        let quoted = UpgradeScript.shellQuoted("/Users/o'brien/my brew")
        #expect(quoted == #"'/Users/o'\''brien/my brew'"#)
    }

    @Test func trapsAreSetBeforeUpgradeRuns() throws {
        let script = UpgradeScript.content(brewPath: brew, greedy: true)
        let exitTrap = try #require(script.range(of: "trap recheck EXIT"))
        let intTrap = try #require(script.range(of: "trap 'recheck; exit 130' INT"))
        let upgrade = try #require(script.range(of: "upgrade --greedy --no-ask"))
        #expect(exitTrap.lowerBound < upgrade.lowerBound)
        #expect(intTrap.lowerBound < upgrade.lowerBound)
    }

    @Test func recheckIsSentOnlyOnce() {
        let script = UpgradeScript.content(brewPath: brew, greedy: true)
        #expect(script.components(separatedBy: "open -g").count == 3)
        #expect(script.contains("if (( ! rechecked )); then"))
    }

    @Test func interruptTrapExitsWithCode130() {
        let script = UpgradeScript.content(brewPath: brew, greedy: true)
        #expect(script.contains("exit 130"))
    }

    @Test func recheckComesBeforeWaitingForKey() throws {
        let script = UpgradeScript.content(brewPath: brew, greedy: true)
        let recheck = try #require(script.range(of: "\nrecheck\n"))
        let wait = try #require(script.range(of: "read -k 1"))
        #expect(recheck.lowerBound < wait.lowerBound)
    }

    @Test func waitsForKeyAtTheEnd() {
        let script = UpgradeScript.content(brewPath: brew, greedy: true, language: "de")
        #expect(script.hasSuffix("beliebige Taste drücken …\"\n"))
    }

    // MARK: Exit status

    @Test func statusIsCapturedRightAfterUpgrade() throws {
        let script = UpgradeScript.content(brewPath: brew, greedy: true)
        let upgrade = try #require(script.range(of: "upgrade --greedy --no-ask\n"))
        let status = try #require(script.range(of: "upgrade_status=$?"))
        #expect(upgrade.upperBound == status.lowerBound)
    }

    @Test func recheckSendsStatusWhenKnown() {
        let script = UpgradeScript.content(brewPath: brew, greedy: true)
        #expect(script.contains("open -g \"thetap://recheck?status=$upgrade_status\""))
    }

    @Test func recheckWithoutStatusAfterAbort() {
        let script = UpgradeScript.content(brewPath: brew, greedy: true)
        #expect(script.contains("open -g \"thetap://recheck\"\n"))
    }

    @Test func recheckUsesTheGivenScheme() {
        let script = UpgradeScript.content(
            brewPath: brew, greedy: true, urlScheme: "thetap-debug")
        #expect(script.contains("open -g \"thetap-debug://recheck?status=$upgrade_status\""))
        #expect(script.contains("open -g \"thetap-debug://recheck\"\n"))
        #expect(!script.contains("\"thetap://"))
    }

    @Test func failureReplacesDoneMessage() {
        let script = UpgradeScript.content(brewPath: brew, greedy: true, language: "de")
        #expect(script.contains("if (( upgrade_status != 0 )); then"))
        #expect(script.contains("brew meldet einen Fehler"))
        #expect(script.contains("Fertig."))
    }

    // MARK: Reading the URL

    @Test func readsSuccessStatus() throws {
        let url = try #require(URL(string: "thetap://recheck?status=0"))
        #expect(UpgradeScript.upgradeOutcome(recheckURL: url) == .succeeded)
    }

    @Test func readsFailedStatus() throws {
        let url = try #require(URL(string: "thetap://recheck?status=3"))
        #expect(UpgradeScript.upgradeOutcome(recheckURL: url) == .failed(exitCode: 3))
    }

    @Test func missingStatusIsUnknown() throws {
        let url = try #require(URL(string: "thetap://recheck"))
        #expect(UpgradeScript.upgradeOutcome(recheckURL: url) == .unknown)
    }

    @Test(arguments: ["abc", "", "256", "-1", "1.5"])
    func invalidStatusIsUnknown(value: String) throws {
        let url = try #require(URL(string: "thetap://recheck?status=\(value)"))
        #expect(UpgradeScript.upgradeOutcome(recheckURL: url) == .unknown)
    }
}
