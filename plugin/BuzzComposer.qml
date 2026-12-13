import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import qs.Ui as Ui
import qs.Commons
import qs.Commons as Commons
import "PlainText.js" as PlainText

// Composer for one destination: the room (empty rootId) or the open thread.
ColumnLayout {
  id: root
  property var service: null
  property string rootId: ""
  property string fieldName: "buzzComposer"
  property string placeholder: ""
  property bool showDelivery: false
  property bool pickerExpanded: false
  property int mentionIndex: 0
  property bool mentionDismissed: false
  // The 📎 control reveals a field for a file's full path, with Browse… for the
  // desktop's file chooser; the helper checks the path either way.
  property bool attachOpen: false
  property var attachPickerScope: null
  readonly property var pending: service && service.attachmentsSupported ? service.pendingFor(rootId) : []
  readonly property string uploadNote: service && service.attachmentsSupported ? service.uploadLabelFor(rootId) : ""
  function attach(path, exactPath) {
    if (!service || !service.composeScope(rootId)) return false
    var value = path === undefined ? attachPath.text : path
    if (!service.uploadAttachment(value, rootId, exactPath === true)) return false
    attachPath.text = ""
    return true
  }
  function currentPickerScope() {
    return service ? {relay: service.relay, identity: service.identity, generation: service.generation,
      instanceId: service.instanceId, roomId: service.selectedRoomId, rootId: rootId} : null
  }
  function pickerScopeMatches(scope) {
    var now = currentPickerScope()
    return !!scope && !!now && ["relay", "identity", "generation", "instanceId", "roomId", "rootId"].every(function(key) {
      return scope[key] === now[key]
    })
  }
  readonly property alias field: area
  readonly property bool active: !!service && service.replyRootId === rootId
  readonly property string stored: service ? service.drafts[service.selectedRoomId + (rootId ? ":" + rootId : "")] || "" : ""
  readonly property bool usable: !!service && (rootId === "" || service.canReplyTo(rootId))
  readonly property var mentionQuery: {
    if (!service || !active || !area.visible || area.readOnly || service.recipientsState !== "snapshot"
        || service.recipientsRoomId !== service.selectedRoomId || service.recipientPickerLocked) return null
    var before = area.text.slice(0, area.cursorPosition)
    var match = /(^|[\s([{,;:])@([^\s@]*)$/.exec(before)
    if (!match) return null
    return {start: before.length - match[2].length - 1, end: before.length, prefix: match[2].toLocaleLowerCase()}
  }
  readonly property var mentionMatches: {
    if (!mentionQuery || !service) return []
    var prefix = mentionQuery.prefix
    return service.recipientEntries.filter(function(entry) {
      if (!entry.name || !entry.name.trim()) return false
      return (entry.name || "").toLocaleLowerCase().indexOf(prefix) === 0
        || entry.key.toLowerCase().indexOf(prefix) === 0
    }).slice(0, 8)
  }
  readonly property bool mentionOpen: !mentionDismissed && mentionMatches.length > 0
  signal escaped()
  onMentionMatchesChanged: mentionIndex = 0
  onStoredChanged: if (area.text !== stored) area.text = stored
  function chooseMention(index) {
    if (!mentionOpen || !mentionQuery || index < 0 || index >= mentionMatches.length || !service) return false
    var query = mentionQuery
    var nextCursor = service.insertMention(mentionMatches[index].key, query.start, query.end)
    if (nextCursor < 0) return false
    if (area.text !== stored) area.text = stored
    area.cursorPosition = nextCursor
    area.forceActiveFocus()
    return true
  }
  function submit() { return !!service && service.canSendFor(rootId) && service.submitFor(rootId) }
  spacing: Style.space(4)

  RowLayout {
    Layout.fillWidth: true
    visible: root.showDelivery && !!root.service && root.service.deliveryState !== "idle"
    spacing: Style.space(8)
    Text {
      Layout.fillWidth: true
      text: root.service ? root.service.deliveryLabel : ""
      textFormat: Text.PlainText
      wrapMode: Text.WordWrap
      color: Commons.Color.foreground
      opacity: root.service && root.service.deliveryState === "acknowledged" ? 0.6 : 1
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
    }
    Ui.Button {
      text: !root.service ? "" : root.service.deliveryState === "unknown"
        ? "Discard uncertain draft" + (root.service.deliveryScopeMismatch ? " from " + root.service.submissionScopeLabel : "")
        : "Start new submission" + (root.service.deliveryScopeMismatch ? " for " + root.service.submissionScopeLabel : "")
      fontSize: Style.font.caption
      focusable: true
      visible: !!root.service && (root.service.deliveryState === "unknown" || root.service.deliveryState === "rejected" || root.service.deliveryCategory === "send_request_reused")
      onClicked: if (root.service) root.service.newDraft(root.service.deliveryState === "rejected" || root.service.deliveryCategory === "send_request_reused")
    }
  }
  Controls.ScrollView {
    visible: root.pickerExpanded && root.active
    Layout.fillWidth: true
    Layout.preferredHeight: Math.min(Style.space(96), people.implicitHeight)
    clip: true
    contentWidth: availableWidth
    Column {
      id: people
      width: parent.width
      Text {
        width: parent.width
        text: (root.service ? root.service.recipientsLabel : "") + " · names are self-asserted"
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: Commons.Color.foreground
        opacity: 0.7
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }
      Repeater {
        model: root.service && root.pickerExpanded ? root.service.recipientEntries : []
        delegate: Controls.CheckBox {
          required property var modelData
          width: people.width
          text: (modelData.name || "Unnamed") + (modelData.status ? " " + root.service.statusEmojiText(modelData.status) : "")
            + " · " + modelData.key.slice(0, 12) + "…" + modelData.key.slice(-8) + " · " + root.service.participantLabel(modelData.key)
          hoverEnabled: true
          Controls.ToolTip.visible: hovered
          Controls.ToolTip.text: PlainText.tip(modelData.key + (modelData.status && modelData.status.text ? " · " + modelData.status.text : ""))
          contentItem: Row {
            leftPadding: parent.indicator ? parent.indicator.width + Style.space(6) : 0
            spacing: Style.space(4)
            // The member's verified presence (`presence`), when known.
            PresenceDot {
              id: pickerPresence
              objectName: "buzzRecipientPresence"
              anchors.verticalCenter: parent.verticalCenter
              service: root.service
              presence: root.service ? root.service.presenceOf(modelData.key) : ""
            }
            Text {
              width: parent.width - parent.leftPadding - (pickerPresence.visible ? pickerPresence.width + parent.spacing : 0)
              text: parent.parent.text
              textFormat: Text.PlainText
              color: Commons.Color.foreground
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              elide: Text.ElideRight
            }
          }
          checked: root.service && root.service.selectedRecipients.indexOf(modelData.key) !== -1
          enabled: root.service && !root.service.recipientPickerLocked && root.service.recipientsState === "snapshot"
          onClicked: root.service.toggleRecipient(modelData.key)
        }
      }
    }
  }
  Repeater {
    model: root.service && root.active ? root.service.unavailableRecipients : []
    delegate: RowLayout {
      required property string modelData
      Layout.fillWidth: true
      Text {
        Layout.fillWidth: true
        text: "Mentioned " + modelData.slice(0, 12) + "…" + modelData.slice(-8) + " is not in the current member list"
        textFormat: Text.PlainText
        wrapMode: Text.WordWrap
        color: Commons.Color.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }
      Ui.Button {
        text: "Remove"
        fontSize: Style.font.caption
        focusable: true
        enabled: root.service && !root.service.recipientPickerLocked
        onClicked: root.service.toggleRecipient(modelData)
      }
    }
  }
  // Uploaded files waiting to go out with this draft.
  Repeater {
    model: root.pending
    delegate: RowLayout {
      required property var modelData
      objectName: "buzzPendingAttachment"
      Layout.fillWidth: true
      spacing: Style.space(6)
      Text {
        text: modelData.kind === "image" ? "🖼" : modelData.kind === "video" ? "🎞" : "📄"
        textFormat: Text.PlainText
        color: Commons.Color.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }
      Text {
        objectName: "buzzPendingName"
        Layout.fillWidth: true
        text: modelData.name + " · " + root.service.formatSize(modelData.size)
        textFormat: Text.PlainText
        elide: Text.ElideMiddle
        color: Commons.Color.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }
      Ui.Button {
        objectName: "buzzPendingRemove"
        text: "×"
        tooltipText: "Remove this file from the message"
        fontSize: Style.font.caption
        horizontalPadding: Style.space(6)
        verticalPadding: Style.space(1)
        focusable: true
        enabled: root.service.deliveryState !== "sending"
        onClicked: root.service.removePendingAttachment(modelData.hash)
      }
    }
  }
  RowLayout {
    objectName: root.fieldName + "AttachRow"
    Layout.fillWidth: true
    visible: root.attachOpen && root.usable
    spacing: Style.space(6)
    Controls.TextField {
      id: attachPath
      objectName: root.fieldName + "AttachPath"
      Layout.fillWidth: true
      placeholderText: "Full path of a file, or Browse…"
      placeholderTextColor: Util.alpha(Commons.Color.foreground, 0.5)
      color: Commons.Color.foreground
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
      maximumLength: 4096
      background: Rectangle {
        color: Commons.Color.popups.background
        border.color: attachPath.activeFocus ? Commons.Color.popups.border : Util.alpha(Commons.Color.foreground, 0.25)
        radius: Style.cornerRadius
      }
      onAccepted: root.attach()
      onTextChanged: attachChooser.problem = ""
      Keys.onEscapePressed: function(event) { root.attachOpen = false; area.forceActiveFocus(); event.accepted = true }
    }
    Ui.Button {
      objectName: root.fieldName + "Attach"
      text: "Attach"
      tooltipText: "Upload this file to the relay; it is sent with the message"
      fontSize: Style.font.caption
      bordered: true
      focusable: true
      // Never disabled under the pointer (its tooltip would stay up): the
      // service refuses an empty path, a fifth file or a second upload.
      enabled: !!root.service && root.service.attachmentsAvailable
      opacity: attachPath.text.trim() !== "" && !root.service.uploadingFor(root.rootId) && root.pending.length < 4 ? 1 : 0.5
      onClicked: root.attach()
    }
    // The desktop's file chooser fills the field and attaches, as Attach does.
    BuzzFileChooser {
      id: attachChooser
      service: root.service
      title: "Attach a file"
      tooltipText: "Choose a file to attach"
      nameFilters: ["All files (*)", "Images (*.png *.jpg *.jpeg *.gif *.webp)"]
      enabled: !!root.service && root.service.attachmentsAvailable
      onChosen: function(path) {
        var scope = root.attachPickerScope
        root.attachPickerScope = null
        if (!root.pickerScopeMatches(scope)) {
          attachChooser.problem = "The room or connection changed while the chooser was open. Choose the file again."
          return
        }
        attachPath.text = path
        root.attach(path, true)
      }
      onOpened: root.attachPickerScope = root.currentPickerScope()
      onCanceled: root.attachPickerScope = null
      onRefused: root.attachPickerScope = null
    }
  }
  Text {
    objectName: root.fieldName + "BrowseProblem"
    Layout.fillWidth: true
    visible: root.attachOpen && root.usable && attachChooser.problem !== ""
    text: attachChooser.problem
    textFormat: Text.PlainText
    wrapMode: Text.WordWrap
    color: Commons.Color.foreground
    opacity: 0.7
    font.family: Style.font.family
    font.pixelSize: Style.font.caption
  }
  Text {
    objectName: root.fieldName + "UploadStatus"
    Layout.fillWidth: true
    visible: root.uploadNote !== ""
    text: root.uploadNote
    textFormat: Text.PlainText
    wrapMode: Text.WordWrap
    color: Commons.Color.foreground
    opacity: 0.7
    font.family: Style.font.family
    font.pixelSize: Style.font.caption
  }
  Text {
    objectName: root.fieldName + "Notifies"
    Layout.fillWidth: true
    visible: root.active && !!root.service && root.service.outgoingMentions.length > 0
    text: root.service ? "Notifies: " + root.service.outgoingMentionNames : ""
    textFormat: Text.PlainText
    wrapMode: Text.WordWrap
    color: Commons.Color.foreground
    opacity: 0.7
    font.family: Style.font.family
    font.pixelSize: Style.font.caption
  }
  ColumnLayout {
    objectName: "buzzMentionSuggestions"
    Layout.fillWidth: true
    visible: root.mentionOpen
    spacing: Style.space(2)
    Repeater {
      model: root.mentionOpen ? root.mentionMatches : []
      delegate: Ui.Button {
        required property var modelData
        required property int index
        Layout.fillWidth: true
        objectName: "buzzMentionOption"
        text: "@" + (modelData.name || "Unnamed") + " · " + modelData.key.slice(0, 12) + "…" + modelData.key.slice(-8)
          + " · " + (root.service ? root.service.participantLabel(modelData.key) : "")
        tooltipText: modelData.key
        fontSize: Style.font.caption
        verticalPadding: Style.space(3)
        leftAlign: true
        focusable: false
        selected: root.mentionIndex === index
        onClicked: root.chooseMention(index)
      }
    }
  }
  RowLayout {
    Layout.fillWidth: true
    spacing: Style.space(6)
    Controls.ScrollView {
      Layout.fillWidth: true
      Layout.preferredHeight: Math.max(Style.space(36), Math.min(Style.space(132), area.implicitHeight))
      contentWidth: availableWidth
      clip: true
      Controls.TextArea {
        id: area
        objectName: root.fieldName
        placeholderText: root.usable ? root.placeholder : "Replies are not available yet"
        placeholderTextColor: Util.alpha(Commons.Color.foreground, 0.5)
        textFormat: TextEdit.PlainText
        wrapMode: TextEdit.Wrap
        text: root.stored
        readOnly: !root.service || !root.usable || root.service.recipientPickerLocked
        color: Commons.Color.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        background: Rectangle {
          color: Commons.Color.popups.background
          border.color: area.activeFocus ? Commons.Color.popups.border : Util.alpha(Commons.Color.foreground, 0.25)
          radius: Style.cornerRadius
        }
        onTextChanged: {
          if (text.length > 4096) text = text.slice(0, 4096)
          if (root.service && text !== root.stored && !root.service.updateDraftFor(root.rootId, text)) text = root.stored
          root.mentionDismissed = false
        }
        onCursorPositionChanged: root.mentionDismissed = false
        Keys.onPressed: function(event) {
          var enter = event.key === Qt.Key_Return || event.key === Qt.Key_Enter
          if (root.mentionOpen) {
            if (event.key === Qt.Key_Down) {
              root.mentionIndex = (root.mentionIndex + 1) % root.mentionMatches.length
              event.accepted = true
            } else if (event.key === Qt.Key_Up) {
              root.mentionIndex = (root.mentionIndex + root.mentionMatches.length - 1) % root.mentionMatches.length
              event.accepted = true
            } else if (event.key === Qt.Key_Tab || enter) {
              event.accepted = root.chooseMention(root.mentionIndex)
            } else if (event.key === Qt.Key_Escape) {
              root.mentionDismissed = true
              event.accepted = true
            }
          } else if (enter && !(event.modifiers & Qt.ShiftModifier)) {
            // Enter sends; Shift+Enter keeps its default and adds a line.
            root.submit()
            event.accepted = true
          } else if (event.key === Qt.Key_Escape && root.rootId !== "") {
            root.escaped()
            event.accepted = true
          }
        }
      }
    }
    Ui.Button {
      Layout.alignment: Qt.AlignBottom
      text: "@" + (root.active && root.service && root.service.selectedRecipients.length ? " " + root.service.selectedRecipients.length : "")
      tooltipText: "Choose who this message notifies. Typing @ in the message does the same."
      focusable: true
      selected: root.pickerExpanded && root.active
      visible: !!root.service && root.usable && (root.service.recipientsSupported || root.service.selectedRecipients.length > 0)
      onClicked: {
        if (!root.service.composeScope(root.rootId)) return
        root.pickerExpanded = !root.pickerExpanded
      }
    }
    Ui.Button {
      objectName: root.fieldName + "AttachToggle"
      Layout.alignment: Qt.AlignBottom
      text: "📎" + (root.pending.length ? " " + root.pending.length : "")
      tooltipText: "Attach a file by its full path or with Browse… (up to four per message)"
      focusable: true
      selected: root.attachOpen
      visible: !!root.service && root.usable && root.service.attachmentsSupported
      onClicked: {
        if (!root.service.composeScope(root.rootId)) return
        root.attachOpen = !root.attachOpen
        if (root.attachOpen) attachPath.forceActiveFocus()
      }
    }
    Ui.Button {
      objectName: root.fieldName + "Send"
      Layout.alignment: Qt.AlignBottom
      text: "Send"
      tooltipText: "Enter sends · Shift+Enter adds a line · 4096 bytes maximum"
      bordered: true
      focusable: true
      enabled: !!root.service && root.service.canSendFor(root.rootId)
      opacity: enabled ? 1 : 0.5
      onClicked: root.submit()
    }
  }
  Text {
    visible: !!root.service && root.service.utf8Size(area.text) > 3600
    text: root.service ? root.service.utf8Size(area.text) + " of 4096 bytes" : ""
    textFormat: Text.PlainText
    color: Commons.Color.foreground
    opacity: 0.7
    font.family: Style.font.family
    font.pixelSize: Style.font.caption
  }
}
