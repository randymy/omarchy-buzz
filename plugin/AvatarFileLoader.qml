import QtQuick
import QtQuick.Layouts
import qs.Ui as Ui
import qs.Commons
import qs.Commons as Commons
import Quickshell.Io
import "AnsiArt.js" as AnsiArt

// Loads avatar art from a local .ans or .txt file the user names by absolute
// path, typed or chosen with Browse… (the desktop's file chooser). The file is
// opened once and read through a bounded helper process, then sanitized: only
// the sanitized text is handed on, never the path. Every failure is closed: no art
// changes. Nothing is sent anywhere.
ColumnLayout {
  id: root
  // The shared service, for the chooser (may be null in tests).
  property var service: null
  property string fieldName: "buzzAvatarPath"
  property bool showClear: false
  property bool canClear: false
  // idle, reading, loaded or failed.
  property string status: "idle"
  property string problem: ""
  property int generation: 0
  property string pendingPath: ""
  readonly property int maxBytes: 262144
  readonly property alias field: pathField
  signal artLoaded(string art)
  signal clearRequested()
  spacing: Style.space(4)

  // "" when the path may be read; otherwise the reason it is refused.
  function pathProblem(path) {
    if (typeof path !== "string" || path === "") return "Enter the file's full path."
    if (!path.startsWith("/") || path.length > 4096 || /[\u0000-\u001f\u007f]/.test(path))
      return "Use an absolute path, starting with /."
    if (path.split("/").some(function(part) { return part === ".." })) return "Paths with .. are not accepted."
    if (!/\.(ans|txt)$/i.test(path)) return "Choose a .ans or .txt file."
    return ""
  }
  function fail(message) {
    status = "failed"
    problem = message
    pendingPath = ""
    return false
  }
  function load(path) {
    generation++
    var refusal = pathProblem(path)
    if (refusal !== "") return fail(refusal)
    pendingPath = path
    status = "reading"
    problem = ""
    reader.running = false
    readerOutput.expected = generation
    reader.command = ["python3", "-c",
      "import os,stat,sys; fd=os.open(sys.argv[1],os.O_RDONLY); info=os.fstat(fd); limit=int(sys.argv[2]); sys.exit(2) if not stat.S_ISREG(info.st_mode) else None; sys.exit(3) if info.st_size > limit else None; data=os.read(fd,limit+1); sys.exit(3) if len(data) > limit else sys.stdout.buffer.write(data)",
      path, String(maxBytes)]
    reader.running = true
    return true
  }
  function finish(expected, text, bytes) {
    if (expected !== generation || status !== "reading") return
    if (bytes > maxBytes) { fail("The file is larger than 256 KiB."); return }
    var art = AnsiArt.sanitize(text)
    if (art === "") { fail("The file holds no art."); return }
    status = "loaded"
    problem = ""
    pendingPath = ""
    artLoaded(art)
  }

  Process {
    id: reader
    stdout: StdioCollector { id: readerOutput; property int expected: 0 }
    stderr: SplitParser { onRead: function(line) {} }
    onExited: function(exitCode) {
      if (readerOutput.expected !== root.generation || root.status !== "reading") return
      if (exitCode === 2) { root.fail("That path is not a regular file."); return }
      if (exitCode === 3) { root.fail("The file is larger than 256 KiB."); return }
      if (exitCode !== 0) { root.fail("The file could not be read."); return }
      var bytes = readerOutput.data
      if (!bytes || typeof bytes.byteLength !== "number") { root.fail("The file could not be read."); return }
      root.finish(readerOutput.expected, readerOutput.text, bytes.byteLength)
    }
  }

  Ui.TextField {
    id: pathField
    objectName: root.fieldName
    Layout.fillWidth: true
    verticalPadding: Style.space(3)
    font.pixelSize: Style.font.caption
    maximumLength: 4096
    placeholderText: "/home/you/avatar.ans"
    onAccepted: root.load(text)
  }
  RowLayout {
    Layout.fillWidth: true
    spacing: Style.space(4)
    Ui.Button {
      objectName: root.fieldName + "Apply"
      text: root.status === "reading" ? "Reading…" : "Apply"
      tooltipText: ".ans or .txt, at most 256 KiB; the art is kept, not the path"
      fontSize: Style.font.caption
      focusable: true
      enabled: root.status !== "reading"
      onClicked: root.load(pathField.text)
    }
    // The desktop's file chooser fills the field and applies, as Apply does.
    BuzzFileChooser {
      id: chooser
      service: root.service
      title: "Choose avatar art"
      tooltipText: "Choose a .ans or .txt file"
      nameFilters: ["ANSI or text art (*.ans *.txt)"]
      enabled: root.status !== "reading"
      onChosen: function(path) {
        pathField.text = path
        root.load(path)
      }
      onRefused: function(reason) { root.fail(reason) }
    }
    Ui.Button {
      objectName: root.fieldName + "Clear"
      visible: root.showClear
      text: "Clear"
      tooltipText: "Remove this avatar art"
      fontSize: Style.font.caption
      focusable: true
      enabled: root.canClear
      opacity: enabled ? 1 : 0.5
      onClicked: { root.status = "idle"; root.problem = ""; root.clearRequested() }
    }
  }
  Text {
    objectName: root.fieldName + "Status"
    visible: text !== ""
    Layout.fillWidth: true
    text: root.problem !== "" ? root.problem : root.status === "loaded" ? "Loaded" : ""
    textFormat: Text.PlainText
    wrapMode: Text.WordWrap
    color: Commons.Color.foreground
    opacity: 0.7
    font.family: Style.font.family
    font.pixelSize: Style.font.caption
  }
}
