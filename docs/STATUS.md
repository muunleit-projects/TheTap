# TheTap – Status

Stand: 04.12.2026

## Aktuelle Phase

Phase 9 – Pflege und Absicherung, Schritt 1 (Tap-README und Lizenz). Die Phasen 9 bis 11 sind am 04.12.2026 geplant worden und stehen in `PLAN.md` unter „Geplante Phasen“. Phase 8 ist abgenommen (02.12.2026).

## Umgebung

- Repo: https://github.com/muunleit-projects/TheTap (Branch `main`), lokal unter `~/Programmieren/swift/TheTap`. Letzter Commit vor dieser Fassung: `8d977d3` („Update Homebrew cask from release workflow“); letzter App-Code-Commit: `700adfc` („Bump version to 1.0.0“). Alle CI-Läufe sind grün. Das GitHub-Feld „About“ ist eingetragen.
- Release: „TheTap 1.0.0“ (Latest) mit `TheTap-1.0.0.zip`, Tag `v1.0.0` auf `9b4e58e`; SHA-256 `14d538a28e7d007287b4d8163cdc093f9d0fd3b4453349af589ccda3fe1a8d6c`. Verbrauchte Tags: `v0.1.0-test.1`, `v1.0.0-beta.1`, `v1.0.0`.
- Tap-Repo: https://github.com/muunleit-projects/homebrew-tap (öffentlich), lokal unter `~/Programmieren/homebrew-tap`. Enthält `Casks/thetap.rb` (Version `1.0.0`) und eine `README.md`, die nur aus der Überschrift besteht; keine CI, keine `LICENSE`. `brew audit --cask --strict` ergab Exit-Code 0. Der Cask ist per `brew trust --cask muunleit-projects/tap/thetap` als vertrauenswürdig eingetragen. Der Tap hat den Deploy Key „TheTap release workflow“ (Lesen und Schreiben), das TheTap-Repo das Secret `TAP_DEPLOY_KEY` (beide angelegt am 03.12.2026).
- Mac: macOS 26, Xcode 27.1, Swift 6.4, xcodegen 2.46.0, Homebrew 7.0.9, git 2.54.0. brew liegt unter `/opt/homebrew/bin/brew`. Editor: Zed ohne KI-Funktionen (ersetzt VS Code seit 04.12.2026; im Repo liegen bis Phase 9, Schritt 6 noch die Tasks für VS Code).
- CI: Runner `macos-26` mit Xcode 26.6 und Swift 6.3.3.
- Tests: 81 Tests in 7 Suites, lokal und in der CI grün (Code seit dem letzten Lauf unverändert).
- Alltagskopie: `/Applications/TheTap.app`, installiert über brew (`thetap 1.0.0`); „Beim Anmelden starten“ ist an. `scripts/install.sh` wird nicht mehr benutzt; zum Entwickeln gilt `scripts/run.sh`.
- Dokumente: Nur die `README.md` ist englisch; die Dateien in `docs/` bleiben deutsch (siehe `PLAN.md`, „Feste Entscheidungen“).
- Arbeitsweise: Chat mit Claude (Free-Plan), Dateien hochladen (bestätigt am 04.12.2026). Claude kann Dateien aus dem GitHub-Repo nicht selbst lesen.

## Zuletzt erledigt

- 04.12.2026: Beide Repos durchgesehen und die Phasen 9 bis 11 geplant. Neue feste Entscheidungen in `PLAN.md`: Editor Zed, Mitteilungs-Aktion nur erklären, Einzel-Upgrade, keine Liste zum Ausblenden, englische Oberfläche per String Catalog (Sprache folgt macOS, CLI bleibt deutsch).
- 03.12.2026: Cask automatisch aktualisieren gebaut (`8d977d3`): `scripts/update-cask.sh` und zwei neue Schritte in `release.yml`, nur bei Tags ohne Bindestrich, Push direkt in den Tap per Deploy Key. Das Skript wurde lokal erprobt, die CI ist grün; der Lauf der neuen Schritte steht aus (Phase 9, Schritt 7).
- 03.12.2026: Entscheidungen zu Quarantäne im Cask und automatischem Cask-Update in `PLAN.md` festgehalten (`4647d77`).
- 02.12.2026: Phase 8 abgenommen.

## Offene Probleme

Mit Verweis, wo ein Punkt erledigt wird. Punkte ohne Verweis gehören zu keiner Phase; sie werden bei Gelegenheit von Hand geprüft und das Ergebnis in `SPEC.md` unter „Erprobtes Verhalten“ eingetragen.

- Die Schritte „Check out tap“ und „Update Homebrew cask“ in `release.yml` sind noch nie gelaufen. → Phase 9, Schritt 7.
- „Log öffnen“ tut nichts, wenn die Datei fehlt. → Phase 10, Schritt 2.
- Eine geänderte Einstellung „Casks mit eigenem Updater“ wirkt erst ab der nächsten Prüfung. → Phase 10, Schritt 3.
- Ein `checkInterval` außerhalb der Auswahl lässt das Auswahlfeld leer; nach Tests mit `defaults delete io.github.muunleit-projects.thetap checkInterval` zurücksetzen. → Phase 10, Schritt 4.
- Ob `brew install` mit vollem Namen allein als Vertrauen für den Tap genügt, ist ungeprüft. Die README nennt deshalb `brew trust` vor der Installation.
- Ob die Freigabe in „Datenschutz & Sicherheit“ bei einem Update der **heruntergeladenen ZIP** erneut nötig ist, ist nicht geprüft (über brew war sie es nicht).
- `brew upgrade --cask thetap` und `brew uninstall --zap --cask thetap` stehen in der README, wurden aber nie ausgeführt.
- Warnungen im Release-Build wurden nie ausgewertet. Bei Bedarf: `scripts/build.sh Release ONLY_ACTIVE_ARCH=YES 2>&1 | grep -i warning`.
- Scroll-Grenze der Paketliste (ab 12 Zeilen) nicht bewusst geprüft.
- Nicht von Hand getestet: Fehlerpfade von `UpgradeLauncher`, Fehler von `register()`/`unregister()`, der Zustand `.requiresApproval` beim Login-Start, der Rückfall auf `x-apple.systempreferences:`.
- Ungeprüft: ob nach einer Zeitüberschreitung Kindprozesse von `brew update` (z. B. `git`) weiterlaufen, weil `ProcessRunner` nur brew selbst beendet. Falls ja, die ganze Prozessgruppe beenden.
- Intel: Die Release-Kopie enthält `x86_64`, wurde aber nie auf einem Intel-Mac gestartet.
- Offene Entscheidungen: siehe `PLAN.md`, „Offene Punkte“.

## Nächster Schritt

Phase 9, Schritt 1: `README.md` und `LICENSE` für das Tap-Repo. Die KI liefert beide Dateien vollständig; der Nutzer legt sie in `~/Programmieren/homebrew-tap` ab, committet und pusht.

Im neuen Chat hochladen: `PLAN.md`, `STATUS.md`, `RELEASE.md` und aus dem Tap-Repo `Casks/thetap.rb` (oder das Tap-Repo als ZIP).
