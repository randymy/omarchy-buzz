// Synthetic agent service: an enrolled agent enabled for start at login is
// stopped when the app opens and must be started exactly once.
import QtQuick
import Quickshell
import Quickshell.Io
import "plugin" as Buzz

ShellRoot {
  id: test
  property int stage: -1
  property int ticks: 0
  property int settleAt: 0
  Buzz.Service {
    id: service
    autoConnect: false
    helperExecutable: Quickshell.env("BUZZ_TEST_HELPER")
  }
  FloatingWindow {
    visible: true
    implicitWidth: 900
    implicitHeight: 600
    Buzz.PanelContent { id: view; anchors.fill: parent; service: service }
  }
  FileView { id: record; path: Quickshell.env("BUZZ_SEND_RECORD"); blockLoading: true }

  function findNamed(item, name, found) {
    if (item.objectName === name) found.push(item)
    for (var i = 0; i < item.children.length; i++) findNamed(item.children[i], name, found)
    return found
  }
  function shown(name) {
    return findNamed(view, name, []).filter(function(entry) {
      for (var node = entry; node; node = node.parent) if (!node.visible) return false
      return true
    })
  }
  function one(name) {
    var found = shown(name)
    if (found.length !== 1) throw new Error("Expected one visible " + name + ", found " + found.length)
    return found[0]
  }
  function requests() {
    record.reload()
    return JSON.parse(record.text()).requests
  }

  Timer {
    interval: 50
    repeat: true
    running: true
    onTriggered: {
      try {
        test.ticks++
        if (test.ticks > 160) { console.error("Agent reconcile timed out at stage " + test.stage); Qt.exit(1); return }
        if (test.stage === -1) {
          service.retry()
          service.agents.retry()
          test.stage = 0
        } else if (test.stage === 0 && service.connection === "authenticated" && service.agents.available
            && service.agents.requestType === "start_agent"
            && service.agents.agent("33333333-3333-4333-8333-333333333333").unit === "active") {
          if (test.one("buzzAgentRow").text !== "Fixture agent")
            throw new Error("Reconciled agent row is missing")
          test.stage = 1
        } else if (test.stage === 1 && service.agents.requestState === "done"
            && service.agents.agent("33333333-3333-4333-8333-333333333333").unit === "active") {
          var ready = test.shown("buzzAgentStatusIcon").filter(function(icon) { return icon.status === "ready" })
          if (ready.length < 1 || test.shown("buzzAgentQuickBringOnline").length !== 0)
            throw new Error("Started agent is not ready or still presents recovery")
          test.settleAt = test.ticks + 20
          test.stage = 2
        } else if (test.stage === 2 && test.ticks >= test.settleAt) {
          var finalRequests = test.requests()
          if (finalRequests.length === 0) return
          var starts = finalRequests.filter(function(r) { return r.type === "start_agent" })
          if (starts.length !== 1 || finalRequests.some(function(r) {
                return ["create_agent", "bring_agent_online", "enroll_agent", "stop_agent"].indexOf(r.type) !== -1
              }))
            throw new Error("App-open reconciliation duplicated a start: " + JSON.stringify(finalRequests))
          console.log("PASS: app-open reconciliation starts each enabled stopped agent once and leaves active agents alone")
          Qt.quit()
        }
      } catch (error) { console.error(error.message); Qt.exit(1) }
    }
  }
}
