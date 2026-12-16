# TheTap – Status

Stand: 16.12.2026

## Aktuelle Phase

Keine. Phase 11 ist am 16.12.2026 abgenommen, Version 1.2.0 ist veröffentlicht und läuft im Alltag. Weitere Phasen sind nicht geplant.

## Umgebung

- Repo: https://github.com/muunleit-projects/TheTap (Branch `main`), lokal unter `~/Programmieren/swift/TheTap`. Letzter Commit vor dieser Fassung: `b627d81` („Bump version to 1.2.0“); der letzte App-Code-Commit ist `209b124` („Test German and English texts and catalogs“). Alle CI-Läufe sind grün. Das GitHub-Feld „About“ ist eingetragen.
- Release: „TheTap 1.2.0“ (Latest) mit `TheTap-1.2.0.zip`, Tag `v1.2.0` auf `b627d81`; SHA-256 `c045678bb84740b29c8e34fc9a2f8e8144ac952012fa44aff847a9111b3cc09a`. Verbrauchte Tags: `v0.1.0-test.1`, `v1.0.0-beta.1`, `v1.0.0`, `v0.0.0-check.1`, `v1.0.0-test.1`, `v1.0.1`, `v1.1.0`, `v1.2.0` (`v0.1.0-test.1`, `v0.0.0-check.1` und `v1.0.0-test.1` waren Tests und sind gelöscht).
- Tap-Repo: https://github.com/muunleit-projects/homebrew-tap (öffentlich), lokal unter `~/Programmieren/homebrew-tap`, letzter Commit `fc2a0ab` („thetap 1.2.0“, vom Release-Workflow). Enthält `Casks/thetap.rb` (Version `1.2.0`), `README.md`, `LICENSE`, die CI (`brew style`, `brew audit --cask --strict`) und `dependabot.yml`. Der Cask ist per `brew trust --cask muunleit-projects/tap/thetap` als vertrauenswürdig eingetragen. Der Tap hat den Deploy Key „TheTap release workflow“ (Lesen und Schreiben), das TheTap-Repo das Secret `TAP_DEPLOY_KEY`.
- Mac: macOS 26, Xcode 27.2 (27B52), Swift 6.4, xcodegen 2.46.0, Homebrew 7.0.9, git 2.54.0. brew liegt unter `/opt/homebrew/bin/brew`. Editor: Zed ohne KI-Funktionen (ersetzt VS Code seit 04.12.2026); die vier Tasks liegen in `.zed/tasks.json`, `.vscode/` ist gelöscht.
- CI: Runner `macos-26` mit Xcode 26.6 und Swift 6.3.3.
- Tests: 130 Tests in 9 Suites, lokal und in der CI grün (CI mit `swift test --build-system swiftbuild`).
- Alltagskopie: `/Applications/TheTap.app`, installiert über brew (`thetap 1.2.0`); „Beim Anmelden starten“ ist an. `scripts/install.sh` wird nicht mehr benutzt; zum Entwickeln gilt `scripts/run.sh`.
- Dokumente: Nur die `README.md` ist englisch; die Dateien in `docs/` bleiben deutsch (siehe `PLAN.md`, „Feste Entscheidungen“).
- Arbeitsweise: seit 15.12.2026 Claude Code direkt im Repo auf dem Mac (siehe `PLAN.md`, „Arbeitsregeln für die KI“).

## Zuletzt erledigt

- 16.12.2026, Phase 11 abgenommen, Release `v1.2.0`: Abnahme von Hand auf Englisch (orangener Hinweis, „Fehler“, „Offline“; Ergebnis in `SPEC.md`, „Englische Oberfläche“), Version 1.2.0 (`b627d81`). Release-Lauf grün (Cask-Commit `thetap 1.2.0` im Tap), `gh attestation verify` meldet Erfolg. Update 1.1.0 → 1.2.0 über „Alles aktualisieren“, danach alle Texte deutsch wie bisher. `PLAN.md`: Phase 11 abgeschlossen, Arbeitsregeln für Claude Code.
- 14. und 15.12.2026, Phase 11, Schritte 1 bis 6: String Catalogs erprobt, Texte der App und aus BrewCheck übersetzt, `LocalizationTests`, Dokumente.
- 14.12.2026, Phase 10 abgenommen, Release `v1.1.0`.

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

Keine Phase offen. Der Nutzer entscheidet, ob eine neue Phase geplant wird (z. B. aus den offenen Problemen oben) oder ob die App erst einmal im Alltag läuft.
