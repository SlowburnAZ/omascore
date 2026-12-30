#!/bin/sh
for url do :; done
case "$url" in
    *dates=20400101)
        [ ! -f "$OMASCORE_SCORE_FIXTURES/first-day-loaded" ] || exit 22
        touch "$OMASCORE_SCORE_FIXTURES/first-day-loaded"
        id=101
        ;;
    *dates=20400102) exit 22 ;;
    *dates=20400103) id=103 ;;
    *dates=20400104) sleep 1; id=104 ;;
    *dates=20400201) id=201 ;;
    *event=301*)
        printf '{"header":{"competitions":[{}]},"gameInfo":{"venue":{"fullName":"OLD"}}}'
        exec sleep 2
        ;;
    *event=302*)
        sleep 1
        printf '{"header":{"competitions":[{}]},"gameInfo":{"venue":{"fullName":"NEW"}}}'
        exit 0
        ;;
    *usa.1/standings*)
        printf '{"children":[{"name":"OLD","standings":{"entries":[{"team":{"name":"OLD"}}]}}]}'
        exec sleep 2
        ;;
    *eng.1/standings*)
        sleep 1
        printf '{"children":[{"name":"NEW","standings":{"entries":[{"team":{"name":"NEW"}}]}}]}'
        exit 0
        ;;
    *) printf '{"events":[]}'; exit 0 ;;
esac
printf '{"events":[{"id":"%s","competitions":[{"competitors":[{"homeAway":"home","team":{"abbreviation":"HOME"}},{"homeAway":"away","team":{"abbreviation":"AWAY"}}]}]}]}' "$id"
# Keep the old stdout pipe open so it is delivered when the old request is canceled.
case "$id" in 103|201) exec sleep 2 ;; esac
