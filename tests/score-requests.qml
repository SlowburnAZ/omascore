import QtQuick
import Quickshell

ShellRoot {
  id: root
  property int step: 0
  property int ticks: 0
  property bool sawOldResponse: false
  property bool sawOldDot: false
  property bool sawOldDetail: false
  property bool sawOldStandings: false

  function check(condition, message) {
    console.log("SCORE TEST " + (condition ? "PASS " : "FAIL ") + message)
  }

  ScoreTestPanel {
    id: panel
    onGamesChanged: {
      if (root.step === 5 && panel.games.some(game => game.id === "103"))
        root.sawOldResponse = true
    }
    onHasGamesChanged: if (root.step === 7 && panel.hasGames.some(Boolean))
      root.sawOldDot = true
    onDetailTeamsChanged: if (root.step === 9 && panel.detailTeams?.venue === "OLD")
      root.sawOldDetail = true
    onDetailStandingsChanged: if (root.step === 9 && panel.detailStandings?.groups[0]?.header === "OLD")
      root.sawOldStandings = true
  }

  Timer {
    interval: 50
    running: true
    repeat: true
    onTriggered: {
      root.ticks++
      if (root.ticks > 140) {
        root.check(false, "timed out at step " + root.step)
        Qt.quit()
      } else if (root.step === 0 && root.ticks >= 5) {
        panel.weekDateStrs = ["20400101", "20400102", "20400103", "20400104"]
        panel.selectDay(0)
        root.step = 1
      } else if (root.step === 1 && panel.games.some(game => game.id === "101")) {
        root.check(true, "valid scoreboard loads")
        panel.selectDay(1)
        root.check(panel.games.length === 0, "changing days immediately clears previous-day rows")
        root.step = 2
        root.ticks = 0
      } else if (root.step === 2 && root.ticks >= 10) {
        root.check(panel.games.length === 0 && panel.lastError === "Couldn't load scores", "failed day shows an error and no previous-day scores")
        panel.selectDay(0)
        root.step = 3
        root.ticks = 0
      } else if (root.step === 3 && root.ticks >= 10) {
        root.check(panel.games.some(game => game.id === "101") && panel.lastError === "Couldn't load scores", "failed refresh may keep a cached scoreboard for the same date")
        panel.selectDay(2)
        root.step = 4
        root.ticks = 0
      } else if (root.step === 4 && root.ticks >= 6) {
        root.step = 5
        panel.selectDay(3)
      } else if (root.step === 5 && panel.games.some(game => game.id === "104")) {
        root.check(!root.sawOldResponse, "superseded stdout never paints on the new day")
        panel.weekDateStrs = ["20400201", "20400202", "20400203", "20400204", "20400205", "20400206", "20400207"]
        panel.checkWeekGames()
        root.step = 6
        root.ticks = 0
      } else if (root.step === 6 && root.ticks >= 6) {
        root.step = 7
        panel.weekDateStrs = ["20400301", "20400302", "20400303", "20400304", "20400305", "20400306", "20400307"]
        panel.checkWeekGames()
        root.ticks = 0
      } else if (root.step === 7 && root.ticks >= 45) {
        root.check(!root.sawOldDot && !panel.hasGames.some(Boolean), "superseded scan never marks the new week")
        panel.currentLeagueId = "mls"
        panel.showDetail({
          id: "301",
          away: {},
          home: {}
        })
        root.step = 8
        root.ticks = 0
      } else if (root.step === 8 && root.ticks >= 6) {
        root.step = 9
        panel.currentLeagueId = "epl"
        panel.showDetail({
          id: "302",
          away: {},
          home: {}
        })
        root.ticks = 0
      } else if (root.step === 9 && root.ticks >= 35) {
        root.check(!root.sawOldDetail && panel.detailTeams?.venue === "NEW", "only the new match details are published")
        root.check(!root.sawOldStandings && panel.detailStandings?.groups[0]?.header === "NEW", "only the new match standings are published")
        Qt.quit()
      }
    }
  }
}
