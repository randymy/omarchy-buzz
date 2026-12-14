import QtQuick
import QtQuick.Controls as Controls
import qs.Commons
import qs.Commons as Commons
import "PlainText.js" as PlainText

// Compact, accessible runner/readiness state. Status words stay in the
// tooltip; the persistent agent row only shows this icon.
Item {
  id: root
  objectName: "buzzAgentStatusIcon"
  property string status: "unknown"
  property string label: "Status unknown"
  property real size: Style.font.body
  readonly property string glyph: ({
    ready: "✓",
    starting: "◌",
    stopped: "▶",
    unenrolled: "+",
    attention: "!",
    disconnected: "×",
    unknown: "?"
  })[status] || "?"
  readonly property color tone: ({
    ready: "#3fb950",
    starting: "#d29922",
    stopped: Commons.Color.muted,
    unenrolled: Commons.Color.accent,
    attention: Commons.Color.urgent,
    disconnected: Commons.Color.urgent,
    unknown: Commons.Color.muted
  })[status] || Commons.Color.muted

  implicitWidth: size
  implicitHeight: size
  width: size
  height: size
  Accessible.name: root.label

  Rectangle {
    anchors.fill: parent
    radius: width / 2
    color: Util.alpha(root.tone, 0.16)
    border.color: Util.alpha(root.tone, 0.68)
    border.width: Math.max(1, Style.space(1))
  }
  Text {
    anchors.centerIn: parent
    text: root.glyph
    color: root.tone
    font.family: Style.font.family
    font.pixelSize: Math.max(9, root.size * 0.7)
    font.bold: true
  }
  Controls.ToolTip.visible: hover.containsMouse
  Controls.ToolTip.text: PlainText.tip(root.label)
  MouseArea {
    id: hover
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.NoButton
  }
}
