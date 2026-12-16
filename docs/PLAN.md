# TheTap – Bauplan für die KI

20.10.2026, neu gegliedert am 27.10.2026, Phasen 9 bis 11 ergänzt am 04.12.2026, Arbeitsregeln für Claude Code am 16.12.2026 · @M.

## Zweck und Kontext

TheTap ist eine Menüleisten-App für macOS, die regelmäßig prüft, welche Homebrew-Pakete veraltet sind, darüber per Mitteilung informiert und auf Klick alle Upgrades im Terminal startet. Sie ist in erster Linie für den Eigengebrauch gedacht; andere laden die fertig gebaute App von GitHub herunter (Phase 7a), oder installieren sie über einen eigenen Homebrew-Tap (Phase 8). Seit Version 1.0.0 (Phasen 0 bis 8) läuft sie im Alltag, seit Version 1.0.1 (Phase 9) sind Tap und Release abgesichert, seit Version 1.1.0 (Phase 10) kann sie einzelne Pakete aktualisieren, seit Version 1.2.0 (Phase 11) zeigt sie ihre Texte auf Deutsch oder Englisch.

Vorbild ist [muunleit-projects/show_updates](https://github.com/muunleit-projects/show_updates): eine Go-App mit Fyne-Fenster, die beim Login `brew update` und `brew outdated` ausführt. TheTap baut die Idee in Swift neu und ersetzt das Fenster durch ein Icon in der Menüleiste, das selbstständig prüft.

Dieses Dokument ist die Arbeitsanweisung für die KI, die die App baut. Lies es zu Beginn jeder Sitzung ganz. Die Entscheidungen im Abschnitt „Feste Entscheidungen“ gelten; willst du davon abweichen, frag zuerst den Nutzer. Widerspricht eine Datei im Repo dem Plan, gilt die Datei; sprich den Widerspruch an und passe den Plan an.

| Datei             | Inhalt                                                     | Lesen                                                |
| ----------------- | ---------------------------------------------------------- | ---------------------------------------------------- |
| `docs/PLAN.md`    | Arbeitsregeln, feste Entscheidungen, Phasen, offene Punkte | zu Beginn jeder Sitzung                              |
| `docs/STATUS.md`  | aktueller Stand, offene Probleme, nächster Schritt         | zu Beginn jeder Sitzung                              |
| `docs/SPEC.md`    | technische Spezifikation und erprobtes Verhalten           | wenn Code, ein Skript oder `project.yml` sich ändert |
| `docs/RELEASE.md` | Ablauf eines Releases, Homebrew-Tap                        | wenn ein Release oder der Tap dran ist               |
| `README.md`       | Anleitung für Nutzer der App (englisch)                    | wenn sich sichtbares Verhalten ändert                |

## Arbeitsregeln für die KI

Der Nutzer hat keine Erfahrung mit Swift und Xcode, aber etwas mit Code-Editoren, und verlässt sich auf dich. Arbeite deshalb in kleinen, überprüfbaren Schritten und erkläre, was du tust und was er selbst tun muss.

- **Arbeitsweise: Claude Code.** Du arbeitest seit dem 15.12.2026 mit Claude Code direkt im Repo auf dem Mac (`~/Programmieren/swift/TheTap`, der Tap unter `~/Programmieren/homebrew-tap`). Du liest und änderst Dateien selbst, führst Befehle selbst aus (bauen, testen, `git`, `gh`, `brew`) und wertest ihre Ausgabe selbst aus. Maßgeblich ist der Stand im Repo; lies eine Datei nach, statt ihren Inhalt zu raten. Vorher lief die Arbeit im Chat, der Nutzer führte jeden Befehl selbst aus.
- **Sitzungsstart.** Lies `PLAN.md`, `STATUS.md` und die Dateien, die `STATUS.md` unter „Nächster Schritt“ nennt. Prüfe mit `git status`, ob es Änderungen gibt, die noch nicht im Commit sind.
- **Sitzungsende.** Ist ein Schritt erledigt oder verlangt es der Nutzer, bringst du `STATUS.md` auf den neuen Stand: aktuelle Phase und Schritt, letzter Commit, zuletzt erledigte Schritte, offene Probleme und nächster Schritt.
- **Jede Information an einer Stelle.** Neue Entscheidungen kommen nach `PLAN.md` unter „Feste Entscheidungen“, dauerhafte Erkenntnisse (Verhalten von macOS, brew, Swift, Toolchain) nach `SPEC.md` unter „Erprobtes Verhalten“, alles Vorläufige nach `STATUS.md`. Nichts wird zusätzlich an einer zweiten Stelle festgehalten. Der Fortschritt innerhalb einer Phase steht nur in `STATUS.md`; ist eine Phase abgenommen, trägst du sie in `PLAN.md` unter „Abgeschlossene Phasen“ ein und kürzt `STATUS.md`. Einzelheiten zu erledigten Schritten stehen in den Commits.
- **Ein Schritt nach dem anderen.** Du erledigst einen überschaubaren Schritt, prüfst ihn und berichtest knapp, was sich geändert hat und was das Ergebnis war. Braucht der nächste Schritt den Nutzer (eine Entscheidung, eine Probe von Hand), wartest du auf seine Rückmeldung.
- **Was nur der Nutzer kann.** Alles, was Augen oder Hände am Mac braucht, macht der Nutzer: in die Menüleiste und auf Mitteilungen schauen, in der App klicken, WLAN ausschalten, Freigaben in den Systemeinstellungen. Du bereitest solche Proben vor (bauen, Attrappen anlegen, App starten), sagst genau, was er tun soll und was zu erwarten ist, und räumst danach auf.
- **Erst grün, dann weiter.** Nach jeder Code-Änderung führst du `swift build` und `swift test` im Package und `scripts/build.sh` aus. Bei Fehlern zuerst reparieren. Reine Änderungen an Dokumenten brauchen das nicht. Nach jedem Push prüfst du die CI mit `gh run list` bzw. `gh run watch`.
- **Rückfrage vor Schritten nach außen.** Commits machst du nach jedem abgeschlossenen Schritt. Vor einem Push, einem Tag, einem Release, Änderungen am Tap oder auf GitHub und vor allem, was sich schwer rückgängig machen lässt, fragst du den Nutzer, sofern er es nicht schon für genau diesen Schritt freigegeben hat. Programme des Nutzers (z. B. die installierte TheTap) beendest du nur, wenn eine Probe es verlangt, und startest sie danach wieder.
- **Editor ist Zed.** Der Nutzer arbeitet im Editor Zed, ohne dessen KI-Funktionen, nicht in der Xcode-Oberfläche (seit 04.12.2026; vorher VS Code, siehe „Feste Entscheidungen“). Alles muss sich per Terminal-Befehl oder Zed-Task bauen, testen und starten lassen. Setzt ein Schritt doch Xcode voraus, kennzeichne ihn ausdrücklich als Ausnahme.
- **Klickanleitungen für den Nutzer.** Alles, was er in der App, im Finder, auf GitHub oder in den Systemeinstellungen tun muss, beschreibst du als nummerierte Schrittfolge mit den genauen Menü- und Knopfnamen.
- **Fachbegriffe erklären.** Beim ersten Auftreten eines Swift- oder Homebrew-Begriffs ein Satz Erklärung.
- **Nichts erfinden.** Bei Unsicherheit über eine Apple-API, ein SF-Symbol, ein brew-Flag oder eine Cask-Angabe prüfst du nach (z. B. mit `brew <befehl> --help`, `brew audit` oder einem kleinen Versuch) oder sagst offen, dass es ungeprüft ist.
- **Phasen-Abschluss.** Am Ende jeder Phase gehst du die Abnahmekriterien mit dem Nutzer durch; abgehakt wird erst, wenn er die Proben von Hand bestätigt hat.
- **Sprache.** Mit dem Nutzer sprichst du Deutsch. Code, Bezeichner, Kommentare und Commit-Messages auf Englisch; alle Texte, die der Nutzer in der App sieht, auf Deutsch und Englisch (String Catalogs, Deutsch ist die Ausgangssprache der Kataloge, Englisch der Rückfall); die CLI bleibt deutsch. Die `README.md` ist englisch (siehe „Feste Entscheidungen“); die Dateien in `docs/` bleiben deutsch. Neue Texte kommen in beide Sprachen in den passenden Katalog (siehe `SPEC.md`, „Sprachen und Texte“).
- **Keine Fremdbibliotheken.** Nur Apple-Frameworks und die Swift-Standardbibliothek. XcodeGen ist ein Werkzeug, keine Abhängigkeit der App.
- **Git.** Das generierte `TheTap.xcodeproj` und der Ordner `build/` werden nicht eingecheckt. `App/Info.plist` erzeugt XcodeGen ebenfalls; sie wird aber eingecheckt und nur über `project.yml` geändert. Die GitHub-Actions-Prüfung ist eine zusätzliche Kontrolle; wird sie rot, reparierst du zuerst.

## Feste Entscheidungen

Diese Punkte sind mit dem Nutzer abgestimmt und werden nicht ohne Rücksprache geändert.

- **Name und Kennungen:** App `TheTap.app`, Bundle-ID `io.github.muunleit-projects.thetap` (nie mehr ändern), URL-Schema `thetap`, Logordner `~/Library/Logs/TheTap/`. Debug-Builds heißen „TheTap Debug“ und haben eigene Kennungen: Bundle-ID `io.github.muunleit-projects.thetap.debug`, URL-Schema `thetap-debug`, Logordner `~/Library/Logs/TheTap Debug/` (entschieden am 16.12.2026, gebaut in Phase 12). _Grund:_ Handproben mit der Debug-App sollen die installierte TheTap nicht stören.
- **Plattform:** Nur macOS, Mindestversion macOS 26 (Tahoe), in `project.yml` und `Package.swift`. _Grund:_ Gebaut für den Mac des Nutzers; die neuesten SwiftUI-APIs sind nutzbar. Wer die App herunterlädt, braucht ebenfalls macOS 26.
- **Entwicklungsumgebung:** Zed ohne KI-Funktionen (entschieden am 04.12.2026, ersetzt VS Code); Xcode ist nur installiert (Compiler, SDK, `xcodebuild`). Die Tasks liegen in `.zed/tasks.json`. _Grund:_ Der Nutzer arbeitet inzwischen mit Zed; alles läuft weiter per Befehl.
- **Toolchain:** Lokal Xcode 27.2 mit Swift 6.4, in der CI Xcode 26.6 mit Swift 6.3.3. Deshalb `swift-tools-version: 6.0` in `Package.swift` und nur APIs, die es im SDK von Xcode 26 gibt. Maßstab ist die CI: Was dort nicht baut, gilt als Fehler. _Grund:_ Auch die Release-Builds entstehen auf dem GitHub-Runner.
- **Sprache und UI:** Swift 6 im Sprachmodus 6, SwiftUI; AppKit nur, wo SwiftUI nicht reicht. _Grund:_ Menüleiste, Mitteilungen und Login-Start sind eingebaute macOS-Funktionen.
- **Sprache der Dokumente:** Nur die `README.md` ist englisch (entschieden am 02.12.2026); die Dateien in `docs/` bleiben deutsch. Die App zeigt ihre Texte auf Deutsch oder Englisch (siehe „Englische Oberfläche“); die README zitiert seit dem 15.12.2026 die englischen Texte der App direkt. Dialogtexte und Einstellungen von macOS zitiert sie unverändert auf Deutsch und erklärt sie in Klammern auf Englisch; diese Übersetzungen sind keine offiziellen englischen macOS-Wortlaute. _Grund:_ Die englischen Wortlaute der macOS-Dialoge sind nicht bekannt.
- **Form:** Menüleisten-App ohne Dock-Icon: `MenuBarExtra` mit Stil `.window`, `LSUIElement = YES`. _Grund:_ Ein Panel mit scrollbarer Paketliste und Knöpfen statt eines schlichten Menüs.
- **Prüfung:** `brew update`, danach `brew outdated --json=v2 --greedy`. _Grund:_ Wie das Vorbild; `--greedy` erfasst auch Casks mit eigenem Updater.
- **Standardwerte:** Prüfintervall alle 6 Stunden, „Casks mit eigenem Updater einbeziehen“ (`--greedy`) an (bestätigt am 24.11.2026). _Grund:_ Eine Woche Alltag (28.10. bis 08.11.2026) ohne Auffälligkeiten; beide Werte lassen sich in den Einstellungen ändern.
- **Upgrade:** Alles auf einmal im Terminal: `brew upgrade --greedy --no-ask` über ein temporäres `.command`-Skript (ab Phase 10 auch für ein einzelnes Paket, siehe unten); es öffnet sich auf dem Mac des Nutzers in der Terminal-App. _Grund:_ Manche Casks fragen nach dem sudo-Passwort und brauchen ein echtes Terminal; kein AppleScript-Berechtigungsdialog.
- **Mitteilungen:** `UserNotifications`, nur wenn neue veraltete Pakete dazukommen. _Grund:_ Nicht bei jeder Prüfung erneut stören.
- **Mitteilungs-Aktion „Alles aktualisieren“:** wirkt nur, wenn der Knopf im Panel gerade aktiv ist; sonst passiert nichts, und es wird nichts vorgemerkt (entschieden am 04.12.2026). Die README erklärt das. _Grund:_ Ein Upgrade, das später von selbst startet, wäre überraschend.
- **Einzelnes Paket aktualisieren:** Kontextmenü „Nur dieses aktualisieren“ in der Paketliste (entschieden am 04.12.2026, gebaut in Phase 10). Läuft wie „Alles aktualisieren“ im Terminal. _Grund:_ Manchmal soll nur ein Paket sofort aktuell sein.
- **Pakete ausblenden:** Keine eigene Liste „Nicht melden“ (entschieden am 04.12.2026). Wer ein Paket zurückhalten will, pinnt es in brew. _Grund:_ Nicht gewünscht.
- **Englische Oberfläche:** String Catalog mit Deutsch (Ausgangssprache) und Englisch (entschieden am 04.12.2026, gebaut in Phase 11). Die Sprache folgt der Einstellung von macOS, ohne Umschalter in der App; `brewcheck-cli` bleibt deutsch. Steht weder Deutsch noch Englisch in der Sprachliste von macOS, zeigt die App Englisch: Entwicklungssprache von App und BrewCheck ist `en` (`developmentLanguage` in `project.yml`, `defaultLocalization` in `Package.swift`; entschieden am 16.12.2026, Release `v1.2.1`). Die Schlüssel der Kataloge bleiben die deutschen Texte. _Grund:_ Wer die App über den Tap installiert, spricht nicht unbedingt Deutsch; die CLI ist nur ein Entwicklerwerkzeug.
- **Aufbau der Übersetzungen:** Je ein Katalog in `App/` und in BrewCheck (entschieden am 14.12.2026). Jeder Eintrag hat eine `de`- und eine `en`-Lokalisierung, ein Test meldet fehlende. Die Einträge werden von Hand gepflegt. Die CLI fragt bei BrewCheck fest die deutschen Texte an. `ci.yml` und `release.yml` rufen `swift test --build-system swiftbuild` auf. _Grund:_ Jeder Text bleibt bei seinem Code, und `swift test` prüft die Übersetzungen; ohne die Option übersetzt Swift 6.3.3 in der CI den Katalog nicht (siehe `SPEC.md`).
- **Zustandslogik:** Die Regeln für Phasen, Fehlerzählung, Offline, Upgrade und vorgemerkten Recheck liegen als `CheckStateMachine` in BrewCheck; `AppState` führt nur aus, was dort entschieden wird (entschieden am 14.12.2026, gebaut in Phase 10). _Grund:_ So prüft `swift test` die Logik, die vorher nur von Hand geprüft wurde.
- **Autostart:** `SMAppService.mainApp`, Schalter in den Einstellungen. _Grund:_ Offizieller Weg seit macOS 13.
- **Sandbox:** App Sandbox ausgeschaltet. _Grund:_ Eine Sandbox-App darf `/opt/homebrew/bin/brew` nicht starten.
- **CLI:** Bleibt als Entwicklerwerkzeug zum Testen der Kernlogik, mit deutschen Texten. _Grund:_ Im Alltag nutzt der Nutzer nur die Menüleisten-App.
- **Signierung:** Ad hoc (`CODE_SIGN_IDENTITY: "-"` in `project.yml`), lokal und in GitHub Actions. **Kein Apple Developer Program** (entschieden am 20.10.2026), also keine Developer-ID-Signatur und keine Notarisierung. Geprüft: Mitteilungen und Login-Start funktionieren damit, auch nach einem Neubau (22. und 26.10.2026); ein kostenloses „Personal Team“ ist nicht nötig. _Grund:_ Kostenlos; Mitteilungs-Erlaubnis und Login-Start hängen an der Bundle-ID. Folge: Wer die App herunterlädt, muss sie beim ersten Start in den Systemeinstellungen freigeben.
- **Verteilung:** GitHub Releases: Ein Versions-Tag `vX.Y.Z` startet `.github/workflows/release.yml`; der Workflow baut eine Release-App für Apple Silicon und Intel und hängt sie als ZIP an den Release. _Grund:_ Kostenlos, ohne eigenen Server; gebaut wird auf einem sauberen GitHub-Runner, nicht auf dem Mac des Nutzers.
- **Homebrew:** eigener Tap `muunleit-projects/homebrew-tap` mit dem Cask `thetap` (entschieden am 27.10.2026). Ab Phase 7b kommt die Alltagskopie in `/Applications` nur noch über brew; eine selbst kopierte App würde die von brew verwaltete Kopie überschreiben, ohne dass brew es merkt (`scripts/install.sh` ist deshalb seit Phase 12 gelöscht). Zum Entwickeln bleibt `scripts/run.sh`. _Grund:_ Das offizielle `homebrew/cask` nimmt keine nicht notarisierten Apps auf: Apps in offiziellen Casks müssen die Gatekeeper-Prüfung auf einem Mac mit Standardeinstellungen bestehen (Developer-ID-Signatur und Notarisierung), Casks ohne beides hat Homebrew mit Version 5.0.0 abgekündigt und bis September 2026 entfernt, und ein vom Autor selbst eingereichtes Paket braucht mindestens 225 Sterne, 90 Forks oder 90 Beobachter (geklärt am 27.10.2026 anhand der Homebrew-Dokumentation); ein eigener Tap ist kostenlos, und Updates laufen über TheTap selbst („Alles aktualisieren“). Fremde Taps lädt brew seit Version 6.0.0 nur nach ausdrücklichem Vertrauen; die README lässt Nutzer deshalb vor der Installation `brew trust --cask muunleit-projects/tap/thetap` ausführen (ob `brew install` mit vollem Namen allein genügt, ist ungeprüft, siehe `SPEC.md`). `--no-quarantine` gibt es nicht mehr; die Freigabe in „Datenschutz & Sicherheit“ ist also wie beim Download nötig.
- **Quarantäne im Cask:** Der Cask bekommt keinen `postflight`-Block, der `xattr -dr com.apple.quarantine` ausführt (entschieden am 03.12.2026). Die Freigabe in „Datenschutz & Sicherheit“ bleibt Sache des Nutzers. _Grund:_ Der Nutzer soll wissen, was passiert, und gegebenenfalls selbst handeln; ein stilles Umgehen von Gatekeeper wäre das Gegenteil. Die README und der `caveats`-Text des Cask erklären die Freigabe.
- **Cask automatisch aktualisieren:** Bei jedem Release mit einem Tag ohne Bindestrich (`v1.0.1`) passt ein Schritt am Ende von `release.yml` `Casks/thetap.rb` im Tap an (entschieden und gebaut am 03.12.2026). Tags mit Bindestrich (`v1.1.0-beta.1`) lassen den Cask unberührt. _Grund:_ Nutzer von brew sollen nur normale Versionen bekommen; `livecheck` mit `:github_latest` ignoriert Vorabversionen ohnehin. Der Schritt läuft nach „Publish GitHub Release“, weil der Cask auf die ZIP im Release zeigt, und pusht direkt auf `main` des Tap (kein Pull Request), mit einem Deploy Key (Schreibrecht nur auf `homebrew-tap`) im Secret `TAP_DEPLOY_KEY` des TheTap-Repos. `scripts/update-cask.sh` setzt `version` und `sha256` und prüft das Ergebnis. Ein `brew audit` läuft im Workflow nicht: Es ändern sich nur zwei Zeilen, und die Prüfsumme stammt aus demselben Lauf, der die ZIP gebaut hat. Schlägt der Schritt fehl, bleibt das Release bestehen, und der Cask wird von Hand nach `docs/RELEASE.md` angepasst.
- **Herkunftsbescheinigung blockiert den Release:** Der Schritt „Attest“ in `release.yml` bricht den Release ab, wenn er scheitert (entschieden am 11.12.2026). Scheitert er an einem Serverfehler (so bei `v1.0.1`: Sigstore-Transparenzlog meldete HTTP 500), startet der Nutzer den Lauf auf GitHub neu, der Tag bleibt (siehe `RELEASE.md`). _Grund:_ Es soll keinen Release ohne Bescheinigung geben; ein Ausfall kostet nur einen Neustart.
- **Versionsnummer:** Der Tag gibt die Version vor (`v0.2.0` → `0.2.0`); `MARKETING_VERSION` in `project.yml` wird vor dem Taggen auf dieselbe Nummer gesetzt. _Grund:_ `Info.plist` liest Version und Build-Nummer aus den Build-Einstellungen.
- **Repo:** [muunleit-projects/TheTap](https://github.com/muunleit-projects/TheTap), Branch `main`, auf den Mac geklont nach `~/Programmieren/swift/TheTap`.
- **CI:** GitHub Actions auf dem Runner `macos-26`: `swift test` und App-Build bei jedem Push auf `main` und bei Pull Requests, ohne `if:`-Bedingungen. _Grund:_ Zweite, unabhängige Prüfung neben den Testläufen des Nutzers.

## Architektur und Projektstruktur

Alle Logik, die ohne Oberfläche auskommt, liegt in der Bibliothek BrewCheck; die App ist nur eine dünne Hülle darum. So lässt sich der Kern mit `swift test` und der CLI prüfen, ohne Xcode zu öffnen. Die genaue Spezifikation steht in `SPEC.md`.

```text
TheTap.app (SwiftUI) ─┐
                      ├──► BrewCheck (Bibliothek) ──Process──► brew update / outdated
brewcheck-cli ────────┘

TheTap.app ──.command-Skript──► Terminal: brew upgrade ──thetap://recheck──► TheTap.app
```

- **BrewCheck** (Swift Package, Bibliothek): brew finden, Befehle mit Timeout ausführen, JSON parsen, den Text des Upgrade-Skripts erzeugen, Texte für Fehler, Mitteilung und Terminal auf Deutsch und Englisch (Katalog `Resources/Localizable.xcstrings`), dazu reine Entscheidungsregeln (`Policies`).
- **brewcheck-cli** (Swift Package, ausführbar): ruft BrewCheck auf und gibt die Liste im Terminal aus. Nur zum Testen.
- **TheTap** (App-Target): Menüleiste, Zustand, Netzwerkstatus, Zeitplan, Mitteilungen, Upgrade-Start, Einstellungen, Logdatei.

```text
TheTap/                          # Repo-Wurzel
├── project.yml                  # XcodeGen-Beschreibung des App-Projekts
├── README.md                    # Anleitung für Nutzer
├── LICENSE                      # MIT
├── Packages/BrewCheck/
│   ├── Package.swift
│   ├── Sources/
│   │   ├── BrewCheck/           # Bibliothek, mit Resources/Localizable.xcstrings
│   │   └── BrewCheckCLI/        # ausführbares Produkt "brewcheck-cli"
│   └── Tests/BrewCheckTests/
│       └── Fixtures/            # JSON-Beispiele, real.json aus echtem brew
├── App/
│   ├── TheTapApp.swift          # @main, MenuBarExtra, Settings-Szene
│   ├── AppIdentity.swift        # Bundle-ID, URL-Schema, Logordner aus der Info.plist
│   ├── AppDelegate.swift        # hält AppState und Scheduler, URL-Schema, Mitteilungs-Delegate
│   ├── AppState.swift           # @Observable, @MainActor
│   ├── NetworkMonitor.swift     # NWPathMonitor
│   ├── Scheduler.swift          # Start, Wecker, Aufwachen
│   ├── Notifier.swift           # Mitteilungen
│   ├── UpgradeLauncher.swift    # .command-Skript ins Terminal
│   ├── LogFile.swift            # ~/Library/Logs/TheTap/thetap.log (Debug: TheTap Debug/)
│   ├── Views/                   # MenuBarLabel, PanelView, PackageListView, SettingsView
│   ├── Localizable.xcstrings    # Texte der App, Deutsch und Englisch
│   ├── Info.plist               # von XcodeGen erzeugt, eingecheckt
│   └── Assets.xcassets/         # App-Icon, erzeugt aus design/
├── design/AppIcon-1024.png      # Master des App-Icons
├── scripts/
│   ├── build.sh                 # xcodegen generate + xcodebuild (Debug, oder Release als 1. Parameter)
│   ├── run.sh                   # Debug bauen, laufende Debug-App beenden, neu starten (--lang, --fake)
│   ├── fake-brew.sh             # brew-Attrappe für Handproben in ~/thetap-fake
│   ├── make-icons.sh            # Icon-Größen aus design/ erzeugen
│   ├── check-version.sh         # Tag gegen MARKETING_VERSION prüfen (Release-Workflow)
│   └── update-cask.sh           # version und sha256 im Cask setzen (Release-Workflow)
├── .zed/                        # tasks.json (Test, CLI, App bauen, App starten)
├── .github/workflows/
│   ├── ci.yml                   # swift test + App-Build bei Push und Pull Request
│   └── release.yml              # bei Tag v…: Release-Build, ZIP, GitHub-Release
├── docs/                        # PLAN.md, STATUS.md, SPEC.md, RELEASE.md
└── .gitignore                   # u. a. TheTap.xcodeproj/, build/, .build/
```

**Achtung Ordnernamen:** Der CLI-Ordner heißt `BrewCheckCLI`, nicht `brewcheck`. Das macOS-Dateisystem unterscheidet standardmäßig nicht zwischen Groß- und Kleinschreibung; `BrewCheck` und `brewcheck` wären derselbe Ordner.

**XcodeGen statt Xcode-Oberfläche:** Eine Mac-App braucht ein Xcode-Projekt, aber niemand muss es in Xcode öffnen. Mit [XcodeGen](https://github.com/yonaskolb/XcodeGen) beschreibt `project.yml` das Projekt als lesbaren Text; `xcodegen generate` erzeugt daraus `TheTap.xcodeproj`, und `xcodebuild` baut die App. Du änderst nur `project.yml`. Was darin steht und was die Skripte tun, beschreibt `SPEC.md` unter „Projekt und Build“.

## Phasenplan

Jede Phase endet mit einem lauffähigen Stand und Kriterien, die der Nutzer selbst abhakt. Eine Phase beginnt erst, wenn die vorige abgehakt ist; Ausnahmen sind vermerkt. Größere Phasen sind in nummerierte Schritte geteilt. Jeder Schritt, der Code ändert, endet mit grünem `swift test`, grünem `scripts/build.sh` und einem Commit; `STATUS.md` nennt den aktuellen Schritt.

### Abgeschlossene Phasen

| Phase                                       | Inhalt                                                                                                                                | Abgenommen | Letzter Commit |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------- | ---------- | -------------- |
| 0 – Werkzeuge und Repo                      | Xcode, Swift-Erweiterung, XcodeGen, Repo, `.gitignore`, `docs/`, `.vscode/`, CI                                                       | ✓          | –              |
| 1 – Kernbibliothek mit Tests                | Datenmodell, `BrewLocator`, `ProcessRunner`, `OutdatedParser`, `BrewChecker`, `Policies`                                              | ✓          | –              |
| 2 – CLI                                     | `BrewCheckError.userMessage`, `brewcheck-cli`                                                                                         | ✓          | –              |
| 3 – App-Gerüst                              | `project.yml`, `build.sh`, `run.sh`, `MenuBarExtra`, `AppState`, Panel                                                                | ✓          | –              |
| 4 – Upgrade und Recheck                     | `UpgradeScript`, `UpgradeLauncher`, `thetap://recheck`, Zustand „Upgrade läuft“                                                       | ✓          | `64eaa17`      |
| 5 – Automatik und Mitteilungen              | `NetworkMonitor`, `checkIfDue()`, Scheduler, stille Wiederholung, `Notifier` mit Aktion                                               | 22.10.2026 | `a8c0114`      |
| 6 – Einstellungen, Login-Start, Feinschliff | Logdatei, Einstellungsfenster, `scripts/install.sh`, „Beim Anmelden starten“, App-Icon, Recheck-Traps im Upgrade-Skript, Woche Alltag | 24.11.2026 | `68763bb`      |
| 7a – Build und Release über GitHub          | Version aus Build-Einstellungen, `release.yml`, Testrelease (gelöscht), README zum Download                                           | 27.10.2026 | `83a151f`      |
| 7b – Update-Test über eigenen Homebrew-Tap  | Tap-Repo und Cask `thetap`, Schritt „Checksum“ in `release.yml`, `v1.0.0-beta.1` und `v1.0.0`, Update über „Alles aktualisieren“      | 02.12.2026 | `d96810c`      |
| 8 – Homebrew-Tap veröffentlichen            | README-Abschnitt „Install with Homebrew“ (mit `brew trust`), Audit, Release-Ablauf bis in den Tap                                       | 02.12.2026 | `8807ab2`      |
| 9 – Pflege und Absicherung                  | Tap-README, Lizenz und CI, Actions auf SHAs, Dependabot, `check-version.sh` und Bescheinigung in `release.yml`, Ergebnis des Upgrades, Zed statt VS Code, Release `v1.0.1` über den Tap | 11.12.2026 | `1462d42`      |
| 10 – Feinschliff und Einzel-Upgrade         | `CheckStateMachine` in BrewCheck, „Log öffnen“ ohne Logdatei, Prüfung nach Umschalten von „Casks mit eigenem Updater“, Version und eigenes Intervall in den Einstellungen, „Nur dieses aktualisieren“, Release `v1.1.0` über den Tap | 14.12.2026 | `f212636`      |
| 11 – Englische Oberfläche                   | String Catalogs in `App/` und BrewCheck (Deutsch und Englisch), `Localization.swift`, `LocalizationTests`, CI mit `--build-system swiftbuild`, README mit englischen Texten der App, Release `v1.2.0` über den Tap | 16.12.2026 | `b627d81`      |

Phase 7a wurde vor Phase 6, Schritt 6 gezogen, weil sie den App-Code nicht berührt. Die ausführlichen Schritte und Abnahmekriterien der abgeschlossenen Phasen stehen in der Git-Historie dieser Datei (Fassungen vor dem 27.10.2026, vor dem 24.11.2026, vor dem 02.12.2026, vor dem 11.12.2026, vor dem 14.12.2026 und vor dem 16.12.2026). Was der Update-Test ergeben hat, steht in `SPEC.md` unter „Erprobtes Verhalten“ und in der README unter „Updating“.

### Geplante Phasen

Geplant am 16.12.2026 nach der Durchsicht der offenen Probleme. Die Phase endet mit einem Release über den Tap.

#### Phase 12 – Entwicklerkomfort (Release `v1.3.0`)

Handproben mit der Debug-App sollen laufen, ohne die installierte TheTap zu stören. Heute teilen sich beide Bundle-ID, URL-Schema, Einstellungen und Logdatei: Die URL aus dem Upgrade-Skript startet die Kopie in `/Applications`, `scripts/run.sh` beendet jede laufende TheTap, und die brew-Attrappe wird für jede Probe neu geschrieben.

1. **Eigene Kennung für Debug-Builds:** In der Konfiguration `Debug` Bundle-ID `io.github.muunleit-projects.thetap.debug`, URL-Schema `thetap-debug`, Name „TheTap Debug“ und Logordner `~/Library/Logs/TheTap Debug/`. Release bleibt unverändert. Die App liest ihr Schema aus der eigenen `Info.plist`; `UpgradeScript` bekommt es als Parameter, der Logger-Subsystem-Name folgt der Bundle-ID.
2. **`scripts/run.sh`** beendet nur noch die Debug-App, nicht die installierte TheTap; Optionen für die Sprache (`--lang en`) und die Attrappe (`--fake`).
3. **brew-Attrappe im Repo:** `scripts/fake-brew.sh` legt `~/thetap-fake/brew` an und schaltet die Fälle um (Anzahl Pakete, `brew update` scheitert, `brew upgrade` scheitert oder gelingt); `scripts/fake-brew.sh clean` räumt auf.
4. **Gelungene Upgrades ins Log:** `thetap.log` bekommt „Upgrade finished“, wie heute schon „Upgrade failed“.
5. **Aufräumen:** `scripts/install.sh` löschen (seit Phase 7b nicht mehr benutzt).
6. **Dokumente:** `SPEC.md` (Handproben mit den neuen Skripten), README (Abschnitt für Entwickler), `.zed/tasks.json` falls nötig.
7. **Release `v1.3.0`.**

Abnahmekriterien:

- [ ] Debug-App und installierte TheTap laufen gleichzeitig; „Alles aktualisieren“ in der Debug-App (mit Attrappe) meldet sich per `thetap-debug://` bei der Debug-App zurück, die installierte bleibt unberührt.
- [ ] Ein gelungenes und ein gescheitertes Upgrade stehen im Log der Debug-App.
- [ ] Die Release-App hat weiter Bundle-ID `io.github.muunleit-projects.thetap` und Schema `thetap`; das Update über den Tap läuft wie bisher.
- [ ] `swift test` ist lokal und in der CI grün.

## Offene Punkte

Diese Punkte sind noch nicht entschieden oder geklärt. Trage die Antwort unter „Feste Entscheidungen“ (oder in `SPEC.md` unter „Erprobtes Verhalten“) ein und lösche den Punkt.

Derzeit keine.

## Quellen

- Durchsicht von TheTap und `homebrew-tap` am 04.12.2026 (Grundlage der Phasen 9 bis 11)
- [actions/attest](https://github.com/actions/attest) und [Dependabot für GitHub Actions](https://docs.github.com/en/code-security/dependabot/working-with-dependabot/keeping-your-actions-up-to-date-with-dependabot) – Phase 9
- [Zed: Tasks](https://zed.dev/docs/tasks) und [Zed: Swift](https://zed.dev/docs/languages/swift) – Editor
- Apple: [Localizing and varying text with a string catalog](https://developer.apple.com/documentation/xcode/localizing-and-varying-text-with-a-string-catalog), Forum: [xcstrings in a Swift Package building via swift build fails](https://developer.apple.com/forums/thread/739447) – Phase 11
- [muunleit-projects/show_updates](https://github.com/muunleit-projects/show_updates) – Vorbild, insbesondere [checkupdates.go](https://raw.githubusercontent.com/muunleit-projects/show_updates/main/pkg/checkupdates/checkupdates.go)
- [Homebrew-Manpage](https://docs.brew.sh/Manpage) – Optionen von `outdated` und `upgrade` (`--json=v2`, `--greedy`, `--no-ask`), `brew trust`, Umgebungsvariablen
- [XcodeGen](https://github.com/yonaskolb/XcodeGen), Standardwerte der Info.plist in [InfoPlistGenerator.swift](https://github.com/yonaskolb/XcodeGen/blob/master/Sources/XcodeGenKit/InfoPlistGenerator.swift)
- [gh release create](https://cli.github.com/manual/gh_release_create) – Optionen `--verify-tag`, `--prerelease`, `--generate-notes`
- [Apple: Safely open apps on your Mac](https://support.apple.com/en-us/102445) – Freigabe nicht notarisierter Apps über „Datenschutz & Sicherheit“
- Homebrew: [Acceptable Casks](https://docs.brew.sh/Acceptable-Casks) (Gatekeeper-Pflicht), [Package Acceptance Policy](https://docs.brew.sh/Package-Acceptance-Policy) (Sterne, Forks, Beobachter), [Tap Trust](https://docs.brew.sh/Tap-Trust), [How to Create and Maintain a Tap](https://docs.brew.sh/How-to-Create-and-Maintain-a-Tap), [Cask Cookbook](https://docs.brew.sh/Cask-Cookbook), [Security and Supply Chain](https://docs.brew.sh/Homebrew-Security-and-Supply-Chain) (Quarantäne)
- [Workbrew: What Homebrew 5.0.0 means](https://workbrew.com/blog/what-homebrew-5-0-0-means-for-your-mac-fleet) – Ende von `--no-quarantine`, Entfernen nicht notarisierter Casks bis September 2026
