#!/bin/sh
# Run the panel's data handlers in Quickshell without its Wayland-only popup.
set -eu
repo=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
mkdir -m 700 "$scratch/runtime" "$scratch/bin"
cp "$repo/"*.qml "$repo/"*.js "$scratch/"
cp "$repo/tests/score-requests.qml" "$scratch/shell.qml"
awk '
  /^Panel \{/ {
    print "Item {"
    print "  property string moduleName"
    print "  property bool manageIpc"
    print "  property bool opened: false"
    print "  property var bar: null"
    print "  Item { id: scrollArea; property var contentItem: null }"
    next
  }
  /^  KeyboardPanel \{/ { print "}"; exit }
  { print }
' "$repo/Panel.qml" > "$scratch/ScoreTestPanel.qml"
cp "$repo/tests/score-fixture.sh" "$scratch/bin/curl"
chmod +x "$scratch/bin/curl"
test_log="$scratch/output"
env -u WAYLAND_DISPLAY -u DBUS_SESSION_BUS_ADDRESS \
    HOME="$scratch" XDG_RUNTIME_DIR="$scratch/runtime" QT_QPA_PLATFORM=offscreen \
    QML_IMPORT_PATH="${QML_IMPORT_PATH:-$HOME/.local/share/qmlshim}" \
    OMASCORE_SCORE_FIXTURES="$scratch" PATH="$scratch/bin:$PATH" timeout 12s qs -p "$scratch/shell.qml" > "$test_log" 2>&1 || {
    cat "$test_log"; exit 1;
}
grep -E 'SCORE TEST (PASS|FAIL)' "$test_log" || { cat "$test_log"; exit 1; }
! grep -q 'SCORE TEST FAIL' "$test_log"
