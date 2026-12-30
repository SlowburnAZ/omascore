#!/bin/sh
# Run the panel's data handlers in Quickshell without its Wayland-only popup.
set -eu
repo=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
mkdir -m 700 "$scratch/runtime" "$scratch/bin"
cp "$repo/"*.qml "$repo/"*.js "$scratch/"
case ${1:-scores} in
    scores) scenario=score-requests; fixture=score-fixture ;;
    notifications) scenario=notifications; fixture=notification-fixture ;;
    persistence) scenario=favorites-persistence; fixture=score-fixture ;;
    detail) scenario=live-detail; fixture=score-fixture ;;
    *) exit 2 ;;
esac
cp "$repo/tests/$scenario.qml" "$scratch/shell.qml"
awk -v scenario="$scenario" '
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
  { if (scenario == "favorites-persistence") gsub(/"\/usr\/bin\/dconf"/, "\"dconf\""); print }
' "$repo/Panel.qml" > "$scratch/ScoreTestPanel.qml"
cp "$repo/tests/$fixture.sh" "$scratch/bin/curl"
cat > "$scratch/bin/notify-send" <<'SCRIPT'
#!/bin/sh
sleep 0.15
printf '%s\n' "$3" >> "$OMASCORE_SCORE_FIXTURES/notifications"
SCRIPT
cat > "$scratch/bin/dconf" <<'SCRIPT'
#!/bin/sh
file="$OMASCORE_SCORE_FIXTURES/favorites"
case "$1" in
    write)
        sleep 0.1
        case "$3" in *FAIL*) exit 1 ;; esac
        printf '%s\n' "$3" > "$file"
        ;;
    read) cat "$file" ;;
esac
SCRIPT
chmod +x "$scratch/bin/curl" "$scratch/bin/notify-send" "$scratch/bin/dconf"
test_log="$scratch/output"
env -u WAYLAND_DISPLAY -u DBUS_SESSION_BUS_ADDRESS \
    HOME="$scratch" XDG_RUNTIME_DIR="$scratch/runtime" QT_QPA_PLATFORM=offscreen \
    QML_IMPORT_PATH="${QML_IMPORT_PATH:-$HOME/.local/share/qmlshim}" \
    OMASCORE_SCORE_FIXTURES="$scratch" PATH="$scratch/bin:$PATH" timeout 12s qs -p "$scratch/shell.qml" > "$test_log" 2>&1 || {
    cat "$test_log"; exit 1;
}
grep -E 'SCORE TEST (PASS|FAIL)' "$test_log" || { cat "$test_log"; exit 1; }
if grep -q 'SCORE TEST FAIL' "$test_log"; then exit 1; fi
if [ "$scenario" = notifications ]; then
    grep -q 'SCORE TEST PASS notification poll complete' "$test_log"
    cat "$scratch/notifications"
    [ "$(wc -l < "$scratch/notifications")" -eq 3 ]
    for team in ONE TWO THREE; do
        grep -q "$team" "$scratch/notifications"
    done
fi
