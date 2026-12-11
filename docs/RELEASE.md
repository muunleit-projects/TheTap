# TheTap – Release und Homebrew-Tap

Ablauf für jeden Release. Gehört zu `docs/PLAN.md`; dessen Arbeitsregeln gelten auch hier. Der Nutzer lädt diese Datei hoch, wenn ein Release oder der Homebrew-Tap dran ist.

## So funktioniert es

`.github/workflows/release.yml` startet bei jedem Tag, der mit `v` beginnt. Der Workflow:

1. prüft, dass die Version im Tag zu `MARKETING_VERSION` in `project.yml` passt (Schritt „Check version“; bricht sonst vor dem Build ab),
2. testet das Package,
3. baut die App als Release für Apple Silicon und Intel,
4. gibt Version, Architekturen und Signatur aus,
5. packt die App mit `ditto` als `TheTap-<Version>.zip`, berechnet die SHA-256-Prüfsumme und erstellt eine Herkunftsbescheinigung (Schritt „Attest“),
6. legt den GitHub-Release an,
7. aktualisiert bei einem Tag ohne Bindestrich den Cask im Tap (siehe „Cask aktualisieren“).

Die Datei im Repo ist maßgeblich; ändere sie nur, wenn ein Lauf fehlschlägt oder ein Schritt dazukommt.

- Tags mit Bindestrich (`v1.1.0-beta.1`) werden „Pre-release“. In die App kommt nur der Teil vor dem Bindestrich (`1.1.0`), weil macOS dort drei durch Punkte getrennte Zahlen erwartet. Die Build-Nummer (`CFBundleVersion`) ist die laufende Nummer des Workflows.
- Ein Tag wird nie wiederverwendet. Die bisher verbrauchten Tags stehen in `STATUS.md`.
- Die App ist ad hoc signiert und nicht notarisiert. Heruntergeladen blockiert macOS sie beim ersten Start; die Freigabe steht in der README unter „First launch: approval in macOS“.

## Ablauf

1. Die gewünschte Phase ist abgehakt, die CI auf `main` ist grün.
2. In `project.yml` `MARKETING_VERSION` auf die neue Nummer setzen, ohne Zusatz (z. B. `1.1.0` auch für `v1.1.0-beta.1`); `CURRENT_PROJECT_VERSION` bleibt `"1"`, im Release setzt der Workflow die Build-Nummer. `scripts/build.sh` ausführen, Commit `Bump version to 1.1.0`, pushen und die CI abwarten.
3. Taggen und pushen, z. B. `git tag v1.1.0-beta.1` und `git push origin v1.1.0-beta.1`.
4. Auf GitHub oben „Actions“ → links „Release“ → oberster Lauf; er dauert einige Minuten.
   - Rot: den roten Schritt aufklappen und der KI die letzten etwa 40 Zeilen schicken.
   - Grün: Folgende Schritte prüfen:
     - „Check version“: Die Nummer entspricht dem Tag ohne Zusatz.
     - „Check build“: `Version:` mit der Nummer aus dem Tag, `Architectures: x86_64 arm64`, `Identifier=io.github.muunleit-projects.thetap` und `Signature=adhoc`.
     - Bei einem Tag ohne Bindestrich außerdem „Update Homebrew cask“: `Cask updated: version <Version>`, danach der Push des Commits `thetap <Version>`. Bei einem Tag mit Bindestrich sind „Check out tap“ und „Update Homebrew cask“ übersprungen.
     - Rot erst im Cask-Schritt: Das Release bleibt bestehen, der Cask wird von Hand angepasst (siehe „Von Hand“).
5. Startseite des Repos → rechts „Releases“: „TheTap <Version>“ mit `TheTap-<Version>.zip`, bei einem Tag mit Bindestrich mit dem Etikett „Pre-release“. Den automatisch erzeugten Text kann der Nutzer über das Stift-Symbol ergänzen.
6. **Download testen**, wenn sich am Build oder an der Signatur etwas geändert hat oder das Verhalten bei Updates noch offen ist: TheTap über „Beenden“ schließen, die ZIP herunterladen und im Finder doppelklicken, `TheTap.app` in „Programme“ ersetzen und starten, bei Bedarf freigeben. Prüfen: Icon in der Menüleiste, „Jetzt prüfen“, „Alles aktualisieren“. Notieren, ob die Freigabe nötig war und ob Mitteilungs-Erlaubnis und „Beim Anmelden starten“ erhalten blieben. Mit dem Tap läuft dieser Test über brew (siehe „Cask aktualisieren“).
7. Cask: Bei einem Tag ohne Bindestrich hat der Workflow ihn schon aktualisiert. Bei einem Tag mit Bindestrich bleibt der Cask bewusst unverändert.

## Herkunft der ZIP prüfen

Die Bescheinigung zur ZIP-Datei lässt sich mit der GitHub CLI `gh` prüfen:

```sh
gh attestation verify TheTap-<Version>.zip --repo muunleit-projects/TheTap
```

Das ersetzt die Notarisierung nicht. Der Befehl ist noch nicht erprobt; das Ergebnis steht in `STATUS.md`, sobald er gelaufen ist.

## Fehlgeschlagener Release

Fehler beheben und committen. Einen schon angelegten Release auf GitHub öffnen und über das Papierkorb-Symbol löschen. Den Tag löschen mit `git push --delete origin <tag>` und danach `git tag -d <tag>`. Dann eine neue Nummer taggen (z. B. `v1.1.0-beta.2`).

Wurde bei einem Tag ohne Bindestrich schon der Cask im Tap geändert, nimmst du den Commit `thetap <Version>` im Tap zurück (`git revert <Commit>`, pushen). Sonst zeigt der Cask auf eine gelöschte ZIP.

## Homebrew-Tap

Der Tap ist ein eigenes öffentliches Repo `muunleit-projects/homebrew-tap`, auf dem Mac unter `~/Programmieren/homebrew-tap`. Er enthält:

- `Casks/thetap.rb`: der Cask, der beschreibt, woher brew die App lädt und wohin es sie installiert,
- `README.md` und `LICENSE` (MIT),
- die CI (`.github/workflows/ci.yml`) mit `brew style` und `brew audit --cask --strict` bei jedem Push und Pull Request,
- `dependabot.yml` für die Actions.

Ein **Tap** ist ein zusätzliches Paket-Verzeichnis für brew. Nutzer installieren mit `brew install --cask muunleit-projects/tap/thetap`.

Der Maßstab für den Cask ist `brew audit`. Lokal prüfst du ihn mit:

```sh
brew audit --cask --strict muunleit-projects/tap/thetap
```

Die Angaben im Cask (Version, Prüfsumme, `uninstall quit:`, `zap`, `depends_on`) ändert der Workflow bzw. die Anleitung unten. Ändere sonst nur etwas, wenn `brew audit` oder ein Lauf es verlangt.

## Cask aktualisieren

Bei einem Tag ohne Bindestrich (`v1.1.0`) erledigt das der Workflow. Nach „Publish GitHub Release“ checkt „Check out tap“ den Tap mit dem Deploy Key aus; „Update Homebrew cask“ ruft `scripts/update-cask.sh` mit Version und Prüfsumme auf, committet `thetap <Version>` als `github-actions[bot]` und pusht direkt auf `main`. Ist der Cask schon auf dem Stand, passiert nichts. Bei Tags mit Bindestrich laufen beide Schritte nicht.

Probe nach dem Lauf:

1. Auf GitHub im Tap-Repo den Commit `thetap <Version>` suchen, oder lokal `git -C ~/Programmieren/homebrew-tap pull` und `git -C ~/Programmieren/homebrew-tap log -1`.
2. `brew update`, dann `brew outdated --cask --greedy`; `thetap` erscheint mit der neuen Version. In TheTap zeigt „Jetzt prüfen“ dasselbe.
3. Optional: `brew audit --cask --strict muunleit-projects/tap/thetap` (läuft nicht im Workflow).

**Deploy Key:** Der Tap hat den Deploy Key „TheTap release workflow“ mit Schreibrecht (Tap-Repo → Settings → Deploy keys). Der private Teil liegt als Secret `TAP_DEPLOY_KEY` im TheTap-Repo (Settings → Secrets and variables → Actions). Deploy Keys laufen nicht ab. Ersetzen, z. B. nach Verlust oder Verdacht auf Missbrauch: neues Paar mit `ssh-keygen -t ed25519 -C "thetap-release" -f ~/thetap-deploy -N ""` erzeugen, den öffentlichen Teil (`~/thetap-deploy.pub`) als neuen Deploy Key mit Schreibrecht eintragen, den privaten Teil im Secret ersetzen, den alten Deploy Key löschen und die beiden Schlüsseldateien auf dem Mac löschen.

**Von Hand** (Rückfall, wenn der Cask-Schritt fehlschlägt): Im Tap-Klon `git pull`. Dann im Ordner `~/Programmieren/swift/TheTap` ausführen:

```sh
scripts/update-cask.sh ~/Programmieren/homebrew-tap/Casks/thetap.rb <Version> <SHA-256>
```

Die SHA-256 steht im Schritt „Checksum“ des Laufs. Danach im Tap `brew audit --cask --strict muunleit-projects/tap/thetap`, Commit `thetap <Version>` und pushen.
