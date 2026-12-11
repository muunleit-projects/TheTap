# TheTap – Release und Homebrew-Tap

Ablauf für jeden Release. Gehört zu `docs/PLAN.md`; dessen Arbeitsregeln gelten auch hier. Der Nutzer lädt diese Datei hoch, wenn ein Release oder der Homebrew-Tap dran ist.

## So funktioniert es

`.github/workflows/release.yml` startet bei jedem Tag, der mit `v` beginnt (erprobt am 27.10.2026, erster Lauf grün). Der Workflow prüft zuerst mit `scripts/check-version.sh`, ob der Tag zu `MARKETING_VERSION` in `project.yml` passt, testet das Package, baut die App als Release für Apple Silicon und Intel, gibt Version, Architekturen und Signatur aus, packt die App mit `ditto` als `TheTap-<Version>.zip`, erzeugt eine Herkunftsbescheinigung für die ZIP (`actions/attest`) und legt einen GitHub-Release an. Bei einem Tag ohne Bindestrich aktualisiert er danach auch den Cask im Tap (unten, „Cask aktualisieren“). Die Datei im Repo ist maßgeblich; ändere sie nur, wenn ein Lauf fehlschlägt oder ein Schritt dazukommt.

- Tags mit Bindestrich (`v1.0.0-beta.1`) werden „Pre-release“. In die App kommt nur der Teil vor dem Bindestrich (`1.0.0`), weil macOS dort drei durch Punkte getrennte Zahlen erwartet. Die Build-Nummer (`CFBundleVersion`) ist die laufende Nummer des Workflows.
- Ein Tag wird nie wiederverwendet, auch nicht nach einem gelöschten Testrelease. Welche Tags verbraucht sind, steht in `STATUS.md`.
- Die Bescheinigung hält fest, dass die ZIP aus diesem Workflow stammt; sie ersetzt keine Notarisierung. Prüfen lässt sie sich mit der GitHub CLI (siehe Ablauf, Schritt 8).
- Die App ist ad hoc signiert und nicht notarisiert. Heruntergeladen blockiert macOS sie beim ersten Start; die Freigabe steht in der README unter „First launch: approval in macOS“.

## Ablauf

1. Die gewünschte Phase ist abgehakt, die CI auf `main` ist grün.
2. In `project.yml` `MARKETING_VERSION` auf die neue Nummer setzen, ohne Zusatz (z. B. `1.0.0` auch für `v1.0.0-beta.1`); `CURRENT_PROJECT_VERSION` bleibt `"1"`, im Release setzt der Workflow die Build-Nummer. `scripts/build.sh` ausführen, mit dem geplanten Tag `scripts/check-version.sh v1.0.0-beta.1` (erwartet: `Version OK: 1.0.0`), Commit `Bump version to 1.0.0`, pushen und die CI abwarten.
3. Taggen und pushen, z. B. `git tag v1.0.0-beta.1` und `git push origin v1.0.0-beta.1`.
4. Auf GitHub oben „Actions“ → links „Release“ → oberster Lauf; er dauert einige Minuten.
   - Rot: den roten Schritt aufklappen und der KI die letzten etwa 40 Zeilen schicken. Rot schon bei „Check version“: Tag und `MARKETING_VERSION` passen nicht zusammen; es gibt dann noch keinen Release (siehe „Fehlgeschlagener Release“).
   - Grün: „Check version“ meldet `Version OK: <Version>`, „Attest“ ist grün. Dann „Check build“ aufklappen. Erwartet: `Version:` mit der Nummer aus dem Tag (ohne Zusatz), `Architectures: x86_64 arm64`, `Identifier=io.github.muunleit-projects.thetap` und `Signature=adhoc`. Bei einem Tag ohne Bindestrich außerdem „Update Homebrew cask“ aufklappen: Erwartet ist `Cask updated: version <Version>`, danach der Push des Commits `thetap <Version>`. Bei einem Tag mit Bindestrich sind „Check out tap“ und „Update Homebrew cask“ übersprungen. Rot erst im Cask-Schritt: Das Release bleibt bestehen, der Cask wird von Hand angepasst (unten, „Von Hand“).
5. Startseite des Repos → rechts „Releases“: „TheTap <Version>“ mit `TheTap-<Version>.zip`, bei einem Tag mit Bindestrich mit dem Etikett „Pre-release“. Den automatisch erzeugten Text kann der Nutzer über das Stift-Symbol ergänzen.
6. **Download testen**, wenn sich am Build oder an der Signatur etwas geändert hat oder das Verhalten bei Updates noch offen ist: TheTap über „Beenden“ schließen, die ZIP herunterladen und im Finder doppelklicken, `TheTap.app` in „Programme“ ersetzen und starten, bei Bedarf freigeben. Prüfen: Icon in der Menüleiste, „Jetzt prüfen“, „Alles aktualisieren“. Notieren, ob die Freigabe nötig war und ob Mitteilungs-Erlaubnis und „Beim Anmelden starten“ erhalten blieben. Mit Tap läuft dieser Test über brew (unten).
7. Cask: Bei einem Tag ohne Bindestrich hat der Workflow ihn schon aktualisiert; die Probe dazu steht unten unter „Cask aktualisieren“. Bei einem Tag mit Bindestrich bleibt der Cask bewusst unverändert.
8. Optional: Herkunft der ZIP prüfen, mit der GitHub CLI (`gh`): `gh attestation verify TheTap-<Version>.zip --repo muunleit-projects/TheTap` (die ZIP vorher von der Release-Seite laden). Erwartet ist eine Erfolgsmeldung.

## Fehlgeschlagener Release

Fehler beheben und committen. Scheitert der Lauf, bevor „Publish GitHub Release“ gelaufen ist (z. B. ein Serverfehler bei „Attest“, so bei `v1.0.1`), gibt es noch keinen Release, und der Cask ist unberührt; dann genügt auf GitHub „Re-run failed jobs“, der Tag bleibt. Sonst: Einen schon angelegten Release auf GitHub öffnen und über das Papierkorb-Symbol löschen. Den Tag löschen mit `git push --delete origin <tag>` und danach `git tag -d <tag>`. Bricht schon „Check version“ ab, gibt es keinen Release; dann entfällt das Löschen auf GitHub, und nur der Tag muss weg. Dann eine neue Nummer taggen (z. B. `v1.0.0-beta.2`). Wurde bei einem Tag ohne Bindestrich schon der Cask im Tap geändert, nimmst du den Commit `thetap <Version>` im Tap zurück (`git revert <Commit>`, pushen), sonst zeigt der Cask auf eine gelöschte ZIP.

## Homebrew-Tap

Der Tap ist ein eigenes öffentliches Repo `muunleit-projects/homebrew-tap`, auf dem Mac z. B. unter `~/Programmieren/homebrew-tap`. Er enthält nur `Casks/thetap.rb` und eine kurze README. Ein **Tap** ist ein zusätzliches Paket-Verzeichnis für brew; ein **Cask** beschreibt, woher brew eine fertige Mac-App lädt und wohin es sie installiert. Nutzer installieren mit `brew install --cask muunleit-projects/tap/thetap`.

**Einmalig anlegen** (Phase 7b, Schritt 1):

1. Prüfen, dass der Name im offiziellen Repo frei ist: `brew info --cask thetap` soll melden, dass es kein solches Cask gibt.
2. In `.github/workflows/release.yml` nach dem Schritt „Zip app“ einfügen (Commit `Print checksum of release zip`):

   ```yaml
         - name: Checksum
           run: shasum -a 256 "TheTap-$VERSION.zip" | tee -a "$GITHUB_STEP_SUMMARY"
   ```

   Die Prüfsumme erscheint im Log des Schritts und in der Zusammenfassung des Laufs, sodass sie nicht von Hand gerechnet werden muss.
3. Auf GitHub ein neues öffentliches Repo `homebrew-tap` unter `muunleit-projects` anlegen (mit README) und auf den Mac klonen.
4. `Casks/thetap.rb` mit dem Grundgerüst unten anlegen, sobald der erste Release mit Prüfsumme existiert; committen und pushen.
5. `brew tap muunleit-projects/tap`, dann `brew audit --cask --strict muunleit-projects/tap/thetap`. Meldungen der KI schicken.

**Grundgerüst** (Stand des ersten Cask mit Platzhaltern für Version und Prüfsumme; maßgeblich ist `Casks/thetap.rb` im Tap, Maßstab ist `brew audit`):

```ruby
cask "thetap" do
  version "1.0.0-beta.1"
  sha256 "SHA-256 aus dem Schritt Checksum des Release-Laufs"

  url "https://github.com/muunleit-projects/TheTap/releases/download/v#{version}/TheTap-#{version}.zip"
  name "TheTap"
  desc "Menüleisten-App, die veraltete Homebrew-Pakete meldet"
  homepage "https://github.com/muunleit-projects/TheTap"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :tahoe

  app "TheTap.app"

  uninstall quit: "io.github.muunleit-projects.thetap"

  zap trash: [
    "~/Library/Logs/TheTap",
    "~/Library/Preferences/io.github.muunleit-projects.thetap.plist",
  ]

  caveats <<~EOS
    TheTap ist ad hoc signiert und nicht notarisiert. macOS blockiert die App
    beim ersten Start. Freigabe: Systemeinstellungen → Datenschutz & Sicherheit
    → „Dennoch öffnen“.
  EOS
end
```

- `uninstall quit:` beendet TheTap vor einem Upgrade mit dem Apple-Event „Beenden“ (wie Cmd+Q). Läuft das Upgrade aus TheTap heraus, öffnet brew die App danach selbst wieder („Reopening 1 application closed during upgrade“); ob auch der `open -g`-Aufruf aus dem Upgrade-Skript sie startet, wurde nicht unterschieden. Im Update-Test (02.12.2026) fragte macOS nicht, ob Terminal TheTap steuern darf (siehe `SPEC.md`, „Erprobtes Verhalten“).
- `zap` löscht bei `brew uninstall --zap --cask thetap` zusätzlich Einstellungen und Log.
- `depends_on macos: :tahoe`: `brew audit --cask --strict` lief mit dem Cask durch (02.12.2026), das Symbol ist also gültig; dass es „mindestens macOS 26“ bedeutet, wurde nicht eigens geprüft.
- Bewusst kein `auto_updates true`: TheTap aktualisiert sich nicht selbst. So erscheint eine neue Version bei `brew outdated` auch ohne `--greedy`.
- `livecheck` mit `:github_latest` ignoriert Vorabversionen; `brew livecheck --cask muunleit-projects/tap/thetap` zeigt die neueste normale Version.

**Cask aktualisieren** (entschieden und gebaut am 03.12.2026; die Entscheidung steht in `PLAN.md`)

Bei einem Tag ohne Bindestrich (`v1.0.1`) erledigt das der Workflow. Nach „Publish GitHub Release“ checkt „Check out tap“ den Tap mit dem Deploy Key aus; „Update Homebrew cask“ ruft `scripts/update-cask.sh` mit Version und Prüfsumme auf, committet `thetap <Version>` als `github-actions[bot]` und pusht direkt auf `main`. Ist der Cask schon auf dem Stand, passiert nichts. Bei Tags mit Bindestrich laufen beide Schritte nicht.

1. Nach dem Lauf im Tap-Repo auf GitHub nach dem Commit `thetap <Version>` sehen, oder lokal `git -C ~/Programmieren/homebrew-tap pull` und `git -C ~/Programmieren/homebrew-tap log -1`.
2. Probe: `brew update`, dann `brew outdated --cask --greedy`; `thetap` erscheint mit der neuen Version. In TheTap zeigt „Jetzt prüfen“ dasselbe.
3. Optional: `brew audit --cask --strict muunleit-projects/tap/thetap` (läuft nicht im Workflow).

**Deploy Key:** Der Tap hat den Deploy Key „TheTap release workflow“ mit Schreibrecht (Tap-Repo → Settings → Deploy keys). Der private Teil liegt als Secret `TAP_DEPLOY_KEY` im TheTap-Repo (Settings → Secrets and variables → Actions). Deploy Keys laufen nicht ab. Ersetzen, z. B. nach Verlust oder Verdacht auf Missbrauch: neues Paar mit `ssh-keygen -t ed25519 -C "thetap-release" -f ~/thetap-deploy -N ""` erzeugen, den öffentlichen Teil (`~/thetap-deploy.pub`) als neuen Deploy Key mit Schreibrecht eintragen, den privaten Teil im Secret ersetzen, den alten Deploy Key löschen und die beiden Schlüsseldateien auf dem Mac löschen.

**Von Hand** (Rückfall, wenn der Cask-Schritt fehlschlägt): Im Tap-Klon `git pull`; dann im Ordner `~/Programmieren/swift/TheTap` `scripts/update-cask.sh ~/Programmieren/homebrew-tap/Casks/thetap.rb <Version> <SHA-256>` ausführen (die SHA-256 steht im Schritt „Checksum“ des Laufs). Danach im Tap `brew audit --cask --strict muunleit-projects/tap/thetap`, Commit `thetap <Version>` und pushen.
