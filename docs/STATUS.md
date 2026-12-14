# TheTap – Status

Stand: 14.12.2026

## Aktuelle Phase

Phase 10 – Feinschliff und Einzel-Upgrade läuft, Schritt 1 (Zustandslogik testbar machen) ist erledigt. Phase 9 ist abgenommen (11.12.2026), Version 1.0.1 ist veröffentlicht. Die Phasen 10 und 11 stehen in `PLAN.md` unter „Geplante Phasen“.

## Umgebung

- Repo: https://github.com/muunleit-projects/TheTap (Branch `main`), lokal unter `~/Programmieren/swift/TheTap`. Letzter Commit vor dieser Fassung: `694a8e9` („Move check state into CheckStateMachine“), zugleich der letzte App-Code-Commit. Alle CI-Läufe sind grün. Das GitHub-Feld „About“ ist eingetragen.
- Release: „TheTap 1.0.1“ (Latest) mit `TheTap-1.0.1.zip`, Tag `v1.0.1` auf `1462d42`; SHA-256 `d72289f2813d816b16221c4300ca8553c7128395ed64bdd147fc0e832cf58e38`. Verbrauchte Tags: `v0.1.0-test.1`, `v1.0.0-beta.1`, `v1.0.0`, `v0.0.0-check.1`, `v1.0.0-test.1`, `v1.0.1` (`v0.1.0-test.1`, `v0.0.0-check.1` und `v1.0.0-test.1` waren Tests und sind gelöscht).
- Tap-Repo: https://github.com/muunleit-projects/homebrew-tap (öffentlich), lokal unter `~/Programmieren/homebrew-tap`, letzter Commit `647b7ea` („thetap 1.0.1“, vom Release-Workflow). Enthält `Casks/thetap.rb` (Version `1.0.1`), `README.md`, `LICENSE`, die CI (`brew style`, `brew audit --cask --strict`) und `dependabot.yml`. Der Cask ist per `brew trust --cask muunleit-projects/tap/thetap` als vertrauenswürdig eingetragen. Der Tap hat den Deploy Key „TheTap release workflow“ (Lesen und Schreiben), das TheTap-Repo das Secret `TAP_DEPLOY_KEY`.
- Mac: macOS 26, Xcode 27.1, Swift 6.4, xcodegen 2.46.0, Homebrew 7.0.9, git 2.54.0. brew liegt unter `/opt/homebrew/bin/brew`. Editor: Zed ohne KI-Funktionen (ersetzt VS Code seit 04.12.2026); die vier Tasks liegen in `.zed/tasks.json`, `.vscode/` ist gelöscht.
- CI: Runner `macos-26` mit Xcode 26.6 und Swift 6.3.3.
- Tests: 110 Tests in 8 Suites, lokal und in der CI grün.
- Alltagskopie: `/Applications/TheTap.app`, installiert über brew (`thetap 1.0.1`); „Beim Anmelden starten“ ist an. `scripts/install.sh` wird nicht mehr benutzt; zum Entwickeln gilt `scripts/run.sh`.
- Dokumente: Nur die `README.md` ist englisch; die Dateien in `docs/` bleiben deutsch (siehe `PLAN.md`, „Feste Entscheidungen“).
- Arbeitsweise: Chat mit Claude (Free-Plan). Am 10., 11. und 14.12.2026 konnte Claude die öffentlichen Repos selbst klonen (Stand des letzten Pushs); Dateien daraus müssen dann nicht hochgeladen werden.

## Zuletzt erledigt

- 14.12.2026, Phase 10, Schritt 1: `CheckStateMachine` und `CheckPhase` in BrewCheck (`9804f9e`, 21 neue Tests); `AppState` führt nur noch aus, was die State Machine entscheidet (`694a8e9`). Handprobe bestanden: Prüfen, Offline und zurück, Fehler bei fehlendem brew, Hinweis zum fehlgeschlagenen Upgrade über `open -a … status=3` und `status=0`. `SPEC.md` und `PLAN.md` angepasst. Das Verhalten ist gleich geblieben; neu ist nur, dass ein vorgemerkter Recheck nicht läuft, solange noch eine Prüfung läuft.
- 11.12.2026, Phase 9 abgenommen, Release `v1.0.1`: Zed-Tasks statt VS Code (`c5326b2`), README, `SPEC.md`, `PLAN.md`, `RELEASE.md` und `.gitignore` aktualisiert (`64c1143` bis `0a1355d`), Version auf 1.0.1 (`1462d42`). Der Release-Lauf scheiterte zuerst bei „Attest“ an einem HTTP 500 des Sigstore-Transparenzlogs und lief nach „Re-run failed jobs“ durch; die Cask-Schritte liefen zum ersten Mal (Commit `thetap 1.0.1` im Tap, Tap-CI grün). `gh attestation verify` meldet Erfolg. Update 1.0.0 → 1.0.1 über „Alles aktualisieren“ ohne Rückfrage von macOS. Fehlgeschlagenes Upgrade mit 1.0.1 und einer Attrappe als brew durchgehend geprüft (Terminal, Panel, Log). Ergebnisse in `SPEC.md`, „Erprobtes Verhalten“.
- 10.12.2026, Phase 9, Schritte 1 bis 5: Tap-README, LICENSE und CI; Actions auf SHAs, Dependabot; `check-version.sh` und „Attest“ in `release.yml`; Exit-Code von `brew upgrade` im Upgrade-Skript, Hinweis im Panel und Logeintrag.
- 04.12.2026: Beide Repos durchgesehen und die Phasen 9 bis 11 geplant (Entscheidungen in `PLAN.md`).

## Offene Probleme

Mit Verweis, wo ein Punkt erledigt wird. Punkte ohne Verweis gehören zu keiner Phase; sie werden bei Gelegenheit von Hand geprüft und das Ergebnis in `SPEC.md` unter „Erprobtes Verhalten“ eingetragen.

- „Log öffnen“ tut nichts, wenn die Datei fehlt. → Phase 10, Schritt 2.
- Eine geänderte Einstellung „Casks mit eigenem Updater“ wirkt erst ab der nächsten Prüfung. → Phase 10, Schritt 3.
- Ein `checkInterval` außerhalb der Auswahl lässt das Auswahlfeld leer; nach Tests mit `defaults delete io.github.muunleit-projects.thetap checkInterval` zurücksetzen. → Phase 10, Schritt 4.
- `open -g "thetap://recheck?status=3"` ohne `-a` ließ am 11.12.2026 ein zweites TheTap starten, der Hinweis erschien nicht; Grund ungeklärt (siehe `SPEC.md`).
- „Attest“ scheiterte beim ersten Lauf von `v1.0.1` an einem Serverfehler (HTTP 500) des Sigstore-Transparenzlogs. Der Schritt blockiert den Release weiter (Entscheidung in `PLAN.md`); kommt der Fehler öfter vor, neu bewerten.
- Der Link `https://github.com/actions/attest` in `PLAN.md` (Quellen) wurde nicht geöffnet.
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

Phase 10, Schritt 2: „Log öffnen“ ohne Logdatei (dieselbe Logik wie „Log im Finder zeigen“ in den Einstellungen). Danach Schritt 3 und 4 (kleine Einstellungen), dann Schritt 5, das Einzel-Upgrade.

Im neuen Chat hochladen: `PLAN.md`, `STATUS.md`, `SPEC.md`. Den Code holt Claude aus dem Repo; klappt das nicht, das Repo als ZIP hochladen.
