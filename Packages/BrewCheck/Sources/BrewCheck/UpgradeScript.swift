import Foundation

/// What brew reported when the upgrade ended, as sent with `thetap://recheck`
/// (`thetap-debug://recheck` from a Debug build).
public enum UpgradeOutcome: Sendable, Equatable {
    /// `brew upgrade` exited with 0.
    case succeeded
    /// `brew upgrade` exited with this code (1 to 255).
    case failed(exitCode: Int32)
    /// No usable status: the user aborted, or the script ended early.
    case unknown
}

/// Builds the contents of the temporary `.command` script that runs
/// `brew upgrade` in Terminal and afterwards asks TheTap to re-check.
/// The re-check is sent once: at the normal end, or from a trap when the
/// user aborts the upgrade (Ctrl+C via INT, closing the window via EXIT).
/// The exit code of `brew upgrade` travels with the re-check as `status`;
/// after an abort there is no code, so the URL has no `status`.
/// The script waits for a key press so the user can read the output.
public enum UpgradeScript {
    /// The URL scheme of release builds.
    public static let defaultURLScheme = "thetap"

    /// - Parameters:
    ///   - brewPath: absolute path of the brew executable.
    ///   - greedy: whether to pass `--greedy` (casks with their own updater).
    ///   - package: upgrade only this package. `--formula` or `--cask` tells brew
    ///     which one is meant if both exist; `--greedy` is not needed, brew
    ///     upgrades a named cask anyway. Without a package everything is upgraded.
    ///   - language: language of the texts in Terminal ("de" or "en"); `nil` means the
    ///     language of the app. The texts must not contain `"`, `$` or backticks,
    ///     because they stand inside double quotes in the script.
    ///   - urlScheme: scheme of the recheck URL, the one the running app owns.
    public static func content(
        brewPath: String, greedy: Bool, package: OutdatedPackage? = nil,
        language: String? = nil, urlScheme: String = defaultURLScheme
    ) -> String {
        let recheckURL = "\(urlScheme)://recheck"
        let brew = shellQuoted(brewPath)
        let upgradeArguments: String
        if let package {
            let kind = package.kind == .cask ? "--cask" : "--formula"
            upgradeArguments = " \(kind) \(shellQuoted(package.name))"
        } else {
            upgradeArguments = greedy ? " --greedy" : ""
        }
        // `$upgrade_status` stays in the text: the shell fills it in.
        let failedText = Localization.text(
            "brew meldet einen Fehler (Exit-Code $upgrade_status). TheTap zeigt das jetzt an.",
            language: language)
        let doneText = Localization.text(
            "Fertig. TheTap aktualisiert die Liste jetzt.", language: language)
        let pressKeyText = Localization.text(
            "Zum Schließen eine beliebige Taste drücken …", language: language)
        return """
        #!/bin/zsh
        eval "$(\(brew) shellenv)"
        rechecked=0
        upgrade_status=""
        recheck() {
          if (( ! rechecked )); then
            rechecked=1
            if [[ -n "$upgrade_status" ]]; then
              open -g "\(recheckURL)?status=$upgrade_status"
            else
              open -g "\(recheckURL)"
            fi
          fi
        }
        trap recheck EXIT
        trap 'recheck; exit 130' INT
        \(brew) upgrade\(upgradeArguments) --no-ask
        upgrade_status=$?
        echo
        if (( upgrade_status != 0 )); then
          echo "\(failedText)"
        else
          echo "\(doneText)"
        fi
        recheck
        read -k 1 "?\(pressKeyText)"

        """
    }

    /// Reads the `status` parameter of a recheck URL. A missing value or
    /// anything but an integer from 0 to 255 gives `.unknown`.
    public static func upgradeOutcome(recheckURL url: URL) -> UpgradeOutcome {
        guard
            let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
            let value = components.queryItems?.first(where: { $0.name == "status" })?.value,
            let code = Int32(value),
            (0...255).contains(code)
        else {
            return .unknown
        }
        return code == 0 ? .succeeded : .failed(exitCode: code)
    }

    /// Wraps a string in single quotes for the shell; an embedded `'` becomes `'\''`.
    static func shellQuoted(_ value: String) -> String {
        "'" + value.replacingOccurrences(of: "'", with: "'\\''") + "'"
    }
}
