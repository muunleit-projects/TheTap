#!/bin/bash
# Sets up a fake brew in ~/thetap-fake for manual tests of the Debug app.
# scripts/run.sh --fake puts that folder first in the app's PATH; BrewLocator
# then finds the fake before the real brew. Every other brew command is passed
# on to /opt/homebrew/bin/brew.
#
# Usage:
#   scripts/fake-brew.sh [--packages N] [--fail-update] [--fail-upgrade]
#   scripts/fake-brew.sh clean
#
#   --packages N    brew outdated reports N formulae fake-formula-01 … (default 1, 0 = all up to date)
#   --fail-update   brew update fails with exit code 1 (state "error" in the app)
#   --fail-upgrade  brew upgrade fails with exit code 3 (orange hint after the upgrade)
#
# Each call replaces the previous settings. The app reads them at every check,
# so it does not need a restart.
set -euo pipefail

DIR="$HOME/thetap-fake"

if [[ "${1:-}" == "clean" ]]; then
    rm -rf "$DIR"
    echo "Removed $DIR"
    exit 0
fi

packages=1
fail_update=0
fail_upgrade=0
while [[ $# -gt 0 ]]; do
    case "$1" in
        --packages)
            packages="${2:?--packages needs a number}"
            [[ "$packages" =~ ^[0-9]+$ ]] || { echo "Not a number: $packages" >&2; exit 2; }
            shift 2 ;;
        --fail-update) fail_update=1; shift ;;
        --fail-upgrade) fail_upgrade=1; shift ;;
        *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
done

mkdir -p "$DIR"
rm -f "$DIR/fail-update" "$DIR/fail-upgrade"
echo "$packages" > "$DIR/packages"
(( fail_update )) && touch "$DIR/fail-update"
(( fail_upgrade )) && touch "$DIR/fail-upgrade"

cat > "$DIR/brew" <<'EOF'
#!/bin/zsh
# Fake brew for TheTap manual tests, written by scripts/fake-brew.sh.
dir=${0:A:h}
case "$1" in
  update)
    [[ -e "$dir/fail-update" ]] && { print -u2 "fake brew: update failed"; exit 1 }
    exit 0 ;;
  outdated)
    items=()
    for (( i = 1; i <= $(<"$dir/packages"); i++ )); do
      name=$(printf 'fake-formula-%02d' $i)
      items+=("{\"name\":\"$name\",\"installed_versions\":[\"1.0\"],\"current_version\":\"2.0\",\"pinned\":false,\"pinned_version\":null}")
    done
    print "{\"formulae\":[${(j:,:)items}],\"casks\":[]}"
    exit 0 ;;
  upgrade)
    print "fake brew upgrade ${@:2}"
    [[ -e "$dir/fail-upgrade" ]] && exit 3
    exit 0 ;;
  *) exec /opt/homebrew/bin/brew "$@" ;;
esac
EOF
chmod +x "$DIR/brew"

echo "Fake brew in $DIR: $packages outdated, update $( ((fail_update)) && echo fails || echo works ), upgrade $( ((fail_upgrade)) && echo fails || echo works )"
