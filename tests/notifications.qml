import QtQuick
import Quickshell
import "Model.js" as Model

ShellRoot {
  ScoreTestPanel {
    id: panel
    currentLeagueId: "favs"
    favoritesRestored: true
    Component.onCompleted: {
      const day = Model.ymd(new Date())
      function live(id, team) {
        return {id: id, away: {abbr: team, score: "1"}, home: {abbr: "HOME", score: "1"}, state: "in"}
      }
      Model.favorites.nfl = ["ONE", "TWO"]
      Model.favorites.nba = ["THREE"]
      panel.favorites = Model.favorites
      Model.noteScoreboard("nfl", day, [live("1", "ONE"), live("2", "TWO")])
      Model.noteScoreboard("nba", day, [live("3", "THREE")])
      Model.liveBoardEntry("nfl", day, Infinity).at = 0
      Model.liveBoardEntry("nba", day, Infinity).at = 0
      panel.refreshSelected()
    }
  }

  Timer {
    running: true
    interval: 2500
    onTriggered: {
      console.log("SCORE TEST PASS notification poll complete")
      Qt.quit()
    }
  }
}
