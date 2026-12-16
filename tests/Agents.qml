// Synthetic stdio helper, agent service and status frames only; no relay, keys or units.
import QtQuick
import Quickshell
import Quickshell.Io
import "plugin" as Buzz
import "plugin/Identicon.js" as Identicon
import "plugin/AnsiArt.js" as AnsiArt

ShellRoot {
  id: test
  property int stage: -1
  // Membership-changing agent requests make the main service read the room's members again.
  property int sequenceBeforeSave: 0
  property int ticks: 0
  readonly property string roomA: "11111111-1111-4111-8111-111111111111"
  readonly property string roomB: "22222222-2222-4222-8222-222222222222"
  readonly property string agentId: "33333333-3333-4333-8333-333333333333"
  readonly property string createdId: "55555555-5555-4555-9555-555555555555"
  readonly property string remoteId: "66666666-6666-4666-8666-666666666666"
  Buzz.Service {
    id: service
    autoConnect: false
    helperExecutable: Quickshell.env("BUZZ_TEST_HELPER")
  }
  // Frames fed directly: validation and a service without `agent_manager`.
  Buzz.Service { id: offline; autoConnect: false }
  FloatingWindow {
    visible: true
    implicitWidth: 1000
    implicitHeight: 640
    Buzz.PanelContent { id: view; anchors.fill: parent; service: service }
  }
  FloatingWindow {
    visible: true
    implicitWidth: 1000
    implicitHeight: 400
    Buzz.PanelContent { id: offlineView; anchors.fill: parent; service: offline }
  }
  FileView { id: record; path: Quickshell.env("BUZZ_SEND_RECORD"); blockLoading: true }
  FileView { id: avatarsFile; path: Quickshell.env("XDG_STATE_HOME") + "/omarchy-buzz/avatars.json"; blockLoading: true; blockWrites: true; printErrors: false }
  readonly property string pastedArt: "+----------+\n|  fixture |\n+----------+\n4\n5\n6"
  // A fresh service object reads the avatar file on creation; nothing connects.
  function freshArt(id) {
    var fresh = Qt.createQmlObject('import "plugin" as Buzz\nBuzz.Service { autoConnect: false }', test, "freshService")
    var art = fresh.agents.avatarArtFor(id)
    fresh.destroy()
    return art
  }
  // A new reader each time: the file on disk, not a cached copy.
  function readStore() {
    var reader = Qt.createQmlObject('import Quickshell.Io\nFileView { blockLoading: true; printErrors: false }', test, "storeReader")
    reader.path = avatarsFile.path
    var text = reader.text()
    reader.destroy()
    return text
  }
  function avatarCases() {
    var editor = findNamed(view, "buzzAgentEditor", [])[0]
    var field = one(view, "buzzAgentAvatarArt")
    var header = shown(editor, "buzzAgentIdentityMark")
    var rowIdentity = shown(view, "buzzAgentIdentityMark").filter(function(item) { return item.name === "Fixture agent" && item !== header[0] })
    if (header.length !== 1 || header[0].key !== "b".repeat(64)
        || rowIdentity.length !== 1 || rowIdentity[0].key !== "b".repeat(64))
      throw new Error("Enrolled agent graphical identities are not keyed by its public key")
    if (field.text !== "" || editor.artPreview.usesArt || editor.artPreview.text !== Identicon.glyph("b".repeat(64)))
      throw new Error("Editor without art does not preview the identicon")
    // Pasting is held to 6 x 12 without control characters, on the field itself.
    field.text = "+----------+XYZ\n|  fixture\u0007 |\n+----------+\n4\n5\n6\n7\n8"
    if (field.text !== pastedArt || editor.draftArt !== pastedArt || editor.artPreview.text !== pastedArt)
      throw new Error("Pasted art not clipped or previewed: " + JSON.stringify(field.text))
    if (!one(view, "buzzAgentSave").enabled) throw new Error("Art change cannot be saved")
    var before = requests().length
    one(view, "buzzAgentSave").clicked()
    if (requests().length !== before || agents().requestState !== "idle")
      throw new Error("Saving art alone sent an agent service request")
    if (service.agents.avatarArtFor(agentId) !== pastedArt || header[0].key !== "b".repeat(64)
        || rowIdentity[0].key !== "b".repeat(64) || service.agents.avatarArtForKey("b".repeat(64)) !== pastedArt
        || one(view, "buzzAgentSave").enabled)
      throw new Error("Saved art did not remain local while the primary identities stayed graphical")
    avatarsFile.reload()
    var stored = JSON.parse(avatarsFile.text())
    if (Object.keys(stored).sort().join(",") !== "avatars,version" || stored.version !== 1
        || JSON.stringify(stored.avatars) !== JSON.stringify({"33333333-3333-4333-8333-333333333333": pastedArt}))
      throw new Error("Avatar file holds unexpected data: " + avatarsFile.text())
    if (freshArt(agentId) !== pastedArt) throw new Error("Art not restored by a fresh service object")
    // Colored art from a file (reading the file is covered by --ansi-art): previewed
    // and saved locally; the primary header/list identities remain graphical.
    one(view, "buzzAgentAvatarLoad").clicked()
    var loader = one(view, "buzzAgentAvatarPath").parent
    var colored = AnsiArt.sanitize("\x1b[38;2;200;40;40m@@\n\x1b[38;5;33m##")
    loader.artLoaded(colored)
    if (editor.draftArt !== colored || shown(view, "buzzAgentAvatarArt").length || !editor.artPreview.usesColor
        || !one(view, "buzzAgentSave").enabled)
      throw new Error("Loaded colored art not previewed as a draft")
    one(view, "buzzAgentSave").clicked()
    if (service.agents.avatarArtFor(agentId) !== colored || header[0].key !== "b".repeat(64)
        || rowIdentity[0].key !== "b".repeat(64) || freshArt(agentId) !== colored)
      throw new Error("Colored agent art not saved/restored or primary identity changed")
    if (service.agents.avatarBrightnessFor(agentId) !== 1.5 || editor.draftBrightness !== 1.5 || editor.artPreview.brightness !== 1.5)
      throw new Error("Colored agent art did not start at brightness 1.5")
    // Brightness is a draft: the preview follows at once, Save keeps it.
    var beforeThumb = JSON.stringify(editor.artPreview.thumbnail)
    one(view, "buzzAgentAvatarBrightnessUp").clicked()
    if (editor.draftBrightness !== 1.75 || editor.artPreview.brightness !== 1.75 || JSON.stringify(editor.artPreview.thumbnail) === beforeThumb
        || service.agents.avatarBrightnessFor(agentId) !== 1.5 || !one(view, "buzzAgentSave").enabled)
      throw new Error("Brightness change not previewed as a draft")
    one(view, "buzzAgentSave").clicked()
    if (service.agents.avatarBrightnessFor(agentId) !== 1.75
        || JSON.stringify(JSON.parse(readStore()).avatars[agentId]) !== JSON.stringify({art: colored, brightness: 1.75}))
      throw new Error("Agent brightness not saved")
    one(view, "buzzAgentAvatarPathClear").clicked()
    if (editor.draftArt !== "" || one(view, "buzzAgentAvatarArt").text !== "") throw new Error("Clear did not return to typed art")
    one(view, "buzzAgentAvatarArt").text = pastedArt
    one(view, "buzzAgentSave").clicked()
    one(view, "buzzAgentAvatarLoad").clicked()
    if (service.agents.avatarArtFor(agentId) !== pastedArt || shown(view, "buzzAgentAvatarPath").length)
      throw new Error("Typed art not restored after colored art")
    // Damaged or out-of-contract files fail closed.
    var damaged = ["{broken", JSON.stringify({version: 2, avatars: {}}),
      JSON.stringify({version: 1, avatars: {"33333333-3333-4333-8333-333333333333": "bell\u0007"}}),
      JSON.stringify({version: 1, avatars: {"not-an-id": "x"}}),
      JSON.stringify({version: 1, avatars: {"33333333-3333-4333-8333-333333333333": "1\n2\n3\n4\n5\n6\n7"}}),
      JSON.stringify({version: 1, avatars: {"33333333-3333-4333-8333-333333333333": "x"}, extra: true})]
    damaged.forEach(function(text, index) {
      avatarsFile.setText(text)
      if (freshArt(agentId) !== "") throw new Error("Damaged avatar file " + index + " was trusted")
    })
    avatarsFile.setText(JSON.stringify({version: 1, avatars: stored.avatars}) + "\n")
  }
  function agents() { return service.agents }
  function findNamed(item, name, found) {
    if (item.objectName === name) found.push(item)
    for (var i = 0; i < item.children.length; i++) findNamed(item.children[i], name, found)
    return found
  }
  function shown(item, name) {
    return findNamed(item, name, []).filter(function(entry) {
      for (var node = entry; node; node = node.parent) if (!node.visible) return false
      return true
    })
  }
  function one(item, name) {
    var found = shown(item, name)
    if (found.length !== 1) throw new Error("Expected one visible " + name + ", found " + found.length)
    return found[0]
  }
  function requests() {
    record.reload()
    return JSON.parse(record.text()).requests
  }
  function persona(overrides) {
    var value = {id: agentId, name: "Fixture agent", description: "", instructions: "", harness: "codex", model: "",
      acpCommand: "buzz-acp", rooms: [roomA], respondTo: "owner-only", workspace: "/home/fixture/w", identity: "b".repeat(64),
      enrolled: true, unit: "inactive", startAtLogin: false, answersDms: false, published: true, lastError: null,
      relay: "wss://fixture.example/", community: "Fixture"}
    value = Object.assign(value, overrides || {})
    // The first instance repeats the top level unless the case gives its own.
    if (!value.hasOwnProperty("instances"))
      value.instances = [instanceOf(value)].concat(value.more || [])
    delete value.more
    return value
  }
  function instanceOf(value, overrides) {
    return Object.assign({relay: value.relay, community: value.community, rooms: value.rooms, unit: "omarchy-buzz-agent-" + value.id + ".service",
      startAtLogin: value.startAtLogin, published: value.published, lastError: value.lastError, state: value.unit}, overrides || {})
  }
  // A further community's instance of the default persona.
  function moreInstance(overrides) {
    return Object.assign({relay: "wss://elsewhere.example/", community: "Elsewhere", rooms: [roomB],
      unit: "omarchy-buzz-agent-" + agentId + "-0123456789ab.service", startAtLogin: false, published: true, lastError: null,
      state: "inactive"}, overrides || {})
  }
  function agentFrame(type, capabilities, status) {
    return JSON.stringify({version: 1, type: type, id: null, instanceId: "offline-agents", capabilities: capabilities, status: status})
  }
  readonly property var idleProbe: ({agentId: null, state: "idle", model: "", detail: null})
  function validStatus(agents, pending, probe) {
    return {activeRelay: "wss://fixture.example/", harnesses: [{id: "codex", bundle: "ready", signedIn: true}], agents: agents || [persona()],
      pending: pending || null, modelProbe: probe || idleProbe}
  }
  function probeState(state, detail, overrides) {
    return Object.assign({agentId: agentId, state: state, model: "gpt-5.5", detail: detail}, overrides || {})
  }
  function helperFrame() {
    var status = {generation: 1, connection: "authenticated", category: null, identity: "a".repeat(64), relay: "wss://fixture.example/",
      catalog: {state: "ready", category: null, rooms: [{id: roomA, name: "Fixture", description: "", kind: "stream", participants: [], hidden: false}]},
      history: {state: "snapshot", roomId: roomA, rows: [], hasMore: false, category: "history_completeness_unknown"}}
    return JSON.stringify({version: 1, type: "hello", instanceId: "offline-fixture", generation: 1,
      capabilities: ["connection_status", "room_catalog", "room_history"], status: status})
  }
  function validationCases() {
    var agents = offline.agents
    offline.beginSession()
    if (!offline.acceptFrame(helperFrame()) || offline.connection !== "authenticated") throw new Error("Offline helper frame refused")
    // A connected helper without the agent service shows only the one-line caption.
    if (shown(offlineView, "buzzAgentsHeading").length || one(offlineView, "buzzAgentsUnavailable").text !== "Agent manager unavailable")
      throw new Error("Unavailable agent service not captioned")
    agents.beginSession()
    if (!agents.acceptFrame(agentFrame("hello", ["agent_manager"], validStatus())) || !agents.available
        || one(offlineView, "buzzAgentsHeading").text !== "Agents" || shown(offlineView, "buzzAgentsUnavailable").length)
      throw new Error("Valid agent service hello refused")
    // Agents are grouped by community: the helper's relay decides which is current.
    if (!agents.acceptFrame(agentFrame("status", ["agent_manager"], Object.assign(validStatus([persona(),
        persona({id: test.createdId, name: "Elsewhere agent", relay: "wss://elsewhere.example/", community: "Elsewhere"})]), {activeRelay: null})))
        || agents.activeRelay !== "" || agents.currentRelay !== "wss://fixture.example/"
        || agents.currentAgents.length !== 1 || agents.otherAgents.length !== 1 || agents.otherAgents[0].id !== test.createdId
        || one(offlineView, "buzzAgentOtherRow").text !== "Elsewhere agent"
        || one(offlineView, "buzzAgentsOtherHeading").text !== "In other communities"
        || agents.startAgent(test.createdId) || agents.deleteAgent(test.createdId, false) || agents.updateAgent(test.createdId, {name: "x"})
        || agents.probeModel(test.createdId) || agents.setStartAtLogin(test.createdId, true))
      throw new Error("Agents of another community not grouped or not read-only")
    // An agent whose first community is another one but which is enrolled
    // here too is listed (and managed) here, with this community's state and
    // rooms; requests name this community's relay.
    var both = persona({id: test.createdId, name: "Both agent", relay: "wss://elsewhere.example/", community: "Elsewhere", unit: "active",
      rooms: [roomB], more: [moreInstance({relay: "wss://fixture.example/", community: "Fixture", rooms: [roomA],
        unit: "omarchy-buzz-agent-" + test.createdId + "-0123456789ab.service", state: "inactive"})]})
    if (!agents.acceptFrame(agentFrame("status", ["agent_manager"], validStatus([persona(), both])))
        || agents.currentAgents.length !== 2 || agents.otherAgents.length !== 0
              || JSON.stringify(shown(offlineView, "buzzAgentRow").map(function(r) { return r.text })) !== JSON.stringify(["Fixture agent", "Both agent"])
        || shown(offlineView, "buzzAgentsOtherHeading").length
        || agents.currentInstance(agents.agent(test.createdId)).rooms[0] !== roomA
        || agents.savedFields(agents.agent(test.createdId)).rooms[0] !== roomA
        || agents.communityNames(agents.agent(test.createdId)) !== "Elsewhere, Fixture"
        // Only the first community's workspace is edited here.
        || agents.updateAgent(test.createdId, {workspace: "/home/fixture/x"}))
      throw new Error("An agent enrolled here as its second community is not listed here")
    if (agents.canAddToCurrent(agents.agent(test.createdId)) || agents.leaveCommunity(test.agentId, "wss://fixture.example/"))
      throw new Error("Add offered for an agent already here, or the last community could be left")
    // A stale bundle is a documented state; its refusal category is known.
    if (!agents.acceptFrame(agentFrame("status", ["agent_manager"], {activeRelay: "wss://fixture.example/", harnesses: [{id: "codex", bundle: "stale", signedIn: true}],
        agents: [persona()], pending: {requestId: "00000000-0000-4000-8000-000000000008", type: "start_agent", state: "failed", category: "bundle_stale", detail: null},
        modelProbe: idleProbe}))
        || !agents.bundleStale("codex") || agents.startAgent(test.agentId)
        || agents.categorySentence("bundle_stale") !== "The harness bundle needs a refresh.")
      throw new Error("Stale bundle status refused")
    // The service's own pending work refuses every mutation.
    var working = {requestId: "00000000-0000-4000-8000-000000000009", type: "start_agent", state: "working", category: null, detail: null}
    if (!agents.acceptFrame(agentFrame("status", ["agent_manager"], validStatus(null, working))) || agents.canMutate
        || agents.statusLabel !== "Starting agent elsewhere…")
      throw new Error("Service pending work did not block mutations")
    // Every probe state the contract names, each with one of the fixed sentences.
    var probes = [probeState("running", null), probeState("ok", "The model answered."),
      probeState("unavailable", "The provider does not offer this model to this account."),
      probeState("not_signed_in", "The provider did not accept the harness sign-in. Sign in again."),
      probeState("failed", "The probe did not finish in time."), probeState("failed", "The probe failed.")]
    probes.forEach(function(probe) {
      if (!agents.acceptFrame(agentFrame("status", ["agent_manager"], validStatus([persona({model: "gpt-5.5"})], null, probe)))
          || JSON.stringify(agents.probeFor(test.agentId)) !== JSON.stringify(probe) || agents.probeFor(test.createdId) !== null)
        throw new Error("Probe state refused: " + JSON.stringify(probe))
    })
    // A refused model: the service's detail is shown after the category.
    agents.requestId = "00000000-0000-4000-8000-00000000000a"
    agents.requestType = "update_agent"
    agents.requestState = "working"
    if (!agents.acceptFrame(agentFrame("status", ["agent_manager"], validStatus(null, {requestId: "00000000-0000-4000-8000-00000000000a",
        type: "update_agent", state: "failed", category: "agent_invalid", detail: "model_not_for_harness"})))
        || agents.requestDetail !== "model_not_for_harness"
        || agents.statusLabel !== "Saving agent · failed. The agent service refused these settings. The model is not one of this harness's models.")
      throw new Error("Refused model detail not shown: " + agents.statusLabel)
    // Local rules name the harness's models before anything is sent.
    if (agents.harnessModelProblem("opus", "codex") !== "Codex models are gpt-…, o… (for example o3) or codex-… ids."
        || agents.harnessModelProblem("gpt-5.5", "claude-code") !== "Claude Code models are opus, sonnet, haiku, fable or a claude-… id."
        || agents.harnessModelProblem("claude-opus-4-5", "claude-code") || agents.harnessModelProblem("o3", "codex")
        || agents.harnessModelProblem("", "codex") || agents.fieldsProblem({harness: "claude-code"}, false, persona({model: "gpt-5.5"})) === ""
        || agents.fieldsProblem({name: "Kept"}, false, persona({model: "GPT-5"})) !== "")
      throw new Error("Harness model rules wrong")
    // Without `agent_manager` the section is hidden and nothing can be requested.
    agents.beginSession()
    if (!agents.acceptFrame(agentFrame("hello", [], {})) || agents.capabilitySupported || agents.available
        || agents.agents.length || shown(offlineView, "buzzAgentsHeading").length || shown(offlineView, "buzzNewAgent").length
        || shown(offlineView, "buzzAgentRow").length || shown(offlineView, "buzzAgentsUnavailable").length !== 1
        || offlineView.openAgentEditor("") || agents.startAgent(test.agentId))
      throw new Error("Missing agent_manager capability still offered the section")
    var refused = [
      "{broken",
      agentFrame("hello", ["agent_manager", "teams"], validStatus()),
      agentFrame("hello", ["agent_manager", "agent_manager"], validStatus()),
      agentFrame("status", ["agent_manager"], validStatus()),
      agentFrame("hello", ["agent_manager"], {harnesses: [], agents: []}),
      agentFrame("hello", ["agent_manager"], Object.assign(validStatus(), {extra: true})),
      agentFrame("hello", ["agent_manager"], {harnesses: [{id: "goose", bundle: "ready", signedIn: true}], agents: [], pending: null, modelProbe: idleProbe, activeRelay: null}),
      agentFrame("hello", ["agent_manager"], {harnesses: [{id: "codex", bundle: "ready", signedIn: "yes"}], agents: [], pending: null, modelProbe: idleProbe, activeRelay: null}),
      agentFrame("hello", ["agent_manager"], {harnesses: [{id: "codex", bundle: "outdated", signedIn: true}], agents: [], pending: null, modelProbe: idleProbe, activeRelay: null}),
      agentFrame("hello", ["agent_manager"], {harnesses: [{id: "codex", bundle: "ready", signedIn: true}, {id: "codex", bundle: "missing", signedIn: null}], agents: [], pending: null, modelProbe: idleProbe, activeRelay: null}),
      // The model probe: present, exact, a known state and sentence, never raw output.
      agentFrame("hello", ["agent_manager"], {harnesses: [], agents: [], pending: null, activeRelay: null}),
      // Communities: the active relay is present (or null) and canonical; each
      // agent names its community's canonical relay and a printable name.
      agentFrame("hello", ["agent_manager"], (function() { var v = validStatus(); delete v.activeRelay; return v })()),
      agentFrame("hello", ["agent_manager"], Object.assign(validStatus(), {activeRelay: "wss://fixture.example"})),
      agentFrame("hello", ["agent_manager"], Object.assign(validStatus(), {activeRelay: ""})),
      agentFrame("hello", ["agent_manager"], validStatus([(function() { var p = persona(); delete p.relay; return p })()])),
      agentFrame("hello", ["agent_manager"], validStatus([(function() { var p = persona(); delete p.community; return p })()])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({relay: "https://fixture.example/"})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({relay: "wss://fixture.example/room"})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({relay: "wss://user@fixture.example/"})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({relay: null})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({community: ""})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({community: "Evil\u202eteam"})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({community: 7})])),
      agentFrame("hello", ["agent_manager"], validStatus(null, null, Object.assign({}, idleProbe, {output: "OK"}))),
      agentFrame("hello", ["agent_manager"], validStatus(null, null, probeState("failed", "Error: 401 {\"token\":\"x\"}"))),
      agentFrame("hello", ["agent_manager"], validStatus(null, null, probeState("ok", null))),
      agentFrame("hello", ["agent_manager"], validStatus(null, null, probeState("running", "The model answered."))),
      agentFrame("hello", ["agent_manager"], validStatus(null, null, probeState("maybe", "The probe failed."))),
      agentFrame("hello", ["agent_manager"], validStatus(null, null, probeState("ok", "The model answered.", {agentId: null}))),
      agentFrame("hello", ["agent_manager"], validStatus(null, null, probeState("ok", "The model answered.", {model: "gpt 5"}))),
      agentFrame("hello", ["agent_manager"], validStatus(null, null, Object.assign({}, idleProbe, {agentId: test.agentId}))),
      agentFrame("hello", ["agent_manager"], validStatus([Object.assign(persona(), {token: "x"})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({unit: "running"})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({answersDms: "yes"})])),
      agentFrame("hello", ["agent_manager"], validStatus([(function() { var p = persona(); delete p.answersDms; return p })()])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({id: "33333333-3333-1333-8333-333333333333"})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({name: ""})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({name: "Evil\u202eagent"})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({description: "x".repeat(257)})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({instructions: "x".repeat(16385)})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({model: "gpt 5"})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({acpCommand: "sh -c true"})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({rooms: []})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({rooms: [roomA, roomA]})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({respondTo: "everyone"})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({workspace: "relative/path"})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({identity: null})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({lastError: "segfault"})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona(), persona()])),
      // Instances: exact keys, the agent's own unit names, 1–4 distinct
      // communities, the first repeating the top level, one for an agent never enrolled.
      agentFrame("hello", ["agent_manager"], validStatus([(function() { var p = persona(); delete p.instances; return p })()])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({instances: []})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({more: [Object.assign(moreInstance(), {workspace: "/w"})]})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({more: [(function() { var i = moreInstance(); delete i.state; return i })()]})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({more: [moreInstance({unit: "omarchy-buzz-agent-" + createdId + "-0123456789ab.service"})]})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({more: [moreInstance({unit: "omarchy-buzz-agent-" + agentId + "-0123456789AB.service"})]})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({more: [moreInstance({unit: "omarchy-buzz-agent-" + agentId + ".service"})]})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({more: [moreInstance({relay: "wss://fixture.example/"})]})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({more: [moreInstance({state: "running"})]})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({more: [moreInstance({rooms: []})]})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({more: [moreInstance({lastError: "segfault"})]})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({more: [moreInstance({community: "Evil\u202eteam"})]})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({more: [1, 2, 3, 4].map(function(n) {
        return moreInstance({relay: "wss://c" + n + ".example/", unit: "omarchy-buzz-agent-" + agentId + "-0123456789a" + n + ".service"}) })})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({instances: [instanceOf(persona(), {rooms: [roomB]})]})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({instances: [instanceOf(persona(), {state: "active"})]})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({instances: [instanceOf(persona(), {relay: "wss://elsewhere.example/"})]})])),
      agentFrame("hello", ["agent_manager"], validStatus([persona({identity: null, enrolled: false, more: [moreInstance()]})])),
      agentFrame("hello", ["agent_manager"], validStatus(null, {requestId: "00000000-0000-4000-8000-000000000009", type: "join_agent", state: "working", category: null, detail: null})),
      agentFrame("hello", ["agent_manager"], validStatus(null, {requestId: "00000000-0000-4000-8000-000000000009", type: "start_agent", state: "failed", category: null, detail: null})),
      agentFrame("hello", ["agent_manager"], validStatus(null, {requestId: "00000000-0000-4000-8000-000000000009", type: "rm", state: "working", category: null, detail: null})),
      agentFrame("hello", ["agent_manager"], validStatus(null, {requestId: "ui-1", type: "start_agent", state: "working", category: null, detail: null})),
      agentFrame("hello", ["agent_manager"], validStatus(null, {requestId: "00000000-0000-4000-8000-000000000009", type: "start_agent", state: "working", category: null})),
      agentFrame("hello", ["agent_manager"], validStatus(null, {requestId: "00000000-0000-4000-8000-000000000009", type: "update_agent", state: "done", category: null, detail: "model_not_for_harness"})),
      agentFrame("hello", ["agent_manager"], validStatus(null, {requestId: "00000000-0000-4000-8000-000000000009", type: "update_agent", state: "failed", category: "agent_invalid", detail: "The model is wrong"}))
    ]
    refused.forEach(function(line, index) {
      agents.beginSession()
      if (agents.acceptFrame(line) || !agents.sessionFailed || agents.available || agents.agents.length)
        throw new Error("Malformed agent frame " + index + " was accepted")
    })
    // Errors must name a known category and this session's instance.
    var badErrors = [
      {version: 1, type: "error", id: "00000000-0000-4000-8000-000000000009", instanceId: "offline-agents", category: "oops"},
      {version: 1, type: "error", id: "00000000-0000-4000-8000-000000000009", instanceId: "other", category: "agent_busy"},
      {version: 1, type: "error", id: "00000000-0000-4000-8000-000000000009", instanceId: "offline-agents", category: "agent_busy", detail: "x"}
    ]
    badErrors.forEach(function(value, index) {
      agents.beginSession()
      if (!agents.acceptFrame(agentFrame("hello", ["agent_manager"], validStatus())))
        throw new Error("Valid hello refused before error case " + index)
      if (agents.acceptFrame(JSON.stringify(value)) || !agents.sessionFailed)
        throw new Error("Malformed error frame " + index + " was accepted")
    })
  }
  Timer {
    interval: 50
    repeat: true
    running: true
    onTriggered: {
      try {
        test.ticks++
        if (test.ticks > 240) { console.error("Agents fixture timed out at stage " + test.stage); Qt.exit(1); return }
        var agents = service.agents
        if (test.stage === -1) { service.retry(); agents.retry(); test.stage = 0; return }
        if (test.stage === 0 && service.connection === "authenticated" && service.catalogState === "ready" && agents.available
            && service.historyState === "snapshot") {
          if (test.one(view, "buzzAgentsHeading").text !== "Agents" || test.shown(view, "buzzAgentsUnavailable").length)
            throw new Error("Agents section not shown for a connected agent service")
          var rows = test.shown(view, "buzzAgentRow")
          if (rows.length !== 1 || rows[0].text !== "Fixture agent") throw new Error("Agent row is not quiet: " + rows.map(function(r) { return r.text }))
          if (test.shown(view, "buzzAgentQuickBringOnline").length !== 1
              || test.one(view, "buzzAgentQuickBringOnline").text !== "↗")
            throw new Error("Offline agent has no quick recovery action")
          var stoppedIcons = test.shown(view, "buzzAgentStatusIcon").filter(function(icon) { return icon.status === "stopped" })
          if (stoppedIcons.length !== 1 || stoppedIcons[0].label !== "Stopped")
            throw new Error("Offline agent does not have the compact stopped icon")
          test.one(view, "buzzNewAgent")
          if (test.shown(view, "buzzAgentEditor").length) throw new Error("Editor open before it was asked for")
          // An agent of another community: listed below, muted, read-only.
          var other = test.one(view, "buzzAgentOtherRow")
          if (test.one(view, "buzzAgentsOtherHeading").text !== "In other communities" || other.text !== "Remote agent"
              || other.tooltipText.indexOf("enrolled in Elsewhere") === -1
              || other.parent.opacity >= 1)
            throw new Error("Other community's agent not listed apart: " + other.text)
          other.clicked()
          var remoteEditor = test.findNamed(view, "buzzAgentEditor", [])[0]
          if (!remoteEditor.readOnly || test.one(view, "buzzAgentCommunity").text !== "Community: Elsewhere"
              || test.one(view, "buzzAgentOtherCommunity").text !== "Enrolled in Elsewhere. Switch to that community to manage it, or add it to Fixture below.")
            throw new Error("Read-only editor does not name the agent's community: " + test.one(view, "buzzAgentOtherCommunity").text)
          // Its communities, read-only: no Start, Stop or Leave for them here.
          if (test.one(view, "buzzAgentCommunitiesHeading").text !== "Communities"
              || test.one(view, "buzzAgentInstanceLabel").text !== "Elsewhere · runner online · starts at login"
              || test.one(view, "buzzAgentInstanceRooms").text !== "Room 99999999…"
              || test.shown(view, "buzzAgentInstanceStart").length || test.shown(view, "buzzAgentInstanceStop").length
              || test.shown(view, "buzzAgentLeave").length)
            throw new Error("Read-only editor's Communities list wrong: " + test.one(view, "buzzAgentInstanceLabel").text)
          // Add to this community: the helper is signed in here; rooms from this community's catalog.
          var addRooms = test.shown(view, "buzzAgentAddRoom")
          var addButton = test.one(view, "buzzAgentAddToCommunity")
          if (addRooms.length !== 2 || addRooms[0].text !== "# Synthetic general" || addButton.text !== "Add to Fixture" || addButton.enabled
              || agents.enrollAgentIn(test.remoteId, ["99999999-9999-4999-8999-999999999999"]) || agents.enrollAgentIn(test.remoteId, []))
            throw new Error("Add to this community wrong: " + addRooms.map(function(r) { return r.text }) + " " + addButton.text)
          addRooms[1].clicked()
          if (!addButton.enabled || JSON.stringify(remoteEditor.addRooms) !== JSON.stringify([test.roomB])) throw new Error("Add room not chosen")
          addRooms[1].clicked()
          if (addButton.enabled) throw new Error("Add enabled without rooms")
          ;["buzzAgentSave", "buzzAgentStart", "buzzAgentStop", "buzzAgentEnroll", "buzzAgentDelete", "buzzProbeModel", "buzzRefreshBundle", "buzzAgentSignIn"].forEach(function(name) {
            if (test.shown(view, name).length) throw new Error("Read-only editor offers " + name)
          })
          // Its room list is its own community's saved rooms, never this community's.
          var remoteRooms = test.shown(view, "buzzAgentRoom")
          if (remoteRooms.length !== 1 || remoteRooms[0].roomId !== "99999999-9999-4999-8999-999999999999" || !remoteRooms[0].checked
              || remoteRooms[0].text !== "Room 99999999…" || test.one(view, "buzzAgentName").enabled)
            throw new Error("Read-only editor room list not scoped: " + remoteRooms.map(function(r) { return r.text }))
          if (remoteEditor.save() || remoteEditor.requestDelete() || agents.stopAgent(test.remoteId) || agents.updateAgent(test.remoteId, {name: "x"}))
            throw new Error("An agent of another community could be changed")
          rows[0].clicked()
          if (test.one(view, "buzzAgentCommunity").text !== "Community: Fixture" || test.shown(view, "buzzAgentOtherCommunity").length
              || test.findNamed(view, "buzzAgentEditor", [])[0].readOnly)
            throw new Error("Current community's agent not editable or community line wrong")
          // One community: listed, its Start is the editor's own, it cannot be left; nothing to add.
          if (test.one(view, "buzzAgentInstanceLabel").text !== "Fixture (this community) · runner offline"
              || test.one(view, "buzzAgentInstanceRooms").text !== "# Synthetic general"
              || test.shown(view, "buzzAgentInstanceStart").length || test.shown(view, "buzzAgentLeave").length
              || test.one(view, "buzzAgentLastCommunity").text !== "Its only community cannot be left; delete the agent instead."
              || test.shown(view, "buzzAgentAddSection").length)
            throw new Error("Communities list of a one-community agent wrong: " + test.one(view, "buzzAgentInstanceLabel").text)
          test.one(view, "buzzAgentEditor")
          if (test.shown(view, "buzzHistoryScroll").length) throw new Error("Room view still shown beside the editor")
          if (test.one(view, "buzzAgentName").text !== "Fixture agent" || test.one(view, "buzzAgentInstructions").text !== "Answer briefly.")
            throw new Error("Editor did not load the fixture's agent")
          test.one(view, "buzzAgentInstructions").text = "Unsaved instructions."
          if (test.one(view, "buzzHeaderBack").text !== "Discard changes"
              || test.one(view, "buzzHeaderBack").tooltipText.indexOf("Discard unsaved changes") === -1)
            throw new Error("Dirty agent editor does not make discard explicit")
          test.findNamed(view, "buzzAgentEditor", [])[0].load()
          if (test.one(view, "buzzHeaderBack").text !== "← Back to agents")
            throw new Error("Clean agent editor still offers discard")
          var rooms = test.shown(view, "buzzAgentRoom")
          if (rooms.length !== 2 || !rooms[0].checked || rooms[1].checked) throw new Error("Room choices are not the verified rooms")
          // The Codex bundle's launcher is stale: Start waits for a refresh.
          var start = test.one(view, "buzzAgentStart")
          if (start.enabled || start.tooltipText !== "Harness bundle needs a refresh"
              || test.one(view, "buzzAgentStatus").text !== "Harness bundle needs a refresh"
              || test.one(view, "buzzRefreshBundle").text !== "Refresh bundle" || agents.startAgent(test.agentId)
              || test.shown(view, "buzzAgentHarness").filter(function(b) { return b.harnessId === "codex" })[0].text !== "Codex · needs refresh")
            throw new Error("Stale harness bundle not shown or Start not held")
          if (test.shown(view, "buzzAgentEnroll").length || test.shown(view, "buzzAgentStop").length || test.shown(view, "buzzAgentSignIn").length)
            throw new Error("Enrolled, stopped, signed-in agent offered the wrong actions")
          // Codex has no aliases: no chips, a hint instead.
          if (test.shown(view, "buzzAgentModelChip").length || test.one(view, "buzzAgentModelHint").text.indexOf("gpt-5.5") === -1)
            throw new Error("Codex model hint wrong")
          if (test.one(view, "buzzAgentSave").enabled) throw new Error("Save enabled with nothing changed")
          test.avatarCases()
          // Delete asks for a second click and sends nothing on the first.
          var remove = test.one(view, "buzzAgentDelete")
          remove.clicked()
          if (remove.text !== "Confirm delete" || test.requests().some(function(r) { return r.type !== "subscribe" })) throw new Error("Delete did not wait for confirmation")
          test.one(view, "buzzHeaderBack").clicked()
          if (test.shown(view, "buzzAgentEditor").length || !test.shown(view, "buzzHistoryScroll").length)
            throw new Error("Back to rooms did not restore the room view")
          test.one(view, "buzzNewAgent").clicked()
          if (test.one(view, "buzzAgentTitle").text !== "New agent" || test.one(view, "buzzAgentName").text !== "")
            throw new Error("New agent editor is not empty")
          if (test.one(view, "buzzAgentCommunity").text !== "Community: Fixture")
            throw new Error("New agent editor does not name the community it joins")
          if (test.one(view, "buzzAgentSave").enabled) throw new Error("Create enabled for an empty agent")
          var newEditor = test.findNamed(view, "buzzAgentEditor", [])[0]
          if (test.one(view, "buzzAgentAvatarArt").text !== "" || newEditor.artPreview.usesArt
              || newEditor.artPreview.text !== Identicon.neutralGlyph())
            throw new Error("New agent editor does not preview the identicon before art is pasted")
          test.one(view, "buzzAgentName").text = "Rejected agent"
          var harness = test.shown(view, "buzzAgentHarness").filter(function(b) { return b.harnessId === "claude-code" })[0]
          harness.clicked()
          if (test.one(view, "buzzAgentSignIn").text !== "Sign in to Claude Code") throw new Error("Sign-in not offered for a signed-out harness")
          // Claude Code's aliases are chips under Model; a click fills the field.
          var chips = test.shown(view, "buzzAgentModelChip")
          if (chips.map(function(c) { return c.alias }).join(",") !== "opus,sonnet,haiku,fable" || test.shown(view, "buzzProbeModel").length)
            throw new Error("Claude Code alias chips wrong or Test offered before the agent is saved")
          chips[1].clicked()
          if (test.one(view, "buzzAgentModel").text !== "sonnet" || !chips[1].selected || chips[0].selected)
            throw new Error("Alias chip did not fill the model field")
          if (test.one(view, "buzzAgentSave").enabled) throw new Error("Create enabled without a room")
          test.shown(view, "buzzAgentRoom")[1].click()
          if (JSON.stringify(test.findNamed(view, "buzzAgentEditor", [])[0].draftRooms) !== JSON.stringify([test.roomB]))
            throw new Error("Room checkbox did not choose the room")
          test.one(view, "buzzAgentModel").text = "gpt-5.5"
          if (test.one(view, "buzzAgentSave").enabled || test.one(view, "buzzAgentProblem").text !== "Claude Code models are opus, sonnet, haiku, fable or a claude-… id.")
            throw new Error("A Codex model on Claude Code was not refused: " + test.one(view, "buzzAgentProblem").text)
          test.shown(view, "buzzAgentModelChip")[1].clicked()
          test.one(view, "buzzAgentWorkspace").text = "relative/path"
          if (test.one(view, "buzzAgentSave").enabled || test.one(view, "buzzAgentProblem").text !== "Workspace must be an absolute path.")
            throw new Error("Relative workspace accepted")
          test.one(view, "buzzAgentWorkspace").text = ""
          if (!test.one(view, "buzzAgentSave").enabled) throw new Error("Create disabled for a valid agent")
          // Local rules refuse what the contract forbids before anything is written.
          var base = {name: "x", description: "", instructions: "", harness: "codex", model: "", rooms: [test.roomA], respondTo: "owner-only", workspace: "", answersDms: false}
          if (agents.createAgent(Object.assign({}, base, {rooms: ["99999999-9999-4999-8999-999999999999"]}))
              || agents.createAgent(Object.assign({}, base, {name: "bad\u0007"})) || agents.createAgent(Object.assign({}, base, {model: "a b"}))
              || agents.createAgent(Object.assign({}, base, {command: "sh"})) || agents.createAgent(Object.assign({}, base, {harness: "goose"}))
              || agents.createAgent(Object.assign({}, base, {answersDms: "yes"})) || agents.updateAgent(test.agentId, {answersDms: 1})
              || agents.updateAgent(test.agentId, {}) || agents.updateAgent(test.agentId, {workspace: ""}) || agents.signIn("codex"))
            throw new Error("Invalid request passed local validation")
          test.one(view, "buzzAgentSave").clicked()
          if (agents.requestState !== "working") throw new Error("Create was not sent")
          test.stage = 1
        } else if (test.stage === 1 && agents.requestState === "failed") {
          if (agents.requestCategory !== "agent_invalid"
              || test.one(view, "buzzAgentStatus").text !== "Creating agent · failed. The agent service refused these settings.")
            throw new Error("Refused create not shown: " + test.one(view, "buzzAgentStatus").text)
          test.one(view, "buzzAgentName").text = "Created agent"
          test.one(view, "buzzAgentAvatarArt").text = "[new]"
          test.one(view, "buzzAgentSave").clicked()
          test.stage = 2
        } else if (test.stage === 2 && agents.requestType === "bring_agent_online" && agents.requestState === "done"
            && agents.agent(test.createdId).unit === "active") {
          if (test.shown(view, "buzzAgentRow").length !== 2 || test.shown(view, "buzzAgentEditor").length
              || test.shown(view, "buzzAgentRow")[1].text !== "Created agent")
            throw new Error("Created agent did not return to the room after auto-start")
          if (agents.avatarArtFor(test.createdId) !== "[new]" || agents.avatarArtFor(test.agentId) !== test.pastedArt
              || test.freshArt(test.createdId) !== "[new]")
            throw new Error("Art pasted before create was not kept for the new agent")
          if (test.shown(view, "buzzAgentQuickBringOnline").filter(function(button) { return button.agentId === test.createdId }).length
              || test.shown(view, "buzzAgentStatusIcon").filter(function(icon) { return icon.status === "ready" }).length < 2)
            throw new Error("Auto-started agent still offers recovery or lacks the ready icon")
          test.shown(view, "buzzAgentRow")[0].clicked()
          // Answering direct messages: a toggle saved as one changed field.
          var dms = test.one(view, "buzzAgentDms")
          if (dms.text !== "Answers direct messages: off" || test.shown(view, "buzzAgentRestartNote").length)
            throw new Error("Direct message toggle not loaded off")
          dms.clicked()
          if (dms.text !== "Answers direct messages: on" || !test.one(view, "buzzAgentSave").enabled)
            throw new Error("Direct message toggle did not change the draft")
          test.sequenceBeforeSave = service.requestSequence
          test.one(view, "buzzAgentSave").clicked()
          test.stage = 20
        } else if (test.stage === 20 && agents.requestState === "done" && agents.agent(test.agentId).answersDms === true) {
          if (test.one(view, "buzzAgentDms").text !== "Answers direct messages: on" || test.one(view, "buzzAgentSave").enabled)
            throw new Error("Saved direct message choice not shown")
          // The update may have changed the agent's rooms: the room's members were read again.
          if (service.requestSequence !== test.sequenceBeforeSave + 1
              || service.recipientsState !== "snapshot" || service.recipientsRoomId !== service.selectedRoomId)
            throw new Error("Members not read again exactly once after an agent update: requests " + (service.requestSequence - test.sequenceBeforeSave))
          if (test.one(view, "buzzAgentStart").enabled) throw new Error("Start enabled for a stale bundle")
          test.one(view, "buzzRefreshBundle").clicked()
          if (agents.requestState !== "working" || agents.refreshBundle("codex")) throw new Error("Refresh was not sent once")
          test.stage = 21
        } else if (test.stage === 21 && agents.requestState === "done" && agents.harness("codex").bundle === "ready") {
          if (test.one(view, "buzzAgentStatus").text !== "Refreshing harness bundle · done" || test.shown(view, "buzzRefreshBundle").length
              || !test.one(view, "buzzAgentStart").enabled || test.one(view, "buzzAgentStart").tooltipText !== "")
            throw new Error("Refreshed bundle did not release Start: " + test.one(view, "buzzAgentStatus").text)
          if (agents.refreshBundle("codex")) throw new Error("Refresh offered for a ready bundle")
          // Test model needs a saved model; it says that a probe may cost usage.
          if (test.one(view, "buzzProbeModel").enabled || agents.probeModel(test.agentId)
              || test.one(view, "buzzProbeModelResult").text !== "Set a model to test it; the harness default is not tested."
              || test.one(view, "buzzProbeModelNote").text.indexOf("may count toward") === -1)
            throw new Error("Test model offered without a model")
          test.one(view, "buzzAgentModel").text = "opus"
          if (test.one(view, "buzzAgentSave").enabled
              || test.one(view, "buzzAgentProblem").text !== "Codex models are gpt-…, o… (for example o3) or codex-… ids.")
            throw new Error("A Claude alias on Codex was not refused")
          test.one(view, "buzzAgentModel").text = "gpt-5.5"
          if (!test.one(view, "buzzAgentSave").enabled || test.one(view, "buzzProbeModel").enabled
              || test.one(view, "buzzProbeModelResult").text !== "Save to test this model.")
            throw new Error("Unsaved model offered for testing")
          test.one(view, "buzzAgentSave").clicked()
          test.stage = 22
        } else if (test.stage === 22 && agents.requestState === "done" && agents.agent(test.agentId).model === "gpt-5.5") {
          if (!test.one(view, "buzzProbeModel").enabled || test.shown(view, "buzzProbeModelResult").length)
            throw new Error("Saved model not offered for testing")
          test.one(view, "buzzProbeModel").clicked()
          if (agents.requestState !== "working" || agents.probeModel(test.agentId) || test.one(view, "buzzProbeModel").enabled)
            throw new Error("Probe was not sent once")
          test.stage = 23
        } else if (test.stage === 23 && agents.requestState === "done" && agents.modelProbe.state === "unavailable") {
          if (test.one(view, "buzzProbeModelResult").text !== "gpt-5.5: The provider does not offer this model to this account."
              || test.one(view, "buzzAgentStatus").text !== "Testing model · done")
            throw new Error("Unavailable model not shown: " + test.one(view, "buzzProbeModelResult").text)
          test.one(view, "buzzProbeModel").clicked()
          test.stage = 24
        } else if (test.stage === 24 && agents.requestState === "done" && agents.modelProbe.state === "ok") {
          if (test.one(view, "buzzProbeModelResult").text !== "gpt-5.5: The model answered.")
            throw new Error("Answered probe not shown")
          test.one(view, "buzzAgentStart").clicked()
          if (agents.requestState !== "working") throw new Error("Start was not sent")
          // One mutating request at a time: every other action is refused meanwhile.
          if (agents.startAgent(test.agentId) || agents.stopAgent(test.agentId) || agents.enrollAgent(test.createdId)
              || agents.deleteAgent(test.agentId, false) || agents.setStartAtLogin(test.agentId, true) || agents.signIn("claude-code")
              || agents.probeModel(test.agentId) || test.one(view, "buzzProbeModel").enabled
              || agents.createAgent({name: "y", description: "", instructions: "", harness: "codex", model: "", rooms: [test.roomA], respondTo: "owner-only", workspace: ""})
              || test.one(view, "buzzAgentDelete").enabled)
            throw new Error("A second mutating request was allowed while one is pending")
          test.stage = 3
        } else if (test.stage === 3 && agents.requestState === "done" && agents.agent(test.agentId).unit === "active") {
          var fixtureQuickAction = test.shown(view, "buzzAgentQuickBringOnline").filter(function(button) {
            return button.agentId === test.agentId
          })
          if (test.shown(view, "buzzAgentRow")[0].text !== "Fixture agent"
              || test.shown(view, "buzzAgentStatusIcon").filter(function(icon) { return icon.status === "ready" }).length < 1
              || test.shown(view, "buzzAgentStart").length || fixtureQuickAction.length)
            throw new Error("Running agent not shown")
          // Like rooms, the choice changes how the agent is launched: saving stops it.
          test.one(view, "buzzAgentDms").clicked()
          if (test.one(view, "buzzAgentRestartNote").text.indexOf("stops the running agent") === -1)
            throw new Error("Restart note not shown for a running agent")
          test.one(view, "buzzAgentDms").clicked()
          if (test.shown(view, "buzzAgentRestartNote").length) throw new Error("Restart note shown without a change")
          var sent = test.requests()
          if (sent.map(function(r) { return r.type }).join(",")
              !== "subscribe,create_agent,create_agent,bring_agent_online,update_agent,refresh_bundle,update_agent,probe_model,probe_model,start_agent") return
          var created = sent[2].fields
          if (JSON.stringify(created) !== JSON.stringify({name: "Created agent", description: "", instructions: "", harness: "claude-code",
              model: "sonnet", rooms: [test.roomB], respondTo: "owner-only", workspace: "", answersDms: false, startAtLogin: true, acpCommand: "buzz-acp"})
              || sent[1].id === sent[2].id || sent[3].agentId !== test.createdId
              || Object.keys(sent[3]).sort().join(",") !== "agentId,id,instanceId,relay,type,version"
              || JSON.stringify(sent[4].fields) !== JSON.stringify({answersDms: true})
              || sent[5].harness !== "codex" || Object.keys(sent[5]).sort().join(",") !== "harness,id,instanceId,type,version"
              || JSON.stringify(sent[6].fields) !== JSON.stringify({model: "gpt-5.5"})
              || sent[7].agentId !== test.agentId || Object.keys(sent[7]).sort().join(",") !== "agentId,id,instanceId,type,version"
              || sent[9].agentId !== test.agentId)
            throw new Error("Create or start request fields wrong: " + JSON.stringify(sent))
          test.one(view, "buzzAgentStop").clicked()
          test.stage = 4
        } else if (test.stage === 4 && agents.sessionFailed) {
          // The fixture answered Stop with an undocumented unit state.
          if (agents.category !== "invalid_response" || agents.agents.length || test.shown(view, "buzzAgentsHeading").length
              || test.shown(view, "buzzAgentEditor").length || test.one(view, "buzzAgentsUnavailable").text !== "Agent manager unavailable"
              || !test.shown(view, "buzzHistoryScroll").length || agents.requestState !== "unknown")
            throw new Error("Malformed status did not end the agent session")
          test.validationCases()
          console.log("PASS: Agents section lists the service's agents, edits, creates, starts and shows refusals; one request at a time; malformed frames end the session; no agent_manager hides the section; pasted avatar art is clipped, previewed, kept locally and restored, colored art from a file is previewed, brightened, saved and cleared, damaged avatar files fail closed; the direct message toggle round-trips and notes the restart; a stale harness bundle holds Start until Refresh bundle makes it ready; model alias chips fill the field, models of the other harness are refused, Test model probes only a saved model and shows each probe state as a fixed sentence; agents of another community are listed apart, open read-only with their community named and only their own rooms, and refuse every change; instances are checked exactly, an agent enrolled here as its second community is listed and managed here with this community's rooms, the editor lists each agent's communities and offers Add to this community with this community's verified rooms")
          Qt.quit()
        }
      } catch (error) { console.error(error.message); Qt.exit(1) }
    }
  }
}
