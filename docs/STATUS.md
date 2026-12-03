# TheTap – Status

Stand: 03.12.2026

## Aktuelle Phase

Phase 8 ist abgenommen (02.12.2026). Damit sind alle Phasen des Plans (0 bis 8) abgeschlossen. Es gibt keine geplante nächste Phase; was noch ansteht, steht unter „Offene Probleme“ und in `PLAN.md` unter „Offene Punkte“.

## Umgebung

- Repo: https://github.com/muunleit-projects/TheTap (Branch `main`), lokal unter `~/Programmieren/swift/TheTap`. Letzter Commit: `8d977d3` („Update Homebrew cask from release workflow“); letzter App-Code-Commit: `700adfc` („Bump version to 1.0.0“). Alle CI-Läufe sind grün, auch die nicht gemeldeten. Das GitHub-Feld „About“ ist eingetragen.
- Release: „TheTap 1.0.0“ (Latest) mit `TheTap-1.0.0.zip`, Tag `v1.0.0` auf `9b4e58e`; SHA-256 `14d538a28e7d007287b4d8163cdc093f9d0fd3b4453349af589ccda3fe1a8d6c`. Verbrauchte Tags: `v0.1.0-test.1`, `v1.0.0-beta.1`, `v1.0.0`.
- Tap-Repo: https://github.com/muunleit-projects/homebrew-tap (öffentlich), lokal unter `~/Programmieren/homebrew-tap`. `Casks/thetap.rb` steht auf Version `1.0.0` (Commit „thetap 1.0.0“). `brew audit --cask --strict` ergab Exit-Code 0 (zuletzt vor den reinen Dokument-Änderungen vom 02.12.2026). Der Cask ist per `brew trust --cask muunleit-projects/tap/thetap` als vertrauenswürdig eingetragen. Der Tap hat den Deploy Key „TheTap release workflow“ (Lesen und Schreiben), das TheTap-Repo das Secret `TAP_DEPLOY_KEY` (beide angelegt am 03.12.2026).
- Mac: macOS 26, Xcode 27.1, Swift 6.4, xcodegen 2.46.0, Homebrew 7.0.9, git 2.54.0. brew liegt unter `/opt/homebrew/bin/brew`. VS Code mit der Swift-Erweiterung.
- CI: Runner `macos-26` mit Xcode 26.6 und Swift 6.3.3.
- Tests: 81 Tests in 7 Suites, lokal und in der CI grün (Code seit dem letzten Lauf unverändert).
- Alltagskopie: `/Applications/TheTap.app`, installiert über brew (`thetap 1.0.0`); „Beim Anmelden starten“ ist an. `scripts/install.sh` wird nicht mehr benutzt; zum Entwickeln gilt `scripts/run.sh`.
- Dokumente: Nur die `README.md` ist englisch; die Dateien in `docs/` bleiben deutsch (siehe `PLAN.md`, „Feste Entscheidungen“).
- Claude kann Dateien aus dem GitHub-Repo nicht selbst lesen. Der Nutzer lädt sie hoch oder das ganze Repo als ZIP.

## Zuletzt erledigt

- 03.12.2026: Cask automatisch aktualisieren gebaut (`8d977d3`): `scripts/update-cask.sh` und zwei neue Schritte in `release.yml`, nur bei Tags ohne Bindestrich, Push direkt in den Tap per Deploy Key. Das Skript wurde lokal mit einer Fantasie-Version und einer falschen Prüfsumme erprobt, die CI ist grün; der Lauf der neuen Schritte im Release-Workflow steht aus (siehe „Offene Probleme“).
- 03.12.2026: Entscheidungen zu Quarantäne im Cask und automatischem Cask-Update in `PLAN.md` festgehalten (`4647d77`).
- 02.12.2026: Phase 8 abgenommen. README ins Englische übersetzt, veraltete Stellen korrigiert (`b51f007`); Entscheidung und Verweise in `docs/` angepasst (`ccaffd0`); README-Abschnitt „Install with Homebrew“ mit `brew trust` vor der Installation (`8807ab2`).
- 02.12.2026: Phase 7b abgenommen (`v1.0.0` veröffentlicht, Update von `1.0.0-beta.1` über „Alles aktualisieren“ getestet).

## Offene Probleme

- Die neuen Schritte „Check out tap“ und „Update Homebrew cask“ in `release.yml` sind noch nie gelaufen; das geschieht erst bei einem Tag ohne Bindestrich (nächster echter Release, z. B. `v1.0.1`). Ungeprüft: ob `actions/checkout` mit `repository` und `ssh-key` den Tap wie erwartet auscheckt und ob der Push mit dem Deploy Key klappt. Ergebnis danach in `SPEC.md` unter „Erprobtes Verhalten“ eintragen.
- Ob `brew install` mit vollem Namen allein als Vertrauen für den Tap genügt, ist ungeprüft (der Trust war schon vor der Installation gesetzt). Die README nennt deshalb `brew trust` vor der Installation.
- Ob die Freigabe in „Datenschutz & Sicherheit“ bei einem Update der **heruntergeladenen ZIP** auf eine neuere Version erneut nötig ist, ist nicht geprüft (über brew war sie es nicht).
- `brew upgrade --cask thetap` und `brew uninstall --zap --cask thetap` stehen in der README, wurden aber nie ausgeführt (nur das Update über „Alles aktualisieren“ in TheTap).
- Warnungen im Release-Build wurden nie ausgewertet. Bei Bedarf: `scripts/build.sh Release ONLY_ACTIVE_ARCH=YES 2>&1 | grep -i warning`.
- Scroll-Grenze der Paketliste (ab 12 Zeilen) nicht bewusst geprüft. Beim nächsten Öffnen des Panels mit vielen Paketen darauf achten.
- VS Code: Findet die Swift-Erweiterung `Packages/BrewCheck` von selbst (keine roten Fehler, Tests in der Seitenleiste)?
- Nicht von Hand getestet: Fehlerpfade von `UpgradeLauncher`, Fehler von `register()`/`unregister()`, der Zustand `.requiresApproval` beim Login-Start, der Rückfall auf `x-apple.systempreferences:`.
- „Log öffnen“ tut nichts, wenn die Datei fehlt.
- Ein `checkInterval` außerhalb der Auswahl lässt das Auswahlfeld leer; nach Tests mit `defaults delete io.github.muunleit-projects.thetap checkInterval` zurücksetzen.
- Eine geänderte Einstellung „Casks mit eigenem Updater“ wirkt erst ab der nächsten Prüfung.
- Intel: Die Release-Kopie enthält `x86_64`, wurde aber nie auf einem Intel-Mac gestartet.
- Offene Entscheidungen: keine (`PLAN.md`, „Offene Punkte“).

## Nächster Schritt

Kein fester Schritt. Zur Auswahl, wenn du weitermachen willst:

1. Eine der ungeprüften Stellen oben von Hand prüfen und das Ergebnis in `SPEC.md` unter „Erprobtes Verhalten“ eintragen.
2. Beim nächsten Release (Tag ohne Bindestrich) den Ablauf aus `RELEASE.md` nutzen; dabei laufen die Cask-Schritte zum ersten Mal. Das Log von „Check out tap“ und „Update Homebrew cask“ aufklappen und das Ergebnis hier melden.

Im neuen Chat hochladen: `PLAN.md` und `STATUS.md`; je nach Thema `SPEC.md` (bei Änderungen an Code, Skripten oder `project.yml`), `RELEASE.md` (Release oder Tap) und `README.md` (sichtbares Verhalten).
