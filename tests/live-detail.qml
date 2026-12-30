import QtQuick
import Quickshell
import "Model.js" as Model

ShellRoot {
  id: root

  readonly property string header: panel.selectedGame ? panel.selectedGame.away.score + "|" + panel.selectedGame.state + "|" + panel.selectedGame.detail : ""
  readonly property bool live: panel.selectedGame !== null && panel.selectedGame.state === "in"

  function check(ok, label) {
    console.log("SCORE TEST " + (ok ? "PASS " : "FAIL ") + label)
  }

  ScoreTestPanel {
    id: panel
    favoritesRestored: true
  }

  Timer {
    running: true
    interval: 50
    onTriggered: {
      const day = Model.ymd(new Date())
      const request = {
        league: "nfl",
        day: day,
        key: "nfl|" + day
      }
      const original = {
        id: "73",
        away: {
          score: "0"
        },
        home: {
          score: "0"
        },
        state: "in",
        detail: "Q1"
      }
      const fresh = {
        id: "73",
        away: {
          score: "7"
        },
        home: {
          score: "0"
        },
        state: "in",
        detail: "Q2"
      }
      const final = {
        id: "73",
        away: {
          score: "14"
        },
        home: {
          score: "0"
        },
        state: "post",
        detail: "Final"
      }

      panel.selectedGame = original
      panel.detailTab = 2
      panel.publishScoreboard(request, [fresh])
      root.check(root.header === "7|in|Q2" && root.live && original.away.score === "0", "score refresh publishes a new snapshot for detail bindings")

      panel.currentLeagueId = "favs"
      panel.selectedGame = Object.assign({}, fresh, {
        _lg: "nfl"
      })
      panel.publishScoreboard({
        league: "nba",
        day: day,
        key: "nba|" + day
      }, [final])
      root.check(root.header === "7|in|Q2", "a different league cannot replace the open detail")
      panel.publishScoreboard(request, [final])
      root.check(root.header === "14|post|Final" && !root.live && panel.detailLeague === "nfl" && panel.detailTab === 2, "the final snapshot updates Favorites detail without resetting the tab")
      Qt.quit()
    }
  }
}
