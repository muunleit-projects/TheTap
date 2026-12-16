import Foundation
import Testing

@testable import BrewCheck

/// Tests for the texts in German and English. The catalogs are read from the
/// source tree (path relative to this file), so a missing translation is noticed
/// even where no other test looks at that text. Texts are always requested with a
/// fixed language, so the tests do not depend on the language of the Mac or runner.
@Suite("Localization")
struct LocalizationTests {
    // MARK: Catalogs

    enum CatalogFile: String, CaseIterable, Sendable {
        case package = "Packages/BrewCheck/Sources/BrewCheck/Resources/Localizable.xcstrings"
        case app = "App/Localizable.xcstrings"
    }

    private struct Catalog: Decodable {
        struct Entry: Decodable { let localizations: [String: Variant]? }
        struct Variant: Decodable { let stringUnit: Unit? }
        struct Unit: Decodable {
            let state: String
            let value: String
        }

        let sourceLanguage: String
        let strings: [String: Entry]

        func unit(_ key: String, _ language: String) -> Unit? {
            strings[key]?.localizations?[language]?.stringUnit
        }
    }

    /// The repository root: this file is five levels below it.
    private static let repoRoot: URL = {
        var url = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { url.deleteLastPathComponent() }
        return url
    }()

    private func load(_ file: CatalogFile) throws -> Catalog {
        let url = Self.repoRoot.appending(path: file.rawValue)
        return try JSONDecoder().decode(Catalog.self, from: Data(contentsOf: url))
    }

    /// How many `%lld` and `%@` a text contains; German and English must agree.
    private static func placeholders(_ text: String) -> [Int] {
        ["%lld", "%@"].map { text.components(separatedBy: $0).count - 1 }
    }

    /// English is the fallback when macOS asks for a language we do not have,
    /// in the package and in the app.
    @Test func fallbackLanguageIsEnglish() throws {
        #expect(Bundle.module.developmentLocalization == "en")
        let project = try String(
            contentsOf: Self.repoRoot.appending(path: "project.yml"), encoding: .utf8)
        #expect(project.contains("developmentLanguage: en"))
    }

    @Test(arguments: CatalogFile.allCases)
    func everyEntryHasGermanAndEnglish(file: CatalogFile) throws {
        let catalog = try load(file)
        #expect(catalog.sourceLanguage == "de")
        #expect(!catalog.strings.isEmpty)
        var problems: [String] = []
        for key in catalog.strings.keys.sorted() {
            guard let de = catalog.unit(key, "de"), let en = catalog.unit(key, "en") else {
                problems.append("language missing: \(key)")
                continue
            }
            if de.state != "translated" || en.state != "translated" {
                problems.append("not translated: \(key)")
            }
            if de.value != key {
                problems.append("German text differs from the key: \(key)")
            }
            if en.value.isEmpty {
                problems.append("English text is empty: \(key)")
            }
            if Self.placeholders(de.value) != Self.placeholders(en.value) {
                problems.append("placeholders differ: \(key)")
            }
        }
        #expect(problems.isEmpty, "\(problems)")
    }

    /// The compiled package bundle must hold every entry of the catalog.
    @Test func packageBundleHoldsEveryEntry() throws {
        let catalog = try load(.package)
        var problems: [String] = []
        for key in catalog.strings.keys.sorted() {
            if Localization.text(key, language: "de") != key {
                problems.append("de: \(key)")
            }
            if Localization.text(key, language: "en") != catalog.unit(key, "en")?.value {
                problems.append("en: \(key)")
            }
        }
        #expect(problems.isEmpty, "\(problems)")
    }

    /// The Terminal texts stand inside double quotes in the script.
    @Test func terminalTextsAreSafeInsideDoubleQuotes() throws {
        let catalog = try load(.package)
        let keys = [
            "brew meldet einen Fehler (Exit-Code $upgrade_status). TheTap zeigt das jetzt an.",
            "Fertig. TheTap aktualisiert die Liste jetzt.",
            "Zum Schließen eine beliebige Taste drücken …",
        ]
        var problems: [String] = []
        for key in keys {
            for language in ["de", "en"] {
                let value = try #require(catalog.unit(key, language)).value
                let withoutStatus = value.replacingOccurrences(of: "$upgrade_status", with: "")
                for forbidden in ["\"", "`", "\\", "$"] where withoutStatus.contains(forbidden) {
                    problems.append("\(language) contains \(forbidden): \(key)")
                }
            }
        }
        #expect(problems.isEmpty, "\(problems)")
    }

    // MARK: Error messages

    private let errors: [BrewCheckError] = [
        .brewNotFound(searched: ["/opt/homebrew/bin/brew"]),
        .timedOut(command: ["brew", "update"], after: .seconds(1)),
        .commandFailed(command: ["brew", "update"], exitCode: 1, output: ""),
        .invalidJSON("x"),
        .cancelled,
    ]

    @Test func everyErrorMessageDiffersBetweenLanguages() {
        for error in errors {
            let de = error.message(in: "de")
            let en = error.message(in: "en")
            #expect(!de.isEmpty && !en.isEmpty)
            #expect(de != en, "\(error)")
        }
    }

    @Test func errorMessagesInEnglish() {
        let notFound = BrewCheckError.brewNotFound(searched: [])
        #expect(
            notFound.message(in: "en")
                == "Homebrew not found. Expected in /opt/homebrew or /usr/local.")
        #expect(
            BrewCheckError.invalidJSON("x").message(in: "en")
                == "Unexpected response from brew. See the log for details.")
        #expect(BrewCheckError.cancelled.message(in: "en") == "The check was cancelled.")
    }

    // MARK: Notification

    private func pkg(_ name: String) -> OutdatedPackage {
        OutdatedPackage(
            name: name, kind: .formula, installedVersions: ["1.0"], currentVersion: "2.0",
            pinned: false)
    }

    @Test func notificationTitleInEnglish() {
        let one = Policies.notificationText(
            newPackages: [pkg("git")], badgeCount: 1, language: "en")
        #expect(one.title == "1 Homebrew update available")
        let three = Policies.notificationText(
            newPackages: [pkg("git")], badgeCount: 3, language: "en")
        #expect(three.title == "3 Homebrew updates available")
    }

    @Test func notificationBodyInEnglish() {
        func body(_ names: [String]) -> String {
            Policies.notificationText(
                newPackages: names.map(pkg), badgeCount: names.count, language: "en"
            ).body
        }
        #expect(body(["git"]) == "git")
        #expect(body(["git", "node"]) == "git and node")
        #expect(body(["git", "node", "wget"]) == "git, node, and wget")
        #expect(body(["git", "node", "wget", "zsh"]) == "git, node, wget, and 1 more")
        #expect(body(["git", "node", "wget", "zsh", "jq"]) == "git, node, wget, and 2 more")
    }

    // MARK: Upgrade script

    @Test func scriptTextsInEnglish() {
        let script = UpgradeScript.content(
            brewPath: "/opt/homebrew/bin/brew", greedy: true, language: "en")
        #expect(
            script.contains(
                "echo \"brew reported an error (exit code $upgrade_status). TheTap is showing this now.\""
            ))
        #expect(script.contains("echo \"Done. TheTap is refreshing the list now.\""))
        #expect(script.hasSuffix("Press any key to close …\"\n"))
        #expect(!script.contains("Fertig."))
    }

    @Test func scriptStructureIsTheSameInBothLanguages() {
        func structure(_ language: String) -> [String] {
            UpgradeScript.content(
                brewPath: "/opt/homebrew/bin/brew", greedy: true, language: language
            )
            .split(separator: "\n")
            .filter { !$0.contains("echo \"") && !$0.contains("read -k 1") }
            .map(String.init)
        }
        #expect(structure("de") == structure("en"))
    }
}
