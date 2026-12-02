# TheTap – Status

Stand: 02.12.2026

## Aktuelle Phase

Phase 7b ist abgenommen (02.12.2026). Als Nächstes die README ins Englische übersetzen und dabei die veralteten Stellen korrigieren, danach Phase 8 (Homebrew-Tap veröffentlichen). Phase 6 und Phase 7a sind ebenfalls abgenommen.

## Umgebung

- Repo: https://github.com/muunleit-projects/TheTap (Branch `main`), lokal unter `~/Programmieren/swift/TheTap`. Letzter Commit: `d96810c` („Describe updating via Homebrew in README“); Letzter Code-Commit: `700adfc` („Bump version to 1.0.0“). CI-Lauf für `d96810c` noch nicht gemeldet.
- Release: „TheTap 1.0.0“ (Latest) mit `TheTap-1.0.0.zip`, Tag `v1.0.0` auf `9b4e58e`; SHA-256 `14d538a28e7d007287b4d8163cdc093f9d0fd3b4453349af589ccda3fe1a8d6c`. Verbrauchte Tags: `v0.1.0-test.1`, `v1.0.0-beta.1`, `v1.0.0`.
- Tap-Repo: https://github.com/muunleit-projects/homebrew-tap (öffentlich), lokal unter `~/Programmieren/homebrew-tap`. `Casks/thetap.rb` steht auf Version `1.0.0` (Commit „thetap 1.0.0“). `brew audit --cask --strict` ergibt Exit-Code 0. Der Cask ist per `brew trust --cask muunleit-projects/tap/thetap` als vertrauenswürdig eingetragen.
- Mac: macOS 26, Xcode 27.1, Swift 6.4, xcodegen 2.46.0, Homebrew 7.0.9, git 2.54.0. brew liegt unter `/opt/homebrew/bin/brew`. VS Code mit der Swift-Erweiterung.
- CI: Runner `macos-26` mit Xcode 26.6 und Swift 6.3.3.
- Tests: 81 Tests in 7 Suites, lokal und in der CI grün (Code seit dem letzten Lauf unverändert).
- Alltagskopie: `/Applications/TheTap.app`, installiert über brew (`thetap 1.0.0`); „Beim Anmelden starten“ ist an. `scripts/install.sh` wird nicht mehr benutzt; zum Entwickeln gilt `scripts/run.sh`.
- Claude kann Dateien aus dem GitHub-Repo nicht selbst lesen. Der Nutzer lädt sie hoch oder das ganze Repo als ZIP.

## Zuletzt erledigt

- 02.12.2026: Phase 7b abgenommen. `v1.0.0` veröffentlicht, Cask auf `1.0.0`, Update von `1.0.0-beta.1` über „Alles aktualisieren“ getestet; Ergebnis in `SPEC.md` (`fd4c805`) und README, Abschnitt „Aktualisieren“ (`d96810c`).
- 24.11.2026: Phase 7b, Schritte 1 und 2 (Tap angelegt, Beta über brew installiert); Phase 6 abgenommen.

## Offene Probleme

- Ob `brew install` mit vollem Namen allein als Vertrauen für den Tap genügt (so steht es in `PLAN.md`, Phase 8), ist offen, weil der Trust schon vor der Installation gesetzt wurde. Für die README in Phase 8 klären.
- Die README ist teilweise veraltet: Hinweis „Stand“ am Anfang, „Geplant: erster Release“ und die Einschränkung zum Platzhalter-Icon in Mitteilungen (das Icon funktioniert seit dem 02.12.2026 von selbst, Ursache unbekannt). Wird bei der Übersetzung korrigiert.
- Ob die Freigabe in „Datenschutz & Sicherheit“ bei einem Update der **heruntergeladenen ZIP** auf eine neuere Version erneut nötig ist, ist nicht geprüft (über brew war sie es nicht).
- Warnungen im Release-Build wurden nie ausgewertet. Bei Bedarf: `scripts/build.sh Release ONLY_ACTIVE_ARCH=YES 2>&1 | grep -i warning`.
- Scroll-Grenze der Paketliste (ab 12 Zeilen) nicht bewusst geprüft. Beim nächsten Öffnen des Panels mit vielen Paketen darauf achten.
- VS Code: Findet die Swift-Erweiterung `Packages/BrewCheck` von selbst (keine roten Fehler, Tests in der Seitenleiste)?
- Nicht von Hand getestet: Fehlerpfade von `UpgradeLauncher`, Fehler von `register()`/`unregister()`, der Zustand `.requiresApproval` beim Login-Start, der Rückfall auf `x-apple.systempreferences:`.
- „Log öffnen“ tut nichts, wenn die Datei fehlt.
- Ein `checkInterval` außerhalb der Auswahl lässt das Auswahlfeld leer; nach Tests mit `defaults delete io.github.muunleit-projects.thetap checkInterval` zurücksetzen.
- Eine geänderte Einstellung „Casks mit eigenem Updater“ wirkt erst ab der nächsten Prüfung.
- Intel: Die Release-Kopie enthält `x86_64`, wurde aber nie auf einem Intel-Mac gestartet.
- Offene Entscheidungen stehen in `PLAN.md` unter „Offene Punkte“.

## Nächster Schritt

1. **README ins Englische** übersetzen (Umfang und englische macOS-Dialogtexte klären, siehe `PLAN.md`, „Offene Punkte“) und dabei die veralteten Stellen korrigieren.
2. GitHub-Feld „About“ eintragen (Text steht im Chat vom 02.12.2026), falls noch nicht geschehen.
3. **Phase 8:** README um „Mit Homebrew installieren“ ergänzen, Audit, Release-Ablauf bis in den Tap prüfen.

Im neuen Chat hochladen: `PLAN.md`, `STATUS.md`, `README.md` und `RELEASE.md`.
