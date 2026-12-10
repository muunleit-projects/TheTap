# TheTap – Bauplan für die KI

20.10.2026, neu gegliedert am 27.10.2026, Phasen 9 bis 11 ergänzt am 04.12.2026 · @M.

## Zweck und Kontext

TheTap ist eine Menüleisten-App für macOS, die regelmäßig prüft, welche Homebrew-Pakete veraltet sind, darüber per Mitteilung informiert und auf Klick alle Upgrades im Terminal startet. Sie ist in erster Linie für den Eigengebrauch gedacht; andere laden die fertig gebaute App von GitHub herunter (Phase 7a), oder installieren sie über einen eigenen Homebrew-Tap (Phase 8). Seit Version 1.0.0 (Phasen 0 bis 8) läuft sie im Alltag; die Phasen 9 bis 11 sichern Tap und Release ab, schließen kleine Lücken, bringen das Aktualisieren einzelner Pakete und eine englische Oberfläche.

Vorbild ist [muunleit-projects/show_updates](https://github.com/muunleit-projects/show_updates): eine Go-App mit Fyne-Fenster, die beim Login `brew update` und `brew outdated` ausführt. TheTap baut die Idee in Swift neu und ersetzt das Fenster durch ein Icon in der Menüleiste, das selbstständig prüft.

Dieses Dokument ist die Arbeitsanweisung für die KI, die die App baut. Lies es zu Beginn jeder Sitzung ganz. Die Entscheidungen im Abschnitt „Feste Entscheidungen“ gelten; willst du davon abweichen, frag zuerst den Nutzer. Widerspricht eine hochgeladene Datei dem Plan, gilt die Datei; sprich den Widerspruch an und passe den Plan an.

| Datei             | Inhalt                                                     | Hochladen                                            |
| ----------------- | ---------------------------------------------------------- | ---------------------------------------------------- |
| `docs/PLAN.md`    | Arbeitsregeln, feste Entscheidungen, Phasen, offene Punkte | in jedem Chat                                        |
| `docs/STATUS.md`  | aktueller Stand, offene Probleme, nächster Schritt         | in jedem Chat                                        |
| `docs/SPEC.md`    | technische Spezifikation und erprobtes Verhalten           | wenn Code, ein Skript oder `project.yml` sich ändert |
| `docs/RELEASE.md` | Ablauf eines Releases, Homebrew-Tap                        | wenn ein Release oder der Tap dran ist               |
| `README.md`       | Anleitung für Nutzer der App (englisch)                               | wenn sich sichtbares Verhalten ändert                |

## Arbeitsregeln für die KI

Der Nutzer hat keine Erfahrung mit Swift und Xcode, aber etwas mit Code-Editoren, und verlässt sich auf dich. Arbeite deshalb in kleinen, überprüfbaren Schritten und erkläre alles, was er selbst tun muss.

- **Arbeitsweise: Chat.** Du arbeitest im Chat (Claude, Free-Plan; so arbeitet der Nutzer an dem Mac, an dem die App entsteht; bestätigt am 04.12.2026) und hast keinen Zugriff auf den Mac. Der Nutzer führt jeden Befehl selbst aus und kopiert dir das Ergebnis in den Chat. Maßgeblich sind die Dateien, die in diesem Chat vorliegen; frag nach einer Datei, statt ihren Inhalt zu raten.
- **Sitzungsstart.** Jeder neue Chat beginnt im selben Projekt. Der Nutzer lädt `PLAN.md`, `STATUS.md` und die Dateien hoch, die `STATUS.md` unter „Nächster Schritt“ nennt. Alternativ lädt er das ganze Repo als ZIP hoch (auf GitHub „Code“ → „Download ZIP“; enthält den Stand des letzten Pushs).
- **Sitzungsende.** Am Ende jedes Chats, wenn ein Schritt erledigt ist oder der Nutzer es verlangt, lieferst du eine aktualisierte `STATUS.md`: aktuelle Phase und Schritt, letzter Commit, zuletzt erledigte Schritte, offene Probleme, nächster Schritt und die Dateien für den nächsten Chat.
- **Jede Information an einer Stelle.** Neue Entscheidungen kommen nach `PLAN.md` unter „Feste Entscheidungen“, dauerhafte Erkenntnisse (Verhalten von macOS, brew, Swift, Toolchain) nach `SPEC.md` unter „Erprobtes Verhalten“, alles Vorläufige nach `STATUS.md`. Nichts wird zusätzlich an einer zweiten Stelle festgehalten. Der Fortschritt innerhalb einer Phase steht nur in `STATUS.md`; ist eine Phase abgenommen, trägst du sie in `PLAN.md` unter „Abgeschlossene Phasen“ ein und kürzt `STATUS.md`. Einzelheiten zu erledigten Schritten stehen in den Commits.
- **Ein Schritt pro Antwort.** Jede Antwort enthält einen überschaubaren Schritt: welche Dateien, ihr Inhalt, die Befehle zum Prüfen mit der erwarteten Ausgabe und was der Nutzer zurückmelden soll. Danach wartest du auf die Rückmeldung.
- **Immer ganze Dateien.** Gib jede neue oder geänderte Datei vollständig aus, mit ihrem Pfad als Überschrift, nie als Ausschnitt oder Diff. Der Nutzer ersetzt den Dateiinhalt komplett. Halte Dateien klein, lieber mehrere kurze als eine lange. Ausnahmen sind `PLAN.md`, `SPEC.md` und `README.md`: Dort gibst du nur die geänderten Abschnitte aus, jeden vollständig von seiner Überschrift bis zur nächsten, und sagst, welchen Abschnitt er ersetzt. Kannst du Dateien zum Herunterladen liefern, lieferst du auch diese drei vollständig.
- **Erst grün, dann weiter.** Nach jeder Code-Änderung lässt du den Nutzer `swift build` und `swift test` im Package und `scripts/build.sh` ausführen. Bei Fehlern zuerst reparieren. Reine Änderungen an Dokumenten brauchen das nicht.
- **Sparsam mit Ausgaben und Kontingent.** Der Free-Plan hat ein Nutzungslimit, das sich alle fünf Stunden erneuert. Keine langen Erklärungen ohne Anlass und keinen Code doppelt ausgeben. Bei langen Ausgaben bittest du nur um die Fehlermeldungen oder die letzten Zeilen und nennst den passenden Befehl, z. B. `swift test 2>&1 | tail -40`.
- **Editor ist Zed.** Der Nutzer arbeitet im Editor Zed, ohne dessen KI-Funktionen, nicht in der Xcode-Oberfläche (seit 04.12.2026; vorher VS Code, siehe „Feste Entscheidungen“). Alles muss sich per Terminal-Befehl oder Zed-Task bauen, testen und starten lassen. Setzt ein Schritt doch Xcode voraus, kennzeichne ihn ausdrücklich als Ausnahme. Bis Phase 9, Schritt 6 liegen im Repo noch die Tasks für VS Code (`.vscode/`).
- **Klickanleitungen für den Nutzer.** Alles, was er in Zed, im Finder, auf GitHub oder in den Systemeinstellungen tun muss, beschreibst du als nummerierte Schrittfolge mit den genauen Menü- und Knopfnamen.
- **Fachbegriffe erklären.** Beim ersten Auftreten eines Swift- oder Homebrew-Begriffs ein Satz Erklärung.
- **Nichts erfinden.** Bei Unsicherheit über eine Apple-API, ein SF-Symbol, ein brew-Flag oder eine Cask-Angabe sagst du das offen und lässt den Nutzer nachprüfen (z. B. mit `brew <befehl> --help` oder `brew audit`), statt zu raten.
- **Phasen-Abschluss.** Am Ende jeder Phase gehst du die Abnahmekriterien mit dem Nutzer durch; abgehakt wird erst, wenn er sie geprüft hat.
- **Sprache.** Code, Bezeichner, Kommentare und Commit-Messages auf Englisch; alle Texte, die der Nutzer in der App oder CLI sieht, auf Deutsch; ab Phase 11 hat jeder Text der App zusätzlich eine englische Fassung im String Catalog, die CLI bleibt deutsch. Die `README.md` ist englisch (siehe „Feste Entscheidungen“); die Dateien in `docs/` bleiben deutsch.
- **Keine Fremdbibliotheken.** Nur Apple-Frameworks und die Swift-Standardbibliothek. XcodeGen ist ein Werkzeug, keine Abhängigkeit der App.
- **Git.** Nach jedem abgeschlossenen Schritt nennst du die Befehle zum Committen und Pushen samt Commit-Nachricht. Das generierte `TheTap.xcodeproj` und der Ordner `build/` werden nicht eingecheckt. `App/Info.plist` erzeugt XcodeGen ebenfalls; sie wird aber eingecheckt und nur über `project.yml` geändert. Die GitHub-Actions-Prüfung ist eine zusätzliche Kontrolle; ihr Ergebnis meldet der Nutzer, wenn sie rot wird.

## Feste Entscheidungen

Diese Punkte sind mit dem Nutzer abgestimmt und werden nicht ohne Rücksprache geändert.

- **Name und Kennungen:** App `TheTap.app`, Bundle-ID `io.github.muunleit-projects.thetap` (nie mehr ändern), URL-Schema `thetap`, Logordner `~/Library/Logs/TheTap/`.
- **Plattform:** Nur macOS, Mindestversion macOS 26 (Tahoe), in `project.yml` und `Package.swift`. _Grund:_ Gebaut für den Mac des Nutzers; die neuesten SwiftUI-APIs sind nutzbar. Wer die App herunterlädt, braucht ebenfalls macOS 26.
- **Entwicklungsumgebung:** Zed ohne KI-Funktionen (entschieden am 04.12.2026, ersetzt VS Code); Xcode ist nur installiert (Compiler, SDK, `xcodebuild`). Die Tasks liegen ab Phase 9, Schritt 6 in `.zed/tasks.json`; `.vscode/` entfällt. _Grund:_ Der Nutzer arbeitet inzwischen mit Zed; alles läuft weiter per Befehl.
- **Toolchain:** Lokal Xcode 27.1 mit Swift 6.4, in der CI Xcode 26.6 mit Swift 6.3.3. Deshalb `swift-tools-version: 6.0` in `Package.swift` und nur APIs, die es im SDK von Xcode 26 gibt. Maßstab ist die CI: Was dort nicht baut, gilt als Fehler. _Grund:_ Auch die Release-Builds entstehen auf dem GitHub-Runner.
- **Sprache und UI:** Swift 6 im Sprachmodus 6, SwiftUI; AppKit nur, wo SwiftUI nicht reicht. _Grund:_ Menüleiste, Mitteilungen und Login-Start sind eingebaute macOS-Funktionen.
- **Sprache der Dokumente:** Nur die `README.md` ist englisch (entschieden am 02.12.2026); die Dateien in `docs/` bleiben deutsch. Die App zeigt bis Phase 11 nur deutsche Texte (danach siehe „Englische Oberfläche“). Die README zitiert Knopfnamen, Meldungen der App und Dialogtexte von macOS unverändert auf Deutsch und erklärt sie in Klammern auf Englisch; diese Übersetzungen sind keine offiziellen englischen macOS-Wortlaute. _Grund:_ Die englischen Wortlaute der macOS-Dialoge sind nicht bekannt, und die Texte der App sind ohnehin deutsch.
- **Form:** Menüleisten-App ohne Dock-Icon: `MenuBarExtra` mit Stil `.window`, `LSUIElement = YES`. _Grund:_ Ein Panel mit scrollbarer Paketliste und Knöpfen statt eines schlichten Menüs.
- **Prüfung:** `brew update`, danach `brew outdated --json=v2 --greedy`. _Grund:_ Wie das Vorbild; `--greedy` erfasst auch Casks mit eigenem Updater.
- **Standardwerte:** Prüfintervall alle 6 Stunden, „Casks mit eigenem Updater einbeziehen“ (`--greedy`) an (bestätigt am 24.11.2026). _Grund:_ Eine Woche Alltag (28.10. bis 08.11.2026) ohne Auffälligkeiten; beide Werte lassen sich in den Einstellungen ändern.
- **Upgrade:** Alles auf einmal im Terminal: `brew upgrade --greedy --no-ask` über ein temporäres `.command`-Skript (ab Phase 10 auch für ein einzelnes Paket, siehe unten); es öffnet sich auf dem Mac des Nutzers in der Terminal-App. _Grund:_ Manche Casks fragen nach dem sudo-Passwort und brauchen ein echtes Terminal; kein AppleScript-Berechtigungsdialog.
- **Mitteilungen:** `UserNotifications`, nur wenn neue veraltete Pakete dazukommen. _Grund:_ Nicht bei jeder Prüfung erneut stören.
- **Mitteilungs-Aktion „Alles aktualisieren“:** wirkt nur, wenn der Knopf im Panel gerade aktiv ist; sonst passiert nichts, und es wird nichts vorgemerkt (entschieden am 04.12.2026). Die README erklärt das (Phase 9). _Grund:_ Ein Upgrade, das später von selbst startet, wäre überraschend.
- **Einzelnes Paket aktualisieren:** Kontextmenü „Nur dieses aktualisieren“ in der Paketliste (entschieden am 04.12.2026, gebaut in Phase 10). Läuft wie „Alles aktualisieren“ im Terminal. _Grund:_ Manchmal soll nur ein Paket sofort aktuell sein.
- **Pakete ausblenden:** Keine eigene Liste „Nicht melden“ (entschieden am 04.12.2026). Wer ein Paket zurückhalten will, pinnt es in brew. _Grund:_ Nicht gewünscht.
- **Englische Oberfläche:** String Catalog mit Deutsch (Ausgangssprache) und Englisch (entschieden am 04.12.2026, gebaut in Phase 11). Die Sprache folgt der Einstellung von macOS, ohne Umschalter in der App; `brewcheck-cli` bleibt deutsch. _Grund:_ Wer die App über den Tap installiert, spricht nicht unbedingt Deutsch; die CLI ist nur ein Entwicklerwerkzeug.
- **Autostart:** `SMAppService.mainApp`, Schalter in den Einstellungen. _Grund:_ Offizieller Weg seit macOS 13.
- **Sandbox:** App Sandbox ausgeschaltet. _Grund:_ Eine Sandbox-App darf `/opt/homebrew/bin/brew` nicht starten.
- **CLI:** Bleibt als Entwicklerwerkzeug zum Testen der Kernlogik, mit deutschen Texten. _Grund:_ Im Alltag nutzt der Nutzer nur die Menüleisten-App.
- **Signierung:** Ad hoc (`CODE_SIGN_IDENTITY: "-"` in `project.yml`), lokal und in GitHub Actions. **Kein Apple Developer Program** (entschieden am 20.10.2026), also keine Developer-ID-Signatur und keine Notarisierung. Geprüft: Mitteilungen und Login-Start funktionieren damit, auch nach einem Neubau (22. und 26.10.2026); ein kostenloses „Personal Team“ ist nicht nötig. _Grund:_ Kostenlos; Mitteilungs-Erlaubnis und Login-Start hängen an der Bundle-ID. Folge: Wer die App herunterlädt, muss sie beim ersten Start in den Systemeinstellungen freigeben.
- **Verteilung:** GitHub Releases: Ein Versions-Tag `vX.Y.Z` startet `.github/workflows/release.yml`; der Workflow baut eine Release-App für Apple Silicon und Intel und hängt sie als ZIP an den Release. _Grund:_ Kostenlos, ohne eigenen Server; gebaut wird auf einem sauberen GitHub-Runner, nicht auf dem Mac des Nutzers.
- **Homebrew:** eigener Tap `muunleit-projects/homebrew-tap` mit dem Cask `thetap` (entschieden am 27.10.2026). Ab Phase 7b kommt die Alltagskopie in `/Applications` nur noch über brew; `scripts/install.sh` würde die von brew verwaltete Kopie überschreiben, ohne dass brew es merkt. Zum Entwickeln bleibt `scripts/run.sh`. _Grund:_ Das offizielle `homebrew/cask` nimmt keine nicht notarisierten Apps auf: Apps in offiziellen Casks müssen die Gatekeeper-Prüfung auf einem Mac mit Standardeinstellungen bestehen (Developer-ID-Signatur und Notarisierung), Casks ohne beides hat Homebrew mit Version 5.0.0 abgekündigt und bis September 2026 entfernt, und ein vom Autor selbst eingereichtes Paket braucht mindestens 225 Sterne, 90 Forks oder 90 Beobachter (geklärt am 27.10.2026 anhand der Homebrew-Dokumentation); ein eigener Tap ist kostenlos, und Updates laufen über TheTap selbst („Alles aktualisieren“). Fremde Taps lädt brew seit Version 6.0.0 nur nach ausdrücklichem Vertrauen; die README lässt Nutzer deshalb vor der Installation `brew trust --cask muunleit-projects/tap/thetap` ausführen (ob `brew install` mit vollem Namen allein genügt, ist ungeprüft, siehe `SPEC.md`). `--no-quarantine` gibt es nicht mehr; die Freigabe in „Datenschutz & Sicherheit“ ist also wie beim Download nötig.
- **Quarantäne im Cask:** Der Cask bekommt keinen `postflight`-Block, der `xattr -dr com.apple.quarantine` ausführt (entschieden am 03.12.2026). Die Freigabe in „Datenschutz & Sicherheit“ bleibt Sache des Nutzers. _Grund:_ Der Nutzer soll wissen, was passiert, und gegebenenfalls selbst handeln; ein stilles Umgehen von Gatekeeper wäre das Gegenteil. Die README und der `caveats`-Text des Cask erklären die Freigabe.
- **Cask automatisch aktualisieren:** Bei jedem Release mit einem Tag ohne Bindestrich (`v1.0.1`) passt ein Schritt am Ende von `release.yml` `Casks/thetap.rb` im Tap an (entschieden und gebaut am 03.12.2026). Tags mit Bindestrich (`v1.1.0-beta.1`) lassen den Cask unberührt. _Grund:_ Nutzer von brew sollen nur normale Versionen bekommen; `livecheck` mit `:github_latest` ignoriert Vorabversionen ohnehin. Der Schritt läuft nach „Publish GitHub Release“, weil der Cask auf die ZIP im Release zeigt, und pusht direkt auf `main` des Tap (kein Pull Request), mit einem Deploy Key (Schreibrecht nur auf `homebrew-tap`) im Secret `TAP_DEPLOY_KEY` des TheTap-Repos. `scripts/update-cask.sh` setzt `version` und `sha256` und prüft das Ergebnis. Ein `brew audit` läuft im Workflow nicht: Es ändern sich nur zwei Zeilen, und die Prüfsumme stammt aus demselben Lauf, der die ZIP gebaut hat. Schlägt der Schritt fehl, bleibt das Release bestehen, und der Cask wird von Hand nach `docs/RELEASE.md` angepasst.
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

- **BrewCheck** (Swift Package, Bibliothek): brew finden, Befehle mit Timeout ausführen, JSON parsen, den Text des Upgrade-Skripts erzeugen, deutsche Fehlertexte, dazu reine Entscheidungsregeln (`Policies`).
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
│   │   ├── BrewCheck/           # Bibliothek
│   │   └── BrewCheckCLI/        # ausführbares Produkt "brewcheck-cli"
│   └── Tests/BrewCheckTests/
│       └── Fixtures/            # JSON-Beispiele, real.json aus echtem brew
├── App/
│   ├── TheTapApp.swift          # @main, MenuBarExtra, Settings-Szene
│   ├── AppDelegate.swift        # hält AppState und Scheduler, URL-Schema, Mitteilungs-Delegate
│   ├── AppState.swift           # @Observable, @MainActor
│   ├── NetworkMonitor.swift     # NWPathMonitor
│   ├── Scheduler.swift          # Start, Wecker, Aufwachen
│   ├── Notifier.swift           # Mitteilungen
│   ├── UpgradeLauncher.swift    # .command-Skript ins Terminal
│   ├── LogFile.swift            # ~/Library/Logs/TheTap/thetap.log
│   ├── Views/                   # MenuBarLabel, PanelView, PackageListView, SettingsView
│   ├── Info.plist               # von XcodeGen erzeugt, eingecheckt
│   └── Assets.xcassets/         # App-Icon, erzeugt aus design/
├── design/AppIcon-1024.png      # Master des App-Icons
├── scripts/
│   ├── build.sh                 # xcodegen generate + xcodebuild (Debug, oder Release als 1. Parameter)
│   ├── run.sh                   # Debug bauen, laufende App beenden, neu starten
│   ├── install.sh               # Release-Build nach /Applications
│   ├── make-icons.sh            # Icon-Größen aus design/ erzeugen
│   └── update-cask.sh           # version und sha256 im Cask setzen (Release-Workflow)
├── .vscode/                     # tasks.json (Test, CLI, App bauen, App starten), extensions.json; ab Phase 9 .zed/tasks.json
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

Phase 7a wurde vor Phase 6, Schritt 6 gezogen, weil sie den App-Code nicht berührt. Die ausführlichen Schritte und Abnahmekriterien der abgeschlossenen Phasen stehen in der Git-Historie dieser Datei (Fassungen vor dem 27.10.2026, vor dem 24.11.2026 und vor dem 02.12.2026). Was der Update-Test ergeben hat, steht in `SPEC.md` unter „Erprobtes Verhalten“ und in der README unter „Updating“.

### Geplante Phasen

Geplant am 04.12.2026 nach einer Durchsicht beider Repos. Reihenfolge: 9, 10, 11. Jede Phase endet mit einem Release über den Tap.

#### Phase 9 – Pflege und Absicherung (Release `v1.0.1`)

Kein neues sichtbares Verhalten der App außer Schritt 5. Ziel: Tap vollständig, Lieferkette abgesichert, Cask-Automatik einmal echt erprobt.

1. **Tap-README und Lizenz:** Die `README.md` des Tap besteht nur aus der Überschrift. Neu: Zweck, die drei Befehle (`brew tap`, `brew trust`, `brew install`), Hinweis auf die Freigabe in macOS, Deinstallation, Link zu TheTap; dazu `LICENSE` (MIT).
2. **Tap-CI:** `.github/workflows/ci.yml` im Tap mit `brew style` und `brew audit --cask --strict` bei Push und Pull Request. So wird jeder automatische Cask-Commit nachträglich geprüft, ohne dass der Release-Workflow selbst `brew audit` braucht. Die genauen Befehle auf dem Runner erproben; Maßstab ist ein grüner Lauf.
3. **Actions festnageln und Dependabot:** In beiden Repos jede Action auf einen Commit-SHA statt auf ein Versions-Tag setzen, mit der Version als Kommentar; dazu `.github/dependabot.yml` mit `package-ecosystem: github-actions`. _Grund:_ Der Release-Job hat Schreibrecht auf das Repo und den Deploy Key des Tap; ein verschobenes Tag einer Action könnte das ausnutzen.
4. **Versions-Prüfung und Bescheinigung in `release.yml`:** Schritt „Check version“ vor dem Build bricht ab, wenn der Teil des Tags vor dem Bindestrich nicht `MARKETING_VERSION` in `project.yml` entspricht. Schritt „Attest“ nach „Zip app“ mit `actions/attest-build-provenance` (braucht `id-token: write` und `attestations: write`). Nutzer können die Herkunft der ZIP dann mit `gh attestation verify` prüfen; das ersetzt die Notarisierung nicht. Wie sich „Check version“ ohne verbrauchten Tag erproben lässt, klären wir in diesem Schritt.
5. **Ergebnis des Upgrades:** Das Upgrade-Skript merkt sich den Exit-Code von `brew upgrade` und sendet ihn mit (`thetap://recheck?status=<Code>`). Bei Code ≠ 0 schreibt es „brew meldet einen Fehler …“ statt „Fertig.“, TheTap zeigt einen Hinweis im Panel und schreibt einen Logeintrag. Skripttext und Auswertung der URL liegen in BrewCheck (`UpgradeScript.swift`); Tests in `UpgradeScriptTests`.
6. **Dokumente und Editor:** `RELEASE.md` bereinigen (veraltet: „Solange Phase 6 nicht abgehakt ist …“, die Liste der verbrauchten Tags, „Grundgerüst (noch nie gelaufen …)“, die offenen Fragen zu `uninstall quit:` und `depends_on macos: :tahoe`). Die README erklärt, wann die Mitteilungs-Aktion nichts tut. `SPEC.md` hält fest, dass jede App und Webseite `thetap://recheck` auslösen kann (Folge: höchstens ein `brew outdated` und das Ende von „Upgrade läuft“). Die vier Tasks als `.zed/tasks.json`, `.vscode/` löschen, README-Abschnitt „Visual Studio Code“ und `SPEC.md` auf Zed umstellen; ob Zed das Package `Packages/BrewCheck` von selbst erkennt, prüft der Nutzer.
7. **Release `v1.0.1`** nach `RELEASE.md`. Dabei laufen „Check out tap“ und „Update Homebrew cask“ zum ersten Mal, danach die Tap-CI auf dem Commit `thetap 1.0.1`; dann Update über „Alles aktualisieren“.

Abnahmekriterien:

- [ ] Die Tap-Seite auf GitHub erklärt Installation, Freigabe und Deinstallation.
- [ ] Die Tap-CI ist grün, auch auf dem automatischen Commit `thetap 1.0.1`.
- [ ] Alle Actions in beiden Repos sind auf SHAs festgenagelt; Dependabot ist eingerichtet.
- [ ] Ein Tag, dessen Nummer nicht zu `project.yml` passt, lässt den Release-Workflow vor dem Build abbrechen.
- [ ] `gh attestation verify TheTap-1.0.1.zip --repo muunleit-projects/TheTap` meldet Erfolg.
- [ ] Ein absichtlich fehlschlagendes Upgrade zeigt im Terminal und im Panel einen Fehler; ein erfolgreiches bleibt unverändert.
- [ ] Die Tasks „Test“, „CLI“, „App bauen“ und „App starten“ laufen in Zed.
- [ ] TheTap 1.0.1 kam über den Tap, ohne dass der Cask von Hand angepasst wurde.

#### Phase 10 – Feinschliff und Einzel-Upgrade (Release `v1.1.0`)

Kleine offene Probleme aus `STATUS.md` und das Aktualisieren einzelner Pakete.

1. **Optional: Zustandslogik testbar machen.** Phasenwechsel, Fehlerzählung, vorgemerkter Recheck und Offline liegen heute in `AppState` und werden nur von Hand geprüft. Als reiner Typ (z. B. `CheckStateMachine`) in BrewCheck gälten für sie dieselben Tests wie für `Policies`. Kommt vor Schritt 5, weil das Einzel-Upgrade diese Logik erweitert. Ob der Schritt kommt, entscheidet der Nutzer zu Beginn der Phase (siehe „Offene Punkte“).
2. **„Log öffnen“ ohne Datei:** dieselbe Logik wie „Log im Finder zeigen“ in den Einstellungen.
3. **Sofort prüfen nach Umschalten von „Casks mit eigenem Updater“:** ohne `brew update`, wie der Recheck.
4. **Version und eigenes Intervall in den Einstellungen:** unten „TheTap 1.1.0 (Build 12)“ aus `CFBundleShortVersionString` und `CFBundleVersion`; ein `checkInterval` außerhalb der Auswahl erscheint als Eintrag „Eigener Wert (… Min.)“ statt als leeres Feld.
5. **Einzelnes Paket aktualisieren:**
   - Kontextmenü (Rechtsklick) auf einer Zeile der Paketliste: „Nur dieses aktualisieren“. Deaktiviert bei angepinnten Paketen, während einer Prüfung und während eines Upgrades.
   - Dasselbe `.command`-Skript mit `brew upgrade --formula <Name>` bzw. `brew upgrade --cask <Name>`; die Angabe trennt Formula und Cask mit gleichem Namen. Der Name steht wie der brew-Pfad in einfachen Anführungszeichen.
   - Ungeprüft: ob ein einzeln genannter Cask mit eigenem Updater zusätzlich `--greedy` braucht. Vor dem Bau mit `brew upgrade --help` und einer Handprobe klären.
   - Danach wie bei „Alles aktualisieren“: Zustand „Upgrade läuft“, Recheck mit Exit-Code (Phase 9, Schritt 5).
   - `UpgradeScript.content` bekommt einen optionalen Paket-Parameter; Tests in `UpgradeScriptTests`.
6. **Dokumente:** `SPEC.md` (Upgrade, Panel, Einstellungen) und README („Package list“, „Upgrade“, „Settings“).
7. **Release `v1.1.0`.**

Abnahmekriterien:

- [ ] „Log öffnen“ zeigt ohne Logdatei den Ordner oder einen Hinweis.
- [ ] Nach dem Umschalten von „Casks mit eigenem Updater“ ändert sich die Liste innerhalb einer Minute.
- [ ] Das Einstellungsfenster zeigt Version und Build-Nummer; ein eigenes Intervall erscheint als eigener Eintrag.
- [ ] „Nur dieses aktualisieren“ aktualisiert genau ein Paket (je einmal mit einer Formula und einem Cask probiert); danach fehlt es in der Liste, die übrigen sind noch da.
- [ ] Bei einem angepinnten Paket ist der Eintrag deaktiviert.

#### Phase 11 – Englische Oberfläche (Release `v1.2.0`)

Die App zeigt ihre Texte auf Englisch oder Deutsch, je nach Sprache von macOS. Deutsch bleibt die Ausgangssprache, `brewcheck-cli` bleibt deutsch. Deutsche Texte stehen heute fest im Code: in sechs Dateien unter `App/` sowie in `BrewCheckError+Message.swift`, `Policies.swift` (Mitteilungstext) und `UpgradeScript.swift` (Terminaltext).

1. **Erprobung:** Wie verhalten sich String Catalogs (`.xcstrings`) ohne Xcode-Oberfläche? Mit einem kleinen Versuch klären: Füllt `xcodebuild` (über `scripts/build.sh`) den Katalog von selbst mit neuen Texten? Verarbeiten `swift build` und `swift test` einen Katalog im Package BrewCheck (braucht `defaultLocalization: "de"` in `Package.swift`; im Apple-Forum gibt es Berichte, dass `swift build` daran scheitert)? Läuft beides in der CI mit Xcode 26.6? Ergebnis nach `SPEC.md` unter „Erprobtes Verhalten“; es entscheidet über Schritt 2.
2. **Aufbau festlegen:** wo die Texte liegen, z. B. je ein Katalog in `App/` und in BrewCheck, oder BrewCheck liefert nur Schlüssel und die App übersetzt. `.xcstrings` ist JSON und lässt sich in Zed pflegen.
3. **Texte der App** (Views, `AppState.statusText`, `Notifier`, `UpgradeLauncher`) in den Katalog, mit englischer Übersetzung.
4. **Texte aus BrewCheck:** Fehlermeldungen, Mitteilungstext, Terminaltext des Upgrade-Skripts in der Sprache der App. Die CLI zeigt weiter die deutschen.
5. **Tests:** Texte mit fester Sprache prüfen, damit `swift test` nicht von der Sprache des Macs oder des Runners abhängt.
6. **Dokumente:** Die feste Entscheidung „Sprache der Dokumente“ anpassen. Die README zitiert dann die englischen Knopfnamen direkt; deutsche Wortlaute von macOS-Dialogen bleiben, wo die englischen nicht bekannt sind.
7. **Release `v1.2.0`.**

Abnahmekriterien:

- [ ] Mit Englisch als Sprache für TheTap (Systemeinstellungen → Allgemein → Sprache & Region, Abschnitt für einzelne Apps) zeigen Panel, Einstellungen, Mitteilungen und Upgrade-Fenster englische Texte; mit Deutsch alles wie bisher.
- [ ] Einmal alle Zustände auf Englisch durchgegangen (offline, Fehler, Upgrade läuft): kein deutscher Text mehr.
- [ ] `swift test` ist lokal und in der CI grün, unabhängig von der Sprache des Macs.

## Offene Punkte

Diese Punkte sind noch nicht entschieden oder geklärt. Trage die Antwort unter „Feste Entscheidungen“ (oder in `SPEC.md` unter „Erprobtes Verhalten“) ein und lösche den Punkt.

- **Zustandslogik testbar machen (Phase 10, Schritt 1):** ja oder nein; entscheidet der Nutzer zu Beginn von Phase 10.

## Quellen

- Durchsicht von TheTap und `homebrew-tap` am 04.12.2026 (Grundlage der Phasen 9 bis 11)
- [actions/attest-build-provenance](https://github.com/actions/attest-build-provenance) und [Dependabot für GitHub Actions](https://docs.github.com/en/code-security/dependabot/working-with-dependabot/keeping-your-actions-up-to-date-with-dependabot) – Phase 9
- [Zed: Tasks](https://zed.dev/docs/tasks) und [Zed: Swift](https://zed.dev/docs/languages/swift) – Editor
- Apple: [Localizing and varying text with a string catalog](https://developer.apple.com/documentation/xcode/localizing-and-varying-text-with-a-string-catalog), Forum: [xcstrings in a Swift Package building via swift build fails](https://developer.apple.com/forums/thread/739447) – Phase 11
- [muunleit-projects/show_updates](https://github.com/muunleit-projects/show_updates) – Vorbild, insbesondere [checkupdates.go](https://raw.githubusercontent.com/muunleit-projects/show_updates/main/pkg/checkupdates/checkupdates.go)
- [Homebrew-Manpage](https://docs.brew.sh/Manpage) – Optionen von `outdated` und `upgrade` (`--json=v2`, `--greedy`, `--no-ask`), `brew trust`, Umgebungsvariablen
- [XcodeGen](https://github.com/yonaskolb/XcodeGen), Standardwerte der Info.plist in [InfoPlistGenerator.swift](https://github.com/yonaskolb/XcodeGen/blob/master/Sources/XcodeGenKit/InfoPlistGenerator.swift)
- [gh release create](https://cli.github.com/manual/gh_release_create) – Optionen `--verify-tag`, `--prerelease`, `--generate-notes`
- [Apple: Safely open apps on your Mac](https://support.apple.com/en-us/102445) – Freigabe nicht notarisierter Apps über „Datenschutz & Sicherheit“
- Homebrew: [Acceptable Casks](https://docs.brew.sh/Acceptable-Casks) (Gatekeeper-Pflicht), [Package Acceptance Policy](https://docs.brew.sh/Package-Acceptance-Policy) (Sterne, Forks, Beobachter), [Tap Trust](https://docs.brew.sh/Tap-Trust), [How to Create and Maintain a Tap](https://docs.brew.sh/How-to-Create-and-Maintain-a-Tap), [Cask Cookbook](https://docs.brew.sh/Cask-Cookbook), [Security and Supply Chain](https://docs.brew.sh/Homebrew-Security-and-Supply-Chain) (Quarantäne)
- [Workbrew: What Homebrew 5.0.0 means](https://workbrew.com/blog/what-homebrew-5-0-0-means-for-your-mac-fleet) – Ende von `--no-quarantine`, Entfernen nicht notarisierter Casks bis September 2026
