import BrewCheck
import SwiftUI

/// The panel that opens when the menu bar icon is clicked.
struct PanelView: View {
    let state: AppState

    @State private var logMissing = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            if let message = state.upgradeFailureMessage {
                Label(message, systemImage: "exclamationmark.triangle")
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !state.packages.isEmpty {
                PackageListView(
                    packages: state.packages,
                    canUpgrade: { state.canUpgradeSingle($0) },
                    onUpgrade: { state.startUpgrade(of: $0) })
            }
            Divider()
            Button {
                state.startUpgrade()
            } label: {
                (state.upgradeRunning
                    ? Text("Upgrade läuft im Terminal …") : Text("Alles aktualisieren"))
                    .frame(maxWidth: .infinity)
            }
            .disabled(!state.canUpgrade)
            HStack {
                Button("Jetzt prüfen") {
                    Task { await state.checkNow(manual: true) }
                }
                .disabled(state.isChecking || state.upgradeRunning)
                if state.phase == .failed || state.upgradeFailureMessage != nil {
                    Button("Log öffnen") {
                        logMissing = state.logFile.show(revealInFinder: false) == .nothing
                    }
                }
                Spacer()
            }
            if logMissing {
                Text(LogFile.missingHint)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            HStack {
                SettingsLink {
                    Text("Einstellungen …")
                }
                Spacer()
                Button("Beenden") {
                    NSApplication.shared.terminate(nil)
                }
            }
        }
        .padding()
        .frame(width: 340)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(state.statusText)
                .font(.headline)
            if let lastSuccess = state.lastSuccess {
                // Re-evaluated every minute so "vor 12 Min." stays current.
                TimelineView(.periodic(from: .now, by: 60)) { context in
                    Text("Zuletzt geprüft: \(Self.relativeText(for: lastSuccess, now: context.date))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private static func relativeText(for date: Date, now: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        // The language of the app, so it matches the other texts.
        formatter.locale = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "de")
        formatter.unitsStyle = .short
        return formatter.localizedString(for: date, relativeTo: now)
    }
}
