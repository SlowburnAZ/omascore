import QtQuick
import Quickshell
import "Model.js" as Model

ShellRoot {
  id: root
  property string callbacks: ""

  ScoreTestPanel {
    id: panel
    favoritesRestored: true
    Component.onCompleted: Qt.callLater(function() {
      const key = Model.DCONF_FAVORITES
      panel.dconfWrite(key, '{"nfl":["BUF"]}', ok => root.callbacks += ok ? "saved;" : "error;")
      panel.dconfWrite(key, "FAIL", ok => root.callbacks += ok ? "saved;" : "error;")
      panel.dconfWrite(key, '{"nfl":["BUF","KC"]}', ok => root.callbacks += ok ? "saved;" : "error;")
      panel.dconfRead(key, raw => {
        const latest = Model.dconfUnescape(raw) === '{"nfl":["BUF","KC"]}'
        const ordered = root.callbacks === "saved;error;saved;"
        console.log("SCORE TEST " + (latest && ordered ? "PASS" : "FAIL") + " queued favorites persist in order after a failed write")
        Qt.quit()
      })
    })
  }

  Timer {
    running: true
    interval: 3000
    onTriggered: {
      console.log("SCORE TEST FAIL favorites queue did not drain: " + root.callbacks)
      Qt.quit()
    }
  }
}
