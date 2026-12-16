# TheTap – Technische Spezifikation

27.10.2026 · gehört zu `docs/PLAN.md`

Diese Datei beschreibt, wie TheTap gebaut ist und sich verhält. Der Nutzer lädt sie hoch, wenn Code in `Packages/` oder `App/`, ein Skript oder `project.yml` geändert wird. Die Arbeitsregeln aus `PLAN.md` gelten auch hier. Code und Tests sind die genaue Quelle; diese Datei hält die Regeln und ihre Gründe fest. Weicht der Code ab, gilt der Code: Sprich den Widerspruch an und passe die Datei an. Dauerhafte Erkenntnisse aus Handproben stehen am Ende unter „Erprobtes Verhalten“.

## Projekt und Build

- **`project.yml`** legt fest: Deployment Target macOS 26, Swift 6, Bundle-ID, Anzeigename, URL-Schema und Logordner je Konfiguration (siehe unten), `LSUIElement = YES`, kein App-Sandbox-Entitlement, Ad-hoc-Signierung (`CODE_SIGN_STYLE: Manual`, `CODE_SIGN_IDENTITY: "-"`), `ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon`, `developmentLanguage: en` und `SWIFT_EMIT_LOC_STRINGS: YES` (siehe „Sprachen und Texte“) und die Abhängigkeit auf das lokale Package `Packages/BrewCheck`. Unter `info → properties` stehen `CFBundleShortVersionString: "$(MARKETING_VERSION)"` und `CFBundleVersion: "$(CURRENT_PROJECT_VERSION)"`; ohne sie schreibt XcodeGen fest `1.0` und `1` in `App/Info.plist` (geprüft im Quelltext von XcodeGen, `InfoPlistGenerator.swift`).
- **Kennung je Konfiguration** (seit Phase 12): Die eigenen Build-Einstellungen `THETAP_DISPLAY_NAME`, `THETAP_URL_SCHEME` und `THETAP_LOG_FOLDER` landen über `$(…)` in der `Info.plist` (`CFBundleDisplayName`, `CFBundleURLSchemes`, eigener Schlüssel `TheTapLogFolder`; `CFBundleURLName` ist die Bundle-ID). Release: `io.github.muunleit-projects.thetap`, „TheTap“, `thetap`, `~/Library/Logs/TheTap/`. Debug: `io.github.muunleit-projects.thetap.debug`, „TheTap Debug“, `thetap-debug`, `~/Library/Logs/TheTap Debug/`. Die App liest die Werte über `App/AppIdentity.swift`; die Bundle-ID ist auch das Subsystem des Systemlogs. So laufen Debug-App und installierte App nebeneinander, mit getrennten Einstellungen, eigener Mitteilungs-Erlaubnis und eigenem Login-Eintrag. Der Dateiname bleibt in beiden `TheTap.app`.
- **`scripts/build.sh [Debug|Release] [xcodebuild-Argumente]`:** `xcodegen generate`, dann `xcodebuild` mit `-derivedDataPath build`. Ergebnis unter `build/Build/Products/<Konfiguration>/TheTap.app`. Ohne Parameter Debug; so ruft es auch die CI auf.
- **`scripts/run.sh [--lang CODE] [--fake]`:** Debug bauen, nur eine laufende Debug-App beenden (Prozess aus `build/Build/Products/Debug/`, SIGTERM, bis 5 Sekunden warten), „TheTap Debug“ mit `open` starten. Die installierte TheTap läuft weiter. `--lang en` übergibt `-AppleLanguages '(en)'`; `--fake` setzt per `open --env` den `PATH` mit `~/thetap-fake` vorn, sodass `BrewLocator` die Attrappe findet.
- **`scripts/fake-brew.sh [--packages N] [--fail-update] [--fail-upgrade]` bzw. `clean`:** legt die brew-Attrappe `~/thetap-fake/brew` (zsh) an. `outdated` meldet N Formulae `fake-formula-01` … (Standard 1), `update` endet mit 1 bei `--fail-update`, `upgrade` mit 3 bei `--fail-upgrade`, sonst jeweils 0; alles andere geht per `exec` an `/opt/homebrew/bin/brew`. Die Einstellungen liegen als Dateien neben der Attrappe und gelten ab der nächsten Prüfung; jeder Aufruf ersetzt die vorigen. `clean` löscht den Ordner. `scripts/install.sh` ist seit Phase 12 gelöscht (seit Phase 7b kommt die Alltagskopie über brew).
- **`scripts/make-icons.sh`:** prüft `design/AppIcon-1024.png` auf 1024 × 1024 Pixel und erzeugt mit `sips` die zehn Dateien in `App/Assets.xcassets/AppIcon.appiconset` (`icon_16x16.png` bis `icon_512x512@2x.png`; die 1024er ist eine Kopie des Masters). Das Master liegt unter `design/`, weil XcodeGen alles unter `App/` in die App kopiert.
- **`scripts/update-cask.sh <Cask-Datei> <Version> <SHA-256>`:** setzt `version` und `sha256` in einer Cask-Datei und prüft danach, dass beide Zeilen die neuen Werte enthalten. Exit-Code 2, wenn die Version nicht die Form `x.y.z` hat oder die Prüfsumme keine 64 Kleinbuchstaben-Hexziffern sind; Exit-Code 1, wenn die Datei fehlt, nicht genau eine `version`- und eine `sha256`-Zeile enthält oder das Ergebnis nicht stimmt. Der Release-Workflow ruft es auf; lokal lässt es sich gegen den Klon des Tap ausprobieren (siehe `docs/RELEASE.md`).
- **`scripts/check-version.sh <Tag>`:** bricht ab, wenn der Tag ohne führendes `v` und ohne alles ab dem ersten Bindestrich nicht `MARKETING_VERSION` aus `project.yml` entspricht (`v1.0.0-beta.1` bedeutet also `1.0.0`). Das Skript liest die Zeile mit `sed`; sie muss die Form `MARKETING_VERSION: "x.y.z"` mit Anführungszeichen haben, sonst findet es sie nicht. Exit-Code 2, wenn nicht genau ein Parameter übergeben wird; Exit-Code 1, wenn die Zeile fehlt oder die Versionen nicht übereinstimmen. Der Release-Workflow ruft es vor Tests und Build auf; lokal läuft es genauso.
- **Zed:** Tasks in `.zed/tasks.json`: „Test“ (`swift test` in `Packages/BrewCheck`), „CLI“ (`swift run brewcheck-cli --no-update`), „App bauen“ (`scripts/build.sh`), „App starten“ (`scripts/run.sh`); aufgerufen über die Befehlspalette mit „task: spawn“. Zed erkennt das Package `Packages/BrewCheck` von selbst (geprüft am 11.12.2026). Eine Datei für Editor-Einstellungen im Repo gibt es nicht.
- **CI** (`.github/workflows/ci.yml`): Runner `macos-26`, `swift test --build-system swiftbuild` im Package (`release.yml` ebenso; ohne die Option übersetzt Swift 6.3.3 die Kataloge nicht, siehe „Erprobtes Verhalten“), XcodeGen installieren, `scripts/build.sh`; bei jedem Push auf `main` und bei Pull Requests. Release-Workflow (`release.yml`, einschließlich Cask-Update im Tap): siehe `docs/RELEASE.md`. Er prüft zuerst die Version mit `check-version.sh` und erzeugt nach dem Zippen mit `actions/attest` eine Bescheinigung (Berechtigungen `id-token: write` und `attestations: write`) für die ZIP; sie hält fest, dass die ZIP aus diesem Workflow stammt, ersetzt aber keine Notarisierung. Prüfen lässt sie sich mit `gh attestation verify <ZIP> --repo muunleit-projects/TheTap`. In beiden Repos (TheTap und Tap) sind alle Actions auf Commit-SHAs festgenagelt; Dependabot prüft sie monatlich.

## Kernbibliothek BrewCheck

BrewCheck führt `brew update` und `brew outdated --json=v2 --greedy` aus und liefert eine sortierte Liste veralteter Pakete oder einen klar benannten Fehler. Die Bibliothek importiert weder SwiftUI noch AppKit.

**Datenmodell** (alle Typen `Sendable`):

```swift
public enum PackageKind: String, Sendable, Codable { case formula, cask }

public struct OutdatedPackage: Sendable, Hashable, Codable {
    public let name: String
    public let kind: PackageKind
    public let installedVersions: [String]
    public let currentVersion: String
    public let pinned: Bool
}

public struct PackageKey: Sendable, Hashable, Codable {
    public let name: String
    public let kind: PackageKind
    public let version: String
}

public enum BrewCheckError: Error, Sendable {
    case brewNotFound(searched: [String])
    case commandFailed(command: [String], exitCode: Int32, output: String)
    case timedOut(command: [String], after: Duration)
    case invalidJSON(String)
    case cancelled
}
```

`PackageKey` bedeutet „dieses Paket in dieser Version“; `OutdatedPackage.key` liefert ihn mit `version = currentVersion`. Eine neue Version desselben Pakets ist ein neuer Schlüssel, Formula und Cask mit gleichem Namen sind verschieden.

**`BrewChecker`** ist ein `actor`, damit nie zwei Prüfungen gleichzeitig laufen:

```swift
public actor BrewChecker {
    public init(runner: any CommandRunner = ProcessRunner(),
                locator: BrewLocator = BrewLocator(),
                baseEnvironment: [String: String] = ProcessInfo.processInfo.environment,
                updateTimeout: Duration = .seconds(600),
                outdatedTimeout: Duration = .seconds(120))
    public func outdated(runUpdate: Bool = true, greedy: Bool = true) async throws -> [OutdatedPackage]
}
```

Ablauf: brew finden; wenn `runUpdate`, `brew update`; dann `brew outdated --json=v2`, plus `--greedy` wenn `greedy`. Jeder Exit-Code ungleich 0 ergibt `commandFailed` mit den letzten 200 Zeilen aus stdout und stderr, ohne zu parsen (geprüft: brew liefert 0, auch wenn Pakete veraltet sind). Geparst wird nur stdout; stderr enthält Warnungen.

Die übrigen Bausteine:

- **`BrewLocator`:** sucht brew erst in jedem Verzeichnis aus `PATH`, dann unter `/opt/homebrew/bin/brew` und `/usr/local/bin/brew`; ein Treffer muss ausführbar sein. `PATH` und Dateiprüfung sind injizierbar. Nichts gefunden → `brewNotFound` mit allen geprüften Pfaden.
- **`CommandRunner`:** Protokoll mit `run(_:arguments:environment:timeout:) async throws -> CommandResult` (`exitCode`, `stdout`, `stderr` als `Data`), damit Tests einen `FakeRunner` einsetzen können.
- **`ProcessRunner`** (Hilfstypen in `ProcessSupport.swift`): liest stdout und stderr parallel während des Laufs, sonst hängt der Prozess bei vollem Pipe-Puffer. Bei Zeitüberschreitung SIGTERM, nach 5 Sekunden SIGKILL, dann `timedOut`; bei Abbruch der Swift-`Task` dasselbe, dann `cancelled`. Wartet danach höchstens 5 Sekunden auf das Schließen der Pipes, weil Kindprozesse von brew sie offen halten können. Blockiert nie den Main Thread.
- **Umgebung für brew:** Ausgangspunkt ist `baseEnvironment`; Tests übergeben eine feste Umgebung, weil z. B. die GitHub-Runner `HOMEBREW_NO_AUTO_UPDATE=1` selbst setzen. `PATH` wird ersetzt durch das Verzeichnis von brew plus `/usr/bin:/bin:/usr/sbin:/sbin`, weil eine aus dem Finder oder beim Login gestartete App einen sehr kurzen `PATH` erbt. Immer `HOMEBREW_NO_ENV_HINTS=1`; nur bei `outdated` zusätzlich `HOMEBREW_NO_AUTO_UPDATE=1`, sonst aktualisiert `outdated` die API-Daten selbst.
- **`OutdatedParser`:** Format wie in `Fixtures/real.json`. Tolerant: fehlendes `formulae` oder `casks` = leere Liste, fehlendes `pinned` = `false`, unbekannte Felder ignorieren, `installed_versions` auch als einzelner String. Leere oder ungültige Ausgabe → `invalidJSON` mit den ersten 500 Zeichen. Sortierung: erst Formulae, dann Casks, jeweils nach Name (`localizedStandardCompare`).
- **`BrewCheckError.userMessage`** und **`message(in:)`** (`BrewCheckError+Message.swift`): eine Zeile pro Fall, gemeinsam für CLI und App. `userMessage` folgt der Sprache der App, `message(in: "de")` nimmt eine feste Sprache (die CLI nutzt immer `"de"`). Die Texte stehen unter „Fehlerbehandlung und Logging“ (deutsche Fassung) und im Katalog.
- **`BrewCheckError.logDetails`** (`BrewCheckError+LogDetails.swift`): englischer Logtext mit Befehl, Exit-Code und den letzten 200 Zeilen Ausgabe.
- **`UpgradeScript.content(brewPath:greedy:package:language:)`:** Text des `.command`-Skripts (siehe „Upgrade“). `language` (`nil` = Sprache der App, sonst `"de"` oder `"en"`) bestimmt die drei Texte im Terminal; sie stehen in doppelten Anführungszeichen im Skript und dürfen kein `"`, `$` (außer `$upgrade_status`), Backtick oder `\` enthalten (getestet). Mit `package` steht statt `--greedy` ` --formula '<Name>'` bzw. ` --cask '<Name>'` im Aufruf. Der brew-Pfad und der Paketname stehen in einfachen Anführungszeichen, ein `'` darin wird zu `'\''`.
- **`UpgradeScript.upgradeOutcome(recheckURL:)`** (ebenfalls in `UpgradeScript.swift`, nicht in `Policies`): liest den Parameter `status` der Recheck-URL und liefert ein `UpgradeOutcome` (`.succeeded`, `.failed(exitCode:)`, `.unknown`). Gültig sind ganze Zahlen von 0 bis 255; alles andere gibt `.unknown`.

**Reine Regeln (`Policies`).** Alles, was die App entscheidet, aber ohne Oberfläche berechenbar ist, liegt hier als reine Funktion ohne Seiteneffekte:

- `isCheckDue(lastSuccess:interval:now:) -> Bool` – fällig, wenn es noch keine erfolgreiche Prüfung gab, das Intervall abgelaufen ist oder `lastSuccess` in der Zukunft liegt (Uhr verstellt).
- `newlyOutdated(current:alreadyNotified:) -> [OutdatedPackage]` – ein Paket ist neu, wenn sein `PackageKey` noch nicht gemeldet wurde. Angepinnte Pakete werden nie gemeldet.
- `pruneNotified(_:current:) -> Set<PackageKey>` – entfernt gemeldete Einträge für Pakete, die nicht mehr in dieser Version veraltet sind.
- `badgeCount(_:) -> Int` – zählt nur nicht angepinnte Pakete, weil `brew upgrade` angepinnte überspringt.
- `failuresBeforeError = 3` und `showsFailure(consecutiveFailures:manual:) -> Bool` – eine manuelle Prüfung zeigt einen Fehler sofort, eine automatische erst ab 3 Fehlschlägen in Folge. `consecutiveFailures` zählt den aktuellen Fehlschlag mit.
- `notificationText(newPackages:badgeCount:language:) -> NotificationText` (Struktur mit `title` und `body`; `language` wie bei `UpgradeScript`; hier die deutschen Fassungen, die englischen stehen im Katalog, z. B. „1 Homebrew update available“ und „git, node, wget, and 2 more“). Titel: „1 Homebrew-Update verfügbar“ bzw. „3 Homebrew-Updates verfügbar“ (Zahl aus `badgeCount`). Text: die Namen der neuen Pakete, bis drei als „git, node und wget“, mehr als „git, node, wget und 1 weiteres“ bzw. „… und 2 weitere“.

**Zustandsautomat (`CheckStateMachine`).** Ein reiner Werttyp mit allem, was sich bei Prüfungen und Upgrades ändert: Phase (`CheckPhase`), Paketliste, letzter Erfolg, Fehlertext, Fehlerzähler, Netzstatus, „Upgrade läuft“, Exit-Code des fehlgeschlagenen Upgrades und vorgemerkter Recheck. Er führt selbst nichts aus: `AppState` meldet, was passiert ist, und handelt nach der Antwort (z. B. `automaticCheckDecision`, `beginCheck`, `checkFailed`, `recheckRequested`).

## CLI

`brewcheck-cli` ruft `BrewChecker` auf und dient nur zum Testen. Aufruf im Ordner `Packages/BrewCheck`: `swift run brewcheck-cli [--no-update] [--no-greedy] [--json]`; die Optionen werden ohne Fremdbibliothek aus `CommandLine.arguments` gelesen. Ausgabe als Tabelle (Formulae, dann Casks, je Zeile `name  installiert → neu`, angepinnte mit „(angepinnt)“, ohne Pakete „Alles aktuell.“) oder mit `--json` als JSON. Fehler gehen auf stderr: `userMessage` plus Befehl, Exit-Code und die letzten 20 Zeilen. Exit-Code 0 bei erfolgreicher Prüfung, 1 bei Fehler, 2 bei falschen Optionen.

## Menüleisten-App

Die App zeigt ein Icon in der Menüleiste, das den Zustand auf einen Blick verrät, und öffnet beim Klick ein Panel mit der Paketliste. Sie prüft selbstständig, meldet neue Updates per Mitteilung und startet Upgrades im Terminal.

### Zustand (`AppState`)

`AppState` ist `@Observable` und `@MainActor` und die einzige Quelle der Wahrheit für die Oberfläche. Die Zustände und ihre Regeln liegen in der `CheckStateMachine` (siehe „Kernbibliothek BrewCheck“); `AppState` hält sie, startet brew, Mitteilungen und Terminal, schreibt das Log und liefert die Texte der Oberfläche (aus dem Katalog der App). Der `AppDelegate` besitzt ihn; `TheTapApp` liest ihn über `@NSApplicationDelegateAdaptor`. Er hält die Phase, die letzte Paketliste, den Zeitpunkt der letzten erfolgreichen Prüfung, den letzten Fehlertext, die Zahl der Fehlversuche in Folge, den Netzwerkstatus, ob gerade ein Upgrade läuft, und den Exit-Code des letzten fehlgeschlagenen Upgrades (`lastUpgradeFailureCode`, sonst leer).

| Phase              | Icon in der Menüleiste                           | Kopfzeile im Panel                                |
| ------------------ | ------------------------------------------------ | ------------------------------------------------- |
| Noch nicht geprüft | `mug`                                            | „Noch nicht geprüft“                              |
| Prüft              | `arrow.triangle.2.circlepath`                    | „Prüfe auf Updates …“                             |
| Alles aktuell      | `mug`                                            | „Alles aktuell“                                   |
| Updates verfügbar  | `mug.fill` und die Zahl aus `badgeCount` daneben | „1 Update verfügbar“ / „3 Updates verfügbar“      |
| Offline            | `mug`                                            | „Offline – Prüfung folgt, sobald das Netz da ist“ |
| Fehler             | `exclamationmark.triangle`                       | Kurze Fehlerbeschreibung, Knopf „Log öffnen“      |

Die Namen sind SF Symbols und auf dem Mac des Nutzers bestätigt, ebenso `pin`. Prüfe jedes neue Symbol vor der Verwendung.

Die Kopfzeilen stehen hier in der deutschen Fassung; die englischen stehen in `App/Localizable.xcstrings` (siehe „Sprachen und Texte“).

### Panel (`MenuBarExtra`, Stil `.window`)

1. Kopfzeile mit Phase und „Zuletzt geprüft: vor 12 Min.“ (`RelativeDateTimeFormatter` in der Sprache der App, jede Minute neu berechnet). Darunter, nur wenn das letzte Upgrade mit Exit-Code ≠ 0 endete, ein orangener Hinweis mit `exclamationmark.triangle`: „brew meldet beim Upgrade einen Fehler (Exit-Code 3). Details im Terminal-Fenster und im Log.“ (`AppState.upgradeFailureMessage`).
2. Paketliste: erst Formulae, dann Casks; je Zeile Name und „installiert → neu“. Angepinnte Pakete grau mit Pin-Symbol. Rechtsklick auf eine Zeile: „Nur dieses aktualisieren“ (siehe „Upgrade“). Ab 12 Zeilen scrollt die Liste, statt das Panel wachsen zu lassen.
3. Knöpfe: „Alles aktualisieren“ in eigener Zeile (nur aktiv bei mindestens einem nicht angepinnten Paket; während eines Upgrades deaktiviert mit Text „Upgrade läuft im Terminal …“); „Jetzt prüfen“ (während einer Prüfung und während eines Upgrades deaktiviert), daneben „Log öffnen“ nur in der Phase „Fehler“ und solange der Hinweis auf ein fehlgeschlagenes Upgrade steht (ohne Logdatei und ohne Ordner erscheint unter den Knöpfen ein Hinweis); in eigener Zeile „Einstellungen …“ (`SettingsLink`) und „Beenden“.

### Prüfplan (`Scheduler`)

Alle automatischen Auslöser rufen denselben Einstiegspunkt `AppState.checkIfDue()`. `checkIfDue()` startet eine Prüfung mit `brew update` nur, wenn alles zutrifft:

1. Es läuft keine Prüfung.
2. Es läuft kein Upgrade. Sonst stößt `brew update` mit `brew upgrade` im Terminal zusammen; geprüft wird nach dem Recheck oder beim nächsten Auslöser.
3. Das Netz ist da. Sonst Phase „Offline“.
4. `isCheckDue` sagt ja. Nach einem Fehlschlag bleibt `lastSuccess` unverändert, die Prüfung ist also weiter fällig; daraus ergibt sich die Wiederholung von selbst.

„Jetzt prüfen“ (`checkNow(runUpdate:manual:)` mit `manual: true`) übergeht Bedingung 4; der Knopf ist während eines Upgrades deaktiviert, Bedingung 2 gilt also auch dort. Der Recheck nach einem Upgrade beendet zuerst den Zustand „Upgrade läuft“ und übergeht Bedingung 4.

Jede Entscheidung (geprüft oder übersprungen, mit Grund) wird mit `os.Logger`, Kategorie `scheduler`, geloggt, damit sich der Prüfplan in der App „Konsole“ nachvollziehen lässt.

**Prüfintervall:** gespeichert in `UserDefaults` unter `checkInterval` in Sekunden, Standard 21600 (6 Stunden); das Einstellungsfenster schreibt denselben Schlüssel.

**Auslöser:**

- **Start:** 10 Sekunden nach dem Start, weil das Netz direkt nach dem Login oft noch fehlt.
- **Wecker:** `NSBackgroundActivityScheduler` mit `repeats = true`, Takt = Prüfintervall durch 3, höchstens 15 Minuten (ab 1 Stunde Prüfintervall gilt also immer die Grenze). Er prüft nicht selbst, sondern ruft nur `checkIfDue()`. Das System legt den Lauf in einen günstigen Moment und darf ihn etwas verschieben. Grund für den kurzen Takt: Liefe der Wecker im Prüfintervall und käme kurz davor eine manuelle Prüfung, folgte die nächste Prüfung erst nach fast dem doppelten Intervall. `Scheduler.restartActivity()` legt den Wecker neu an.
- **Aufwachen:** `NSWorkspace.didWakeNotification` (sie kommt über `NSWorkspace.shared.notificationCenter`, nicht über das normale Notification Center), danach 60 Sekunden warten und `checkIfDue()`.
- **Netz wieder da** (`NetworkMonitor`, `NWPathMonitor`): `AppState.networkChanged(isOnline:)` ruft `checkIfDue()`; ist nichts fällig, zurück zur vorigen Phase (`CheckStateMachine.leaveOfflinePhase()`).

**Fehlschläge:**

- Jeder Fehlschlag erhöht `consecutiveFailures`; eine erfolgreiche Prüfung setzt ihn auf 0.
- Ob ein Fehler sichtbar wird, entscheidet `Policies.showsFailure`. Bei einem stillen Fehlschlag bleiben die letzte Paketliste und die vorige Phase stehen; der nächste Wecker versucht es erneut. Typischer Grund: Der Nutzer benutzt gerade selbst brew.
- „Jetzt prüfen“ setzt den Zähler zurück und zeigt einen Fehler sofort. Der Recheck nach einem Upgrade zählt als automatische Prüfung, weil der Nutzer ihn nicht selbst auslöst.
- Ein Fehlschlag ohne Netz ergibt „Offline“, nicht „Fehler“.

**Recheck nach dem Upgrade** (`thetap://recheck`): beendet „Upgrade läuft“ und prüft ohne `brew update`. Läuft gerade eine Prüfung, wird der Recheck vorgemerkt (`CheckStateMachine.recheckPending`) und direkt nach ihrem Ende ausgeführt, statt verloren zu gehen. Die URL kann `status` (Exit-Code von `brew upgrade`) tragen; `AppState.recheckAfterUpgrade(outcome:)` merkt sich einen Fehler (siehe „Upgrade“), die Prüfung läuft in jedem Fall.

### Mitteilungen (`Notifier`)

- Der `AppDelegate` ist `UNUserNotificationCenterDelegate` und setzt sich in `applicationWillFinishLaunching(_:)` als Delegate. Apple verlangt, dass das vor dem Ende des Starts geschieht.
- Erlaubnis beim Start mit `UNUserNotificationCenter.requestAuthorization(options: [.alert])` anfragen.
- Nach jeder erfolgreichen Prüfung ruft `AppState` `notifier.handle(_:)`: `newlyOutdated` gegen die gespeicherte Menge gemeldeter Pakete. Ist das Ergebnis nicht leer, die Einstellung „Mitteilungen senden“ an und die Erlaubnis da, eine Mitteilung mit Titel und Text aus `Policies.notificationText` senden.
- Danach die Menge immer fortschreiben (neue Schlüssel ergänzen, mit `pruneNotified` aufräumen), und zwar vor dem ersten `await`. Das gilt auch, wenn keine Mitteilung gesendet wurde (nicht erlaubt oder in den Einstellungen aus; Log: `Not sending: notifications are switched off in the settings`); sonst käme beim Einschalten eine Mitteilung über längst bekannte Pakete.
- Speicherort: `UserDefaults`, Schlüssel `notifiedPackages`, als JSON-codiertes Array von `PackageKey`. Zum Testen leeren mit `defaults delete io.github.muunleit-projects.thetap notifiedPackages` (App vorher beenden).
- Kategorie `thetap.updates` mit der Aktion `thetap.upgrade` („Alles aktualisieren“, `Notifier.registerCategories()`). Sie startet das Upgrade wie der Knopf im Panel, aber nur, wenn dieser Knopf gerade aktiv ist. Sonst passiert nichts, und es wird nichts vorgemerkt (Entscheidung vom 04.12.2026).
- `userNotificationCenter(_:willPresent:)` liefert `[.banner, .list]`, damit Mitteilungen auch erscheinen, während die App aktiv ist.
- Mitteilungen funktionieren nur in der gebündelten, signierten App, nicht über `swift run`.

### Upgrade (`UpgradeLauncher`)

`UpgradeLauncher` schreibt den Text aus `UpgradeScript.content` (mit dem URL-Schema der laufenden App) bei jedem Upgrade neu als `<Schema>-upgrade.command` in `FileManager.default.temporaryDirectory`, setzt die Rechte auf `0o755`, öffnet die Datei mit `NSWorkspace.shared.open(_:)` in der Terminal-App und setzt „Upgrade läuft“. Fehler kommen als `UpgradeLaunchError` mit deutschem `userMessage` und der Ursache in `description`. Das Skript (`<BREW>` ist der brew-Pfad in einfachen Anführungszeichen; `--greedy` nur, wenn die Einstellung aktiv ist; die drei Texte stehen hier deutsch, im Skript kommen sie aus dem Katalog in der Sprache der App):

```zsh
#!/bin/zsh
eval "$('<BREW>' shellenv)"
rechecked=0
upgrade_status=""
recheck() {
  if (( ! rechecked )); then
    rechecked=1
    if [[ -n "$upgrade_status" ]]; then
      open -g "thetap://recheck?status=$upgrade_status"
    else
      open -g "thetap://recheck"
    fi
  fi
}
trap recheck EXIT
trap 'recheck; exit 130' INT
'<BREW>' upgrade --greedy --no-ask
upgrade_status=$?
echo
if (( upgrade_status != 0 )); then
  echo "brew meldet einen Fehler (Exit-Code $upgrade_status). TheTap zeigt das jetzt an."
else
  echo "Fertig. TheTap aktualisiert die Liste jetzt."
fi
recheck
read -k 1 "?Zum Schließen eine beliebige Taste drücken …"
```

- **Einzelnes Paket:** Das Kontextmenü (Rechtsklick) einer Zeile in der Paketliste bietet „Nur dieses aktualisieren“ (`AppState.startUpgrade(of:)`). Es nutzt dasselbe Skript, aber `brew upgrade --formula '<Name>' --no-ask` bzw. `--cask`, ohne `--greedy`. Der Eintrag ist deaktiviert bei angepinnten Paketen, während einer Prüfung und während eines Upgrades (`CheckStateMachine.canUpgradePackage(_:)`). Danach läuft alles wie bei „Alles aktualisieren“ (Zustand „Upgrade läuft“, Recheck mit Status).
- `thetap://recheck` löst eine Prüfung **ohne** `brew update` aus (die Daten sind frisch) und beendet den Zustand „Upgrade läuft“.
- Der Exit-Code von `brew upgrade` wird sofort danach in `upgrade_status` gesichert, denn schon `echo` würde `$?` überschreiben. Bei 0 steht „Fertig.“ im Terminal, sonst „brew meldet einen Fehler (Exit-Code N) …“. Der Recheck hängt den Code als `?status=N` an die URL; nach einem Abbruch (Strg+C, Fenster schließen) gibt es keinen Code, die URL bleibt ohne `status`.
- TheTap wertet `status` mit `UpgradeScript.upgradeOutcome(recheckURL:)` aus. Bei `.failed` zeigt das Panel den Hinweis und die Logdatei bekommt einen Eintrag (siehe „Fehlerbehandlung und Logging“); `.succeeded` und `.unknown` löschen den Hinweis, ebenso der Start des nächsten Upgrades. Der Hinweis ist keine Phase der Prüfung: Phase und Icon bleiben unberührt, die Prüfung läuft in jedem Fall.
- Das Skript stammt immer von der **laufenden** App: Aktualisiert sich TheTap über „Alles aktualisieren“ selbst, schickt für dieses eine Upgrade noch die alte Version ihr Skript, bis 1.0.0 also ohne Status.
- Der Recheck wird höchstens einmal pro Skriptlauf gesendet (Flag `rechecked`). Er kommt am normalen Ende vor dem Warten auf die Taste, damit sich die Liste aktualisiert, während der Nutzer die brew-Ausgabe liest.
- Bricht der Nutzer ab, sendet ein Trap den Recheck: Der `INT`-Trap bei Strg+C (danach `exit 130`; der `EXIT`-Trap greift nur noch über das Flag), der `EXIT`-Trap beim Schließen des Terminal-Fensters. Beide werden vor `brew upgrade` gesetzt.
- Das Skript wartet am Ende auf einen Tastendruck, weil Terminal das Fenster sonst sofort schließt und die brew-Ausgabe nicht lesbar wäre.
- Kommt trotzdem kein Recheck (nicht erprobt: etwa wenn der Prozess hart beendet wird), endet der Zustand nach 2 Stunden von selbst; die nächste reguläre Prüfung korrigiert die Liste.
- **Offene Tür für fremde Aufrufe:** Jede App, die `thetap://recheck` öffnet, löst eine Prüfung aus und beendet „Upgrade läuft“ vorzeitig. Das ist beabsichtigt harmlos, weil ohne `brew update` nur `brew outdated` läuft. Ein fremder Aufruf mit `status=3` zeigt aber ebenso den Fehler-Hinweis und schreibt einen Logeintrag, weil TheTap den Status nicht prüfen kann. Nicht geprüft ist, ob der Browser vor dem Öffnen des Schemas nachfragt.

### URL-Schema und App-Delegate

- `CFBundleURLTypes` mit dem Schema `thetap` (Debug: `thetap-debug`), eingetragen über `project.yml`. Der `AppDelegate` nimmt nur URLs mit dem eigenen Schema an (`AppIdentity.urlScheme`).
- Empfang über `@NSApplicationDelegateAdaptor` und `application(_:open:)` im `AppDelegate`; das klappt auch in einer reinen `MenuBarExtra`-App ohne Fenster. Unbekannte URLs ignorieren und loggen (Kategorie `upgrade`). Bei `recheck` loggt der `AppDelegate` auch das Ergebnis (`Recheck requested via URL (outcome: …)`).
- Jede App und jede Webseite kann `thetap://recheck` aufrufen, nicht nur das Upgrade-Skript. Folge: höchstens ein `brew outdated` (ohne `brew update`) pro Aufruf und das Ende des Zustands „Upgrade läuft“.
- Der `AppDelegate` hält `AppState`, `NetworkMonitor` und den Scheduler und ist zugleich `UNUserNotificationCenterDelegate`.
- Zwei Kopien mit derselben Bundle-ID (z. B. ein Release-Build in `build/` und die installierte App in `/Applications`) dürfen nie gleichzeitig laufen, sonst landet `thetap://recheck` womöglich in der falschen. Die Debug-App hat seit Phase 12 eine eigene Kennung und darf neben der installierten laufen.

### Einstellungen

SwiftUI-`Settings`-Szene (`App/Views/SettingsView.swift`, `Form` mit `.formStyle(.grouped)`, Breite 460), geöffnet über `SettingsLink` („Einstellungen …“) im Panel. In einer App ohne Dock-Icon erscheint das Fenster leicht hinter anderen Fenstern; `NSApp.activate()` in `onAppear` bringt es nach vorne, das Panel bleibt dabei offen. Werte werden mit `@AppStorage` gespeichert; die Schlüssel stehen als `nonisolated static` in `AppState` und `Notifier`, damit Swift 6 sie im View zulässt.

- **Beim Anmelden starten** (Abschnitt „Start“ ganz oben): `SMAppService.mainApp.register()` bzw. `unregister()`. Der Schalter ist über eine eigene `Binding` an, wenn `SMAppService.mainApp.status` `.enabled` oder `.requiresApproval` ist. Bei `.requiresApproval` erscheinen ein Hinweis und der Knopf „Anmeldeobjekte öffnen“ (`SMAppService.openSystemSettingsLoginItems()`), bei `.notFound` ein Hinweis. Fehler von `register()`/`unregister()` erscheinen als rote Zeile und im Systemlog (Kategorie `settings`). Der Status wird bei `onAppear` und bei jedem Aktivwerden der App neu gelesen, weil der Nutzer ihn auch in den Systemeinstellungen ändern kann. Nur mit der Kopie in `/Applications` einschalten: Bei zwei Kopien mit derselben Bundle-ID ist nicht verlässlich, welche beim Anmelden startet.
- **Prüfintervall:** 1, 3, 6, 12 oder 24 Stunden, Standard 6 (als „Standard“ beschriftet), gespeichert unter `checkInterval` in Sekunden. Ändert sich der Wert, ruft das Fenster `AppState.checkIntervalChanged()`; der `AppDelegate` hat dort `scheduler.restartActivity()` als Rückruf (`onCheckIntervalChange`) eingetragen, der Wecker wird also ohne Neustart neu angelegt. Ein Wert außerhalb der Auswahl (z. B. 180 zum Testen) gilt weiter und erscheint im Auswahlfeld als eigener Eintrag „Eigener Wert (3 Min.)“ (unter einer Minute in Sekunden); wählt der Nutzer einen anderen Wert, verschwindet der Eintrag.
- **Casks mit eigenem Updater einbeziehen** (`--greedy`): `includeGreedy`, Standard an. `AppState.includeGreedy` liest `UserDefaults` bei jedem Zugriff und steuert Prüfung (`BrewChecker.outdated(greedy:)`) und Upgrade (`UpgradeLauncher.start(greedy:)`), jeweils ab dem nächsten Aufruf. Beim Umschalten ruft das Fenster `AppState.includeGreedyChanged()`: Das prüft sofort, ohne `brew update` und als manuelle Prüfung (ein Fehler erscheint sofort). Während eines Upgrades geschieht nichts, der Recheck danach nimmt die neue Einstellung; läuft gerade eine Prüfung, wird die neue danach ausgeführt (`CheckStateMachine.requestRecheck()`).
- **Mitteilungen senden:** `notificationsEnabled`, Standard an (`Notifier.isEnabled`). Erlaubt macOS keine Mitteilungen (`Notifier.isAllowedBySystem()`), zeigt das Fenster einen Hinweis und den Knopf „Systemeinstellungen öffnen“ (`x-apple.systempreferences:com.apple.Notifications-Settings.extension`, Rückfall auf `x-apple.systempreferences:`); der Status wird beim Öffnen und bei jedem Aktivwerden der App neu gelesen.
- **Version:** ganz unten die Zeile „Version“ mit `CFBundleShortVersionString` und `CFBundleVersion` aus der `Info.plist` der laufenden App, z. B. „1.0.1 (Build 12)“; ein lokaler Build zeigt die Build-Nummer 1.
- **Log im Finder zeigen:** markiert `thetap.log` im Finder, öffnet sonst den Ordner, falls er existiert; gibt es beides nicht, erscheint der Hinweis „Noch kein Log vorhanden. Es entsteht beim ersten Fehler.“ Die Logik liegt in `LogFile.show(revealInFinder:)` und gilt auch für „Log öffnen“ im Panel.

## Sprachen und Texte

Die App zeigt ihre Texte auf Deutsch oder Englisch. Deutsch ist die Ausgangssprache der Kataloge (`sourceLanguage: de`); der Schlüssel eines Eintrags ist der deutsche Text. Die Entwicklungssprache von App und BrewCheck ist dagegen Englisch (`developmentLanguage: en` in `project.yml`, damit `CFBundleDevelopmentRegion = en`; `defaultLocalization: "en"` in `Package.swift`), damit macOS bei einer fremden Sprache auf Englisch zurückfällt. Wie es erprobt wurde, steht unter „Erprobtes Verhalten“.

- **Zwei Kataloge** (String Catalogs, JSON): `App/Localizable.xcstrings` (Oberfläche und Aktion der Mitteilung) und `Packages/BrewCheck/Sources/BrewCheck/Resources/Localizable.xcstrings` (Fehlertexte, Mitteilungstext, Terminaltext des Upgrade-Skripts). Jeder Eintrag hat `de` und `en` mit dem Status `translated`; die Einträge von BrewCheck tragen zusätzlich `extractionState: manual`. Beide Dateien werden von Hand gepflegt, ohne Xcode-Oberfläche; `xcodebuild` ergänzt keine Einträge.
- **Welche Sprache gilt:** die der App nach den bevorzugten Sprachen von macOS, einschließlich der Einstellung je App (Systemeinstellungen → Allgemein → Sprache & Region). Zum Ausprobieren: `open <Pfad>/TheTap.app --args -AppleLanguages '(en)'`. Steht weder Deutsch noch Englisch in der Liste, gilt Englisch, die Entwicklungssprache.
- **App:** SwiftUI-Literale (`Text("…")`, `Button("…")`, `Toggle`, `Section`, `Picker`, `LabeledContent`) werden von selbst nachgeschlagen. Texte als `String` (Status, Fehler, Beschriftungen der Auswahl, Name der Mitteilungs-Aktion, `LogFile.missingHint`) laufen über `String(localized:)`. Was keine Übersetzung braucht (die Zahl im Menüleisten-Icon, „installiert → neu“), steht in `Text(verbatim:)`. Zahlen und Fremdwerte sind Argumente des Textes (`%lld`, `%@`); den Exit-Code reicht `AppState` als `String(code)` weiter. Die Zeitangabe „vor 12 Min.“ nimmt die Sprache der App (`Bundle.main.preferredLocalizations`).
- **BrewCheck:** `Localization.text(_:_:language:)` (intern, `Localization.swift`) holt den Text. Ohne `language` kommt er aus dem Paket-Bundle und folgt damit der Sprache der App; mit `"de"` oder `"en"` aus dem Unterbundle `<Sprache>.lproj`. Ein fehlender Eintrag liefert den deutschen Schlüssel. Das Unterbundle ist nötig, weil `String(localized:locale:)` die Sprache nicht wählt. `userMessage` folgt der App, `message(in:)`, `Policies.notificationText(…language:)` und `UpgradeScript.content(…language:)` nehmen eine feste Sprache. Die CLI nutzt `message(in: "de")` und eigene deutsche Texte.
- **Nicht übersetzt:** Logdatei und Systemlog (Englisch), Paketnamen, die Ausgabe von brew und die Texte von macOS.
- **Neuen Text ergänzen:** Literal im Code schreiben und im passenden Katalog einen Eintrag mit `de` und `en` anlegen. Für die App Abgleich mit dem Compiler (nach `scripts/build.sh`); „neu“ und „unbenutzt“ müssen leer sein:

  ```zsh
  rm -rf /tmp/loc && mkdir /tmp/loc && cp App/Localizable.xcstrings /tmp/loc/
  xcrun xcstringstool sync /tmp/loc/Localizable.xcstrings $(find build/Build/Intermediates.noindex/TheTap.build -name '*.stringsdata' | sed 's/^/--stringsdata /')
  ```

  Danach die Schlüssel von `/tmp/loc/Localizable.xcstrings` mit denen der Datei im Repo vergleichen; neue Einträge und Einträge mit `extractionState: stale` zeigen die Lücken.
- **Tests:** `LocalizationTests` liest beide Kataloge aus dem Quellordner (Pfad relativ zur Testdatei) und prüft: jeder Eintrag hat `de` und `en`, `translated`, gleiche Platzhalter, das übersetzte Paket-Bundle enthält jeden Eintrag, die Terminaltexte enthalten keine Zeichen, die das Skript brechen, die Entwicklungssprache ist in Package und `project.yml` Englisch. Tests mit Wortlaut nennen die Sprache ausdrücklich.
- **CI:** `swift test --build-system swiftbuild` in `ci.yml` und `release.yml`, weil Swift 6.3.3 den Katalog im Package sonst nicht übersetzt.

## Fehlerbehandlung und Logging

Die App stürzt nie wegen brew ab und blockiert nie die Oberfläche; jeder Fehler wird geloggt und dem Nutzer kurz und verständlich angezeigt.

- **Systemlog:** `os.Logger` mit der Bundle-ID als Subsystem und den Kategorien `check`, `scheduler`, `upgrade`, `notifications` und `settings`. Der Nutzer sieht es in der App „Konsole“ (nach dem Subsystem filtern) oder im Terminal (siehe „Handproben“).
- **Logdatei:** `App/LogFile.swift` (`@MainActor`, `write(_:date:)`) schreibt Fehlerdetails und gelungene Upgrades nach `~/Library/Logs/TheTap/thetap.log` (Debug: `~/Library/Logs/TheTap Debug/`): Zeitstempel (ISO 8601, lokale Zeit), Kopfzeile `Check failed (N in a row, manual: …, shown: …)`, darunter `BrewCheckError.logDetails`, nach jedem Eintrag eine Leerzeile. Geloggt wird jeder gezählte Fehlschlag, auch ein stiller; ein Fehlschlag ohne Netz („Offline“) nicht. Fehler beim Starten des Upgrades stehen als `Upgrade could not be started` mit `Upgrade launch failed: …` in derselben Datei. Ein Upgrade, das mit Exit-Code ≠ 0 endet, steht als `Upgrade failed` mit `` `brew upgrade` exited with code N `` ebenfalls dort, ein gelungenes (Exit-Code 0) als `Upgrade finished`; ein abgebrochenes ohne Exit-Code nicht. Ab 1 MB (`maxBytes`) wird die Datei vor dem Schreiben in `thetap.log.1` umbenannt (eine ältere `.1` wird ersetzt). Nicht `/tmp` verwenden, das leert macOS. Schreibfehler landen nur im Systemlog (Kategorie `check`).
- **„Log öffnen“:** Knopf im Panel, nur in der Phase „Fehler“ und bei einem Hinweis auf ein fehlgeschlagenes Upgrade; öffnet die Logdatei mit `LogFile.show(revealInFinder: false)` (in der App „Konsole“). Fehlt die Datei, öffnet sich der Ordner; fehlt auch er, zeigt das Panel unter den Knöpfen denselben Hinweis wie die Einstellungen.
- **Meldungen in der Oberfläche:** eine Zeile in der Sprache der App (hier die deutsche Fassung, Englisch im Katalog), die sagt, was zu tun ist (`BrewCheckError.userMessage`):
  - `brewNotFound` → „Homebrew nicht gefunden. Erwartet unter /opt/homebrew oder /usr/local.“
  - `timedOut` → „brew hat nicht rechtzeitig geantwortet. Neuer Versuch folgt.“
  - `commandFailed` → „brew meldet einen Fehler. Details im Log.“
  - `invalidJSON` → „Unerwartete Antwort von brew. Details im Log.“
  - `cancelled` → „Die Prüfung wurde abgebrochen.“
- **Keine sensiblen Daten** ins Log außer der brew-Ausgabe selbst; keine Umgebungsvariablen vollständig loggen. Bekannte Ausnahme, vom Nutzer so belassen (22.10.2026): Der Eintrag zu `brewNotFound` listet alle durchsuchten Ordner, also praktisch den `PATH` der App mit Pfaden aus dem Home-Verzeichnis (die README weist darauf hin).

## Teststrategie

Die Bibliothek BrewCheck wird vollständig automatisch getestet, ohne dass dabei echtes brew läuft; die App wird anhand der Abnahmekriterien von Hand geprüft (keine UI-Tests). Testframework ist Swift Testing (`import Testing`), ausgeführt mit `swift test` im Package (in der CI und mit Xcode 26 mit `--build-system swiftbuild`, siehe „Erprobtes Verhalten“).

Jede Komponente hat eine eigene Testdatei: `OutdatedParserTests` (Fixtures `real.json` als echte Ausgabe des Nutzers, `empty.json`, `formulae-only.json`, `casks-only.json`, `pinned.json`, `extra-fields.json`, `broken.json`, `blank.json` als leere Datei), `BrewLocatorTests` (injizierter `PATH`), `ProcessRunnerTests` (echte, harmlose Systembefehle: Exit-Codes, getrennte Ausgaben, mehrere MB, Timeout, Abbruch), `BrewCheckerTests` (mit `FakeRunner`: Argumente, Umgebung, Fehlerfälle), `PoliciesTests` (Tabellen inklusive angepinnter Pakete und neuer Versionen), `CheckStateMachineTests` (Phasen, Fehlerzählung, Offline, Upgrade, vorgemerkter Recheck), `UpgradeScriptTests` (Skripttext und Auswertung der Recheck-URL), `ErrorMessageTests`, `LocalizationTests` (Kataloge und englische Texte), `LogDetailsTests` und `ModelsTests`. Neue Regeln bekommen ihre Tests in der passenden Datei. Tests, die einen Wortlaut prüfen, nennen die Sprache ausdrücklich (`language: "de"` bzw. `"en"`), damit sie nicht von der Sprache des Macs oder des Runners abhängen. Code in `App/` (z. B. `LogFile`) liegt außerhalb des Packages und wird von Hand geprüft.

- `real.json` enthält nur ein Cask (`losslesscut`) und keine Formulae; Formulae und angepinnte Pakete kommen aus selbst geschriebenen Fixtures.
- Tests dürfen nie von der Umgebung der Maschine abhängen. Gegenprobe: `HOMEBREW_NO_AUTO_UPDATE=1 swift test` muss ebenfalls grün sein.
- Die Testausgabe zählt weniger Suites als Testdateien, weil `BrewLocatorTests` und `ModelsTests` kein `@Suite` haben; das ist harmlos. `Target Platform: arm64e-apple-macos14.0` in der Ausgabe ist nur eine Anzeige des Test-Frameworks.

## Erprobtes Verhalten

Auf dem Mac des Nutzers oder in der CI beobachtet. Neue dauerhafte Erkenntnisse kommen hierher, nicht nach `STATUS.md`.

- zsh-Trap bei Abbruch (24.11.2026): Beim Schließen des Terminal-Fensters läuft ein `trap … EXIT`, bei Strg+C nicht; dort braucht es zusätzlich `trap '…; exit 130' INT` (danach läuft der EXIT-Trap noch einmal, daher das Flag `rechecked`). Mit beiden Traps endete „Upgrade läuft“ in der Handprobe in beiden Fällen sofort mit dem Recheck.

- Upgrade-Skript mit Status (10.12.2026): In der Sandbox mit zsh 5.9, gefälschtem `brew` und `open` geprüft: Exit-Code 0 ergibt „Fertig.“ und `thetap://recheck?status=0`; Code 3 ergibt die Fehlerzeile und `?status=3`; SIGINT während des Upgrades ergibt genau einen Recheck ohne `status`, das Skript endet mit 130. Auf dem Mac erschien die Fehlerzeile mit dem Exit-Code im Terminal wie erwartet.

- Fremder Aufruf mit `status` (11.12.2026): `open -a /Applications/TheTap.app "thetap://recheck?status=3"` bei genau einer laufenden Kopie zeigt den orangenen Hinweis zum fehlgeschlagenen Upgrade noch nicht an und startet kein zweites TheTap. `open -g "thetap://recheck?status=3"` ohne `-a` ließ dagegen ein zweites TheTap starten, und der Hinweis erschien nicht. Wahrscheinliche Ursache (16.12.2026): Ohne `-a` stellt macOS die URL nicht unbedingt der laufenden Kopie zu, sondern einer anderen registrierten `TheTap.app`. Läuft die Debug-App, startet `open -g` die Kopie in `/Applications` (am 10., 15. und 16.12.2026 so beobachtet, siehe „Zustellung von `thetap://`“). Im Alltag läuft nur die Kopie in `/Applications`, dort kommt die URL an.

- Scroll-Grenze (16.12.2026, Attrappe mit 13 Formulae): Das Panel zeigt die Zeilen 1 bis 11, der Rest lässt sich scrollen; das Panel wächst nicht weiter (`PackageListView.maxRows = 12`).

- Kontextmenü während einer Prüfung (16.12.2026, von Hand): „Nur dieses aktualisieren“ ist grau, solange eine Prüfung läuft.

- „Attest“ in `release.yml`: Scheitert gelegentlich an Fehlern auf der Seite von GitHub oder Sigstore (bei `v1.0.1` HTTP 500 vom Transparenzlog), nicht an TheTap. Ein Neustart des Laufs („Re-run failed jobs“) läuft dann durch (Erfahrung des Nutzers, Stand 16.12.2026).
- CI ohne Runner: Ist kein macOS-Runner frei, bricht GitHub den Job nach etwa 15 Minuten ab („The job was not acquired by Runner of type hosted“). Ein Neustart des Laufs genügt (16.12.2026, Commit `08a3cfb`).

**brew**

- Einzelnes Paket (14.12.2026, `--dry-run`): `brew upgrade --dry-run --cask tailscale-app` meldet das Update auch ohne `--greedy`, obwohl `brew outdated` den Cask ohne `--greedy` nicht zeigt; mit `--greedy` dasselbe Ergebnis. Ein genannter Cask braucht `--greedy` also nicht. `brew upgrade --formula ffmpeg` aktualisiert die veralteten Abhängigkeiten (`sdl2-compat`, `x265`) mit; „Nur dieses aktualisieren“ kann bei einer Formula also mehr als ein Paket ändern. `brew upgrade` kennt außerdem `--greedy-latest` und `--greedy-auto-updates`.
- `brew upgrade` kennt `--no-ask` (kurz `-y`) und `--greedy` (kurz `-g`).
- Zeitüberschreitung und Kindprozesse (16.12.2026, Wegwerf-Package mit `ProcessRunner` und 1 bzw. 2 Sekunden Zeit): `brew update --force` lief mit `brew.sh`, einer Sub-Shell und `git fetch` samt `git-remote-https` in einer eigenen Prozessgruppe (Gruppe = PID des gestarteten brew). Nach der Zeitüberschreitung (`timedOut`) war keiner dieser Prozesse mehr da; eine Attrappe (bash-Skript mit `sleep` im Vordergrund) verhielt sich genauso. Ein anschließendes `brew update` lief normal („Already up-to-date.“). Die Prozessgruppe muss also nicht eigens beendet werden.
- Ohne Netz scheitert `brew update` mit Exit-Code 1 und „Could not resolve host“; die App zeigt dann „Offline“, sofern `NWPathMonitor` das Netz als weg meldet.
- Ohne `HOMEBREW_NO_AUTO_UPDATE` aktualisiert `brew outdated` die API-Daten selbst; ein CLI-Lauf mit `--no-update` zeigt deshalb ggf. weniger Pakete als ein manueller `brew outdated`.

**Update über Homebrew** (Cask im eigenen Tap, `1.0.0-beta.1` → `1.0.0`, beide ad hoc signiert, 02.12.2026)

- `brew outdated --cask --greedy` erkennt den Wechsel von `1.0.0-beta.1` auf `1.0.0` als Update (`thetap (1.0.0-beta.1) != 1.0.0`), obwohl `CFBundleShortVersionString` in beiden `1.0.0` ist; „Jetzt prüfen“ in TheTap zeigt `thetap` in der Liste.
- „Alles aktualisieren“ aktualisiert TheTap über brew selbst: brew beendet die laufende App (`uninstall quit:`, Ausgabe „Application … quit successfully“), ersetzt `/Applications/TheTap.app`, gibt die Warnung „signer changed so macOS may prompt at next launch“ aus und öffnet die App wieder („Reopening 1 application closed during upgrade“). Danach läuft genau eine TheTap, `brew list --cask --versions thetap` zeigt `1.0.0`, und der Recheck hat die Liste aktualisiert. Ob die App durch brews Wiedereröffnung oder durch `thetap://recheck` aus dem Skript wieder startet, wurde nicht unterschieden.
- Keine Rückfrage von macOS, ob Terminal TheTap steuern darf; keine erneute Freigabe in „Datenschutz & Sicherheit“; keine neue Abfrage der Mitteilungs-Erlaubnis; Mitteilungen kamen weiter an; „Beim Anmelden starten“ und der Eintrag unter Anmeldeobjekte blieben erhalten. Die Warnung „signer changed“ hatte also in dieser Probe keine sichtbare Folge.
- `brew audit --cask --strict` lief mit Exit-Code 0, nachdem der Cask per `brew trust --cask muunleit-projects/tap/thetap` vertraut war. Ob `brew install` mit vollem Namen allein als Vertrauen genügt, ist offen (der Trust war schon vor der Installation gesetzt).

**Update 1.0.0 → 1.0.1 über Homebrew** (11.12.2026, ad hoc signiert)

- Der Release-Workflow hat den Cask selbst aktualisiert (Commit `thetap 1.0.1` von `github-actions[bot]`, Prüfsumme gleich der SHA-256 der Release-ZIP). `brew outdated --cask --greedy` zeigte `thetap (1.0.0) != 1.0.1`, „Alles aktualisieren“ aktualisierte TheTap; danach lief genau eine Kopie, `brew list --cask --versions thetap` zeigte `1.0.1`. macOS fragte nichts und bemängelte nichts.

**Deinstallation mit `zap` und Neuinstallation** (16.12.2026, 1.2.1)

- `brew uninstall --zap --cask thetap` (Exit-Code 0) entfernt `/Applications/TheTap.app` und legt `~/Library/Logs/TheTap` und `~/Library/Preferences/io.github.muunleit-projects.thetap.plist` in den Papierkorb („Trashing files“); `defaults read` findet die Domain danach nicht mehr.
- `brew install --cask muunleit-projects/tap/thetap` installiert wieder mit Quarantäne (`com.apple.quarantine`); beim ersten Start war die Freigabe in „Datenschutz & Sicherheit“ erneut nötig. Mit zurückgespielten Einstellungen (`defaults export`/`import`) und Log blieben Mitteilungs-Erlaubnis und „Beim Anmelden starten“ erhalten.

**Update 1.0.1 → 1.1.0 über Homebrew** (14.12.2026, ad hoc signiert)

- Der Release-Workflow hat den Cask wieder selbst aktualisiert (Commit `thetap 1.1.0`, Prüfsumme gleich der SHA-256 der Release-ZIP); `gh attestation verify` meldet Erfolg. `brew outdated --cask --greedy` zeigte `thetap (1.0.1) != 1.1.0`, „Alles aktualisieren“ aktualisierte TheTap zusammen mit den übrigen Paketen; danach lief genau eine Kopie (`x86_64 arm64`), die Einstellungen zeigten die neue Version samt Build-Nummer des Workflows. macOS fragte nichts und bemängelte nichts, „Beim Anmelden starten“ blieb an.

**macOS**

- `NWPathMonitor` meldet einen Wechsel oft mehrfach kurz nacheinander. Der `AppDelegate` loggt jede Meldung; `AppState.networkChanged` ignoriert eine Meldung ohne Statuswechsel.
- `NSBackgroundActivityScheduler` verschiebt den Wecker in beide Richtungen: Bei 60 Sekunden Takt kamen Ticks nach 53 bis 75 Sekunden (der erste nach 108); bei 900 Sekunden feuerte er schon direkt nach dem Start, vor dem Start-Trigger, der dann richtigerweise `Skipped: not due yet` loggt. Nach dem Ruhezustand begann eine Prüfung teils schon vor dem Wake-Trigger.
- `.command`-Dateien öffnen sich in der Terminal-App (nicht iTerm). Terminal schließt das Fenster, sobald die Shell sauber endet. Terminal zeigt zuerst die Zeile `<Pfad>/thetap-upgrade.command ; exit;`; so startet Terminal jede `.command`-Datei.
- Mitteilungs-Erlaubnis beim ersten Start (22.10.2026, ad hoc signierter Debug-Build): macOS zeigt ein Banner „Mitteilungen von „TheTap““. Ein Klick darauf öffnet die Systemeinstellungen (Mitteilungen → TheTap), dort „Mitteilungen erlauben“ einschalten. Die Anfrage lief rund 43 Sekunden und endete mit „Notifications are not allowed for this application“; danach war ein Neustart der App nötig (Ursache ungeklärt, obwohl `notificationSettings()` bei jeder Mitteilung neu gelesen wird). Die Erlaubnis bleibt nach einem Neubau, nach `scripts/install.sh` und beim Wechsel auf die heruntergeladene Runner-Kopie erhalten. Die Aktion „Alles aktualisieren“ erscheint als Knopf in der Mitteilung in der Mitteilungszentrale.
- Login-Start mit Ad-hoc-Signierung funktioniert für die Kopie in `/Applications`: Banner „Anmeldeobjekt hinzugefügt …“, Eintrag unter Systemeinstellungen → Allgemein → Anmeldeobjekte & Erweiterungen; bei aktivem Login-Item loggt die App `Login item status: SMAppServiceStatus(rawValue: 1)` (= `.enabled`).
- Zustellung von `thetap://` (10.12.2026): `open -g thetap://recheck…` aus dem Upgrade-Skript kam bei der Kopie in `/Applications` an, obwohl die Debug-App direkt aus `build/` gestartet worden war (Prozess-Pfad in `log show … --style ndjson` unter `processImagePath`). `open -a <Pfad>/TheTap.app "thetap://recheck?status=3"` stellt dagegen an genau diese App zu. Ein durchgehender Test Terminal → Debug-App klappt so nicht; ein Eingriff über `lsregister` wurde nicht versucht.
- `NSWorkspace.shared.open` öffnet die Logdatei in der App „Konsole“. Die URL `x-apple.systempreferences:com.apple.Notifications-Settings.extension` öffnet unter macOS 26 die Seite „Mitteilungen“.
- Freigabe einer heruntergeladenen Ad-hoc-App: Ablauf mit allen Dialogtexten in der README unter „First launch: approval in macOS“; `xattr -dr com.apple.quarantine /Applications/TheTap.app` ersetzt die Freigabe. Einstellung „Apps erlauben von“ beim Nutzer: „App Store & Bekannte Entwicklungsteams“.
- Intel-Code unter Rosetta (16.12.2026, Release 1.2.1 aus brew, `arch -x86_64 /Applications/TheTap.app/Contents/MacOS/TheTap`): `vmmap` meldet `Code Type: X86-64 (translated)`. Icon, Panel und Einstellungen erscheinen, „Jetzt prüfen“ meldet alle Pakete aktuell (mit dem brew für Apple Silicon unter `/opt/homebrew`). Ein echter Intel-Mac mit brew unter `/usr/local` wurde nicht geprüft.
- `lsregister` liegt unter `/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister`; der Dump zeigte vor dem Aufräumen vier Pfade für `TheTap.app` (`/Applications`, Papierkorb, `build/…/Debug`, `build/…/Release`).

**Swift 6 und Toolchain**

- Top-Level-`await` ist in `main.swift` erlaubt; `exit(n)` beendet die CLI mit dem Exit-Code.
- Eine `nonisolated` Funktion darf nicht auf Konstanten einer `@MainActor`-Klasse zugreifen („main actor-isolated static property … can not be referenced from a nonisolated context“). Deshalb sind `categoryIdentifier`, `upgradeActionIdentifier` und `enabledKey` in `Notifier` sowie `checkIntervalKey`, `includeGreedyKey` und `defaultCheckInterval` in `AppState` `nonisolated static`.
- Der Block von `NSBackgroundActivityScheduler.schedule` ist `@Sendable [weak self] completion in …`; `completion(.finished)` wird direkt im Block aufgerufen, nur `trigger` läuft in einer `Task { @MainActor … }`. Baut mit Swift 6.4 und 6.3.3.
- `Notifier` nutzt `UNUserNotificationCenter.current()` als lokale Konstante in den `async`-Methoden; die Delegate-Methoden im `AppDelegate` sind `nonisolated async` und springen für die Aktion per `await` auf eine `@MainActor`-Methode.
- Die `xcodebuild`-Meldung „Using the first of multiple matching destinations“ ist harmlos.
- Release-Build ohne Compiler-Warnungen (16.12.2026, Xcode 27.2, `scripts/build.sh Release ONLY_ACTIVE_ARCH=YES`). Außer der Meldung oben erscheint nur „appintentsmetadataprocessor … warning: Metadata extraction skipped, no AppIntents.framework dependency found“; harmlos, die App nutzt keine App Intents.
- Lokale Builds enthalten nur `arm64`, wenn `ONLY_ACTIVE_ARCH=YES` gesetzt ist; Universal-Builds (Apple Silicon und Intel) entstehen auf dem Runner.

**String Catalogs ohne Xcode-Oberfläche** (Wegwerf-Package und Mini-App, 14.12.2026)

- Lokal (Xcode 27.2, Swift 6.4): `swift build`/`swift test` übersetzen einen `.xcstrings`-Katalog im Package (`defaultLocalization: "de"`, `.process("Resources")`) zu `.lproj`-Ordnern.
- In der CI (Xcode 26.6, Swift 6.3.3) schlägt `swift test` im Standard fehl; mit `--build-system swiftbuild` ist es grün. Mit Swift 6.4 und `--build-system native` (abgekündigt) wird der Katalog nur roh kopiert, und es gibt keine `.lproj`.
- `de.lproj` entsteht nur, wenn die Einträge auch eine deutsche Lokalisierung haben, obwohl Deutsch die Ausgangssprache ist.
- `xcodebuild` übersetzt die Kataloge von App und Package (lokal und in der CI), ergänzt aber neue Texte aus dem Code nicht im Katalog.
- Tests mit fester Sprache: das Unter-Bundle laden (`Bundle.module.url(forResource: "en", withExtension: "lproj")`) und darauf `localizedString(forKey:value:table:)` aufrufen.

**Englische Oberfläche** (15.12.2026)

- Die Debug-App mit `open build/Build/Products/Debug/TheTap.app --args -AppleLanguages '(en)'` zeigt Panel, Kontextmenü einer Paketzeile und Einstellungen auf Englisch. Bei umbenanntem brew (Handprobe unten) erscheint „Homebrew not found. Expected in /opt/homebrew or /usr/local.“.
- Der Build der App enthält im Bundle `BrewCheck_BrewCheck.bundle` die Ordner `de.lproj` und `en.lproj`.
- Abgleich des App-Katalogs mit `xcstringstool sync` und den `.stringsdata` aus dem Build: keine neuen und keine veralteten Einträge (Befehl unter „Sprachen und Texte“).
- 130 Tests in 9 Suites grün, lokal mit Xcode 27.2 und in der CI mit Xcode 26.6 (`--build-system swiftbuild`).
- Mitteilung und Terminal-Fenster auf Englisch (15.12.2026, Debug-App mit `-AppleLanguages '(en)'` und brew-Attrappe): Mitteilung samt Knopf „Update All“, Panel, Kontextmenü, Einstellungen, Terminal-Fenster mit Fehlerzeile (Exit-Code 3) und mit „Done …“, orangener Hinweis und „Open Log“ englisch. Die URL aus dem Skript startete jedes Mal die Kopie in `/Applications` (siehe „Zustellung von `thetap://`“); sie wurde beendet und die URL mit `open -a` an die Debug-App geschickt. Weil beide Kopien `notifiedPackages` teilen, meldete die Debug-App danach den Test-Cask erneut; das ist eine Folge des Tests.
- Alle Zustände auf Englisch (16.12.2026, gleicher Aufbau): Nach einem gescheiterten Upgrade erschien der orangene Hinweis englisch, nach einem erfolgreichen war er weg. „Fehler“ (Attrappe mit Datei `fail`, `brew update` endet mit 1): Warndreieck, englische Fehlermeldung, „Open Log“, im Log „Check failed“. „Offline“ (WLAN aus, „Check Now“): Das Panel zeigt „Offline“. Nirgends deutscher Text. Gelungene Upgrades schreibt die App nicht ins Log.
- Update 1.1.0 → 1.2.0 über „Alles aktualisieren“ (16.12.2026, Mac auf Deutsch): Danach läuft 1.2.0, alle Texte deutsch wie bisher.
- Update 1.2.0 → 1.2.1 (Englisch als Rückfallsprache) über „Alles aktualisieren“ (16.12.2026, Mac auf Deutsch): Danach läuft 1.2.1, alle Texte deutsch wie bisher.
- Update 1.2.1 → 1.3.0 (eigene Kennung für Debug-Builds) über „Alles aktualisieren“ (16.12.2026): Danach läuft 1.3.0, alle Texte deutsch. Die installierte App behält Bundle-ID `io.github.muunleit-projects.thetap`, Schema `thetap` und Logordner `~/Library/Logs/TheTap/`; dort steht jetzt „Upgrade finished“.
- Fremde Sprache (16.12.2026, Debug-App mit `-AppleLanguages '(fr)'`): Mit der Entwicklungssprache `de` zeigte die App Deutsch, weil macOS auf `CFBundleDevelopmentRegion` zurückfällt. Mit `developmentLanguage: en` und `defaultLocalization: "en"` (die Kataloge weiter mit `sourceLanguage: de`) zeigt sie Englisch, auch die Fehlermeldung aus BrewCheck; mit `(de)` alles deutsch, mit `(en)` alles englisch (Prüfung mit scheiterndem `brew update` per Attrappe). `swift build`, `swift test` und `scripts/build.sh` laufen ohne neue Warnungen; beide Bundles haben `CFBundleDevelopmentRegion = en` und weiter `de.lproj` und `en.lproj`.

**Handproben**

- Systemlog live: `log stream --predicate 'subsystem == "io.github.muunleit-projects.thetap"'` (Debug-App: `….thetap.debug`); rückwirkend `log show --last 5m --predicate …`. `Logger.notice` erscheint ohne weitere Optionen. Typische Zeilen: `Trigger: startup` bzw. `Trigger: timer`, `Starting check`, `Skipped: not due yet`, `Check interval changed to … s`, `Timer set: tick every 900 s`, `Authorization granted`, `Not sending: notifications are not allowed (1 new)`, `Launch at login registered`/`unregistered`, `Login item status: …`. Erfolgreiche Prüfungen loggt `AppState` nicht selbst; sichtbar sind sie nur über die Zeilen der Kategorie `notifications`.
- Fehlschlag erzeugen: erst `which -a brew` (nur ein Treffer), dann `mv /opt/homebrew/bin/brew /opt/homebrew/bin/brew.off` → „Homebrew nicht gefunden …“. Zurück mit `mv /opt/homebrew/bin/brew.off /opt/homebrew/bin/brew`; danach muss `which brew` wieder `/opt/homebrew/bin/brew` zeigen.
- Rotation: `head -c 1100000 /dev/zero | tr '\0' 'x' > ~/Library/Logs/TheTap/thetap.log`, dann einen Fehler auslösen und `ls -l ~/Library/Logs/TheTap/` ansehen.
- Prüfplan schneller testen: App beenden, `defaults write io.github.muunleit-projects.thetap checkInterval -float 180` (3 Minuten); zurück mit `defaults delete io.github.muunleit-projects.thetap checkInterval`. Für die Debug-App die Domain `io.github.muunleit-projects.thetap.debug`.
- Probe mit Attrappe (seit Phase 12): `scripts/fake-brew.sh --packages 3 --fail-upgrade`, dann `scripts/run.sh --fake` (optional `--lang en`). Im Panel von „TheTap Debug“ „Alles aktualisieren“: Fehlerzeile im Terminal, orangener Hinweis, `Upgrade failed` in `~/Library/Logs/TheTap Debug/thetap.log`. Dann `scripts/fake-brew.sh --packages 3` und erneut: „Fertig …“, Hinweis weg, `Upgrade finished`. Weitere Fälle: `--fail-update` (Zustand „Fehler“), `--packages 13` (Scroll-Grenze). Aufräumen: Debug-App über „Beenden“ schließen, `scripts/fake-brew.sh clean`. Am 16.12.2026 so geprüft: Die URL `thetap-debug://recheck…` aus dem Skript kam bei der Debug-App an, die installierte TheTap lief unberührt weiter (Startzeit unverändert), ihr Log blieb unverändert, die Debug-App hat eine eigene `….thetap.debug.plist`.
- Bis Phase 11 (10.12.2026): Die Debug-App teilte Bundle-ID und Schema mit der installierten App; die URL aus dem Skript startete deshalb die Kopie in `/Applications` und musste mit `open -a` an die Debug-App geschickt werden.
- Fehlgeschlagenes Upgrade durchgehend (11.12.2026): Attrappe wie oben, die installierte 1.0.1 direkt aus `/Applications/TheTap.app/Contents/MacOS/TheTap` mit dem `PATH` der Attrappe gestartet. „Alles aktualisieren“ zeigte im Terminal die Fehlerzeile mit Exit-Code 3, im Panel den orangenen Hinweis samt „Log öffnen“, `thetap.log` bekam „Upgrade failed“; mit der Datei `succeed` verschwand der Hinweis. Es lief durchgehend nur eine TheTap.
- Welche Kopie läuft: `pgrep -fl TheTap` zeigt den Pfad; `lipo -archs /Applications/TheTap.app/Contents/MacOS/TheTap` ergibt lokal gebaut `arm64`, heruntergeladen `x86_64 arm64`. Signatur: `codesign -dv /Applications/TheTap.app` mit `Signature=adhoc` und `TeamIdentifier=not set`.
