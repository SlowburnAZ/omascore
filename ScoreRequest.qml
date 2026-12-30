import QtQuick
import Quickshell.Io

Process {
  id: root

  property var _active: null
  property var _pending: null
  property bool _superseded: false
  readonly property bool busy: root._active !== null || root._pending !== null

  signal completed(var request, string output, bool ok)

  function submit(request) {
    if (root._pending && root._pending.key === request.key)
      return
    if (root._active && !root._superseded && root._active.key === request.key)
      return
    root._pending = request
    if (root._active) {
      root._superseded = true
      root.running = false
    } else {
      Qt.callLater(root._launch)
    }
  }

  function cancel() {
    root._pending = null
    if (!root._active)
      return
    root._superseded = true
    root.running = false
  }

  function _launch() {
    if (root._active || !root._pending)
      return
    root._active = root._pending
    root._pending = null
    root._superseded = false
    root.command = root._active.args
    root.running = true
  }

  stdout: StdioCollector {
    id: output
    waitForEnd: true
  }

  onExited: function (exitCode, exitStatus) {
    // Keep the old context until its process exits. Even a canceled process
    // can still deliver stdout while it is shutting down.
    const request = root._active
    const publish = request !== null && !root._superseded
    root._active = null
    if (publish)
      root.completed(request, output.text, exitCode === 0 && exitStatus === 0)
    Qt.callLater(root._launch)
  }
}
