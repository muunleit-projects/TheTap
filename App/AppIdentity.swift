import Foundation

/// Who this build is, read from its own Info.plist. Release builds are
/// `io.github.muunleit-projects.thetap` with the URL scheme `thetap`; Debug builds
/// get their own values (see `project.yml`), so they can run next to the
/// installed app without sharing settings, URL scheme or log file.
enum AppIdentity {
    /// The bundle ID; also the subsystem of the system log.
    static let bundleID = Bundle.main.bundleIdentifier ?? "io.github.muunleit-projects.thetap"

    /// The URL scheme the upgrade script uses to report back.
    static let urlScheme: String = {
        let types = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: Any]]
        let schemes = types?.first?["CFBundleURLSchemes"] as? [String]
        return schemes?.first ?? "thetap"
    }()

    /// The folder below `~/Library/Logs` that holds the log file.
    static let logFolder =
        Bundle.main.object(forInfoDictionaryKey: "TheTapLogFolder") as? String ?? "TheTap"
}
