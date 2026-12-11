# TheTap – Status

Stand: 11.12.2026

## Aktuelle Phase

Phase 9 – Pflege und Absicherung. Die Schritte 1 bis 6 sind erledigt, als Nächstes kommt Schritt 7 (Release `v1.0.1`). Die Phasen 9 bis 11 stehen in `PLAN.md` unter „Geplante Phasen“.

## Umgebung

- Repo: https://github.com/muunleit-projects/TheTap (Branch `main`), lokal unter `~/Programmieren/swift/TheTap`. Letzter Commit vor dieser Fassung: `77766d9` („Clean up RELEASE.md, add version check and attestation“); der letzte App-Code-Commit ist `bb5a3d3` („Show failed upgrade in the panel and log it“). Alle CI-Läufe sind grün. Das GitHub-Feld „About“ ist eingetragen.
- Release: „TheTap 1.0.0“ (Latest) mit `TheTap-1.0.0.zip`, Tag `v1.0.0` auf `9b4e58e`; SHA-256 `14d538a28e7d007287b4d8163cdc093f9d0fd3b4453349af589ccda3fe1a8d6c`. Verbrauchte Tags: `v0.1.0-test.1`, `v1.0.0-beta.1`, `v1.0.0`, `v0.0.0-check.1`, `v1.0.0-test.1` (die beiden letzten waren Tests und sind gelöscht).
- Tap-Repo: https://github.com/muunleit-projects/homebrew-tap (öffentlich), lokal unter `~/Programmieren/homebrew-tap`, letzter Commit `e6a56f0`. Enthält `Casks/thetap.rb` (Version `1.0.0`), `README.md`, `LICENSE`, die CI (`brew style`, `brew audit --cask --strict`) und `dependabot.yml`. Der Cask ist per `brew trust --cask muunleit-projects/tap/thetap` als vertrauenswürdig eingetragen. Der Tap hat den Deploy Key „TheTap release workflow“ (Lesen und Schreiben), das TheTap-Repo das Secret `TAP_DEPLOY_KEY`.
- Mac: macOS 26, Xcode 27.1, Swift 6.4, xcodegen 2.46.0, Homebrew 7.0.9, git 2.54.0. brew liegt unter `/opt/homebrew/bin/brew`. Editor: Zed ohne KI-Funktionen (ersetzt VS Code seit 04.12.2026); die vier Tasks liegen in `.zed/tasks.json`, `.vscode/` ist gelöscht.
- CI: Runner `macos-26` mit Xcode 26.6 und Swift 6.3.3.
- Tests: 89 Tests in 7 Suites, lokal und in der CI grün.
- Alltagskopie: `/Applications/TheTap.app`, installiert über brew (`thetap 1.0.0`); „Beim Anmelden starten“ ist an. `scripts/install.sh` wird nicht mehr benutzt; zum Entwickeln gilt `scripts/run.sh`.
- Dokumente: Nur die `README.md` ist englisch; die Dateien in `docs/` bleiben deutsch (siehe `PLAN.md`, „Feste Entscheidungen“).
- Arbeitsweise: Chat mit Claude (Free-Plan). Am 10. und 11.12.2026 konnte Claude die öffentlichen Repos selbst klonen (Stand des letzten Pushs); Dateien daraus müssen dann nicht hochgeladen werden.

## Zuletzt erledigt

- 11.12.2026, Phase 9, Schritt 6 (`c5326b2`, `64c1143`, `37574ea`, `cd63c4b`, `1fab884`, `77766d9`): Die vier Tasks liegen als `.zed/tasks.json` im Repo und laufen in Zed, Zed erkennt `Packages/BrewCheck`; `.vscode/` ist gelöscht (mit `launch.json`, die es nur noch in der Git-Historie gibt) und der VS-Code-Block steht nicht mehr in `.gitignore`. README: Hinweis im Panel nach fehlgeschlagenem Upgrade, Erklärung der Mitteilungs-Aktion, Abschnitt „Zed“, Versionsprüfung und Bescheinigung. `SPEC.md`: Zed, `check-version.sh`, Bescheinigung, Hinweis zu `thetap://recheck`, Handprobe mit `open -a … "thetap://recheck?status=3"`. `PLAN.md`: `actions/attest` statt `actions/attest-build-provenance`. `RELEASE.md` bereinigt und um Versionsprüfung und Bescheinigung ergänzt. Alle CI-Läufe grün.
- 10.12.2026, Phase 9, Schritt 5 (`2aef3d5`, `bb5a3d3`): Das Upgrade-Skript sichert den Exit-Code von `brew upgrade` und sendet ihn als `thetap://recheck?status=<Code>` mit; bei Code ≠ 0 schreibt es „brew meldet einen Fehler …“ statt „Fertig.“. `UpgradeScript.upgradeOutcome(recheckURL:)` wertet die URL aus (liegt in `UpgradeScript.swift`, nicht in `Policies`; Tests in `UpgradeScriptTests`). Das Panel zeigt einen orangenen Hinweis, `thetap.log` bekommt „Upgrade failed“ mit dem Code. Geprüft: Skript in der Sandbox mit zsh (Erfolg, Fehler, Strg+C), im Terminal auf dem Mac mit einer Attrappe als brew (Fehlerzeile mit Code 3) und die App-Seite mit `open -a … "thetap://recheck?status=3"` (Hinweis erscheint, mit `status=0` oder ohne `status` verschwindet er, Logeintrag da). Dokumentiert in `SPEC.md`.
- 10.12.2026, Phase 9, Schritt 4 (`3214efb`): `scripts/check-version.sh` und die Schritte „Check version“ und „Attest“ in `release.yml`. Erprobt: Tag `v0.0.0-check.1` brach bei „Check version“ ab; `v1.0.0-test.1` lief grün, Cask-Schritte übersprungen. Die Bescheinigung ist bei GitHub zur SHA-256 der ZIP hinterlegt (Tag, `release.yml`, Commit `3214efb`); die Signatur selbst wurde noch nicht mit `gh attestation verify` geprüft.
- 10.12.2026, Schritt 3: `actions/checkout` in beiden Repos auf den SHA von v7.0.1 festgenagelt, Dependabot monatlich (`213c751`, `e6a56f0`).
- 10.12.2026, Schritte 1 und 2: README, LICENSE und CI im Tap (`5743765`, `54c3353`).
- 04.12.2026: Beide Repos durchgesehen und die Phasen 9 bis 11 geplant. Neue feste Entscheidungen in `PLAN.md`: Editor Zed, Mitteilungs-Aktion nur erklären, Einzel-Upgrade, keine Liste zum Ausblenden, englische Oberfläche per String Catalog (Sprache folgt macOS, CLI bleibt deutsch).
- 03.12.2026: Cask automatisch aktualisieren gebaut (`8d977d3`): `scripts/update-cask.sh` und zwei neue Schritte in `release.yml`, nur bei Tags ohne Bindestrich, Push direkt in den Tap per Deploy Key. Das Skript wurde lokal erprobt, die CI ist grün; der Lauf der neuen Schritte steht aus (Phase 9, Schritt 7).
- 03.12.2026: Entscheidungen zu Quarantäne im Cask und automatischem Cask-Update in `PLAN.md` festgehalten (`4647d77`).
- 02.12.2026: Phase 8 abgenommen.

## Offene Probleme

Mit Verweis, wo ein Punkt erledigt wird. Punkte ohne Verweis gehören zu keiner Phase; sie werden bei Gelegenheit von Hand geprüft und das Ergebnis in `SPEC.md` unter „Erprobtes Verhalten“ eingetragen.

- Der Weg Terminal → App für den Status wurde nur in Teilen geprüft: Launch Services stellte `thetap://recheck?status=3` der Kopie in `/Applications` zu, nicht der direkt gestarteten Debug-App (siehe `SPEC.md`). Am 11.12.2026 geprüft: `open -a /Applications/TheTap.app "thetap://recheck?status=3"` zeigt bei einer einzigen laufenden Kopie den Hinweis; `open -g` ohne `-a` ließ ein zweites TheTap starten, Grund ungeklärt (siehe `SPEC.md`). Beim Abnahmekriterium „absichtlich fehlschlagendes Upgrade“ (Phase 9) gilt das als Teilprüfung; durchgehend zeigt es sich erst mit einer installierten Version, die Teil b enthält. → Phase 9, Schritt 7.
- Das Skript stammt von der laufenden App: Beim Update 1.0.0 → 1.0.1 über „Alles aktualisieren“ sendet noch die alte Version ihr Skript, ohne Status. Die Fehleranzeige greift erst ab dem Update von 1.0.1 aus. → Phase 9, Schritt 7.
- Die Schritte „Check out tap“ und „Update Homebrew cask“ in `release.yml` sind noch nie gelaufen. → Phase 9, Schritt 7.
- `gh attestation verify` wurde noch nie ausgeführt; der Link `https://github.com/actions/attest` in `PLAN.md` (Quellen) wurde nicht geöffnet. → Phase 9, Schritt 7.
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

Phase 9, Schritt 7: Release `v1.0.1` nach `RELEASE.md`.

1. In `project.yml` `MARKETING_VERSION: "1.0.1"` setzen (mit Anführungszeichen, sonst findet `check-version.sh` die Zeile nicht), `scripts/check-version.sh v1.0.1` (erwartet `Version OK: 1.0.1`), `scripts/build.sh`, Commit `Bump version to 1.0.1`, pushen, CI abwarten.
2. Tag `v1.0.1` pushen. Im Lauf zum ersten Mal beobachten: „Check version“, „Attest“, „Check out tap“, „Update Homebrew cask“ (Commit `thetap 1.0.1` im Tap). Danach läuft die Tap-CI auf diesem Commit.
3. `gh attestation verify TheTap-1.0.1.zip --repo muunleit-projects/TheTap` ausführen (setzt die GitHub CLI voraus).
4. Update 1.0.0 → 1.0.1 über „Alles aktualisieren“. Dabei sendet noch die alte Version ihr Skript, ohne Status.
5. Mit 1.0.1 installiert: absichtlich fehlschlagendes Upgrade mit der Attrappe als brew (Verfahren in `SPEC.md`, „Handproben“), danach ein erfolgreiches.
6. Abnahmekriterien von Phase 9 durchgehen; ist alles abgehakt, Phase 9 in `PLAN.md` nach „Abgeschlossene Phasen“ verschieben und `STATUS.md` kürzen.

Im neuen Chat hochladen: `PLAN.md`, `STATUS.md`, `RELEASE.md`, `SPEC.md`; die `README.md` nur, wenn sich sichtbares Verhalten ändert. Den Code holt Claude aus dem Repo; klappt das nicht, das Repo als ZIP hochladen.
