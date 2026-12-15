import ServiceManagement
import SwiftUI
import UserNotifications
import os

/// The settings window (`Settings` scene).
struct SettingsView: View {
    let state: AppState

    @AppStorage(AppState.checkIntervalKey) private var checkInterval = AppState.defaultCheckInterval
    @AppStorage(Notifier.enabledKey) private var notificationsEnabled = true
    @AppStorage(AppState.includeGreedyKey) private var includeGreedy = true
    @State private var systemAllowsNotifications = true
    @State private var loginStatus = SMAppService.mainApp.status
    @State private var loginError: String?
    @State private var logMissing = false

    private let logger = Logger(
        subsystem: "io.github.muunleit-projects.thetap", category: "settings")

    private static let intervals: [(label: String, seconds: Double)] = [
        (String(localized: "Jede Stunde"), 3600),
        (String(localized: "Alle 3 Stunden"), 10800),
        (String(localized: "Alle 6 Stunden (Standard)"), 21600),
        (String(localized: "Alle 12 Stunden"), 43200),
        (String(localized: "Einmal täglich"), 86400),
    ]

    /// Label for an interval outside the list (e.g. 180 s set with `defaults write`).
    private static func customLabel(for seconds: Double) -> String {
        if seconds < 60 {
            return String(localized: "Eigener Wert (\(Int(seconds)) s)")
        }
        return String(localized: "Eigener Wert (\(Int((seconds / 60).rounded())) Min.)")
    }

    /// "1.0.1 (Build 12)", read from the Info.plist of the running app.
    private static var versionText: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(version) (Build \(build))"
    }

    /// The switch is on while the login item is registered, even if the user
    /// still has to approve it in the system settings.
    private var launchAtLoginBinding: Binding<Bool> {
        Binding(
            get: { loginStatus == .enabled || loginStatus == .requiresApproval },
            set: { setLaunchAtLogin($0) }
        )
    }

    var body: some View {
        Form {
            Section("Start") {
                Toggle("Beim Anmelden starten", isOn: launchAtLoginBinding)
                if loginStatus == .requiresApproval {
                    Text("macOS wartet auf deine Freigabe in den Systemeinstellungen.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button("Anmeldeobjekte öffnen") {
                        SMAppService.openSystemSettingsLoginItems()
                    }
                }
                if loginStatus == .notFound {
                    Text("macOS findet die App nicht als Anmeldeobjekt.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                if let loginError {
                    Text(loginError)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
            Section("Prüfung") {
                Picker("Prüfintervall", selection: $checkInterval) {
                    ForEach(Self.intervals, id: \.seconds) { interval in
                        Text(interval.label).tag(interval.seconds)
                    }
                    if !Self.intervals.contains(where: { $0.seconds == checkInterval }) {
                        Text(Self.customLabel(for: checkInterval)).tag(checkInterval)
                    }
                }
                Toggle("Casks mit eigenem Updater einbeziehen", isOn: $includeGreedy)
                Text("Gilt für die Prüfung und für „Alles aktualisieren“ (brew --greedy).")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section("Mitteilungen") {
                Toggle("Mitteilungen senden", isOn: $notificationsEnabled)
                if !systemAllowsNotifications {
                    Text("In den Systemeinstellungen sind Mitteilungen für TheTap nicht erlaubt.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button("Systemeinstellungen öffnen") {
                        openNotificationSettings()
                    }
                }
            }
            Section("Log") {
                Button("Log im Finder zeigen") {
                    revealLog()
                }
                if logMissing {
                    Text(LogFile.missingHint)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Section {
                LabeledContent("Version", value: Self.versionText)
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
        .fixedSize(horizontal: false, vertical: true)
        .onAppear {
            NSApp.activate()
            refreshLoginStatus()
        }
        .task { await refreshNotificationStatus() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            refreshLoginStatus()
            Task { await refreshNotificationStatus() }
        }
        .onChange(of: checkInterval) {
            state.checkIntervalChanged()
        }
        .onChange(of: includeGreedy) {
            Task { await state.includeGreedyChanged() }
        }
    }

    // MARK: Launch at login

    /// Reads the status again, because the user can also change it in the system settings.
    private func refreshLoginStatus() {
        loginStatus = SMAppService.mainApp.status
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        loginError = nil
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            logger.notice(
                "Launch at login \(enabled ? "registered" : "unregistered", privacy: .public)")
        } catch {
            logger.error(
                "Launch at login failed: \(error.localizedDescription, privacy: .public)")
            loginError = enabled
                ? String(localized: "Anmelden-Start konnte nicht eingeschaltet werden: \(error.localizedDescription)")
                : String(localized: "Anmelden-Start konnte nicht ausgeschaltet werden: \(error.localizedDescription)")
        }
        refreshLoginStatus()
        logger.notice("Login item status: \(String(describing: loginStatus), privacy: .public)")
    }

    // MARK: Notifications

    private func refreshNotificationStatus() async {
        systemAllowsNotifications = await state.notifier.isAllowedBySystem()
    }

    private func openNotificationSettings() {
        let specific = URL(
            string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension")!
        if !NSWorkspace.shared.open(specific) {
            _ = NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:")!)
        }
    }

    // MARK: Log

    /// Shows the log file in Finder; without it, opens its folder; without that,
    /// the window shows a hint.
    private func revealLog() {
        logMissing = state.logFile.show(revealInFinder: true) == .nothing
    }
}
