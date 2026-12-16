# TheTap – Status

Stand: 16.12.2026

## Aktuelle Phase

Phase 12 – Entwicklerkomfort (siehe `PLAN.md`). Die Schritte 1 bis 6 sind erledigt und von Hand geprüft; offen ist Schritt 7 (Release `v1.3.0`). Version 1.2.1 ist veröffentlicht.

## Umgebung

- Repo: https://github.com/muunleit-projects/TheTap (Branch `main`), lokal unter `~/Programmieren/swift/TheTap`. Letzter Commit vor dieser Fassung: `b2b0c4a` („Bump version to 1.2.1“); der letzte App-Code-Commit ist `c0168a0` („Fall back to English for languages other than German and English“). Alle CI-Läufe sind grün. Das GitHub-Feld „About“ ist eingetragen.
- Release: „TheTap 1.2.1“ (Latest) mit `TheTap-1.2.1.zip`, Tag `v1.2.1` auf `b2b0c4a`; SHA-256 `550bcdba2f417b74ae17537f29bc975fbe74a20d26f8038726cb33523455cf5c`. Verbrauchte Tags: `v0.1.0-test.1`, `v1.0.0-beta.1`, `v1.0.0`, `v0.0.0-check.1`, `v1.0.0-test.1`, `v1.0.1`, `v1.1.0`, `v1.2.0`, `v1.2.1` (`v0.1.0-test.1`, `v0.0.0-check.1` und `v1.0.0-test.1` waren Tests und sind gelöscht).
- Tap-Repo: https://github.com/muunleit-projects/homebrew-tap (öffentlich), lokal unter `~/Programmieren/homebrew-tap`, letzter Commit `264dc91` („thetap 1.2.1“, vom Release-Workflow). Enthält `Casks/thetap.rb` (Version `1.2.1`), `README.md`, `LICENSE`, die CI (`brew style`, `brew audit --cask --strict`) und `dependabot.yml`. Der Cask ist per `brew trust --cask muunleit-projects/tap/thetap` als vertrauenswürdig eingetragen. Der Tap hat den Deploy Key „TheTap release workflow“ (Lesen und Schreiben), das TheTap-Repo das Secret `TAP_DEPLOY_KEY`.
- Mac: macOS 26, Xcode 27.2 (27B52), Swift 6.4, xcodegen 2.46.0, Homebrew 7.0.21, git 2.54.0. brew liegt unter `/opt/homebrew/bin/brew`. Editor: Zed ohne KI-Funktionen (ersetzt VS Code seit 04.12.2026); die vier Tasks liegen in `.zed/tasks.json`, `.vscode/` ist gelöscht.
- CI: Runner `macos-26` mit Xcode 26.6 und Swift 6.3.3.
- Tests: 132 Tests in 9 Suites, lokal und in der CI grün (CI mit `swift test --build-system swiftbuild`).
- Alltagskopie: `/Applications/TheTap.app`, installiert über brew (`thetap 1.2.1`); „Beim Anmelden starten“ ist an. Zum Entwickeln gilt `scripts/run.sh`; „TheTap Debug“ läuft daneben, mit eigenen Einstellungen und eigenem Log.
- Dokumente: Nur die `README.md` ist englisch; die Dateien in `docs/` bleiben deutsch (siehe `PLAN.md`, „Feste Entscheidungen“).
- Arbeitsweise: seit 15.12.2026 Claude Code direkt im Repo auf dem Mac (siehe `PLAN.md`, „Arbeitsregeln für die KI“).

## Zuletzt erledigt

- 16.12.2026, Phase 12, Schritte 1 bis 6: eigene Kennung für Debug-Builds (`21f14e2`), `fake-brew.sh`, `run.sh` mit `--lang`/`--fake`, „Upgrade finished“ im Log, `install.sh` gelöscht (`bd36f4c`), Dokumente. Von Hand geprüft: Debug-App und installierte TheTap gleichzeitig, gescheitertes und gelungenes Upgrade kamen per `thetap-debug://` bei der Debug-App an, beide im Debug-Log; die installierte blieb unberührt.
- 16.12.2026: Intel-Code unter Rosetta gestartet, `brew uninstall --zap` mit Neuinstallation geprüft, leeren Ordner `probe/` gelöscht (Ergebnisse in `SPEC.md`).
- 16.12.2026, Release `v1.2.1`: Englisch als Rückfallsprache (`c0168a0`), Version 1.2.1 (`b2b0c4a`). Release-Lauf grün (Cask-Commit `thetap 1.2.1` im Tap), `gh attestation verify` meldet Erfolg. Update 1.2.0 → 1.2.1 über „Alles aktualisieren“, danach alles deutsch wie bisher.
- 16.12.2026: Offene Probleme durchgesehen (URL-Zustellung, „Attest“, Kontextmenü, Warnungen, Kindprozesse, Scroll-Grenze geklärt; Ergebnisse in `SPEC.md`).
- 16.12.2026, Phase 11 abgenommen, Release `v1.2.0`; `PLAN.md` mit Arbeitsregeln für Claude Code.

## Offene Probleme

Mit Verweis, wo ein Punkt erledigt wird. Punkte ohne Verweis gehören zu keiner Phase; sie werden bei Gelegenheit von Hand geprüft und das Ergebnis in `SPEC.md` unter „Erprobtes Verhalten“ eingetragen.

- Ob `brew install` mit vollem Namen allein als Vertrauen für den Tap genügt, ist ungeprüft. Die README nennt deshalb `brew trust` vor der Installation.
- Ob die Freigabe in „Datenschutz & Sicherheit“ bei einem Update der **heruntergeladenen ZIP** erneut nötig ist, ist nicht geprüft (über brew war sie es nicht).
- `brew upgrade --cask thetap` lief am 16.12.2026 mit 1.2.0 (Exit-Code 0, „Not upgrading thetap, the latest version is already installed“); ein echtes Update mit diesem Befehl steht noch aus, etwa beim nächsten Release.
- Nicht von Hand getestet: Fehlerpfade von `UpgradeLauncher`, Fehler von `register()`/`unregister()`, der Zustand `.requiresApproval` beim Login-Start, der Rückfall auf `x-apple.systempreferences:`.
- Intel: Der Intel-Code läuft unter Rosetta (siehe `SPEC.md`); auf einem echten Intel-Mac mit brew unter `/usr/local` nie gestartet.
- Offene Entscheidungen: siehe `PLAN.md`, „Offene Punkte“.

## Nächster Schritt

Phase 12, Schritt 7: Release `v1.3.0` nach `RELEASE.md`, Update über „Alles aktualisieren“ einspielen und prüfen, dass die Alltagskopie weiter `io.github.muunleit-projects.thetap` mit Schema `thetap` ist (Abnahmekriterium 3). Dann Phase 12 in `PLAN.md` unter „Abgeschlossene Phasen“ eintragen und `STATUS.md` kürzen.
