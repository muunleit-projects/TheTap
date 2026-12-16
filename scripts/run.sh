#!/bin/bash
# Builds the Debug app ("TheTap Debug"), quits a running Debug instance and
# starts the fresh build. The installed TheTap keeps running: Debug builds have
# their own bundle ID, URL scheme and log folder (see project.yml).
#
# Usage: scripts/run.sh [--lang CODE] [--fake]
#   --lang CODE  start in this language, e.g. en, de or fr
#   --fake       use the fake brew from scripts/fake-brew.sh (~/thetap-fake)
set -euo pipefail

cd "$(dirname "$0")/.."

APP_PATH="$PWD/build/Build/Products/Debug/TheTap.app"
EXECUTABLE="$APP_PATH/Contents/MacOS/TheTap"

lang=""
fake=0
while [[ $# -gt 0 ]]; do
    case "$1" in
        --lang) lang="${2:?--lang needs a language code}"; shift 2 ;;
        --fake) fake=1; shift ;;
        *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
done

if (( fake )) && [[ ! -x "$HOME/thetap-fake/brew" ]]; then
    echo "No fake brew found. Run scripts/fake-brew.sh first." >&2
    exit 1
fi

scripts/build.sh

# Quit a running Debug instance (SIGTERM), wait up to 5 seconds for it to end.
# Only the process started from this build folder is matched.
if pgrep -f "^$EXECUTABLE" > /dev/null; then
    pkill -f "^$EXECUTABLE" || true
    for _ in {1..25}; do
        pgrep -f "^$EXECUTABLE" > /dev/null || break
        sleep 0.2
    done
fi

open_args=()
(( fake )) && open_args+=(--env "PATH=$HOME/thetap-fake:$PATH")
app_args=()
[[ -n "$lang" ]] && app_args+=(--args -AppleLanguages "($lang)")

# The ${a[@]+...} form keeps bash 3.2 (macOS) happy with empty arrays under set -u.
open ${open_args[@]+"${open_args[@]}"} "$APP_PATH" ${app_args[@]+"${app_args[@]}"}
