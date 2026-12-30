#!/bin/sh
for url do :; done
event() {
    printf '{"id":"%s","status":{"type":{"state":"post","shortDetail":"Final"}},"competitions":[{"competitors":[{"homeAway":"away","team":{"abbreviation":"%s"},"score":"2"},{"homeAway":"home","team":{"abbreviation":"HOME"},"score":"1"}]}]}' "$1" "$2"
}
printf '{"events":['
case "$url" in
    */football/nfl/*) event 1 ONE; printf ','; event 2 TWO ;;
    */basketball/nba/*) event 3 THREE ;;
esac
printf ']}'
