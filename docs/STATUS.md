# TheTap – Status

Stand: 16.12.2026

## Aktuelle Phase

Phase 11 – Englische Oberfläche (siehe `PLAN.md`). Die Schritte 1 bis 6 und die Abnahme von Hand auf Englisch sind erledigt; offen ist Schritt 7 (Release `v1.2.0`). Version 1.1.0 ist veröffentlicht.

## Umgebung

- Repo: https://github.com/muunleit-projects/TheTap (Branch `main`), lokal unter `~/Programmieren/swift/TheTap`. Letzter Commit vor dieser Fassung: `209b124` („Test German and English texts and catalogs“); der letzte App-Code-Commit ist `7e0f66b` („Add upgrade of a single package from the list“). Alle CI-Läufe sind grün. Das GitHub-Feld „About“ ist eingetragen.
- Release: „TheTap 1.1.0“ (Latest) mit `TheTap-1.1.0.zip`, Tag `v1.1.0` auf `f212636`; SHA-256 `5f4f21115bfcc45246bb3aa2b7d85e60cb73e15383367889f6d79466f10a5f9a`. Verbrauchte Tags: `v0.1.0-test.1`, `v1.0.0-beta.1`, `v1.0.0`, `v0.0.0-check.1`, `v1.0.0-test.1`, `v1.0.1`, `v1.1.0` (`v0.1.0-test.1`, `v0.0.0-check.1` und `v1.0.0-test.1` waren Tests und sind gelöscht).
- Tap-Repo: https://github.com/muunleit-projects/homebrew-tap (öffentlich), lokal unter `~/Programmieren/homebrew-tap`, letzter Commit `e821c69` („thetap 1.1.0“, vom Release-Workflow). Enthält `Casks/thetap.rb` (Version `1.1.0`), `README.md`, `LICENSE`, die CI (`brew style`, `brew audit --cask --strict`) und `dependabot.yml`. Der Cask ist per `brew trust --cask muunleit-projects/tap/thetap` als vertrauenswürdig eingetragen. Der Tap hat den Deploy Key „TheTap release workflow“ (Lesen und Schreiben), das TheTap-Repo das Secret `TAP_DEPLOY_KEY`.
- Mac: macOS 26, Xcode 27.2 (27B52), Swift 6.4, xcodegen 2.46.0, Homebrew 7.0.9, git 2.54.0. brew liegt unter `/opt/homebrew/bin/brew`. Editor: Zed ohne KI-Funktionen (ersetzt VS Code seit 04.12.2026); die vier Tasks liegen in `.zed/tasks.json`, `.vscode/` ist gelöscht.
- CI: Runner `macos-26` mit Xcode 26.6 und Swift 6.3.3.
- Tests: 130 Tests in 9 Suites, lokal und in der CI grün (CI mit `swift test --build-system swiftbuild`).
- Alltagskopie: `/Applications/TheTap.app`, installiert über brew (`thetap 1.1.0`); „Beim Anmelden starten“ ist an. `scripts/install.sh` wird nicht mehr benutzt; zum Entwickeln gilt `scripts/run.sh`.
- Dokumente: Nur die `README.md` ist englisch; die Dateien in `docs/` bleiben deutsch (siehe `PLAN.md`, „Feste Entscheidungen“).
- Arbeitsweise: Chat mit Claude (Free-Plan). Am 10., 11. und 14.12.2026 konnte Claude die öffentlichen Repos selbst klonen (Stand des letzten Pushs); Dateien daraus müssen dann nicht hochgeladen werden.

## Zuletzt erledigt

- 16.12.2026, Phase 11, Abnahme von Hand: orangener Hinweis nach gescheitertem und gelungenem Upgrade, Zustände „Fehler“ und „Offline“ auf Englisch geprüft, ohne deutschen Text (Ergebnis in `SPEC.md`, „Englische Oberfläche“). Attrappe gelöscht, installierte TheTap läuft wieder.
- 15.12.2026, Phase 11, Schritte 3 bis 6: Texte der App im Katalog `App/Localizable.xcstrings` (`edf2a75`), Texte aus BrewCheck mit `Localization.swift`, `message(in:)` und `language:` (`4636e05`, CI jetzt mit `--build-system swiftbuild`), `LocalizationTests` (`209b124`), README, `SPEC.md` („Sprachen und Texte“, „Erprobtes Verhalten“) und `PLAN.md` auf den neuen Stand gebracht. App auf Englisch und englischer Fehlertext von Hand geprüft, CI jeweils grün.
- 14.12.2026, Phase 11, Schritte 1 und 2: String Catalogs mit Wegwerf-Package, Mini-App und dem Branch `probe/catalog` erprobt (wieder gelöscht); Ergebnis in `SPEC.md` (`079df79`, CI grün). Aufbau entschieden (`PLAN.md`, „Feste Entscheidungen“).
- 14.12.2026, Phase 10 abgenommen, Release `v1.1.0`: `CheckStateMachine` und `AppState` darauf umgestellt (`9804f9e`, `694a8e9`), „Log öffnen“ ohne Logdatei (`de635b8`), Prüfung nach Umschalten von „Casks mit eigenem Updater“ (`75e65dc`), Version und „Eigener Wert“ in den Einstellungen (`390f6dd`), „Nur dieses aktualisieren“ im Kontextmenü (`7e0f66b`), README und `SPEC.md` (`36491e4`), Version 1.1.0 (`f212636`). Release-Lauf grün (Cask-Commit `thetap 1.1.0` im Tap), `gh attestation verify` meldet Erfolg. Update 1.0.1 → 1.1.0 über „Alles aktualisieren“ ohne Rückfrage von macOS. Einzel-Upgrade mit einer Formula und einem Cask von Hand geprüft. Ergebnisse in `SPEC.md`, „Erprobtes Verhalten“.
- 11.12.2026, Phase 9 abgenommen, Release `v1.0.1`: Zed-Tasks statt VS Code, Dokumente aktualisiert, Version 1.0.1 (`1462d42`). Der Release-Lauf scheiterte zuerst bei „Attest“ an einem HTTP 500 des Sigstore-Transparenzlogs und lief nach „Re-run failed jobs“ durch.
- 10.12.2026, Phase 9, Schritte 1 bis 5: Tap-README, LICENSE und CI; Actions auf SHAs, Dependabot; `check-version.sh` und „Attest“ in `release.yml`; Exit-Code von `brew upgrade` im Upgrade-Skript, Hinweis im Panel und Logeintrag.
- 04.12.2026: Beide Repos durchgesehen und die Phasen 9 bis 11 geplant (Entscheidungen in `PLAN.md`).

## Offene Probleme

Mit Verweis, wo ein Punkt erledigt wird. Punkte ohne Verweis gehören zu keiner Phase; sie werden bei Gelegenheit von Hand geprüft und das Ergebnis in `SPEC.md` unter „Erprobtes Verhalten“ eingetragen.

- `open -g "thetap://recheck?status=3"` ohne `-a` ließ am 11.12.2026 ein zweites TheTap starten, der Hinweis erschien nicht; Grund ungeklärt (siehe `SPEC.md`).
- „Attest“ scheiterte beim ersten Lauf von `v1.0.1` an einem Serverfehler (HTTP 500) des Sigstore-Transparenzlogs. Der Schritt blockiert den Release weiter (Entscheidung in `PLAN.md`); kommt der Fehler öfter vor, neu bewerten.
- Der Link `https://github.com/actions/attest` in `PLAN.md` (Quellen) wurde nicht geöffnet.
- Ob `brew install` mit vollem Namen allein als Vertrauen für den Tap genügt, ist ungeprüft. Die README nennt deshalb `brew trust` vor der Installation.
- Ob die Freigabe in „Datenschutz & Sicherheit“ bei einem Update der **heruntergeladenen ZIP** erneut nötig ist, ist nicht geprüft (über brew war sie es nicht).
- `brew upgrade --cask thetap` und `brew uninstall --zap --cask thetap` stehen in der README, wurden aber nie ausgeführt.
- Warnungen im Release-Build wurden nie ausgewertet. Bei Bedarf: `scripts/build.sh Release ONLY_ACTIVE_ARCH=YES 2>&1 | grep -i warning`.
- Scroll-Grenze der Paketliste (ab 12 Zeilen) nicht bewusst geprüft.
- Das Kontextmenü „Nur dieses aktualisieren“ wurde nicht während einer laufenden Prüfung probiert (Eintrag soll dann grau sein; die Regel ist getestet).
- Nicht von Hand getestet: Fehlerpfade von `UpgradeLauncher`, Fehler von `register()`/`unregister()`, der Zustand `.requiresApproval` beim Login-Start, der Rückfall auf `x-apple.systempreferences:`.
- Ungeprüft: ob nach einer Zeitüberschreitung Kindprozesse von `brew update` (z. B. `git`) weiterlaufen, weil `ProcessRunner` nur brew selbst beendet. Falls ja, die ganze Prozessgruppe beenden.
- Intel: Die Release-Kopie enthält `x86_64`, wurde aber nie auf einem Intel-Mac gestartet.
- Ungeprüft: die Sprache der App, wenn weder Deutsch noch Englisch in der Sprachliste von macOS steht (erwartet: Deutsch).
- Offene Entscheidungen: siehe `PLAN.md`, „Offene Punkte“.

## Nächster Schritt

Phase 11, Schritt 7: Release `v1.2.0` nach `RELEASE.md` (`MARKETING_VERSION` auf `1.2.0`, Commit `Bump version to 1.2.0`, Tag `v1.2.0`). Danach das Update auf 1.2.0 über „Alles aktualisieren“ einspielen und prüfen, dass die Alltagskopie auf Deutsch alles wie bisher zeigt (letzter Teil des ersten Abnahmekriteriums). Dann Phase 11 in `PLAN.md` unter „Abgeschlossene Phasen“ eintragen und `STATUS.md` kürzen. Außerdem die „Arbeitsregeln für die KI“ in `PLAN.md` an Claude Code anpassen (seit 15.12.2026: Claude arbeitet direkt im Repo auf dem Mac und führt Befehle selbst aus).
