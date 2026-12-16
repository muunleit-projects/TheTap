# TheTap

[![CI](https://github.com/muunleit-projects/TheTap/actions/workflows/ci.yml/badge.svg)](https://github.com/muunleit-projects/TheTap/actions/workflows/ci.yml)

TheTap is a macOS menu bar app that checks in the background which Homebrew packages are outdated. It announces new updates with a notification and, on a click, starts all upgrades in Terminal.

> **Status:** TheTap is released and runs in daily use. Install it with [Homebrew](#install-with-homebrew), download it from [Releases](https://github.com/muunleit-projects/TheTap/releases) (see [Download and install](#download-and-install)) or build it yourself from the source (see [Build from source](#build-from-source)).

> **Language note:** The app's interface is in English or German, following the language of macOS (see [Language](#language)). This README quotes the English texts of the app. Texts that belong to macOS itself (system dialogs and settings) are quoted in German, as they appear on a German macOS, followed by an English translation in parentheses; those translations are explanations, not the official English wording of macOS.

The idea comes from [show_updates](https://github.com/muunleit-projects/show_updates), a Go app that runs `brew update` and `brew outdated` at login and shows the result in a window. TheTap rebuilds the idea in Swift: instead of a window, there is a menu bar icon that checks on its own.

## Features

- **Overview in the menu bar:** The icon shows the state and the number of available updates.
- **Package list:** Formulae and casks with the installed and the new version. Pinned packages appear greyed out with a pin symbol and are not counted, because `brew upgrade` skips them. A right-click on a row offers **Update Only This One**.
- **Automatic checks:** shortly after launch, then at the configured interval (default: every 6 hours), after waking from sleep, and as soon as the network is back.
- **Notifications only for new things:** TheTap speaks up only when new outdated packages appear, not on every check. You can start the upgrade straight from the notification.
- **Upgrade in Terminal:** **Update All** starts `brew upgrade` in the Terminal app, so casks that need a password can ask for it. Afterwards the list refreshes by itself.
- **Calm when things go wrong:** Without a network TheTap says it is offline instead of showing an error. Single failures of automatic checks stay silent; an error appears only from the third one in a row. Details go to a log file.
- **Settings** for the check interval, casks with their own updater, notifications and launching at login.
- **English and German:** the interface follows the language of macOS.
- **No third-party libraries:** only Apple frameworks and the Swift standard library.

## Usage

### Menu bar icon

TheTap has no Dock icon; it lives only in the menu bar.

| Icon                | Meaning                                                            |
| ------------------- | ------------------------------------------------------------------ |
| Mug                 | Not checked yet, everything up to date, or offline                 |
| Filled mug + number | Updates available; the number does not count pinned packages       |
| Circular arrows     | Check in progress                                                  |
| Warning triangle    | Error; the description is in the panel, the details are in the log |

### Panel

A click on the icon opens the panel:

- **Header** with the state (e.g. „3 updates available“) and the time of the last check („Last checked: 12 min. ago“).
- **Failed upgrade notice:** If the last upgrade ended with an exit code other than 0, an orange notice appears below the header, e.g. „brew reported an error during the upgrade (exit code 3). See the Terminal window and the log for details.“ It is only a notice: the icon and the state of the check stay as they are.
- **List** of the outdated packages, formulae first, then casks, each as `installed → new`. A right-click on a row opens a menu with **Update Only This One**; see [Upgrade](#upgrade).
- **Update All**: starts the upgrade in Terminal. The button is active only if at least one package that is not pinned is outdated. While an upgrade is running it is disabled and reads „Upgrade running in Terminal …“.
- **Check Now**: refreshes the Homebrew data immediately and checks. An error is shown right away. It is disabled during a check and during an upgrade.
- **Open Log**: appears only when there is an error or while the notice about a failed upgrade is shown. If the log file is missing, the folder opens instead; if that is missing too, the panel shows „There is no log yet. It is created with the first error.“.
- **Settings …** and **Quit**.

### Upgrade

**Update All** writes a small script to the temporary folder and opens it in the Terminal app. The script runs `brew upgrade --greedy --no-ask` (`--greedy` only if „Include casks with their own updater“ is switched on). The texts the script prints in Terminal are in the language of the app at the moment the upgrade starts. At the end it reports back to TheTap via `thetap://recheck`, the list is reloaded, and the window waits for a key press so you can read the output of brew in peace. If you abort the upgrade with Ctrl+C or close the Terminal window, the script reports back to TheTap as well, and the list is reloaded.

**Upgrading a single package:** A right-click on a row in the package list opens **Update Only This One**. It starts the same script in Terminal, but runs `brew upgrade --formula '<name>' --no-ask` (for a cask `--cask`), without `--greedy`: brew upgrades a cask that is named explicitly anyway. Everything else works as for **Update All**: the panel shows „Upgrade running in Terminal …“, and afterwards the list refreshes. The entry is disabled for pinned packages, during a check and during an upgrade. Note that brew also upgrades outdated dependencies of a formula (for `ffmpeg`, for example, outdated libraries it needs), so more than one package may change.

**If the upgrade fails:** The script remembers the exit code of `brew upgrade` and sends it along (`thetap://recheck?status=<code>`). With a code other than 0 the Terminal window says „brew reported an error (exit code N). TheTap is showing this now.“ instead of „Done. TheTap is refreshing the list now.“, the panel shows the orange notice described above, and `thetap.log` gets an entry „Upgrade failed“. The notice disappears after the next upgrade that succeeds or is aborted, and when you start the next upgrade. If you abort an upgrade, there is no exit code, so no notice appears.

The script always comes from the running version of TheTap. If TheTap updates itself with **Update All**, that one upgrade still uses the script of the old version. A version that does not yet send the exit code will therefore not show this notice for that upgrade.

**Notification action:** The notification for new updates has the same **Update All** button. It only works if the button in the panel is active at that moment. If it is not (for example because an upgrade is already running, or only pinned packages are outdated), nothing happens, and nothing is queued for later: an upgrade that started by itself at some later time would be a surprise. Start it from the panel instead.

While the upgrade is running, TheTap starts no check of its own, so that `brew update` and `brew upgrade` do not get in each other's way. If, for whatever reason, no message arrives from the script, the „upgrade running“ state ends by itself after two hours.

## Requirements

- macOS 26 (Tahoe) or newer
- [Homebrew](https://brew.sh/), installed under `/opt/homebrew` (Apple silicon) or `/usr/local` (Intel)

To [build from source](#build-from-source) you also need:

- Xcode 26 or newer. Only the compiler, the SDK and `xcodebuild` are needed; you do not have to open Xcode's user interface.
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`

## Install with Homebrew

TheTap has its own Homebrew tap (a tap is an additional package source for brew). It is not in the official `homebrew/cask` repository, because the app is not notarized. Install it in Terminal:

```sh
brew tap muunleit-projects/tap
brew trust --cask muunleit-projects/tap/thetap
brew install --cask muunleit-projects/tap/thetap
```

- **`brew trust`:** Homebrew loads packages from third-party taps only after you have explicitly trusted them. The second command trusts exactly this one cask. Whether `brew install` with the full name alone would be enough has not been tested, so the trust step stays in.
- **Approval in macOS:** The app installed this way is also signed ad hoc and not notarized, so macOS blocks it on first launch, just like a downloaded copy. Follow [First launch: approval in macOS](#first-launch-approval-in-macos).
- **Updating:** If a newer version appears in the tap, `thetap` shows up in TheTap's package list, and **Update All** updates it. In Terminal, `brew upgrade --cask thetap` does the same. The test of such an update is described under [Updating](#updating).
- **Uninstalling:** `brew uninstall --cask thetap` removes the app. With `--zap` the settings and the log file are removed as well (brew moves them to the Trash): `brew uninstall --zap --cask thetap`. After a reinstall, macOS asks for approval again.

## Download and install

Ready-built versions are available under [Releases](https://github.com/muunleit-projects/TheTap/releases). They contain code for Apple silicon and Intel; so far only Apple silicon has been tested (the Intel code once under Rosetta). Pre-releases are marked as „Pre-release“ there.

1. Download the latest `TheTap-….zip` file.
2. Double-click the ZIP in Finder. `TheTap.app` appears next to it.
3. Drag `TheTap.app` into the „Programme“ (_Applications_) folder.

### First launch: approval in macOS

TheTap is signed ad hoc and not notarized, because there is no Apple Developer account. For that reason macOS blocks the downloaded app on first launch until you approve it. The texts below are quoted from macOS 26 in German; in other languages they read differently.

1. Double-click `TheTap.app` in „Programme“. macOS reports „„TheTap“ nicht geöffnet“ (_"TheTap" not opened_; „Apple konnte nicht überprüfen, ob „TheTap“ frei von Schadsoftware ist …“, _Apple could not verify that "TheTap" is free of malware …_). Click **Fertig** (_Done_), not „In den Papierkorb legen“ (_Move to Trash_).
2. Open the System Settings → **Datenschutz & Sicherheit** (_Privacy & Security_) and scroll to the „Sicherheit“ (_Security_) section. It says „„TheTap“ wurde blockiert, um deinen Mac zu schützen.“ (_"TheTap" was blocked to protect your Mac._). Click **Dennoch öffnen** (_Open anyway_).
3. In the dialog „„TheTap“ öffnen?“ (_Open "TheTap"?_) click **Dennoch öffnen** again.
4. macOS asks for an admin user name and password. Enter them and confirm with **OK**. TheTap starts.

From then on the app starts without a warning.

Alternatively, you can do it in Terminal. The command removes the "downloaded from the internet" mark, after which the app starts without a warning:

```sh
xattr -dr com.apple.quarantine /Applications/TheTap.app
```

### Updating

**Installed via Homebrew** (`brew install --cask muunleit-projects/tap/thetap`): If a newer version appears in the tap, `thetap` shows up in TheTap's package list. **Update All** quits TheTap, replaces the app in „Programme“ and opens it again. In the test (from `1.0.0-beta.1` to `1.0.0`) the approval in „Datenschutz & Sicherheit“, the notification permission and „Launch at login“ were all kept, and macOS asked neither for a new approval nor whether Terminal may control TheTap. During the update Homebrew warns that the signature changed and that macOS might ask at the next launch; in the test this had no consequences.

**Downloaded as a ZIP:** Close TheTap with **Quit** in the panel, download the new version and replace the old one in „Programme“. In one test, replacing a locally built copy with `TheTap-0.1.0-test.1` kept the notification permission and the login item entry. Whether the approval in „Datenschutz & Sicherheit“ is needed again for a newer downloaded version has not been tested yet.

## Build from source

```sh
git clone https://github.com/muunleit-projects/TheTap.git
cd TheTap
scripts/build.sh Release ONLY_ACTIVE_ARCH=YES
```

This builds the release version for your Mac's architecture into `build/Build/Products/Release/TheTap.app`. Quit a running TheTap with **Quit**, then copy the app to „Programme“ and start it:

```sh
rm -rf /Applications/TheTap.app
ditto build/Build/Products/Release/TheTap.app /Applications/TheTap.app
open /Applications/TheTap.app
```

A copy you built yourself needs no approval in „Datenschutz & Sicherheit“. Don't do this if you installed TheTap with Homebrew: brew would not notice the replaced app. To update, run `git pull` and repeat the steps.

## First run

1. The mug icon appears in the menu bar. The first check runs about 10 seconds after launch.
2. macOS asks for permission to send notifications with the banner „Mitteilungen von „TheTap““ (_Notifications from "TheTap"_). A click on the banner opens the System Settings; switch on „Mitteilungen erlauben“ (_Allow notifications_) there. If no notifications arrive afterwards, quit TheTap once with **Quit** and start it again.
3. If TheTap should start at every login: panel → „Settings …“ → switch on „Launch at login“.

## Settings

You open the window in the panel via „Settings …“. All values are kept after a restart.

| Setting                               | Default                 | Effect                                                                                                                                                                   |
| ------------------------------------- | ----------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Launch at login                       | off                     | Adds TheTap to the macOS login items. If macOS is waiting for your approval, the button „Open Login Items“ takes you there.                                              |
| Check interval                        | Every 6 hours (default) | Every hour, every 3, 6 or 12 hours, or once a day. A change takes effect immediately, without a restart. A value set outside the list (for example with `defaults write`, see [Resetting values](#resetting-values)) is kept and shown as „Custom (3 min)“. |
| Include casks with their own updater  | on                      | Corresponds to `brew --greedy` and applies to checking and upgrading. Switching it triggers a check right away (without `brew update`, not during an upgrade), so the list matches the new setting. |
| Send notifications                    | on                      | Switches TheTap's notifications off. If notifications are not allowed in macOS, the window shows a button „Open System Settings“.                                        |
| Show Log in Finder                    | –                       | Selects the log file in Finder; without a file it opens the folder, and without a folder a hint appears.                                                                 |

The last line of the window shows the version and build number of the running app, e.g. „Version 1.1.0 (Build 12)“. A local build always has build number 1; only the release workflow counts up.

You should switch on „Launch at login“ only with the copy in `/Applications`. If there are several copies of the app, it is not certain which one macOS starts at login.

### Language

TheTap shows its texts in English or German, following the language list of macOS (System Settings → Allgemein → Sprache & Region, _General → Language & Region_). In the same pane you can give a single app its own language. For a quick look at the other language you can start the app from Terminal, e.g. `open /Applications/TheTap.app --args -AppleLanguages '(en)'` (quit TheTap first). The texts of the notification and of the Terminal window follow the same language. If neither English nor German is in your language list, TheTap uses English.

## Troubleshooting

### Messages in the panel

| Message (English)                                                       | Meaning                                                                                                                                              |
| ----------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| „Homebrew not found. Expected in /opt/homebrew or /usr/local.“          | `brew` is not in any of the expected places. German: „Homebrew nicht gefunden. Erwartet unter /opt/homebrew oder /usr/local.“                         |
| „brew did not respond in time. Will try again.“                         | Time limit exceeded (10 minutes for `brew update`, 2 minutes for `brew outdated`). German: „brew hat nicht rechtzeitig geantwortet. Neuer Versuch folgt.“ |
| „brew reported an error. See the log for details.“                      | brew ended with an error, e.g. because you are running a brew command yourself or the network is flaky. German: „brew meldet einen Fehler. Details im Log.“ |
| „Unexpected response from brew. See the log for details.“               | The output of `brew outdated` was not valid JSON. German: „Unerwartete Antwort von brew. Details im Log.“                                            |

### Log file

TheTap writes error details to `~/Library/Logs/TheTap/thetap.log`: for every failure the command, the exit code and the last 200 lines of brew's output, plus errors when starting the upgrade. Finished upgrades are noted there too („Upgrade finished“ or „Upgrade failed“ with brew's exit code). From 1 MB the file is renamed to `thetap.log.1` and a new one is started. You open it via „Open Log“ in the panel, or find it via „Show Log in Finder“ in the settings.

The entry for „Homebrew not found“ lists all folders that were searched, which is practically the app's `PATH` including paths from your home folder. Keep that in mind before you share the log publicly.

### System log

What TheTap decides (for example whether a check starts or why it is skipped) is in the system log. Follow it live in Terminal:

```sh
log stream --predicate 'subsystem == "io.github.muunleit-projects.thetap"'
```

Looking back, e.g. over the last half hour:

```sh
log show --last 30m --predicate 'subsystem == "io.github.muunleit-projects.thetap"'
```

The categories are `check`, `scheduler`, `upgrade`, `notifications` and `settings`. Alternatively, the Console app shows the same entries if you filter by the subsystem.

### Resetting values

Quit TheTap with **Quit** first.

```sh
# Reset the check interval to the default (6 hours)
defaults delete io.github.muunleit-projects.thetap checkInterval

# Forget packages that were already announced; the next check announces all outdated packages again
defaults delete io.github.muunleit-projects.thetap notifiedPackages
```

## Development

### Build and run

```sh
scripts/build.sh            # debug build
scripts/build.sh Release    # release build; further parameters go to xcodebuild unchanged
scripts/run.sh              # build debug, quit a running debug build, start the new one
scripts/run.sh --lang en    # the same, with the app in English (any language code works)
```

`build.sh` uses XcodeGen to generate the project `TheTap.xcodeproj` from `project.yml` and builds it with `xcodebuild` into the `build/` folder (debug under `build/Build/Products/Debug/TheTap.app`). The Xcode project is generated and not checked in. Changes to the project belong in `project.yml`; this also applies to `App/Info.plist`, which XcodeGen generates but which is checked in.

**Debug build next to the installed app:** Debug builds are called „TheTap Debug“ and have their own bundle ID (`io.github.muunleit-projects.thetap.debug`), URL scheme (`thetap-debug`), settings and log folder (`~/Library/Logs/TheTap Debug/`). They run next to the installed TheTap without touching it; you see two icons in the menu bar then. The debug build asks for notification permission once by itself. Release builds keep `io.github.muunleit-projects.thetap` and `thetap`; don't run a release build from `build/` next to the installed app, the two would share the URL scheme.

### Fake brew for manual tests

`scripts/fake-brew.sh` puts a fake `brew` into `~/thetap-fake`, and `scripts/run.sh --fake` starts the debug build with that folder first in its `PATH`. Every brew command the fake does not handle goes to the real brew.

```sh
scripts/fake-brew.sh --packages 3 --fail-upgrade   # 3 outdated formulae, brew upgrade fails
scripts/run.sh --fake                              # start TheTap Debug with the fake
scripts/fake-brew.sh --packages 3                  # now brew upgrade works
scripts/fake-brew.sh --fail-update                 # brew update fails: state "error"
scripts/fake-brew.sh clean                         # remove the fake
```

Each call replaces the previous settings; the app picks them up at the next check.

### Zed

The project is set up for the [Zed](https://zed.dev/) editor. The tasks are defined in `.zed/tasks.json`; open the command palette and choose **task: spawn**, then pick one:

| Task        | Command                                                       |
| ----------- | ------------------------------------------------------------- |
| Test        | `swift test` in `Packages/BrewCheck`                          |
| CLI         | `swift run brewcheck-cli --no-update` in `Packages/BrewCheck` |
| App bauen   | `scripts/build.sh`                                            |
| App starten | `scripts/run.sh`                                              |

(„App bauen“ = _build app_, „App starten“ = _start app_.) The same commands work in any terminal, so no particular editor is required.

### Tests

```sh
swift test --package-path Packages/BrewCheck
```

The core library is tested with Swift Testing without running a real brew: a `FakeRunner` replaces the commands, and JSON samples in `Tests/BrewCheckTests/Fixtures/` replace brew's output. The tests must not depend on the machine's environment; as a cross-check this run must be green as well:

```sh
HOMEBREW_NO_AUTO_UPDATE=1 swift test --package-path Packages/BrewCheck
```

The tests also check that every text in the two string catalogs has a German and an English version, and they always ask for a fixed language, so they do not depend on the language of the Mac or the runner. The code in `App/` lies outside the package and is checked by hand.

With Xcode 26 (Swift 6.3) the string catalog of the package is only compiled by the newer build system, so add `--build-system swiftbuild` there (CI does); with Xcode 27 (Swift 6.4) that is the default.

### Command line

`brewcheck-cli` checks like the app but prints the result in Terminal, always in German. It is meant for testing the core logic without the app:

```sh
cd Packages/BrewCheck
swift run brewcheck-cli [--no-update] [--no-greedy] [--json]
```

| Option        | Effect                                      |
| ------------- | ------------------------------------------- |
| `--no-update` | Skip `brew update` (quick test run)         |
| `--no-greedy` | Do not include casks with their own updater |
| `--json`      | Output as JSON instead of a table           |

Exit code 0 for a successful check, 1 for an error, 2 for unknown options.

### Testing the check schedule

To avoid waiting hours for the automatic check, you can shorten the interval in Terminal, e.g. to 3 minutes (quit the app first):

```sh
defaults write io.github.muunleit-projects.thetap checkInterval -float 180
```

A value outside the selection applies, but is not shown in the settings window. Afterwards reset it with `defaults delete io.github.muunleit-projects.thetap checkInterval`.

### App icon

The master image is in the repo as `design/AppIcon-1024.png` (1024 × 1024 pixels, with transparency). `scripts/make-icons.sh` uses `sips` to generate the ten sizes in `App/Assets.xcassets/AppIcon.appiconset` from it; `project.yml` points to them via `ASSETCATALOG_COMPILER_APPICON_NAME`. After changing the master image, run the script again.

### CI and release

GitHub Actions ([`ci.yml`](.github/workflows/ci.yml)) runs the tests (with `--build-system swiftbuild`) and builds the app on a macOS 26 runner on every push to `main` and on every pull request.

A tag of the form `vX.Y.Z` starts [`release.yml`](.github/workflows/release.yml): the workflow first checks the version, then tests the package, builds the app for Apple silicon and Intel, packs it as a ZIP and attaches it to a GitHub release. Tags with a hyphen (e.g. `v0.2.0-beta.1`) are published as „Pre-release“. For tags without a hyphen the workflow also updates the cask in the [tap](https://github.com/muunleit-projects/homebrew-tap).

- **Version check:** `scripts/check-version.sh <tag>` fails unless the tag, without the leading `v` and without anything after a hyphen, equals `MARKETING_VERSION` in `project.yml`. The release workflow runs it before the build, so a wrong tag stops the release early. You can also run it locally.
- **Build provenance:** The workflow creates a signed attestation for the ZIP. It states that the ZIP was built by this workflow. You can check a downloaded file with the [GitHub CLI](https://cli.github.com/):

  ```sh
  gh attestation verify TheTap-1.0.1.zip --repo muunleit-projects/TheTap
  ```

  This does not replace notarization by Apple; it only shows where the file comes from.

The exact procedure is described in [`docs/RELEASE.md`](docs/RELEASE.md) (in German).

## Structure

All logic that does not need a user interface lives in the BrewCheck library; the app is a thin shell around it.

```text
TheTap.app (SwiftUI) ─┐
                      ├──► BrewCheck (library) ──► brew update / brew outdated
brewcheck-cli ────────┘

TheTap.app ──.command script──► Terminal: brew upgrade ──thetap://recheck──► TheTap.app
```

```text
TheTap/
├── App/                    # menu bar app: state, check schedule, notifications, upgrade, log file
│   ├── Views/              # menu bar icon, panel, package list, settings
│   ├── Localizable.xcstrings  # texts of the app, German and English
│   └── Assets.xcassets/    # app icon (generated from design/)
├── Packages/BrewCheck/
│   ├── Sources/BrewCheck/     # find and run brew, parse JSON, rules, error texts
│   │   └── Resources/         # Localizable.xcstrings: texts of the library, German and English
│   ├── Sources/BrewCheckCLI/  # brewcheck-cli
│   └── Tests/BrewCheckTests/  # tests including JSON samples
├── design/                 # master image of the app icon
├── scripts/                # build.sh, run.sh, fake-brew.sh, make-icons.sh, check-version.sh, update-cask.sh
├── docs/                   # build plan, status, specification, release guide (in German)
├── project.yml             # XcodeGen description of the app project
└── .github/workflows/      # CI and release
```

## Good to know

- **No App Sandbox:** An app in the sandbox would not be allowed to start `brew`. TheTap runs `brew update` and `brew outdated`, and `brew upgrade` only on your click. The app itself sends nothing to the network; only brew loads data.
- **Ad hoc signature:** TheTap is signed ad hoc and not notarized (no Apple Developer account). For a copy you built yourself this is no problem: notifications and launching at login work with it. A downloaded copy has to be approved on first launch (see [Download and install](#download-and-install)).
- **Stored values:** Settings and the list of already announced packages are stored in `UserDefaults` under the bundle ID `io.github.muunleit-projects.thetap`.

## More documentation

The files in `docs/` are written in German.

- [`docs/PLAN.md`](docs/PLAN.md): build plan with fixed decisions, architecture and phases
- [`docs/SPEC.md`](docs/SPEC.md): technical specification and tested behavior
- [`docs/STATUS.md`](docs/STATUS.md): current state of development
- [`docs/RELEASE.md`](docs/RELEASE.md): release procedure via GitHub and the Homebrew tap

## License

[MIT](LICENSE) © 2026 muunleit-projects
