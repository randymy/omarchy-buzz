import QtQuick
import QtQuick.Controls as Controls
import qs.Commons
import qs.Commons as Commons
import "Identicon.js" as Identicon
import "PlainText.js" as PlainText

// A quiet graphical identity mark for primary agent surfaces. It deliberately
// does not render pasted ASCII/ANSI art; that data remains available in the
// editor for migration and local preservation.
Item {
  id: root
  objectName: "buzzGraphicalIdentity"
  property string key: ""
  property string name: ""
  property real size: Style.font.body * 1.65
  readonly property string ink: Identicon.color(key) || Commons.Color.foreground

  implicitWidth: size
  implicitHeight: size
  width: size
  height: size
  Accessible.name: name !== "" ? name + " avatar" : "Avatar"

  Rectangle {
    anchors.fill: parent
    radius: width / 2
    color: Util.alpha(root.ink, 0.14)
    border.color: Util.alpha(root.ink, 0.72)
    border.width: Math.max(1, Style.space(1))
  }

  Canvas {
    id: motif
    anchors.fill: parent
    anchors.margins: Math.max(2, Style.space(3))
    onPaint: {
      var ctx = getContext("2d")
      ctx.reset()
      var hex = Identicon.digits(root.key) || "0000000000000000"
      var cell = Math.min(width / 3, height / 3)
      var inset = cell * 0.18
      ctx.fillStyle = root.ink
      ctx.globalAlpha = 0.92
      for (var row = 0; row < 3; row++) {
        for (var col = 0; col < 3; col++) {
          var index = row * 3 + (col < 2 ? col : 1 - col)
          var nibble = parseInt(hex[index % hex.length], 16)
          if (((nibble + row + col) % 3) === 0) continue
          var x = col * cell + inset
          var y = row * cell + inset
          var w = cell - inset * 2
          ctx.fillRect(x, y, w, w)
        }
      }
    }
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
  }

  Controls.ToolTip.visible: hover.containsMouse
  Controls.ToolTip.text: PlainText.tip(root.name !== "" ? root.name : "Avatar")
  MouseArea {
    id: hover
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.NoButton
  }
}
