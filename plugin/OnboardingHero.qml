import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons

// A compact, Buzz Desktop-inspired introduction for setup and no-room states.
// It is presentation-only: the existing service controls remain responsible
// for identity, community and runner operations.
Rectangle {
  id: root
  property string title: ""
  property string subtitle: ""
  property string stepLabel: ""
  property int progress: 0
  property int total: 3
  property bool prominent: false

  Layout.fillWidth: true
  implicitHeight: body.implicitHeight + (root.prominent ? Style.space(8) : Style.space(28))
  radius: root.prominent ? 0 : Style.cornerRadius * 1.5
  color: root.prominent ? "transparent" : Util.alpha(Commons.Color.accent, 0.12)
  border.color: root.prominent ? "transparent" : Util.alpha(Commons.Color.accent, 0.32)
  border.width: root.prominent ? 0 : Math.max(1, Style.space(1))

  ColumnLayout {
    id: body
    anchors.fill: parent
    anchors.margins: root.prominent ? 0 : Style.space(14)
    spacing: root.prominent ? Style.space(4) : Style.space(8)

    RowLayout {
      Layout.fillWidth: true
      spacing: Style.space(8)
      visible: !root.prominent

      Rectangle {
        Layout.preferredWidth: Style.space(12)
        Layout.preferredHeight: Style.space(12)
        radius: width / 2
        color: Commons.Color.accent
        Text {
          anchors.centerIn: parent
          text: "B"
          color: Commons.Color.background
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
          font.bold: true
        }
      }

      Text {
        Layout.fillWidth: true
        text: root.title
        textFormat: Text.PlainText
        color: Commons.Color.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.body * 1.35
        font.bold: true
      }

      Text {
        visible: root.stepLabel !== ""
        text: root.stepLabel
        textFormat: Text.PlainText
        color: Commons.Color.foreground
        opacity: 0.65
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }
    }

    Text {
      Layout.fillWidth: true
      visible: root.subtitle !== ""
      text: root.subtitle
      textFormat: Text.PlainText
      wrapMode: Text.WordWrap
      color: Commons.Color.foreground
      opacity: 0.82
      font.family: Style.font.family
      font.pixelSize: Style.font.body
      horizontalAlignment: root.prominent ? Text.AlignHCenter : Text.AlignLeft
    }

    Text {
      Layout.fillWidth: true
      visible: root.prominent
      text: root.title
      textFormat: Text.PlainText
      horizontalAlignment: Text.AlignHCenter
      color: Commons.Color.foreground
      font.family: Style.font.family
      font.pixelSize: Style.font.body * 1.7
      font.bold: true
    }

    Row {
      Layout.fillWidth: true
      visible: root.stepLabel !== ""
      spacing: Style.space(4)
      Repeater {
        model: Math.max(0, root.total)
        Rectangle {
          required property int index
          width: (parent.width - Math.max(0, root.total - 1) * Style.space(4)) / Math.max(1, root.total)
          height: Style.space(3)
          radius: height / 2
          color: index < root.progress ? Commons.Color.accent : Util.alpha(Commons.Color.foreground, 0.18)
        }
      }
    }
  }
}
