# PRD: Buzz for Omarchy — quiet onboarding and desktop-style agent UX

**Status:** In implementation — PR #27
**Date:** 2026-12-15
**Scope:** Product, UX and staged implementation plan

**Implementation baseline:** this PR continues on
`codex/desktop-onboarding-redesign` at `fde2b6e`, targeting `main` at
`b822292`. The branch includes the reviewed hosted-community browser sign-in
flow; do not regress it while replacing first-run setup. The current setup
slice is panel-only; no helper/Rust change is expected.

The click-first setup in Section 7 supersedes the older setup choices in this
document. The account-menu community join flow remains separate.

## 1. Product decision

Buzz for Omarchy should feel like Buzz Desktop inside Omarchy: calm, visual,
spacious and immediately understandable.

The interface must communicate through layout, icons, affordances and state
changes. It must not make the user read an explanation before taking the next
action.

Remove ASCII avatars from the primary experience. Each person and agent gets a
compact graphical identity mark with a stable color. Runner and connection state
appears as a small icon beside the identity, never as a persistent phrase such
as “runner online”. Hover and keyboard focus may reveal a tooltip; room and agent
lists remain visually quiet.

## 2. Design principles

1. **Show, do not explain.** Prefer a recognizable icon, card, preview or
   direct action over instructional copy.
2. **One decision at a time.** Each onboarding view has one primary action.
3. **Reveal complexity only when needed.** Diagnostics, provider details and
   recovery controls are behind a details affordance or appear only when a step
   cannot continue.
4. **Success should feel automatic.** After an agent is enrolled and started,
   return the user to the room with the agent visible and ready to mention.
5. **State must be honest.** A runner process, relay session, provider login
   and successful model turn are different facts.
6. **Icons are not decoration.** Every status icon has a tooltip and accessible
   label; color is never the only signal.
7. **No silent loss.** Preserve room content, drafts, instructions and partial
   setup across retries, reconnects and navigation.

### UI copy budget

Onboarding and agent-management surfaces may use a short title, field labels,
placeholder examples, short button labels, and short recovery messages when an
action is impossible.

They must not contain tutorial paragraphs, architecture descriptions, feature
lists, service names or “how this works” explanations. Technical detail belongs
in an expandable diagnostics view or developer documentation.

Hard rule: the primary onboarding surface and agent list may contain only
essential names, field labels, controls, short action labels, status icons and
short failure/recovery messages. Tooltips and accessible labels are allowed on
hover or keyboard focus, but are not persistent UI copy. Details and
diagnostics may be text-heavy only after the user explicitly opens them.

## 3. Definitions

### Agent

A named Buzz identity with instructions, a harness, a model, room membership and
an Omarchy runner configuration.

### Harness

A reviewed adapter/runtime that turns Buzz events into model sessions and
publishes replies. Initial harnesses are Claude Code and Codex. Goose and Gemini
CLI are later candidates.

### Omarchy runner

The supervised process running on the user's Omarchy machine. It receives
authorized room events, starts the selected harness in its bounded workspace
and publishes replies as the agent identity. The product term is **Omarchy
runner**; “local runner” must not appear in the UI.

The current implementation uses one systemd user unit per enrolled
agent/community instance. The panel observes and manages that unit; opening the
panel must not create a duplicate runner.

### Readiness

Readiness is a collection of independent facts: enrollment, bundle integrity,
provider sign-in, model probe, relay session and runner process. The UI may
combine them into one compact icon for the common case, but the details view
must retain the individual evidence.

## 4. Current problem

The plugin works, but onboarding and agent management expose too much
implementation detail:

- setup crosses community, identity, helper, systemd, harness and provider
  concepts;
- readiness is split across words, sections and service states;
- “runner online” is noisy in a list that should scan at a glance;
- ASCII avatars make the interface look experimental rather than like Buzz
  Desktop;
- first-run screens ask the user to understand the system instead of making the
  next action obvious;
- failures can look like blank or unavailable content instead of a recoverable
  state.

## 5. Goals

1. Let a prepared Omarchy machine reach a connected room and a working agent
   with a short sequence of obvious actions.
2. Make the agent list scannable without persistent status prose.
3. Start enrolled agents automatically at Omarchy login when enabled; reconcile
   them when the app opens without starting duplicates.
4. Make the common successful path require no explanation.
5. Make failures honest, inspectable and recoverable.
6. Match Buzz Desktop's visual language: graphical identity marks, rounded
   surfaces, whitespace, clear hierarchy and calm states.
7. Keep Omarchy strengths: native panel/bar access, notifications, keyboard
   support, local service control and no browser requirement for daily use.

## 6. Not in scope

- Reimplementing all Buzz Desktop features.
- Remote or hosted runner deployment.
- Arbitrary executable commands supplied by QML or the user.
- Putting credentials, private keys, raw tool telemetry or command lines in QML.
- Teams, workflows, huddles, Canvas, Docs, Memory or Attention before the core
  lifecycle is reliable.
- Automatic deletion of existing avatar data.
- Promising a native provider or identity flow before it exists and is reviewed.

## 7. Target onboarding

The initial panel is a focused surface, not the full room layout. Progress by
replacing the current card rather than adding explanatory panels.

### 7.1 First-run community setup — click first

The first-run setup view is a focused surface, not the normal room layout.
It has one field, one primary button and two quiet links:

- Title: **Join your team on Buzz**.
- Field placeholder: **Paste your invite link**.
- Primary button: **Join**. Enter submits the same action.
- Link: **No invite? Create a community**. Opens the existing browser hand-off
  view for buzz.xyz.
- Link: **I already have a Buzz key**. Opens a small view with the fixed
  command `omarchy-buzz setup identity enroll`, a Copy button and
  **Done, check again**. The private-key warning appears only in that view.

Hide the sidebar, agents, rooms, account footer, retry button and setup
paragraphs until the user is connected. Keep the header status empty while
unconfigured. Show one short error line only after a failed action.

The field accepts invite links and community URLs. A bare invite code is valid
only when a relay is already configured, so it remains supported in the
account-menu join view rather than being promised on a fresh setup screen.
Do not expose `wss://`, NIP terminology, helper paths or systemd in the primary
surface.

### 7.2 Join flow and identity rules

On **Join**:

1. Send `join_community` with the field text.
2. If no identity exists and the join succeeds, create exactly one identity
   automatically. The Join click is the explicit user action authorizing this
   local identity creation.
3. Redeem a saved invite after the identity exists.
4. Show community terms and require **Accept and join** when required.
5. Return to the first room or open-room picker after the helper reports the
   joined state.

If an identity already exists, Join must not create one. Retry, reconnect,
panel reopen and helper restart must never create one. Preserve the field text
and show a short error for invalid links, rejected joins, rate limits,
   unavailable relays and locked identity storage.

### 7.3 Fresh setup versus resume

Fresh setup starts with an empty field. If a previous attempt saved a relay but
has no identity, show **Continue joining <host>** as the primary resume action
and a quiet **Use a different invite** link that returns to the empty field.
The resume action creates an identity only after that click.

Use an explicit first-run predicate rather than `!connected` alone. A
temporary relay disconnect must keep the existing room/sidebar state and show
reconnection UI, not replace the app with onboarding.

### 7.4 Connected room

After connection, show available rooms as visual rows. Selecting a room is the
action; no progress prose is needed.

Primary action: **Continue**.

Terms, invite acceptance and sign-in remain explicit user actions. Technical
details are behind an info/details icon.

### 7.5 Create agent

Use a compact card with an immediate visual preview:

- agent name;
- instructions;
- harness cards;
- model choice;
- graphical identity mark.

Advanced settings are collapsed: rooms, response policy, direct messages,
workspace, start-at-login and description.

The default path selects the first available harness and model that pass
readiness. The user can change them without leaving the flow.

Primary action: **Create agent**.

### 7.6 Start automatically

After successful enrollment, start the Omarchy runner immediately. The
**Start at login** toggle controls future Omarchy logins; it does not change the
immediate post-enrollment start. Default it on only when the service can be
created safely and the review screen shows a visible toggle.

The toggle label is **Start at login**. Do not add a sentence underneath.

Lifecycle contract:

- App open reconciles every enrolled instance and displays its state.
- App open does not start an instance that the user intentionally stopped.
- Omarchy login starts enrolled instances whose Start at login setting is on.
- Manual Start starts one instance; repeated clicks are idempotent.
- Manual Stop records an intentional stop and prevents app-open auto-start.
- Re-enable Start at login or use Start to clear the intentional stop.
- A runner that crashes may be restarted by its supervised service, but the UI
  must report the crash/restart state rather than silently calling it ready.

### 7.7 Success

When enrollment and startup succeed:

1. close setup automatically;
2. return to the selected room;
3. show the agent in the member/agent list with its graphical mark and active
   status icon;
4. leave the agent visible and selectable so the user can mention it naturally.

The only optional success affordance is a small toast with the agent name and a
**Mention** action.

If startup fails, keep setup open with the failed step highlighted, instructions
preserved and one recovery action.

## 8. Status icon system

Agent rows show the identity mark, name and one compact status icon. No status
phrase sits next to the name.

| State | Icon treatment | Hover/focus label | Primary action |
| --- | --- | --- | --- |
| Active and connected | green pulse/link icon | “Ready” | none or stop in details |
| Starting | spinner | “Starting” | none |
| Enrolled but stopped | hollow link/play icon | “Stopped” | start |
| Not enrolled | link-plus icon | “Enroll” | enroll and start |
| Sign-in required | key icon | “Sign in required” | sign in |
| Provider/model check failed | warning icon | “Needs attention” | retry/check details |
| Relay unavailable | disconnected-link icon | “Relay unavailable” | retry |
| Unknown | question icon | “Status unknown” | reconcile |

The icon is the compact summary, not proof that all evidence passed. A details
sheet can show evidence rows and the appropriate action. Persistent labels such
as “runner online”, “bundle ready” and “provider signed in” do not appear in the
agent list.

The active/ready icon is allowed only when all applicable evidence is true:

- enrollment/publication accepted;
- verified harness bundle present;
- required provider sign-in valid;
- selected model probe passed;
- relay session connected;
- runner unit active.

If the unit is active but any other applicable evidence is missing, show the
partial-attention icon instead of the ready icon. If the evidence is unknown,
show the unknown icon. A green process state alone never means “Ready”.

Every icon must have an Accessible.name/ARIA equivalent, a tooltip on hover and
keyboard focus, a non-color shape difference, and a stable meaning across rooms,
agents and setup.

## 9. Agent details and recovery

The details sheet is quiet by default: graphical identity, name, instruction
preview and one status icon. A details affordance opens evidence and controls
only when requested.

| State | Action |
| --- | --- |
| Stopped | Start |
| Starting | none |
| Failed | Retry |
| Not enrolled | Enroll and start |
| Sign-in required | Sign in |
| Bundle missing/stale | Set up integration / Refresh |
| Relay unavailable | Retry |
| Unknown | Reconcile |
| Active | Stop in the details menu |

“Bring online” may remain an internal operation name, but not the primary
user-facing term.

Add **Start all stopped agents** only after single-agent recovery is reliable.
Show per-agent results and require confirmation because runners can consume
provider quota and perform tools.

## 10. Evidence and failure rules

The service owns the state machine. QML receives bounded state names and fixed
actions, not commands or credentials.

| Evidence | Proves | Does not prove |
| --- | --- | --- |
| Enrollment accepted | Relay accepted the agent record/membership | Local process runs |
| Bundle verified | Reviewed harness files match their pins | Provider access |
| Credentials detected | A credential record exists | Validity, quota or billing |
| Provider check passed | A bounded probe succeeded | Future turns always work |
| Unit active | systemd has the runner active | Relay or model health |
| Relay connected | Authenticated relay session exists | Harness health |
| Model probe passed | Selected harness answered a bounded probe | Room routing |
| Reply observed | Agent published a signed response | Every tool action was safe |

The app must preserve the last useful room content through transient history or
reply failures. A failed refresh may show a small inline warning and retry icon;
it must not replace the room with an empty screen.

Partial setup is durable:

- enrollment success plus startup failure remains an enrolled agent;
- unknown publication results are reconciled before retry;
- instructions and drafts survive every failure;
- the UI never claims completion merely because a systemd start was requested.

## 11. Harness catalog

Use a reviewed harness descriptor owned by the service:

    id
    displayName
    supportedPlatforms
    installMethod
    authMethod
    modelChoices
    providerService
    configuredBillingMode
    effectiveBillingMode
    accountStatus
    bundleState
    signInState
    capabilities

The UI exposes cards and fixed actions such as sign_in, refresh_bundle and
start_agent. It never exposes an arbitrary command field.

### Phase A

- Claude Code
- Codex
- Honest bundle/sign-in/model readiness
- Prepared-machine onboarding acceptance

### Phase B

- Goose, after Linux bundle and authentication validation

### Phase C

- Gemini CLI via ACP, after compatibility, authentication, model,
  cancellation, permissions, packaging and terms review

Gemini should use a fixed verified launcher, not screen scraping or a prompt
wrapper. See [Gemini ACP mode](https://github.com/google-gemini/gemini-cli/blob/main/docs/cli/acp-mode.md).

### Phase D — hosted community support

The current branch includes the reviewed browser handoff for hosted Buzz
communities that require a short-lived federated-identity assertion before the
WebSocket upgrade. The panel shows **Sign in with Buzz** only when the helper
reports that requirement; account tokens stay in the browser/helper boundary,
not in QML, command arguments or relay messages.

Keep these guarantees while changing onboarding:

- the assertion is sent only to the intended relay origin and is refreshed by
  the helper before expiry;
- reconnect, community switching, invite claims, media and agent enrollment
  preserve the same origin and identity binding;
- expired, missing and rejected assertions have distinct recovery states;
- hosted communities work from the Omarchy plugin without requiring Buzz
  Desktop.

The first-run redesign must leave this flow available after Join creates a new
identity. It must not treat hosted identity requirements as a network outage or
ask users to recreate their Buzz identity.

The UI should answer “what drives this agent?” with the harness card and “where
does it run?” with the Omarchy runner icon/details. Do not present “Local” as a
harness.

## 12. Visual direction

### Adopt

- Buzz Desktop-like graphical avatars and identity marks;
- rounded cards and controls;
- generous whitespace;
- large primary actions;
- quiet surfaces and restrained status color;
- icon-led state changes;
- smooth card replacement during onboarding;
- clear close/back affordances only where navigation requires them.

### Remove

- ASCII avatar gallery;
- persistent “runner online” and similar status phrases;
- tutorial paragraphs in setup;
- dense terminal-style headings;
- technical nouns in primary actions;
- blank states that erase the last useful content.

### Preserve

- Omarchy theme compatibility;
- compact room/message density after onboarding;
- keyboard navigation;
- native notifications and bar-widget entry;
- room, thread, reaction, direct-message and attachment functionality.

## 13. Migration

- Keep existing agent names, instructions, harnesses, models, rooms, identities,
  workspaces and enrollment.
- Do not delete existing avatar data automatically.
- Stop rendering ASCII avatars in redesigned primary surfaces; use a deterministic
  graphical identity mark.
- Keep existing systemd unit names and provider profiles stable.
- If a harness is unsupported, keep the agent visible with an icon and a
  recoverable migration action.
- Existing saved custom settings remain honored.

## 14. Acceptance criteria

### Onboarding

- A new user can paste an invite or community URL and click **Join** without
  first understanding identities, relays or helper services.
- A fresh setup surface contains exactly one field, one primary Join button and
  two quiet links; no sidebar, account footer, Retry button or tutorial prose.
- A saved relay with no identity shows a distinct resume action rather than
  silently repopulating the fresh setup field.
- A prepared user can connect, choose a room, create an agent and see it active
  without reading documentation.
- Every screen has one obvious action.
- No onboarding screen contains a tutorial paragraph or feature list.
- Join with no identity sends one `join_community`, then one
  `create_identity`, then redeems any saved invite. Join with an identity never
  sends `create_identity`.
- Retry, reconnect, panel reopen and helper restart never create an identity.
- Hosted sign-in remains available after automatic identity creation.
- Setup closes automatically after successful enrollment and startup.
- Instructions survive failed enrollment, sign-in, reconnect and navigation.
- Provider sign-in and model probes are clearly bounded actions.

### Agent list

- Agent rows show graphical mark, name and status icon only.
- No persistent “runner online”, “bundle ready” or equivalent status prose.
- Every icon has a tooltip, keyboard-focus label and non-color shape.
- Clicking the row opens details; the common path does not require details.

### Runners

- Start-at-login is explicit and testable.
- Opening the app reconciles state and never creates duplicate runners.
- Enrollment, publication and startup failures remain recoverable.
- “Ready” is not shown unless the adapter-specific readiness evidence passes.

### Design

- No ASCII avatar gallery is needed to create or identify an agent.
- Setup and agent pages use the Buzz Desktop-inspired visual system.
- The interface remains usable at narrow panel widths and with keyboard input.
- Room content remains visible during transient history/reply failures.

### Visual tests

- An agent row renders exactly: graphical identity mark, agent name and one
  status icon. It must not render status prose such as “runner online”.
- The onboarding primary surface contains no explanatory paragraph or feature
  list.
- Tooltips appear only on hover/focus and accessible labels remain available to
  assistive technology without adding visible text.
- A successful create flow closes setup and returns to the room without opening
  Details.
- App-open reconciliation does not start an instance marked intentionally
  stopped; Omarchy login starts enabled instances exactly once.
- A partial readiness state never renders the active/ready icon.

### Harnesses

- Claude Code and Codex retain current functionality.
- Goose and Gemini are not advertised until compatibility gates pass.
- No arbitrary command execution path is exposed to QML.

## 15. Implementation sequence

### First-run setup slice

1. Add a synthetic first-run fixture for the one-field, one-click surface.
2. Add an explicit setup predicate so transient disconnects do not look like
   first-run onboarding.
3. On successful Join with no identity, trigger exactly one guarded
   `create_identity`; preserve failure and reconnect boundaries.
4. Add the saved-relay resume view and the existing-key sub-view.
5. Replace the current setup layout, hide pre-connection sidebar content and
   keep hosted **Sign in with Buzz** available when required.
6. Update onboarding/community tests, security/join docs and the checkpoint.

### Agent and lifecycle work

7. Freeze the current agent/service model and write migration fixtures.
8. Define the icon/state matrix and evidence API.
9. Replace agent-list status text with the icon system and accessible tooltips.
10. Replace ASCII avatars in primary surfaces with graphical identity marks.
11. Auto-enroll/start on successful agent creation and close setup.
12. Reconcile systemd state on app open and login without duplicate starts.
13. Preserve room content through history/reply failures.
14. Move Claude Code and Codex behind the harness descriptor catalog.
15. Validate the prepared-machine flow on the Omarchy vMachine.
16. Add Goose after bundle/auth validation.
17. Run the Gemini ACP compatibility spike; integrate only if all gates pass.

## 16. Concrete visual target

The implementation should use a small, consistent token set rather than an
unbounded interpretation of “Buzz Desktop-like”:

- graphical identity marks: simple rounded illustration or generated geometric
  mark, one stable accent color per identity, no ASCII art;
- status icons: one familiar outline icon family, 14–16 px beside the name;
- surfaces: rounded cards with 12–16 px corners and generous internal spacing;
- typography: one readable sans-serif hierarchy, short headings, no dense
  monospace copy in primary setup surfaces;
- layout: one dominant card, one primary action, and no competing explanation;
- motion: brief card replacement, spinner while starting, no decorative motion;
- reference: compare screenshots side by side with Buzz Desktop's onboarding and
  agent list at the same approximate width.

## 17. Review questions

1. Should the graphical identity mark be deterministic from the agent name or
   selected from a small Buzz-style illustration set?
2. Should Start at login default on for every newly created agent?
3. Should the agent details sheet use a bottom sheet or a side sheet?
4. Should the compact active icon be a pulsing link, a small check, or another
   symbol that reads clearly at narrow panel widths?
