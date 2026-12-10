# TheTap – Status

Stand: 10.12.2026

## Aktuelle Phase

Phase 9 – Pflege und Absicherung. Die Schritte 1 bis 4 sind erledigt, als Nächstes kommt Schritt 5 (Ergebnis des Upgrades). Die Phasen 9 bis 11 stehen in `PLAN.md` unter „Geplante Phasen“.

## Umgebung

- Repo: https://github.com/muunleit-projects/TheTap (Branch `main`), lokal unter `~/Programmieren/swift/TheTap`. Letzter Commit vor dieser Fassung: `3214efb` („Check version and attest build in release workflow“); letzter App-Code-Commit: `700adfc` („Bump version to 1.0.0“). Alle CI-Läufe sind grün. Das GitHub-Feld „About“ ist eingetragen.
- Release: „TheTap 1.0.0“ (Latest) mit `TheTap-1.0.0.zip`, Tag `v1.0.0` auf `9b4e58e`; SHA-256 `14d538a28e7d007287b4d8163cdc093f9d0fd3b4453349af589ccda3fe1a8d6c`. Verbrauchte Tags: `v0.1.0-test.1`, `v1.0.0-beta.1`, `v1.0.0`, `v0.0.0-check.1`, `v1.0.0-test.1` (die beiden letzten waren Tests und sind gelöscht).
- Tap-Repo: https://github.com/muunleit-projects/homebrew-tap (öffentlich), lokal unter `~/Programmieren/homebrew-tap`, letzter Commit `e6a56f0`. Enthält `Casks/thetap.rb` (Version `1.0.0`), `README.md`, `LICENSE`, die CI (`brew style`, `brew audit --cask --strict`) und `dependabot.yml`. Der Cask ist per `brew trust --cask muunleit-projects/tap/thetap` als vertrauenswürdig eingetragen. Der Tap hat den Deploy Key „TheTap release workflow“ (Lesen und Schreiben), das TheTap-Repo das Secret `TAP_DEPLOY_KEY`.
- Mac: macOS 26, Xcode 27.1, Swift 6.4, xcodegen 2.46.0, Homebrew 7.0.9, git 2.54.0. brew liegt unter `/opt/homebrew/bin/brew`. Editor: Zed ohne KI-Funktionen (ersetzt VS Code seit 04.12.2026; im Repo liegen bis Phase 9, Schritt 6 noch die Tasks für VS Code).
- CI: Runner `macos-26` mit Xcode 26.6 und Swift 6.3.3.
- Tests: 81 Tests in 7 Suites, lokal und in der CI grün (Code seit dem letzten Lauf unverändert).
- Alltagskopie: `/Applications/TheTap.app`, installiert über brew (`thetap 1.0.0`); „Beim Anmelden starten“ ist an. `scripts/install.sh` wird nicht mehr benutzt; zum Entwickeln gilt `scripts/run.sh`.
- Dokumente: Nur die `README.md` ist englisch; die Dateien in `docs/` bleiben deutsch (siehe `PLAN.md`, „Feste Entscheidungen“).
- Arbeitsweise: Chat mit Claude (Free-Plan). Am 10.12.2026 konnte Claude die öffentlichen Repos selbst klonen (Stand des letzten Pushs); Dateien daraus müssen dann nicht hochgeladen werden.

## Zuletzt erledigt

- 10.12.2026, Phase 9, Schritt 4 (`3214efb`): `scripts/check-version.sh` und die Schritte „Check version“ und „Attest“ in `release.yml`. Erprobt: Tag `v0.0.0-check.1` brach bei „Check version“ ab; `v1.0.0-test.1` lief grün, Cask-Schritte übersprungen. Die Bescheinigung ist bei GitHub zur SHA-256 der ZIP hinterlegt (Tag, `release.yml`, Commit `3214efb`); die Signatur selbst wurde noch nicht mit `gh attestation verify` geprüft.
- 10.12.2026, Schritt 3: `actions/checkout` in beiden Repos auf den SHA von v7.0.1 festgenagelt, Dependabot monatlich (`213c751`, `e6a56f0`).
- 10.12.2026, Schritte 1 und 2: README, LICENSE und CI im Tap (`5743765`, `54c3353`).
- 04.12.2026: Beide Repos durchgesehen und die Phasen 9 bis 11 geplant. Neue feste Entscheidungen in `PLAN.md`: Editor Zed, Mitteilungs-Aktion nur erklären, Einzel-Upgrade, keine Liste zum Ausblenden, englische Oberfläche per String Catalog (Sprache folgt macOS, CLI bleibt deutsch).
- 03.12.2026: Cask automatisch aktualisieren gebaut (`8d977d3`): `scripts/update-cask.sh` und zwei neue Schritte in `release.yml`, nur bei Tags ohne Bindestrich, Push direkt in den Tap per Deploy Key. Das Skript wurde lokal erprobt, die CI ist grün; der Lauf der neuen Schritte steht aus (Phase 9, Schritt 7).
- 03.12.2026: Entscheidungen zu Quarantäne im Cask und automatischem Cask-Update in `PLAN.md` festgehalten (`4647d77`).
- 02.12.2026: Phase 8 abgenommen.

## Offene Probleme

Mit Verweis, wo ein Punkt erledigt wird. Punkte ohne Verweis gehören zu keiner Phase; sie werden bei Gelegenheit von Hand geprüft und das Ergebnis in `SPEC.md` unter „Erprobtes Verhalten“ eingetragen.

- Die Schritte „Check out tap“ und „Update Homebrew cask“ in `release.yml` sind noch nie gelaufen. → Phase 9, Schritt 7.
- Für Schritt 6 vorgemerkt: In `PLAN.md` `actions/attest-build-provenance` durch `actions/attest` ersetzen (die erste Action ist seit Version 4 nur eine Hülle, ihr README empfiehlt `actions/attest`); `check-version.sh` und die Bescheinigung in `SPEC.md`, `RELEASE.md` und `README.md` beschreiben.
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

Phase 9, Schritt 5: Das Upgrade-Skript sendet den Exit-Code von `brew upgrade` mit (`thetap://recheck?status=<Code>`), TheTap zeigt bei einem Fehler einen Hinweis im Panel und schreibt einen Logeintrag.

Im neuen Chat hochladen: `PLAN.md`, `STATUS.md`, `SPEC.md`. Den Code holt Claude aus dem Repo; klappt das nicht, das Repo als ZIP hochladen.
