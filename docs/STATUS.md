# TheTap – Status

Stand: 16.12.2026

## Aktuelle Phase

Keine. Phase 12 ist am 16.12.2026 abgenommen, Version 1.3.0 ist veröffentlicht. Eine neue Phase wird mit dem Nutzer geplant.

## Umgebung

- Repo: https://github.com/muunleit-projects/TheTap (Branch `main`), lokal unter `~/Programmieren/swift/TheTap`. Letzter Commit vor dieser Fassung: `2f94309` („Bump version to 1.3.0“); der letzte App-Code-Commit ist `bd36f4c` („Add fake brew script, run debug app beside the installed one, log finished upgrades“). Alle CI-Läufe sind grün. Das GitHub-Feld „About“ ist eingetragen.
- Release: „TheTap 1.3.0“ (Latest) mit `TheTap-1.3.0.zip`, Tag `v1.3.0` auf `2f94309`; SHA-256 `1ded8c562b9069f665689cae7d4fcd3c0ce7a842fdc73d20de7b3d73e946799b`. Verbrauchte Tags: `v0.1.0-test.1`, `v1.0.0-beta.1`, `v1.0.0`, `v0.0.0-check.1`, `v1.0.0-test.1`, `v1.0.1`, `v1.1.0`, `v1.2.0`, `v1.2.1`, `v1.3.0` (`v0.1.0-test.1`, `v0.0.0-check.1` und `v1.0.0-test.1` waren Tests und sind gelöscht).
- Tap-Repo: https://github.com/muunleit-projects/homebrew-tap (öffentlich), lokal unter `~/Programmieren/homebrew-tap`, letzter Commit `31d9a9b` („thetap 1.3.0“, vom Release-Workflow). Enthält `Casks/thetap.rb` (Version `1.3.0`), `README.md`, `LICENSE`, die CI (`brew style`, `brew audit --cask --strict`) und `dependabot.yml`. Der Cask ist per `brew trust --cask muunleit-projects/tap/thetap` als vertrauenswürdig eingetragen. Der Tap hat den Deploy Key „TheTap release workflow“ (Lesen und Schreiben), das TheTap-Repo das Secret `TAP_DEPLOY_KEY`.
- Mac: macOS 26, Xcode 27.2 (27B52), Swift 6.4, xcodegen 2.46.0, Homebrew 7.0.21, git 2.54.0. brew liegt unter `/opt/homebrew/bin/brew`. Editor: Zed ohne KI-Funktionen (ersetzt VS Code seit 04.12.2026); die vier Tasks liegen in `.zed/tasks.json`, `.vscode/` ist gelöscht.
- CI: Runner `macos-26` mit Xcode 26.6 und Swift 6.3.3.
- Tests: 132 Tests in 9 Suites, lokal und in der CI grün (CI mit `swift test --build-system swiftbuild`).
- Alltagskopie: `/Applications/TheTap.app`, installiert über brew (`thetap 1.3.0`); „Beim Anmelden starten“ ist an. Zum Entwickeln gilt `scripts/run.sh`; „TheTap Debug“ läuft daneben, mit eigenen Einstellungen und eigenem Log.
- Dokumente: Nur die `README.md` ist englisch; die Dateien in `docs/` bleiben deutsch (siehe `PLAN.md`, „Feste Entscheidungen“).
- Arbeitsweise: seit 15.12.2026 Claude Code direkt im Repo auf dem Mac (siehe `PLAN.md`, „Arbeitsregeln für die KI“).

## Zuletzt erledigt

- 16.12.2026, Phase 12 abgenommen, Release `v1.3.0`: eigene Kennung für Debug-Builds (`21f14e2`), `fake-brew.sh`, `run.sh` mit `--lang`/`--fake`, „Upgrade finished“ im Log, `install.sh` gelöscht (`bd36f4c`), Dokumente (`08a3cfb`), Version 1.3.0 (`2f94309`). Release-Lauf grün, `gh attestation verify` meldet Erfolg, die ZIP hat die Release-Kennung. Update 1.2.1 → 1.3.0 über „Alles aktualisieren“: läuft, alles deutsch, Kennung und Schema unverändert.
- 16.12.2026: Intel-Code unter Rosetta, `brew uninstall --zap` mit Neuinstallation, Rückfall auf Englisch (Release `v1.2.1`), Durchsicht der offenen Probleme, Phase 11 mit Release `v1.2.0` (Ergebnisse in `SPEC.md`).

## Offene Probleme

Mit Verweis, wo ein Punkt erledigt wird. Punkte ohne Verweis gehören zu keiner Phase; sie werden bei Gelegenheit von Hand geprüft und das Ergebnis in `SPEC.md` unter „Erprobtes Verhalten“ eingetragen.

- Ob `brew install` mit vollem Namen allein als Vertrauen für den Tap genügt, ist ungeprüft. Die README nennt deshalb `brew trust` vor der Installation.
- Ob die Freigabe in „Datenschutz & Sicherheit“ bei einem Update der **heruntergeladenen ZIP** erneut nötig ist, ist nicht geprüft (über brew war sie es nicht).
- `brew upgrade --cask thetap` lief am 16.12.2026 mit 1.2.0 (Exit-Code 0, „Not upgrading thetap, the latest version is already installed“); ein echtes Update mit diesem Befehl steht noch aus, etwa beim nächsten Release.
- Nicht von Hand getestet: Fehlerpfade von `UpgradeLauncher`, Fehler von `register()`/`unregister()`, der Zustand `.requiresApproval` beim Login-Start, der Rückfall auf `x-apple.systempreferences:`.
- Intel: Der Intel-Code läuft unter Rosetta (siehe `SPEC.md`); auf einem echten Intel-Mac mit brew unter `/usr/local` nie gestartet.
- Offene Entscheidungen: siehe `PLAN.md`, „Offene Punkte“.

## Nächster Schritt

Mit dem Nutzer entscheiden, ob eine neue Phase geplant wird oder einzelne offene Probleme von Hand geprüft werden.
