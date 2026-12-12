# Development checkpoint — 2026-09-29

## Latest verified state

- Installed messaging preview is 0.0.8. Native rooms, sends, usernames,
  thread reading and reply composition, overlay, normal window and application-search launcher are available. A separate isolated Codex room service now passes real subscription
  acceptance and is running manually; no public release or marketplace listing exists.
- Both Codex/ChatGPT and Claude native-subscription fixed-response model tests
  pass through guarded ACP adapters, including session-correlated responses and
  explicit API-auth rejection. This is separate from room-agent acceptance.
- ARM64 helper package run 36584446129 passed; archive digest and all notice
  texts were checked. The artifact's helper smoke, send-scope and inherited-socket
  tests pass on this Omarchy machine without credentials or a relay.
- The current package has 252 dependency records, 192 unique notice texts and
  no package without notice text. Distribution review flags remain explicit.
- The approved stock Codex path now works without upstream patches. Broader agent UI, Claude room acceptance and distribution remain unfinished. See
  [isolated room agents](ROOM_AGENTS.md).

The dated sections below retain historical evidence; older installed-version
and pending-test statements are superseded by this summary and later entries.

Current source version: **0.0.8 thread-composition development preview**, not a community release.
Implemented: source-grounded design; native hosted/custom setup; Rust daemon and
QML bridge; Secret Service identity enrollment; bounded local IPC and systemd
units; exact-ID connection freshness; signed room discovery; conservative recent
history snapshots; plain-text sends with durable metadata-only delivery tracking;
and exact public-key mentions selected from a verified room roster. Optional self-asserted names never establish authority. Signed kind-10100
profiles identify only self-described agents with unknown execution state.

Selected-room history refreshes automatically; bounded background polling
provides local activity badges across the shown joined rooms. Content-free
notifications are opt-in with a saved preference. Counts are session-only
observations, not synchronized unread state. Full live synchronization, ACP
execution and authoritative approvals remain unfinished. A separate human identity is enrolled
on the operator's self-hosted relay; the operator confirmed cross-client sending.
Hosted setup uses the official buzz.xyz handoff; connecting the community URL
and existing identity remains manual. Self-hosted relays use the same adapter.

## Clickable links with Omarchy integration (branch `links`)

Links in messages are clickable (`open_link` capability): click opens the
Omarchy default browser, shift-click a floating app window, right-click on a
link offers Open, Open floating, Copy link and Ask agent about this. Rendering
and launching are described in [SECURITY.md](SECURITY.md#opening-links-open_link).
Verified: helper unit tests (URL validation, exact argv per mode, scope refusal,
capability, launch reaping), `scripts/preview --links` and the related
previews, `tests/test_no_rich_text.py`. Not verified here: the floating window
against a real Hyprland rule, and Ask agent with a configured agent. Unreleased.

## Current handoff

The entries below preserve milestone history. See the latest dated entry at the
end for installation and validation status; old unconfigured/uninstalled claims
are historical and are superseded by the successful human enrollment.

The deferred pending-request issue is fixed and installed. The actor rejects
changed room/text/mentions/generation under a pending UUID through a correlated
reply, while preserving the original watched receipt and acknowledgement.
Identical replay does not re-sign; another pending request is busy. Lost actor
replies are explicitly unknown, and QML retains rejected drafts without treating
late receipts as acknowledgement of changed intent.

Runtime source is committed in `617bd73`; the installed plugin was updated to
`17c1cf9`, including notice packaging, downstream documentation and clearer
incompatible-helper update guidance.
The installed 0.0.3 helper SHA256 is
`f9d3a577d01e344d2db0ac610ecb1fc53d55b93a60d7e3891cbe20f7c4072049`
(after the hosted metadata fix described below).
The prior installed helper is preserved as
`~/.local/bin/omarchy-buzz.before-617bd73`, in addition to earlier `.previous`
backups. Native panel summon passed after service and shell restart; service
inspection reports active/running with core dumps disabled.

A verified local ARM64 development archive and checksum manifest are saved in
`artifacts/local-20260926-checked/` (ignored by Git). The archive is 7.7 MB and
matches the installed binary. It includes a 252-package dependency notice
inventory, with 19 review flags and no compliance or public-release claim.
Five cached packages lack notice text in that archive. An exact-commit nostr
notice and its pinned provenance are now tracked under `docs/evidence/notices/`;
the generator can include them explicitly with `--supplemental`, while retaining
a review flag. The existing archive predates that option and was not rebuilt.
Four Bitcoin packages lack exact source revision metadata,
so their notice provenance remains unresolved. See
[DEPENDENCY_NOTICES.md](DEPENDENCY_NOTICES.md).
Public publication and authenticated production-relay work remain deferred.

## Validation and installed state

The installed ARM64 Rust suite passed 85 tests (0 failures). Actual rebuilt
helper IPC and QML/helper bridge tests pass, as do offscreen QML rejection
checks and the composer Process fixture. Notice and packaging suites pass six
offline tests. Tests cover
synthetic signed HTTP/WS flows, freshness, authentication, membership revocation,
request/scope fencing, durable-ledger failure/restart behavior, exact recipients,
and IPC bounds. Actual daemon/bridge and QML composer process tests pass, as do
isolated Secret Service and inherited-socket activation tests. These fixtures
are not certification against a deployed Buzz relay.

The development plugin was removed with the native manager and reinstalled from
this local Git repository. Native enable/summon and the setup panel passed a live
visual check. The matching 0.0.3 helper is installed at
`~/.local/bin/omarchy-buzz`; previous helper/unit copies retain `.previous`
suffixes. The service has `LimitCORE=0`. Its socket is enabled for future logins;
without enrollment it does not connect to a relay. The tested shell needed
`omarchy restart shell` to load changed QML reliably. Plugin rescan is asynchronous;
wait for the plugin to appear before enabling it.

The optional Super+B binding is installed. Conflict detection, effective native
binding, clean Hyprland configuration, removal/reinstall and preservation of
unrelated bindings passed. A physical keypress and multiple-monitor behavior
remain unverified. Remove only the owned binding with `scripts/desktop-shortcut
remove` when needed; the script retains backups and refuses modified blocks.

## Updating Buzz

The helper pins official Buzz revision
`781d39510cf23cfe224e8f521ae06a23377e06de`. The official upstream HEAD check at
07:52 UTC matched this pin. `scripts/check-upstream` and the daily GitHub workflow
prepare tested draft updates, never automatic deployment. The private remote `randymy/omarchy-buzz` now exists. Initial remote validation
passed in run 36278075520. The daily update workflow is on the default branch;
a completed scheduled check or successful draft creation is not yet established. Plugin/QML updates
do not replace the helper binary. See [UPDATES.md](UPDATES.md).

## Next release gates (updated September 28)

1. Resolve upstream WebSocket resource bounds described in
   `helper/WS_UPSTREAM.md`. Isolated relay tests and authenticated production
   messaging/thread reads have passed; they do not establish hostile-load bounds.
2. Review dependency notices before public binary distribution. Source remains
   available with manual helper build/setup; experimental archives are not releases.
3. Finish target desktop acceptance (physical shortcut, multi-monitor, lock/DND
   and failure states) and target architecture coverage. Local activity badges
   and optional content-free notifications are implemented.
4. Review and approve the prepared messaging-only community submission in
   [MARKETPLACE_SUBMISSION.md](MARKETPLACE_SUBMISSION.md). The repository is public;
   a marketplace listing has not been submitted.
5. Separately advance the ACP preview through upstream contributions, real
   subscription acceptance and supervised room-agent validation. These are not
   prerequisites for a messaging-only listing. No Buzz/Omarchy fork or legacy
   publication fallback is authorized.

## Shutdown-safe build recovery

Source, lockfile, installed binary, units and shortcut persist across shutdown.
The temporary build output at `/tmp/omarchy-buzz-build-20260926` does not.
The Buzz checkout's generated `.hermit/rust/registry` is a symlink to
`/tmp/omarchy-buzz-cargo-registry`, moved because the home filesystem is nearly
full. A verified 52 MB archive of registry downloads/index is saved at
`~/.cache/omarchy-buzz/cargo-registry-20260926.tar.gz`. Restore the symlink target
on the next boot before building (Cargo reextracts source from the saved crates):

```sh
mkdir -p /tmp/omarchy-buzz-cargo-registry
tar -xzf ~/.cache/omarchy-buzz/cargo-registry-20260926.tar.gz -C /tmp/omarchy-buzz-cargo-registry
cd ~/Projects/buzz
./bin/cargo test --locked --offline \
  --manifest-path ~/Projects/omarchy-buzz/helper/Cargo.toml \
  --target-dir /tmp/omarchy-buzz-build-20260926 -j 2 \
  --config profile.dev.debug=0 --config profile.test.debug=0
```

The inspected wrapper supplies Rust 1.95. Keep build targets on a filesystem with
enough free space. No source depends on these temporary paths. Local Git history
is the primary checkpoint; a Git bundle under `~/.cache/omarchy-buzz/` provides a
second local copy. Committed source is backed up to the private GitHub remote;
ignored artifacts remain local. No public release or marketplace listing exists. No private relay addresses or desktop screenshots are committed.
Upstream Buzz, Omarchy and downstream project source files remain unmodified.

## Isolated relay progress, 2026-09-26

The pinned actual relay now builds, starts, and passes readiness on disposable
GitHub runners. [Run 36280427402](https://github.com/randymy/omarchy-buzz/actions/runs/36280427402)
passed the actual messaging component test and cleanup completed. Its sanitized
summary is saved in `docs/evidence/relay-messaging-36280427402.json`. Earlier runs
found inaccessible MinIO images and unsupported internal-only Docker port
publication. The fixture now explicitly excludes object storage and uses
loopback-published ports on a dedicated bridge; relay egress is not blocked.
No workstation identity or production relay has been used.

Ten runner fixtures pass locally. Source review corrected the revocation test:
Buzz may filter inaccessible data instead of returning 403. The test checks an
owner-visible signed roster change plus the removed member's rejected write;
it does not claim an empty query is an authoritative denial. Fixed protocol
stage labels support sanitized failure diagnostics. The passing run uses plugin
commit `f276997` and the exact Buzz pin above. This proves helper components;
full daemon/QML integration, automatic revocation observation, unread state,
notifications, edit/delete overlays and reconnect/lost-receipt cases still need
real-relay coverage. Git/media/object storage were excluded.

Optional synthetic ACP routing is prepared behind the manual workflow's
`synthetic_acp` input, default false, and executes only after messaging passes.
[ACP run 36280557661](https://github.com/randymy/omarchy-buzz/actions/runs/36280557661)
passed messaging and synthetic ACP routing, with cleanup. Evidence is saved in
`docs/evidence/relay-acp-36280557661.json`. No model-backed agent has been
exercised. ACP key
input and permission limitations remain in ACP_VALIDATION.md. The read-only
upstream tracking workflow completed successfully in run 36279926788; candidate
updates and scheduled execution remain separately unverified.

Final verification: [run 36280910334](https://github.com/randymy/omarchy-buzz/actions/runs/36280910334)
passed both messaging and synthetic ACP at `1f4c22f`, with cleanup complete.
The revised ACP fixture sends one trigger after the supervisor's bounded
post-spawn handshake, then requires a signed room reply; process startup alone
is never agent readiness. This avoids queued readiness prompts contaminating
the bounded excluded-trigger observations. Evidence is saved in
`docs/evidence/relay-acp-36280910334.json`. Local test compilation and ten runner
fixtures also passed. Ordinary CI passed at the same revision in run
36280897277. Production relays and persistent agent identities remain
unused; deployed compatibility and upstream secure identity/permission handling
are the next gates.

## Workflow notification preference

Automatic push/PR validation and daily upstream checks are paused at the user's
request to stop noisy development run notifications. All three workflows remain
available through `workflow_dispatch`; failures remain real failures. Do not
resume automatic triggers or routine CI trial-and-error runs without revisiting
this preference. Prefer local checks and batch remote validation deliberately.
This does not change GitHub account notification settings: a manually triggered
run can still notify its initiating account. Historical test evidence is retained.

## Deployed discovery and hosted metadata fix, 2026-09-27

Read-only checks reached the supplied self-hosted relay on HTTP port 3000:
`/info` reports Buzz 0.2.0 and a signing identity; `/_readiness` reports ready.
Standard HTTPS is unavailable. The helper requires remote HTTPS/WSS, so native
connection is blocked pending a suitable TLS endpoint. No identity, messages,
rooms or relay settings were changed. A usable Mac mini SSH account/alias is
needed to inspect the deployment and prepare that change; no private keys or
passwords should be supplied to the assistant.

The upstream-documented hosted onboarding relay returned valid TLS metadata
advertising 0.2.1. Its inline icon makes the document 35,782 bytes, exceeding our
old 32 KiB cap. The helper now allows a bounded 128 KiB document, still returns
only the signing identity, and retains redirect/timeout/pin checks. Eight catalog
tests pass, including a larger-icon HTTP fixture and exact-limit rejection.
The rebuilt helper is installed with rollback at
`~/.local/bin/omarchy-buzz.before-hosted-metadata-20260927`; service restart passed,
active/running with LimitCORE=0. It remains unconfigured and unenrolled.

See [DEPLOYED_COMPATIBILITY.md](DEPLOYED_COMPATIBILITY.md) for the source-backed
HTTPS plan, hosting requirements and limits of these observations. Neither
deployment's advertised version proves compatibility with all authenticated
interfaces. GitHub workflows remain manual-only; no remote CI was triggered.

## SSH access and TLS provisioning follow-up

The operator authorized a dedicated SSH key, and Mac mini access is working.
Deployment/source inspection found Buzz `8342dfcc5890b81a269a8ec3db73a8a56f76ce79`
with a configured WSS port-3000 origin but a plain HTTP Docker listener.
Tailscale Serve is currently disabled at the tailnet level. Provisioning the
staging HTTPS listener is waiting for the operator to enable Serve through
Tailscale's authenticated browser page. The relay has not been restarted or
reconfigured. Details and the refined origin-preserving plan are in
DEPLOYED_COMPATIBILITY.md. No GitHub workflows were started.

## Secure relay transport completed, 2026-09-27

Tailscale Serve authorization succeeded. HTTPS on the existing tailnet port 3000
now proxies directly to the unchanged loopback HTTP backend. No Docker restart,
image update, community mapping edit or origin change was needed. The temporary
443 staging rule was removed; only the port-3000 rule remains. No Funnel was
enabled. Earlier provisioning/port-move plans above are superseded.

Certificate validation, HTTP 200 metadata/readiness, signer continuity, and an
anonymous WebSocket 101 upgrade passed. These are transport checks, not proof of
authenticated compatibility. Existing plaintext Docker publication is unchanged.

Configured the installed helper's relay URL locally and restarted its service:
active/running, LimitCORE=0. Opened a hidden terminal enrollment prompt on Omarchy;
the operator must supply their existing Buzz identity privately. No credentials
were read by the assistant. Authenticated room access remains the next gate;
no production messages, subscriptions or agent tasks were sent during probing.
See DEPLOYED_COMPATIBILITY.md for scoped rollback. GitHub CI remains manual-only.

## Enrollment and authenticated discovery verified, 2026-09-27

The operator completed hidden-terminal enrollment. Restarted the helper and
observed `authenticated` with no connection error. Catalog discovery reports
`partial` / `room_catalog_partial`, with zero rooms. A read-only database count
check found one relay membership for this identity, zero active channel
memberships, and zero live stream channels on the deployment. The empty view is
consistent with that state. No conversation contents or credentials were read,
and no production room, membership or message was created. Native panel summon
succeeded. History/send and actual-agent verification still need an appropriate
real room and the previously documented agent security prerequisites.

## Room creation exposed a deployed roster mismatch, 2026-09-27

The operator created a development stream on the self-hosted community. Read-only
checks confirm the room exists, its creator is the helper's enrolled identity,
and that identity has an active canonical membership. However, its stored live
kind-39002 event contains only the room's `d` tag and no `p` member tags. The
helper's authenticated `#p` discovery therefore still returns zero rooms. This
supersedes the earlier empty-deployment explanation; identity/origin setup is
correct for the newly created room.

Deployed revision 8342dfc emits discovery events from
`crates/buzz-relay/src/handlers/side_effects.rs::emit_group_discovery_events`,
reading `db.get_members` before signing. Its metadata-edit handler also invokes
this publication path. A normal channel-description edit is a candidate scoped
repair via upstream behavior; it has not been attempted or verified. The precise
cause of the empty snapshot is not established. Do not bypass signed membership
validation, directly edit production events, or claim discovery now works.
No messages or agent tasks were sent, and no production mutation was performed
by the assistant during this diagnosis.

## Identity collision explains empty rosters, 2026-09-27

The helper identity equals the relay's public signing identity. This was checked
using public metadata/config only, without reading a secret. Deployed discovery
signing omits `allow_self_tagging`; nostr drops member tags matching the signer.
Newer inspected Buzz already preserves those tags in its roster writer. This
supersedes the previous unknown-cause diagnosis and description-edit suggestion.
The second described stream shows the same issue.

Stopped the local helper and activation socket while separating human identity
from relay identity; the remote relay is untouched. Asked the operator for only
their original Buzz human public key to check reuse without abandoning accounts.
Next: supported relay admission/channel access for that identity, hidden-terminal
enrollment, restart socket/service, then signed room discovery. Preserve existing
owner access until the replacement works. No remote membership changes, identity
deletion, or upgrade yet. See DEPLOYED_COMPATIBILITY.md for the recovery boundary.

## Human identity migration preparation

The operator supplied both hex and npub encodings; checksum-validated decoding
confirmed they represent the same relay signing identity. No separate existing
human public key is available yet. The deployed container's `buzz-admin --help`
confirms `add-member` is available, so supported server-side admission can be
prepared once a replacement public key exists. No add-member call has run.

Inspected desktop `SignOutSection.tsx`: signing out deletes the local identity,
agent settings and cached data, with explicit backup and typed-confirmation
gates. Do not treat this as a harmless account switch. Offered an independent
macOS user account to preserve the original app state, versus an explicitly
chosen backup/reset of the existing app. Await that choice before directing
destructive laptop steps. The helper remains stopped; relay and rooms unchanged.

## Separate public identity admitted

The operator supplied a distinct human public key and explicitly requested
continuation after being advised that its associated private key had been posted
in chat. The assistant did not use or copy that private key. The deployed
`buzz-admin add-member --pubkey … --role member` command successfully admitted
the supplied public identity; a read-only check confirmed the regular-member role.
No administrator or owner privileges were granted. Do not consider this identity
unexposed or silently reuse the chat private key in subsequent work.

Both requested development streams are private and the new identity is not yet
a channel member. Existing owner access is preserved; a supported room invitation
is still needed. Opened the local hidden enrollment prompt for operator input.
Helper/socket remain stopped until enrollment is verified against the supplied
public key. No channel membership mutation, message send, or relay restart ran.

## Human profile published; desktop invitation search still unresolved

Read-only checks now confirm the new human identity has a kind-0 profile, an
active users row, regular community membership, and a profile in the same
community as the requested private development room. Its generated search vector
matches the supplied display name; the event is channel-less and not future-dated.
The identity is still not a member of either requested room. The operator confirms
they are searching from the original owner profile, but the desktop picker reports
no matches. Database evidence alone does not certify the authenticated HTTP search
response or the desktop's active origin/version. Requested the laptop Buzz version
and a fresh app session on the Mac mini community to narrow that remaining gap.
No new remote mutations or credential access occurred during these checks.

## Desktop invitation failure traced to the same empty roster

Operator reports desktop 0.5.25 and confirms the Mac mini WSS origin in the
original owner session. Screenshot shows the private development stream with a
zero-member count. Inspected 0.5.25 source at 781d395:
`MembersSidebar.tsx` derives `selfMember` from `useChannelMembersQuery`; the
`canAddChannelMembers` policy requires a non-null self role for private streams.
The member search is enabled only when that policy passes. Consequently the
empty signed roster suppresses invitation search for the creator too. The
database's searchable human profile does not overcome this UI gate. Earlier
suggestions to search differently, republish the human profile, or reselect the
community do not repair it.

Next repair work must address the upstream signed roster while preserving
canonical membership and relay identity. Inspected newer buzz-admin exposes
targeted `reconcile-channels --channel`, and newer roster publication preserves
self-tags. The deployed administrator binary only advertises missing-channel
reconciliation; do not assume it supports forced targeted repair. Prepare and
validate a compatible upstream binary/schema path and rollback before production
changes. Do not use SQL membership/event edits or reopen rooms publicly as a
workaround. No upgrade, repair, invite or message was executed in this check.

## Private development-room admission unblocked

Operator explicitly authorized repair. The deployed reconciliation command cannot
replace an existing roster. Further inspection found that even newer upstream
`buzz-admin reconcile-channels --channel` still signs without self-tagging,
unlike the corrected relay roster writer. It was NOT run against production.
Downloaded upstream image 781d395 (digest
`sha256:8096413eb360785f510e4b62deeb749330a29a291423c9996c807433263e6412`)
for inspection only; the running relay and schema were not upgraded.

Instead, completed the already-authorized human admission through the normal
upstream signed operation: `buzz_sdk::build_add_member`, regular member role,
sent through `buzz_ws_client::NostrWsConnection`. A temporary one-shot operator
program loaded the existing owner key from Secret Service, verified the expected
public identity, signed once, and required the matching positive relay receipt.
No private key was read from chat, put in argv/environment, printed, or saved to
disk. Core dumps were disabled. This administration path is not installed or
exposed in plugin IPC/QML. It is not a new permanent plugin capability.

Read-only checks after the acknowledgement confirmed: the new human is an active
regular member of the requested private development room, its key appears in the
live signed 39002 roster, and the original canonical owner remains. No direct SQL
mutation, relay restart, metadata edit, or chat message was used. The deployed
self-tag omission remains for the relay identity; this unblocks the human path
without claiming that upstream bug has been repaired for every identity/room.

Opened hidden-terminal enrollment for the human identity. Helper/socket remain
stopped until configuration matches the supplied human public key. Next verify
enrollment, restart activation/service, and confirm authenticated room discovery.
Temporary maintenance source retained outside the repo at
`/tmp/omarchy-buzz-maintenance-add-member.rs`; binary is in the existing temporary
build tree. No broader admin surface was added to the plugin.

## Human enrollment and native room access verified

Operator completed hidden-terminal enrollment with the intended separate human
public identity. Started the helper socket/service. Its projected status confirms
the expected human identity, authenticated connection, and four discovered rooms,
including the requested private development stream. A scoped read-only history
request returned `snapshot` with zero visible rows and the expected conservative
`history_completeness_unknown` category. No message contents were printed and no
chat message was sent. Native panel summon succeeded. The earlier enrollment and
room-discovery blockers are resolved for this human identity; sending and a
cross-client reply remain to be exercised deliberately by the operator.

The old server-identity Secret Service entry has not been deleted; configuration
now selects the human identity. The original relay's self-tag omission and the
previously documented exposed-human-key limitation remain separate follow-ups.

## 2026-09-28 — automatic history and private activity alerts (0.0.4)

Implemented selected-room verified history polling at five-second intervals after
completion, with one in-flight request, bounded timeouts, and scope/membership
fences. Added the optional `history_auto_refresh` capability; update plugin and
helper together. Enrollment now discovers the configured relay signer and refuses
to store that identity as a human key. Discovery failure leaves enrollment intact.

Panel alerts are opt-in for the current shell session and selected room only.
Initial snapshots, reconnects, catalog uncertainty, history gaps, own messages,
edits and panel-open activity do not alert. Notifications use fixed native argv
and contain no message text or room names. This is not unread synchronization.

Validation: Rust suite 89 passed, two live/ACP tests ignored; six protocol tests
passed again after capability addition. Isolated keyring/enrollment, helper IPC,
send IPC, package tests, JS observer tests, manifest validation, full offscreen
panel and send bridge passed. Two-phase offscreen activity fixture verifies both
suppression and exactly one generic notifier invocation without desktop alerts.
No production message or agent invocation was used. GitHub CI remains manual.

Before installation, the existing helper reported disconnected, no catalog rows,
and an acknowledged delivery (no active send). Recheck connectivity after update;
do not infer the relay is reachable from earlier successful enrollment.

Installed 0.0.4 helper and matching plugin at commit `697495c` through native
`omarchy plugin update`; restarted the user helper and Omarchy shell. The helper
reports authenticated, four rooms, and `history_auto_refresh`; service is active
with `LimitCORE=0`. Native panel summon returned `ok`. Alerts default off.
Previous helper retained at `~/.local/bin/omarchy-buzz.before-0.0.4-20260928`;
previous plugin source is commit `4dda7b0`. Roll back both together with helper
service stopped, then restart helper/socket and shell. No relay changes made.

Next: implement truthful local unread state across rooms, persistent notification
preferences, and broader reconnect/access-revocation testing before the ACP
milestone. ACP permissions/credential propagation and upstream resource limits
remain release gates; this update does not claim a completed public release.

## 2026-09-28 — 0.0.5 local activity, saved preferences, agent discovery

Source implementation adds bounded background polling of the current joined-room
catalog (up to 20), selected-room polling unchanged, and memory-only observed
activity counters. These are not synchronized unread counts. Initial snapshots,
gaps, reauthentication and failures silently rebaseline. Native alerts now cover
new observed activity outside the visible conversation; the default-off boolean
preference persists across shell restarts, independently of identities/secrets.

Signed kind-10100 profiles are queried only for verified room roster authors.
At most ten sanitized self-described agent hints fit the existing 64 KiB status
limit; runtime state is explicitly unknown. Profiles cannot invent ownership,
permissions, process status or authority. Exact-key mentions use the existing
recipient picker. New capabilities: `room_activity`, `agent_profiles`.

A discovered background-revocation/selection race now aborts corresponding
history/recipient jobs and clears stale views; selected-history denial likewise
clears recipients. Synthetic two-room regression tests cover the race and prove
revoking another room preserves the selected room. No production writes or real
agent invocations are used for testing.

Real ACP execution remains blocked by inspected upstream credential propagation
and implicit permission granting. ACP_READINESS.md records exact source evidence,
implemented discovery, and concrete upstream acceptance criteria. No Buzz fork,
Omarchy fork, downstream-project modification, fake approval mechanism or live agent launch
was introduced. Full task/branch/PR dashboards require reliable upstream telemetry.

Validation before installation: all 99 Rust tests pass; the two deliberately
ignored real-relay/ACP tests were not run against production. Worst-case combined
status remains below 64 KiB. Actual helper IPC smoke/send-scope tests and isolated
Secret Service enrollment pass. Offscreen component, send bridge, activity,
multiroom activity and preference persistence checks pass; notifier calls use a
fake executable. JS observer tests and package tests pass. Manual-only GitHub
workflow behavior is unchanged. Preflight reports authenticated and acknowledged
delivery, with no send in progress.

Installed 0.0.5 from `ed01778` using the native plugin updater, a matching helper
binary, user-service restart and native shell restart. Installed plugin HEAD
matches source. Native summon returns `ok`; helper reports authenticated, four
joined rooms, a history snapshot and four monitored activity entries. No agent
profile hints are present in the selected room (not fabricated as humans/idle).
Service is active/running with core dumps disabled. Previous 0.0.4 helper is
retained at `~/.local/bin/omarchy-buzz.before-0.0.5-20260928`; previous plugin
implementation is `697495c`. Restore both together with the service stopped if
rollback is needed. No relay configuration, identity or production message was
changed for validation.

Remaining boundaries: real ACP/model execution, truthful per-run dashboard,
stop/cancel and authoritative approvals cannot be completed with the inspected
upstream interfaces under this project's credential/permission requirements.
See ACP_READINESS.md for concrete upstream changes and acceptance tests. Public
community submission also remains gated by upstream WS resource bounds,
dependency-notice/provenance review and broader desktop compatibility checks.
Current local activity is deliberately sampled, session-only and distinct from
Buzz synchronized unread state. Native messaging and the generic downstream-project
desktop consumption path are operational without a fork. GitHub workflows stay manual.

## Upstream readiness work, 2026-09-28

Refreshed official Buzz refs to `ebe99a46e8802b9ff20fdf6a1028ce93bdefaa43`.
Client/ACP/managed-agent paths are unchanged; installed production pin remains
781d395. Prepared `docs/upstream/ws-resource-limits.patch` with an isolated
locked harness and source-hash-checked staging tool. All 21 client/consumer tests pass
from both the development staging tree and reconstructed patch. No upstream
checkout, installed binary, relay, identity or production conversation changed.
The contribution is ready for upstream review but has not been submitted; a
local patch is not treated as closing the release gate.

`AGENT_AUTH_COMPATIBILITY.md` records provider subscription support separately
from ACP verification. Actual adapters are absent from the inspected PATH.
Found an additional upstream terminal-auth mismatch: Buzz advertises terminal
auth capability but its authenticate subcommand does not implement that flow.
Account login and paid runs remain deferred; no provider credentials inspected.

Supplemental notice tooling now preserves exact pinned nostr license evidence,
checks hashes/locked package provenance and retains explicit review flags.
The inventory still has 19 flagged packages, including four Bitcoin packages
without full notice text; source SPDX headers are evidence, not legal clearance.
No public release, issue/PR posting or automatic GitHub workflow was performed.

Added a second upstream proposal correcting unsupported ACP terminal-auth
advertising. Review against the official draft preserves its legacy default:
absent method type means agent-driven authentication; explicit terminal/unknown
or malformed types are rejected until implemented. Two tests compile the exact
pure policy/capability functions extracted from the staged patch. The full ACP
harness and real subscription flows are not certified by those tests.

The WebSocket contribution now includes the actual upstream test-client's
exhaustive error mapping and its tests: 21 pass, including 5 consumer tests.
Both proposals have reproducible locked staging harnesses; no installed pin
change or public submission occurred. Notice/package tool tests and upstream
pin-tool self-tests pass. All GitHub workflow jobs remain manual-only.

## Independent review fixes, 2026-09-28

Version 0.0.6 fixes two independent-review findings: atomic catalog/activity
publication and optional profile denial incorrectly revoking room membership.
See [review record](reviews/2026-09-28.md). Final Rust suite: 99 passed, two
explicit live-relay/ACP skips; rebuilt IPC, packaging, activity and manifest
checks passed. Upstream pins and manual-only CI remain unchanged.

Installed 0.0.6 helper and plugin implementation `c70d33b`; restarted the user
helper and native shell. Sanitized verification: authenticated, four joined
rooms, four activity summaries, idle delivery. Native panel summon returned
`ok`. The previous 0.0.5 binary is preserved at
`~/.local/bin/omarchy-buzz.before-0.0.6-20260928`; previous plugin implementation
is `ed01778`. No relay/identity configuration or production message was changed.

## ACP permission and adapter follow-up, 2026-09-28

Prepared a third isolated upstream proposal: reject unadvertised nondefault
permission modes and propagate mode-setter rejection instead of silently
running under defaults. Four focused tests pass from the exact staged functions;
a second agent reviewed caller propagation. See
[proposal](upstream/ACP_PERMISSION_MODE.md) and
[evidence](evidence/acp-permission-mode.json). This does not fix default bypass,
automatic tool approval, secret propagation or prove effective permissions.
No production Buzz dependency or installed binary changed.

Pinned Claude adapter source inspection confirms subscription and Console
terminal-login choices, the bundled native CLI, ARM64 package entries, and
why its asynchronous auth status cannot establish a turn's effective payer.
See [assessment](CLAUDE_ADAPTER_SOURCE.md). No adapter/account/model was run.

Regenerated the ARM64 notice inventory against the 0.0.6 lock: 252 packages,
19 review flags unchanged. Four Bitcoin crates' checksum-matched archives
lack full notices and VCS markers; no unsupported substitute was added. The
new inventory is locally at `/tmp/omarchy-buzz-notices-006`; packaging must
always regenerate rather than reuse older lock evidence.

Corrected two Rust formatting differences from the prior review fix; formatting
check now passes. Manual CI now includes the four permission proposal checks;
no GitHub workflow was triggered. Installed 0.0.6 remains the tested messaging
preview. Real ACP and public release gates remain open.

## Reusing Buzz authentication, 2026-09-28

Confirmed Buzz Desktop already implements account connection and Claude terminal
login in `desktop/src-tauri/src/commands/agent_auth.rs`. The earlier missing-flow
finding concerns the standalone harness. We reuse adapter/native provider login;
no OAuth implementation or credential copying belongs in the plugin. The
desktop launcher cannot be copied unchanged because it accepts descriptor-owned
commands and some paths report launch rather than login completion.

Prepared the alternative [interactive-login proposal](upstream/ACP_INTERACTIVE_LOGIN.md):
configured executable, one-time argument normalization, restricted environment,
separate foreground terminal process, bounded timeout/cancellation, terminal
restoration and fresh ACP initialization after success. Existing desktop method
discovery remains available via an explicit external-terminal capability flag.
Apply this patch OR the smaller capability-disable patch, not both. Neither is
installed or submitted. Full Buzz/Tauri compilation and actual provider login
remain unverified.

Final reconstructed fixture: two descriptor tests and twelve disposable PTY
cases passed. It compiles the exact patched auth command and terminal module
with ACP transport/normalization doubles. Independent review found and prompted
fixes for controlling-terminal descriptors and repeated argument normalization.
See [evidence](evidence/acp-interactive-login.json). Manual-only CI now includes
the fixture; no workflow was triggered.

[Codex adapter inspection](CODEX_ADAPTER_SOURCE.md) confirms ordinary ACP-owned
ChatGPT login, unlike Claude's terminal flow. Both retain native credentials.
Effective-payer evidence, safe Buzz key input, permission decisions and full
upstream integration are still required before real-agent use. No provider
account, credential store, production relay or installed 0.0.6 binary changed.

## Complete ACP build and real-client auth conformance, 2026-09-28

A single explicit manual GitHub run
[36476363859](https://github.com/randymy/omarchy-buzz/actions/runs/36476363859)
succeeded at plugin revision `a4db938327e8e06268505c3ce28673abadb51558`.
It restored the previous synthetic build cache and finished in 5m12s. Local
storage was too constrained for a full Buzz build; no local source/cache was
deleted and no automatic workflow triggers were enabled.

The complete patched `buzz-acp` crate built and its full unit-test target compiled
on Ubuntu 24.04 x86_64/Rust 1.95.0. The WS, permission-mode and interactive-login
proposals apply and compile together. Three targeted upstream unit tests passed.
Nine real-binary authentication tests passed against a fake stdio peer, covering
terminal flow, input, cancellation, failures, reconnect, descriptor validation,
ordinary agent-owned auth and discovery capabilities. This closes the earlier
ACP compile/real-client integration gap; it is not a full desktop build or the
complete upstream test suite. See [evidence](evidence/acp-integration-36476363859.json).

No real adapter/provider, native account, credentials or production relay were
used. Installed 0.0.6 remains unchanged. Next: actual adapter artifact and isolated
initialization validation, then user-driven subscription sign-in when ready;
effective-payer and safe execution requirements remain. The local patches are
still unsubmitted proposals and have not changed the production dependency pin.

## Published adapter discovery verified, 2026-09-28

[Manual run 36478940003](https://github.com/randymy/omarchy-buzz/actions/runs/36478940003)
succeeded in 2m58s at `4b28fb659d9df5c5a3e8da1a1c868e95e02b729c`.
Pinned npm artifacts Codex ACP 2.0.0/native Codex 0.158.0 and Claude ACP
0.82.0/SDK 0.3.280 initialize through the complete patched Buzz harness on
Linux x86_64/Node 22.23.3. Codex advertises agent-owned `chat-gpt` and `api-key`;
Claude advertises terminal `claude-ai-login` and `console-login` only with
explicit terminal capability. Four discovery cases, five probe boundary tests,
nine real-client synthetic auth cases and three targeted upstream unit tests
passed. See [validation](VENDOR_ADAPTER_VALIDATION.md) and its sanitized evidence.

Discovery ran in an offline network/PID namespace with fresh profiles; no account
sign-in, model task, production relay or installed plugin changed. Automatic
workflows remain disabled. ARM64 runtime, real login, effective payer and safe
execution remain gates. Independent review reconfirmed there is no current
key-FD/stdin input in Buzz ACP; adding one alone would not stop mandatory Git
bootstrap from writing and forwarding the relay key. Address that upstream
boundary together with child propagation before a persistent-identity demo.

## Harness-only relay identity conformance, 2026-09-28

Prepared [ACP_KEY_ISOLATION.md](upstream/ACP_KEY_ISOLATION.md) and a fourth local
upstream patch, applied after the WS, permission and interactive-login proposals.
Linux `--private-key-fd` accepts a bounded anonymous read pipe, keeps relay signing
in the harness, disables credential-sharing Git/MCP and the incompatible built-in
CLI prompt, and carries the policy through initial/task/recovery launches.
Known relay credentials/Git config are removed after every child-env override.
Legacy launch behavior is unchanged. No installed component or provider account
was changed and automatic GitHub triggers remain disabled.

The first manual build (36480950556) caught upstream's unsafe-code prohibition;
the reader was rewritten using safe standard-library/nix APIs and Linux procfs.
The second run (36481710299) built successfully and passed seven of eight new
unit tests; a synthetic peer's incorrect response ID caused its handshake timeout.
That fixture was corrected rather than relaxing the isolation checks.

[Run 36482217831](https://github.com/randymy/omarchy-buzz/actions/runs/36482217831)
at `dae221dbcc2b9e78a9dcda8264f37aea1707f092` passes the complete ACP build,
full unit-test target compilation, five pipe tests, three runtime/child-env tests,
eight real-CLI input cases, three existing targeted upstream tests, nine auth
integration cases, five discovery-boundary tests and four real-adapter offline
discovery cases. See [evidence](evidence/acp-key-isolation-36482217831.json).

Important product limit: upstream currently expects the agent's signed Buzz CLI
calls to post normal room replies. FD mode removes that capability; it is not yet
a working room agent. The next upstream reply proposal must capture bounded
user-facing ACP text and sign/publish from the harness to the authorized incoming
room/thread. Tool auto-approval/default bypass and same-UID isolation remain open.

The user reconfirmed Pro subscription support is required: the first real-account
demo must use Pro, not an API-billed substitute. Codex's generated native types
expose `forced_login_method` as a potential enforcement mechanism; matching native
0.158.0 source/precedence still needs inspection before relying on it. Neither
provider's real login or effective billing mode has been tested.

## Harness-owned reply draft (2026-09-28)

Added a fifth incremental upstream proposal, [harness replies](upstream/ACP_HARNESS_REPLIES.md),
with bounded ACP user-facing text capture, fresh-session routing, SDK signing and
single-attempt HTTP delivery. It is unsubmitted and uninstalled. Independent
review caught a dropped input batch during session-guard recycling; that path now
preserves the batch. Review also identified the unresolved open-room membership
removal race described in the proposal; this remains a release blocker.

[Manual run 36490384302](https://github.com/randymy/omarchy-buzz/actions/runs/36490384302)
at `50977e68be423cec8d1d6edd96e8fbf69fddc651` passed in 3m17s: complete ACP
build, compilation of the 991-test unit target, 14 new reply tests (including two
actual ACP-client stdio tests and seven HTTP cases in one transport test), eight
key/runtime unit tests, three earlier targeted tests, eight CLI input cases,
nine synthetic auth cases and five discovery-boundary cases. The entire 991-test
suite was not run. Vendor discovery was not repeated. The earlier run failed on
two test-fixture string borrows, now corrected. See [sanitized evidence](evidence/acp-harness-replies-36490384302.json).

No installed plugin, production relay or account changed. Pro real-login, payer
control, tool policy, the open-room membership fence and full isolated
prompt-to-room acceptance remain outstanding. The preferred membership fix needs
relay-side atomic enforcement; a preflight query alone is insufficient.

## Permission denial, membership fence and subscription startup (2026-09-28)

Two focused source reviewers helped prepare the next proposals. Changes are
saved at `d86847d` and remain unsubmitted/uninstalled:

- [ACP deny policy](upstream/ACP_DENY_TOOL_REQUESTS.md): explicit request rejection,
  propagation through all launch/recovery paths, advertised mode and returned
  mode confirmation. Codex uses `read-only`; `default` is not in its mode catalog.
- [Member-bound replies](upstream/MEMBER_BOUND_EVENTS.md): proposed endpoint with
  a database membership lock shared with removal, exact-route NIP-98 and no
  fallback to ordinary publication. Source review found no lock-order blocker.
- [Codex startup policy](CODEX_SUBSCRIPTION_ENFORCEMENT.md): native 0.158.0 policy
  belongs at app-server startup, not thread CODEX_CONFIG. Added an offline native
  artifact test rejecting a synthetic API login without starting any model task.

Initial permission run `36491742128` built the executable but caught a fixture
attempt to clone upstream's non-Clone Config. Fixed the fixture without changing
production Config. [ACP/native run 36492581585](https://github.com/randymy/omarchy-buzz/actions/runs/36492581585)
passed in 3m53s: full ACP build, 995-test target compilation, four denial/mode
tests, 14 reply tests, prior key/auth regressions, four real-adapter discovery
cases, and actual native Codex 0.158.0 rejecting synthetic API login under a
startup ChatGPT restriction. No real account or model task was used. See
[evidence](evidence/acp-policy-subscription-36492581585.json). Provider routing,
real Pro entitlement and effective task billing remain unverified.
Postgres/relay run `36492581271` passed both database tests but caught missing
imports in the HTTP test fixture. Corrected run [36493588467](https://github.com/randymy/omarchy-buzz/actions/runs/36493588467)
at `f8db0ce46b755ec5347e090e89952df5aab109fe` passed: full relay/ACP builds,
two database membership/removal tests, one actual HTTP router test and one
transport test containing eight cases. The full unit suites were not run. See
[evidence](evidence/member-bound-36493588467.json). The endpoint is still an
unsubmitted proposal, unavailable on deployed relays. Four new Python probe
tests and five discovery tests pass locally. No account or installed component changed.

Next: constrain subscription provider routing and validate the complete synthetic
prompt-to-room lifecycle before any real Pro task. Codex and Claude are the
first supported-agent targets, Goose next; these are goals, not certified integrations.

## Full synthetic reply and adapter login rejection (2026-09-28)

[Run 36501371837](https://github.com/randymy/omarchy-buzz/actions/runs/36501371837)
passes the actual patched ACP/relay lifecycle: owner mention, fresh read-only
session, synthetic tool permission rejection, thought exclusion, signed kind-9
reply to the admitted root, and a separate persisted event query. Messaging
conformance and owned-process cleanup also passed. [Evidence](evidence/harness-room-36501371837.json).
The initial run caught a Python path-type error before supervisor startup; fixed
and covered by a full mock startup check. No vendor model was used.

[Run 36501374029](https://github.com/randymy/omarchy-buzz/actions/runs/36501374029)
also passes actual Codex ACP 2.0.0 authentication rejection under native 0.158.0
ChatGPT-only startup config. The ACP SDK wraps the exact native policy denial
in error data; the test now verifies that exact wrapper using locked SDK source.
Native rejection, four vendor-discovery cases and previous ACP regressions also
pass. [Evidence](evidence/codex-adapter-subscription-36501374029.json).
No real account or paid task was used; effective routing/billing remains open.

A product gap was found: the installed panel queries top-level room messages,
so these thread replies are not visible there yet. An eight-row thread view,
signed thread-window reducer and scoped IPC are being implemented. See
[thread design](THREAD_REPLY_READINESS.md). Installed 0.0.6 remains unchanged.

## Native thread view validation (2026-09-28)

Source 0.0.7 implements an eight-reply, depth-one read-only thread pane, scoped
helper IPC, signed request-bound NIP-CW bounds, manual retry and automatic
refresh while the panel is open. It clears on root/room/access/generation loss
and hides with older helpers. Offscreen UI fixtures and manifest validation pass.
Request frames remain capped at 64 KiB; bounded status responses allow 96 KiB
for simultaneous room/thread projections. No agent execution or thread composer
is introduced.

Native ARM64 run `36502926877` passed 111 helper tests (two external fixtures
ignored) and the actual synthetic IPC/send/activation checks. Actual relay
thread validation initially failed because upstream ACP's signed kind-7
reactions have only an event target and no room tag. Sanitized diagnostic run
`36503438982` confirmed that exact shape. Commit `dc3776e` fixes both room and
thread readers, with SDK-built reaction regressions, and `5542ad1` additionally
checks that the root remains in room history while its reply stays in the
thread. An independent source review found no blocker. Corrected relay run
`36503855340` and ARM64 run `36503857736` both passed at source `5542ad1`.
The native run passed 114 helper tests (two external fixtures ignored), plus
synthetic IPC/send/activation. The downloaded artifact's SHA-256, exact source,
architecture and version were checked, and all three isolated process checks
also passed locally outside the socket-restricted sandbox. See
[thread evidence](evidence/thread-room-36503855340.json) and
[native evidence](evidence/helper-arm64-36503857736.json).

Installed helper and plugin are now 0.0.7. The plugin checkout is `4c0a7bc`
(runtime sources match tested `5542ad1`; subsequent commits only updated docs).
Native plugin update, helper service restart, shell restart and panel summon
succeeded. The helper is active/running with core dumps disabled. Shell logs
after restart show no Buzz load error. `plugin list`'s `active` flag only applies
to whole-bar alternatives, not Buzz's service/widget/panel; it is not a panel
health signal. Physical keyboard/display interaction remains unverified.

Rollback is preserved at
`~/.cache/omarchy-buzz/rollback/0.0.6-before-36503857736/` with the previous
binary, hash and plugin revision (`c70d33b`). Configuration, identity, delivery
ledger and relay deployment were preserved. No real agent/model task was run.

## Normal desktop window (2026-09-28)

User requested a normal window alongside the overlay. Installed plugin
`b929332` adds a **Window / Overlay** switch and direct summon payload
`{"mode":"window"}`. One PanelContent instance moves between native
FloatingWindow and PanelWindow, preserving the shared service/draft/selection;
only one presentation is shown at a time. Helper remains the validated 0.0.7
artifact above. Native Wayland synthetic switching/host-close test and the
existing offscreen content check passed. Native update/restart/summon passed;
Hyprland reported a mapped, visible, tiled `Buzz for Omarchy` application window
(836 × 986 on this session). No QML load/type/reference errors were found after
restart. Normal window size/presentation are not persisted, and the existing
bar/Super+B toggle closes an already-open view. Physical keyboard and
multi-monitor interaction remain unverified. See [native behavior](NATIVE.md).

## Subscription routing characterization (2026-09-28)

Manual run [36506274738](https://github.com/randymy/omarchy-buzz/actions/runs/36506274738)
passed both new account-free probes at `ce4a0ca`, with 11 synthetic fixture
tests. Actual Codex ACP 2.0.0 accepted a provider mutation and sent the custom
provider/URL to a scripted native peer; the peer rejected thread creation.
Actual Claude ACP 0.82.0 / SDK 0.3.280 native auth status reports the synthetic
API key even when the disposable home sets `forceLoginMethod: claudeai`.
The first run caught an unrecognized `api_key` status label in our parser;
corrected without treating any status as subscription approval. Both probes
run non-root without an external network interface and with fresh homes.
No login, real credential or model turn was used.

Evidence: [Codex routing](evidence/codex-routing-36506274738.json) and
[Claude native status](evidence/claude-subscription-36506274738.json).
These characterize the controls we need; they are not real Pro acceptance.
The contract is subscription authentication with no automatic API/provider
fallback, not unlimited plan usage or per-turn billing attestation.

A fresh-session-only Codex subscription policy is being prepared as a staged,
uninstalled upstream proposal, using native startup restrictions and supported
cwd-aware configuration/account checks. The corresponding
[Claude proposal](upstream/CLAUDE_SUBSCRIPTION_POLICY.md) is design-only.
Installed plugin/helper remain 0.0.7 with the normal-window addition; no user
configuration, provider credentials, relay or production agent changed.

## GitHub notification pause (2026-09-28)

The user reported excessive failed-run emails. These came from manually
dispatched development checks, including failures corrected in later runs;
they do not report failures of the installed desktop app. New remote workflow
dispatches and reruns are paused. Continue local source work and feasible
checks; do not silently resume remote CI. Account notification preferences
have not been changed. The staged Codex policy proposal is uninstalled and
its build/typecheck/runtime tests remain pending; saving a manual workflow
does not constitute validation.

## Local subscription policy work (2026-09-28)

Saved an uninstalled [Codex adapter proposal](upstream/CODEX_SUBSCRIPTION_POLICY.md)
against the exact pinned upstream revision, with native ChatGPT-only startup,
controlled child environment, per-prompt account/config checks and explicit
denial of provider mutation and imported sessions. Dependency-free execution
of its policy module passed locally on Node 26.9.0, along with 20 existing
Python authentication/routing fixture tests. These checks use synthetic data
and establish neither adapter integration nor actual Pro-account acceptance.

The manual `codex-policy.yml` workflow is saved for future typecheck/build and
adapter tests, but has not been dispatched. Remote CI remains paused. Local
disk has about 160 MB free (and `/tmp` about 19 MB), so dependency installation
and full builds remain deferred; no user files were removed. The installed
plugin/helper, relay and provider accounts are unchanged.

Focused static review found and prompted fixes for a configuration-context
change (the adapter automatically trusted the workspace after the precheck)
and client-supplied MCP processes. The revised proposal preserves existing
workspace trust and rejects client MCP servers/additional directories in its
initial subscription mode. Its advertised login/session/MCP capabilities now
match those restrictions. These fixes still need the full adapter and pinned
native configuration fixtures; static review and policy-module checks are not
a substitute for those gates.

## Remote validation resumed (2026-09-28)

The user explicitly authorized remote tests again. The earlier dispatch pause
is lifted; workflows remain manual-only and account notification settings are
unchanged. First gate: build/typecheck and isolated tests of the Codex policy
proposal against the pinned adapter. No real account or model task is implied.

Codex policy run [36508544990](https://github.com/randymy/omarchy-buzz/actions/runs/36508544990)
passed typecheck, build, module smoke and 42 tests across three selected adapter
files at `c2e2307`. All tests ran in an isolated network namespace without real
accounts or model turns. [Evidence](evidence/codex-policy-36508544990.json).
The next focused run adds actual native config/read compatibility and compiled
adapter denial checks; these are still account-free conformance checks.

## Codex native policy conformance (2026-09-28)

Run [36509294886](https://github.com/randymy/omarchy-buzz/actions/runs/36509294886)
passed build/typecheck, focused tests, actual native config compatibility and
compiled ACP policy denials at `e733acf`. The preceding run caught the native
default ChatGPT URL being rejected; the corrected guard admits only its exact
pinned value. API login, provider mutation and imported-session requests are
rejected through the compiled adapter. Evidence is saved under
`docs/evidence/codex-policy-{native,adapter}-36509294886.json`. No real account,
model turn or installed agent was used. Next: equivalent Claude policy work,
then the controlled harness/adapter integration; real Pro acceptance remains
unverified. Installed plugin/helper remain unchanged.

## Claude subscription policy proposal (2026-09-28)

Saved an uninstalled adapter proposal against Claude ACP 0.82.0 / SDK 0.3.280.
It admits subscription accounts only, removes provider/API login paths, limits
the first version to fresh sessions and rejects steering, imported sessions and
client routing overrides. Independent review caught and closed the direct
steering input path. Native login uses a restricted child environment.

Run [36510233749](https://github.com/randymy/omarchy-buzz/actions/runs/36510233749)
passed TypeScript build and 163 focused tests at `bd43cd4`. These were isolated,
account-free tests, not real Pro acceptance. Additional guarded session
creation/prompt tests and native status/logout environment checks are underway.
The SDK account read is cached per query; the policy requires controlled profile
configuration and does not prove credentials stayed unchanged externally.
[Evidence](evidence/claude-policy-36510233749.json). Nothing is installed.

## Claude session lifecycle validation passed (2026-09-28)

Run [36510783911](https://github.com/randymy/omarchy-buzz/actions/runs/36510783911)
passed the build and all 172 tests at `81eb6aa`, including 13 policy tests.
Fake SDK fixtures now cover accepted session creation, rejection cleanup,
account change/read failure before prompt enqueue, and client overrides denied
before query creation. Native auth status/logout use the restricted environment
in guarded mode; normal logout retains its original call signature after the
preceding regression test caught the changed argument shape.
[Evidence](evidence/claude-policy-36510783911.json).

Both subscription guard proposals remain uninstalled and unsubmitted. Remote
checks are authorized and manual-only. No production relay, identity, provider
account or installed plugin/helper changed. Next concrete gates:

1. Validate the compiled Claude adapter and native login interface account-free.
2. Connect the guarded adapters to the isolated Buzz ACP harness using the
   reviewed permission, identity-isolation and room-membership proposals.
3. Validate target ARM64 artifacts and controlled profile/service lifecycle.
4. Perform an authorized real subscription acceptance flow before claiming Pro
   support or enabling normal room-agent launches. Preserve cached-account and
   externally mutable configuration limitations in the deployment contract.

## Username-first message headers (2026-09-28)

User requested usernames instead of abbreviated keys plus Participant. Messages
and thread replies now use verified current-room recipient profile names. Full
keys remain available on hover; exact-key mentions are unchanged. Unknown or
blank names fall back to a short key. Explicit recipient room scope prevents
labels carrying into another room. The synthetic author-name test and full
offscreen panel check passed. This UI-only change does not require a new helper
binary. The helper still limits recipient profiles to 20 current members.

## Installed reply styling and confirmed relay blocker (2026-09-28)

Installed plugin `665603d` uses native `Ui.Button` for View/Hide replies and
Refresh replies. Thread and full-panel offscreen checks passed. Username lookup
on the actual selected room returned its signed profile name; neither names nor
keys are hard-coded in the UI.

ARM64 workflow [36511830911](https://github.com/randymy/omarchy-buzz/actions/runs/36511830911)
passed formatting, release tests, build and isolated IPC/send/activation checks.
Its exact `665603d5158e2a94e44851ca4e9e679ca1e157da` helper was verified against
artifact provenance and SHA-256
`d51d64cbbe86a0b9104e551b38313c1a2693ab541abcfbbb38484eb28d8afa7f`,
installed, and the service restarted. Previous binary is preserved locally under
`~/.cache/omarchy-buzz/rollback/before-36511830911/`. Version remains 0.0.7;
this is a diagnostic development build, not a release.

An authenticated read of an existing thread now confirms the exact static error
`thread_missing_bounds`. No message or agent task was sent. Deployed Buzz
`8342dfc` has no NIP-CW thread-window implementation: it interprets the query as
a legacy depth-limited query and never emits signed kind-39007 bounds. The
plugin must not turn this into an empty thread or silently weaken validation.
Replies remain unavailable on this deployment.

Next: prepare and rehearse the upstream relay upgrade described in
[RELAY_UPGRADE.md](RELAY_UPGRADE.md). The source gap contains 22 migrations, so
production must not be upgraded by blindly pulling the mutable main image.
Only container names/images/health were inspected remotely; no relay, database,
identity, environment or proxy configuration was changed.

## Relay upgraded; live replies verified (2026-09-28)

Completed the reviewed relay upgrade to upstream `781d395` using its immutable
ARM64 image. Database migrations and both target startup and old-image restore
were rehearsed privately first. Production cutover used a consistent backup and
separate copied volumes, preserving the community URL and relay identity.
Backup checksums, all four service health checks and 49 successful migrations
passed. The original project remains stopped with its data retained.

The installed helper now reads both recent thread roots successfully: snapshots
contain zero and two replies, replacing `thread_missing_bounds`. These reads
sent no messages or agent tasks. `thread_completeness_unknown` remains honest;
thread composition, pagination and nested-reply coverage are not implemented.
Native themed reply buttons and verified profile-name labels remain installed.

Active deployment, private backup locations and recovery constraints are in
[RELAY_UPGRADE.md](RELAY_UPGRADE.md); sanitized production evidence is in
[evidence/relay-cutover-2026-09-28.json](evidence/relay-cutover-2026-09-28.json).
Do not restart the old deployment or discard the newer data during rollback.
Subscription guard proposals remain uninstalled; the pending ACP gates above
are unchanged.

## Compiled subscription adapters and Buzz discovery passed (2026-09-28)

Run `36516177558` passed the compiled Claude policy checks, native CLI
subscription-login help check, build and focused tests at `acab26f`. SDK 1.5.0's
auth error prefix was corrected in the probe after the first run exposed the
assertion mismatch. Native CLI is 2.1.280; SDK is 0.3.280. No login was started.

Run `36516179113` passed full proposed Buzz ACP compilation/unit checks, all 10
terminal-auth subprocess tests, and real compiled guarded-adapter discovery.
The integration review caught missing `CODEX_HOME` / `CLAUDE_CONFIG_DIR` in the
auth subprocess allowlist. The updated proposal preserves these controlled
paths across discovery/login/reconnect without forwarding credential markers.
Codex offers only ChatGPT login; Claude offers only subscription terminal login
when requested. No session or model turn was created.

Sanitized evidence is saved under `docs/evidence/{claude-policy-adapter,
claude-policy-native}-36516177558.json`, `guarded-harness-36516179113.json`,
and `acp-profile-auth-36516179113.json`. Proposals remain uninstalled and
unsubmitted; production is unchanged. Next gates: target ARM64 artifacts,
controlled profile/service lifecycle and then real subscription acceptance.
Do not claim discovery alone completes agent room collaboration. Local disk is
still constrained; use remote builds. The new failed local fixture build was
removed without deleting prior caches or user data.

## ARM64 authentication preview staged (September 28)

Manual workflow `36518401395` passed at
`043668cd35f77ff7fe004d16dc7043d9a42ac598`: patched Buzz ACP unit checks,
compiled Codex/Claude guarded discovery and the actual ARM64 Claude native
subscription-login help check. All seven Buzz proposals are included, including
membership-bound publication; there is no legacy endpoint fallback. The bundle
contains notices and provenance and omits vendor runtimes pending locked setup.

Downloaded and verified archive/manifest digests, source revision and all nine
proposal hashes against this checkout. Bundle is staged beneath
`~/.cache/omarchy-buzz/agent-previews/36518401395/agent-preview/agent-preview-arm64`.
Both private profiles were prepared with the launcher on this ARM64 machine.
No credentials were imported, login started, account verified, session created,
model invoked or room-agent service enabled. Production messaging is unchanged.
Sanitized evidence: [agent-arm64-preview-36518401395.json](evidence/agent-arm64-preview-36518401395.json).

Target hydration is blocked by approximately 300 MiB free disk. Added a tested
preflight floor (1 GiB Codex / 2 GiB Claude on bundle/profile filesystems) before
npm can replace a runtime. The actual target invocation safely refused with
`runtime_setup_insufficient_disk`. Do not repeatedly retry or fill the disk.
GitHub download needed a home-cache TMPDIR because /tmp is also full. No further
user files or caches were removed in this staging pass.

Fresh source checkout and non-overwriting helper/unit installation are now
explicit in the public documentation. The current release-gate list distinguishes
messaging from later ACP work. Nine launcher tests, four packaging tests, native
manifest validation and shell syntax validation passed. Marketplace submission
remains prepared but unsubmitted; resource-bound, notice and desktop acceptance
gates remain. Next: obtain disk headroom, hydrate/verify target runtimes, then
interactive subscription acceptance; independently finish messaging release gates.

## Target runtimes ready; native sign-in opened (September 29)

Try Omarchy enlarged the virtual disk to 64 GiB and expanded ext4 on boot.
After setup, approximately 38 GiB remains available. Both vendor runtimes were
hydrated from the staged bundle's original locks with lifecycle scripts disabled.
Package versions and native runtime hashes passed against the ARM64 build report.
Restricted-network attempts failed DNS; explicit network-enabled retries passed.

On this machine, the compiled Buzz harness and adapters expose only `chat-gpt`
for Codex and `claude-ai-login` for Claude. Authentication-method validation now
rejects incompatible types, duplicate IDs and discovery lists lacking the method
used by the login command. npm retries/timeouts are bounded. Eleven launcher
boundary tests pass; no provider credentials were inspected or imported.

A native Omarchy terminal was launched with a private local wrapper for sequential
ChatGPT and Claude subscription sign-in. Completion is not observed or certified;
do not infer a logged-in Pro account or successful model execution. Its local
wrapper is beneath the staged run directory (`sign-in.sh`); no credentials or
login output are stored in the repository. The installed messaging socket is
active. No room agent, production relay change or model task was initiated.
Evidence: [agent-target-setup-2026-09-29.json](evidence/agent-target-setup-2026-09-29.json).

Independent notice review confirmed the staged Buzz workspace crate manifests,
lock and root license match pinned source. Three exact registry notice sources
remain unavailable locally: nostr 0.44.7, bitcoin-io 0.1.4, bitcoin_hashes 0.14.1.
Older cached versions cannot supply their provenance. Preserve inventory review
flags; the bundle is still experimental. Next: observe user-controlled sign-in,
verify subscription admission without API fallback, and advance upstream gates
before any supervised room-agent acceptance. Marketplace remains unsubmitted.

## Codex generated profile links fixed (September 29)

The first interactive login stopped before authentication with
`profile_tree_unsafe`. Actual discovery had created four native command shims
in `provider/tmp/arg0/codex-arg0*/`; the blanket link prohibition rejected its
own runtime output. Added a narrow exception for those four exact names/paths,
owned by the current user and pointing directly to the recorded native Codex
binary with a matching SHA-256. Arbitrary targets, modified binaries and
configuration links remain rejected. No existing profile files were removed.

Twelve launcher tests pass, including rejection of alternate targets/tampering.
Actual target discovery followed by another status/profile check passes. Reopened
the native sign-in terminal. Provider login completion remains unverified; no
agent task or API-billed operation was started.

## Native Codex login handoff (September 29)

Browser sign-in opened but Buzz exited `auth_authenticate_failed`; the subsequent
localhost callback could not connect. Source inspection found a generic 60-second
ACP request deadline inside the nominal ten-minute authenticate operation. That
is a likely cause, not a timed trace of the user's failure. No callback URLs or
authorization codes were saved. The preview now invokes the verified native Codex
binary's subscription-only login directly in the same isolated profile; installed
help confirms syntax. Claude retains the terminal-auth handoff. The upstream ACP
timeout remains unresolved and should be corrected separately.

Browser startup also creates legitimate fontconfig and Chromium singleton links.
Recursive profile validation now excludes only the contents of real current-user
home/.cache and config/chromium directories; their roots cannot be links. Provider
configuration links remain rejected. This is not isolation from same-user code.
Fifteen tests and target profile/status recheck pass. A fresh native sign-in
terminal was opened. Login completion/account entitlement still unverified.

## Codex ChatGPT login confirmed (September 29)

User completed native sign-in. The verified bundled Codex binary, run with the
same dedicated CODEX_HOME and forced ChatGPT login setting, returned success
and the native ChatGPT-login status. Only the classified boolean was reported;
no credential files or raw account output were inspected or saved. This confirms
the authentication route, not a specific Pro tier or successful model execution.
Claude sign-in and room-agent acceptance remain unverified.

## Existing native profile selection (September 29)

Preview CLI now supports explicit --profile-mode existing and optional absolute
--provider-directory alongside the preserved separate-profile default. Clean
HOME/work/cache and provider environment filtering remain. Credentials are never
copied; native tools resolve them through CODEX_HOME/CLAUDE_CONFIG_DIR. Added
bounded auth-status classification without exposing raw account output.

The default existing Codex profile reports ChatGPT login through the verified
native CLI. Existing Claude native status did not confirm subscription login;
review identified native settings could invoke credential helpers. Added a
preflight rejecting hooks/env/provider/helper overrides and unsafe paths before
future native probes. The existing Claude profile now correctly reports
existing_settings_review_required; no settings were changed. Do not claim native
status guarantees zero provider-managed side effects or establishes model billing.

Eighteen launcher tests pass; model/room agents remain disabled. User-facing
selection is CLI-only for this experimental stage; no QML account selector or
saved default was added. See AGENT_PREVIEW_SETUP.md and sanitized evidence
existing-profile-check-2026-09-29.json. Next: review Claude settings compatibility
without weakening subscription guards, then actual guarded session acceptance
once upstream room-agent gates are resolved.

## Both existing native subscription routes confirmed (September 29)

Claude's compatibility gate was an existing SessionStart hook. No hook command
or user settings were changed. Pinned native CLI help exposes --setting-sources
and --settings. Added a settings-free, hooks-disabled auth-status command and
an account-free fixture containing synthetic SessionStart/apiKeyHelper commands;
neither executed. Scoped the user-hook exception to auth-status only; managed
hooks and API/provider/helper overrides remain blocked. Existing-hook discovery
and login are not thereby enabled.

Native Claude status now reports loggedIn, firstParty, nonempty subscriptionType
and no API key/token source. Combined with the prior Codex ChatGPT check, both
existing native profiles support subscription-status reuse without new login or
credential copying. No raw account output, credential content or tier was saved.
Nineteen unit tests and the pinned native status fixture pass. These are native
status reports, not model-turn billing or room-agent acceptance. Remaining work:
validate existing-profile adapter/session behavior, upstream publication and
permission gates, then the room-agent demo; no agent services are enabled.

## Existing profiles pass adapter discovery (September 29)

Both compiled guarded adapters now pass Buzz auth-methods discovery with the
existing native profiles: chat-gpt for Codex and claude-ai-login for Claude.
Codex requires normal host profile access for its runtime files; read-only
sandbox startup failed and host execution passed. No config file was rewritten.
The native config/read probe additionally confirms forced ChatGPT, default/OpenAI
provider and absence of custom provider definitions or endpoint overrides in the
controlled work directory. These checks send no prompt and create no session.

Claude discovery with synthetic existing SessionStart hooks passed inside a
loopback-only network namespace without executing the hook. The user-hook
exception is now scoped to auth-status and auth-methods; login/session acceptance
is still separate. The real existing-profile discovery then passed. Tests and
reproduction probes are checked in. Evidence: existing-adapter-check-2026-09-29.json.

Prepared an independent upstream auth-timeout patch so ordinary agent-owned
browser login can use its advertised ten-minute window instead of the generic
60-second transport timeout. It is uninstalled/unsubmitted; apply checks passed,
but Rust compilation and delayed-process acceptance remain unrun. Our verified
native-login path remains installed. No production relay or room-agent service
changed. Next gates are real session permission/subscription admission and the
unmerged relay publication interface; discovery alone does not complete them.

## Codex live session admission passed (September 29)

Added a bounded no-prompt admission probe and three synthetic-peer tests. It
verifies bundle/runtime, reads effective native config, refuses custom routing
and configured MCP/hooks/plugins/projects/skills, initializes ACP, requires API
login rejection, then requests a session in an empty private temporary workspace.
All ACP client permission requests are cancelled and other client operations
refused. Payloads, account output and session IDs are not logged. Child process
groups are terminated after the result; native empty-session metadata may persist.

The dedicated signed-in Codex profile passed on the actual host: routing/integration
preflight, initialization, API auth rejection and session/new all succeeded.
Sandboxed attempt rejected admission; normal-access retry passed. No model prompt,
relay event, native tool action or room-agent service was requested. The native
process can perform account/config operations during admission; do not call this
read-only or proof of billing for a model turn. Evidence is saved in
codex-session-admission-2026-09-29.json. Existing Codex discovery remains verified,
but its session-level config has not been certified by this separate-profile test.

Claude session/new remains deferred: SDK query spawns native CLI before final
account admission, and user/managed hooks need session-level validation. Discovery
hook tests alone are insufficient. The new probe refuses Claude sessions outright
until that gate is addressed. Three admission fixture tests, 19 launcher tests
and four native-config tests pass. Upstream relay publication remains unresolved.

## Live subscription responses and authentication deadline (September 29)

Codex's separate ChatGPT profile and Claude's existing native subscription profile
both passed actual guarded model smoke tests: initialize, reject API login,
create session, return exact fixed response, finish normally. No room was used,
no agent service enabled, no client permission request arrived. These results
prove the tested subscription route/model response, not independently audited
native tool behavior, plan tier or billing receipts. Evidence lives in the
respective `*-subscription-smoke-2026-09-29.json` files.

Claude session-start hooks were tested in a loopback-only network namespace:
ordinary adapter ran the synthetic hook; guarded adapter rejected the missing
subscription without running it. This does not isolate suppression from account
rejection or independently prove hook behavior in an admitted session. Source
inspection separately establishes guarded SDK `settingSources: []`. The admission probe now supports Claude
subject to managed-hook/provider/MCP/plugin preflight. This supersedes the earlier
Claude-session deferral. Five synthetic admission tests exercise the probe, including rejection of
early and cross-session response text. Both live fixed-response checks were
repeated successfully after this independent-review correction.

Manual ARM64 run 36582892134 at 21b36af passed all eight proposed Buzz patches,
both guarded adapter builds and native packaging. An actual synthetic ACP login
lasting 65 seconds passed, closing the generic 60-second timeout regression.
The downloaded archive digest matches its sidecar; no replacement was installed.

Remaining room-agent blockers include unmerged harness key isolation and tool
permission changes, lifecycle/room acceptance, and the publication contract.
The user has been asked whether ordinary Buzz room permissions suffice or the
stronger atomic membership-removal guarantee is required. No answer yet; no
legacy fallback or patched production relay has been deployed. Release notice
evidence and packaging validation are being completed independently.

## Upstream alignment and ordinary relay conformance (September 29)

Refreshed official Buzz main; it remains 12670bd. Prepared a focused WebSocket
PR packet at `docs/upstream/WS_PR_SUBMISSION.md`, validated on that exact target
with 21 focused Rust tests and formatting. Existing upstream PRs 4212 and 3964
address adjacent surfaces rather than these shared-client queue bounds.
Permission to send the draft using a contribution-only fork is pending; no
upstream message, fork or PR has been created.

Source inspection also found the open keyless broker stack #6922/#6967. The
review is in `docs/upstream/KEYLESS_UPSTREAM_REVIEW.md`. It may supersede a
long-term local signing-key path, but still passes scoped broker credentials
to children and lacks a completed-turn harness reply. It does not close native
permission or subscription-policy requirements and is not merged.

Manual conformance run 36587419111 at 5122750 is testing ordinary `POST /events`
with synthetic agents and a disposable relay. The workflow retains member-bound
as its default and labels selected-contract evidence explicitly. Neither mode
changes the product policy or production relay. Membership removal is not
covered by this reply-persistence scenario.

## Pause checkpoint — September 29

User requested a pause for a couple of hours. Working tree was clean before
this checkpoint; all implementation, evidence and contribution plans are saved.
The installed messaging plugin/helper and Mac mini relay were not changed in
this work period. No local agent service or long-running build must remain up.

GitHub run [36587419111](https://github.com/randymy/omarchy-buzz/actions/runs/36587419111)
is still in progress independently of this workstation. It tests ordinary
publication with synthetic credentials/agents; no real subscription usage or
production relay is involved. Leave it running. On resume, inspect its result,
download sanitized evidence, and address any concrete failure before broadening
tests. ARM64 package run 36584446129 and auth-deadline run 36582892134 passed.
All 71 Python regression tests passed locally, as did five session-correlation
tests and target packaged-helper IPC checks. Both live subscription fixed-response
checks passed after session-correlation review.

Two requested decisions remain unanswered: ordinary Buzz versus stronger atomic
publication semantics for the product, and permission to send the prepared
WebSocket draft PR using a contribution-only fork and signed-off commits. Do not
interpret elapsed time as approval. No upstream fork, PR, comment, marketplace
submission, release tag or room-agent enablement occurred. Resume with the saved
WS_PR_SUBMISSION and KEYLESS_UPSTREAM_REVIEW plans rather than rediscovering them.

## Resumed: ordinary signed replies passed

Run 36587419111 completed successfully at 5122750. The isolated real-relay
fixture accepted a synthetic mention, ran the proposed six-patch ACP harness,
verified its signed reply, queried the persisted event and projected it through
the plugin's thread reducer. It used existing upstream `POST /events`, with no
member-bound relay patch. Fixture cleanup completed. Evidence is in
`evidence/ordinary-replies-36587419111.json`. This closes ordinary-route
reply-persistence conformance, not removal semantics, real-provider integration
with a room, or upstream adoption. No production changes were made.

## Ordinary private-room HTTP revocation passed

Run 36611201645 at fde56e6 passed both messaging and synthetic harness-reply
conformance. A current private-room member received HTTP 200 with the exact
accepted event ID. After owner-visible removal, a freshly signed request received
HTTP 400 with the exact membership rejection. Transport errors cannot satisfy
the negative assertion. Signed reply persistence/thread projection and cleanup
also passed. See `evidence/private-room-revocation-36611201645.json`.

This is sequential ordinary membership enforcement, not a concurrent-removal
guarantee or open-room revocation test. No product contract/default, installed
helper, production relay or room-agent service changed. Upstream main refreshed
to 8519db1; its new NIP-FI authentication behavior is under source review before
any dependency update. The shared WS client and ACP paths are unchanged.

## Current upstream admission review complete

Source review of 8519db1 finds plain NIP-42/NIP-98 compatible in the default
FI-off mode; FI-enforce requires an assertion the helper does not support.
Deny-protected intentionally blocks messaging. The helper currently reads only
the NIP-11 signer, so it does not pre-detect FI enforcement. This is not runtime
certification or an adopted dependency update. Exact sources and limits are in
`upstream/BUZZ_8519DB1_COMPATIBILITY.md`. Shared WS/client and ACP files remain
unchanged, preserving the focused contribution's source basis.

No GitHub test remains running from this work period. Both ordinary reply
conformance and subsequent private-room revocation conformance passed, and the
working changes/evidence are committed. The requested publication-contract and
upstream contribution-fork/sign-off decisions are still pending; no upstream
submission or production agent deployment occurred.

## Approved contract and upstream draft submitted

The user approved ordinary Buzz room permissions for the first release and
the contribution-only fork/signed-off draft submission. These decisions are
no longer pending. Stronger atomic member-bound publication is optional future
work; no silent route fallback or weakening of the other agent boundaries is
authorized.

[Upstream draft PR #7976](https://github.com/block/buzz/pull/7976) is open from
`randymy/buzz:omarchy-buzz/ws-resource-limits`, head 7c75297 on base 8519db1.
DCO passed. Independent source review found no blockers. Full workspace/native
acceptance and human test confirmation remain outstanding; the PR stays draft
and carries no review-completed marker. The plugin/helper still pins official
upstream, and no production relay, helper or room-agent service was changed.

## Ordinary ARM64 bundle and packaging follow-through

Manual ARM64 agent run 36619625452 at 0991c2f passed. The build omits the
member-bound patch, retains subscription/key/permission/auth-timeout guards,
and tests the ordinary single-attempt reply transport. New manifests label
ordinary `/events` explicitly. Artifact download/digest review remains next;
no installed bundle or agent service has changed.

Helper packaging now selects system D-Bus with Rust crypto instead of keyring's
vendored feature. Cargo's resolver removed seven unused packages, including
OpenSSL source/bindings and foreign-types; no package version/checksum was
added or changed. Local dependency download then hit the existing broken Hermit
registry cache, so compilation is delegated to the fresh CI environment. The
ARM64 workflow now checks actual libdbus linkage and isolated Secret Service
enrollment before producing a new archive. Runtime verification remains pending
and the installed helper is unchanged.

## Verified ordinary bundle and system D-Bus helper

Ordinary agent bundle 36619625452 has verified archive/manifest checksums and
explicit `/events` metadata; evidence is saved in
`evidence/ordinary-agent-arm64-36619625452.json`. It remains a synthetic
experimental build, not an installed production agent.

Helper ARM64 run 36621010979 at 8928adc passed all build, IPC, private keyring
and system D-Bus checks. Its downloaded artifact passed version, actual
libdbus linkage, IPC, inherited-socket restart and private Secret Service
enrollment/retrieval tests on Omarchy. Tests used temporary resources and
synthetic identities. Archive and all notice-text hashes match; inventory is
245 packages/14 review flags, down from 252/19. See
`evidence/helper-package-36621010979.json`. The installed helper is unchanged.
The dangling Hermit registry cache was restored from the saved September 26
archive using safe tar extraction; no dependency upgrade was performed.

Manual run 36621707596 tests the exact submitted WS contribution 7c75297 in
Buzz's actual workspace. Check its result before claiming workspace validation.
The upstream PR remains draft pending its documented review gates.

## Workspace and x86-64 checks passed

Run 36621707596 passed all 21 affected library tests in the real locked Buzz
workspace at submitted contribution head 7c75297. The draft upstream PR body
now links this evidence; full workspace CI/native/human confirmation remain
outstanding. Run 36622093137 at b96d140 passed all three validation jobs,
including x86-64 helper Rust/IPC/private keyring tests with the system D-Bus
change, native manifest validation and isolated WS/ACP policy/terminal fixtures.
Neither run used real provider credentials or production relays. Evidence is
in `evidence/ws-workspace-36621707596.json` and
`evidence/x86-validation-36622093137.json`.

## Observed-removal regression passed; work saved

Added a handler-level completed-reply suppression test to the staged harness
reply contribution. Initial run 36623181009 caught an invalid fixture missing
its in-flight TaskMeta; correction d736929 registers the task and scope owner.
Run 36623681719 passed the corrected regression, existing security/transport
checks, auth deadlines, adapter probes and preview packaging. It uses the
approved ordinary seven-patch series; no member-bound endpoint. Evidence is
`evidence/observed-removal-36623681719.json`. Five package-preview tests pass
locally. No new production relay/helper/agent installation or model use occurred.

All manual runs from this work period have finished. Current upstream draft
is https://github.com/block/buzz/pull/7976, with exact workspace evidence in
its description. Remaining product work: upstream review/adoption of WS and
ACP/adapter interfaces; supervised room-agent lifecycle and execution scope;
integrated subscription room acceptance; distribution review and remaining
desktop acceptance. Normal room permissions and contribution-only fork/sign-off
are approved and must not be asked again. The existing installed messaging
client remains available. Do not claim the full agent product is released.

## 0.0.8 installed — September 29 afternoon

ARM64 run 36627997783 and x86-64 validation 36627997557 passed at
31c6fe649f61a4d234836a2b06ca2561c902c21f. The isolated real-relay messaging
run 36627466468 passed at fd0b77a, including signed thread replies, exact ACK,
idempotent replay and persisted thread history. No production test messages
were sent. See the corresponding JSON in `docs/evidence/`.

The downloaded ARM64 package passed checksum, package metadata and version
checks, then actual local IPC, send-scope, inherited-socket lifecycle and private
Secret Service tests. The native UI was updated first, then `scripts/helper-install`
installed the helper with a backup at
`~/.local/share/omarchy-buzz/backups/20260929T204731.462590Z`.
The live helper subsequently reported authenticated with `thread_send` capability.
MemoryMax remains 256 MiB and core dumps are disabled. Identity and relay config
were preserved. The installed optional desktop entry passed actual GIO argument
parsing and launch; Hyprland confirmed the Buzz normal window was mapped.

Thread composition keeps independent room/thread drafts. Delivery receipts identify
the original scope; discarding an uncertain draft clears only that draft, even
when another room is selected. Unavailable roots disable replies without changing
the destination. New thread ledger entries require 0.0.8; preserve the ledger and
do not downgrade to 0.0.7 after sending thread replies.

Usable today: the messaging development preview. Still not shipped: supervised
subscription room agents, a public release, or a community marketplace listing.
The upstream WS draft is PR 7976. The permission contribution now includes four
passing real ACP session-path fake-peer tests; the seven staged patches apply in
order, but they are contribution prototypes, not installed production dependencies.

## Stock Codex room acceptance passed — September 29 evening

The owner approved an isolated-workspace first agent. Build 36639519388 passed
for unchanged Buzz 781d395 (buzz-acp, buzz CLI and buzz-admin). Official npm
Codex ACP 2.0.0 and Codex 0.158.0 were installed with scripts disabled. The native
wrapper forces ChatGPT login and reuses the already signed-in separate profile.
No provider API credentials or normal HOME/desktop session enter the sandbox.

A dedicated Buzz identity was generated using upstream buzz-admin, stored in
Secret Service and added to the approved private room. One startup attempt failed
before agent execution because this bwrap lacks --preserve-fds. The corrected
launcher uses a memfd containing --args options; synthetic checks cover the
key handoff without putting its value in process arguments or disk files.

The successful owner mention asked the agent to read a harmless workspace marker.
It returned the exact marker in a signed reply to the same thread. The installed
0.0.8 helper verified and projected that exact reply. Evidence is
`evidence/stock-codex-room-2026-09-29.json`. This is actual subscription room
acceptance, not the earlier independent provider and synthetic-relay checks.

The transient test unit was stopped and replaced with the manually started
`omarchy-buzz-codex.service`, memory-limited to 2 GiB and 128 tasks, with core
dumps disabled and whole-cgroup cleanup. It is not enabled at login. Per-turn
limits are 180 seconds absolute and 60 seconds idle. It has its own workspace,
not another project's checkout. Stock agent tools hold their dedicated Buzz signing key;
room/owner filters route input and do not restrict all possible signed events.
Shared network and provider credentials inside the dedicated profile remain
explicit trust limits. Do not present this as a hostile-code or network sandbox,
a future vMachine authority layer, human approval UI, or full agent-state dashboard.

## Running UI upgrade corrected

The operator reported `Incompatible helper` despite matching 0.0.8 files.
`omarchy restart shell` followed by normal-window summon resolved it. A targeted
window capture confirmed authenticated rooms and messages in the approved private
room. The
earlier helper/socket verification did not establish that old compiled QML had
unloaded. Future upgrades must include the actual rendered-window check.

## Usernames and inline mentions corrected

A room-open burst sends history and recipients into a one-slot helper command
queue. Recipient rejection as request_busy previously left names and mentions
unavailable permanently. The UI now retries that read at most twice, scoped to
room, helper instance and generation. The actual Process fixture rejects the
first lookup and verifies recovery without duplicate message sends.

Composer @ completion uses only the current verified room roster. Click or
Tab/Enter attaches an exact key and inserts its readable token. Duplicate names
receive a distinguishing key suffix. Inline targets are removed when their tokens
are deleted or an unchanged draft is acknowledged; explicit picker selections
remain independent. Rendered tests cover duplicate names, exact submission keys,
deleted tokens, acknowledgment cleanup, emails, missing/foreign recipients and
room switching. No model task was used to test these UI changes.

## Codex reply visibility and native reaction follow-through

The user's September 29 18:16:45 CDT message carried the correct Codex `p`
mention. The stock agent replied 18 seconds later in the correct thread:
root `c6ac01443861699fff2693f415343cf139e8414c1fe8d8383f44227ec255c9b6`,
reply `ec38ad8828267776880f4166d33e6c67b288567948b0cb65bf9b141dad657de1`.
Both the upstream CLI and installed helper's verified thread projection returned
the response. No replacement task or test message was sent. The room service
was active. The UI could expand a bottommost thread below its visible viewport.

Upstream `crates/buzz-acp/src/pool.rs` uses signed kind-7 👀 for queued and 💬
for actively prompting; the cleanup guard removes both when the turn ends.
These are cosmetic reactions, not proof of successful completion or reply counts.
The helper now projects observed distinct-author counts from its existing bounded,
verified history auxiliary set, applies reaction deletions, and suppresses uncertain
authority. It does not introduce a separate reaction polling CLI, raw events in QML,
or a new Buzz protocol. Thread rows currently omit reaction metadata. Empty counts
are not a completeness claim; absent metadata remains compatible with older helpers.

ARM64 run 36646298882 passed native tests, IPC and private keyring checks.
The downloaded package passed its digest/version checks and isolated socket
checks on this machine. It was installed with backup
`~/.local/share/omarchy-buzz/backups/20260930T003325.465724Z`.
The installed binary SHA256 is
`f6b8f6d6c870828152b26110984456a4023f6e53530719a1cf31cabedf30eda7`.
A fresh authenticated helper read returned the user's exact reply and observed
zero remaining 👀/💬 reactions for the completed turn. The shell was restarted;
the normal window was visually checked authenticated. The expanded last-message
viewport and snapshot reaction rendering were validated in a rendered synthetic
fixture; no new production turn was generated for these tests.

## Quiet background updates

The displayed lists were replaced on every status frame, including identical
five-second history snapshots. The eight-second thread timer also called the
initial-open path, clearing replies and toggling loading on every poll.
Same-scope refreshes now retain the validated snapshot while loading; errors,
revocation, room/identity changes and unavailable results still clear it.
Unchanged catalog/history/thread/recipient projections retain their model identity.
The message view uses keyed rows so actual additions and reaction changes update
existing delegates without rebuilding the conversation. Background updates never
invoke the explicit thread-reveal scroll action.

The rendered thread regression verifies repeated snapshot identity, quiet loading,
new-message delegate retention, unchanged scroll position and open-thread retention.
Mention, thread-send and author-name checks passed. No helper or relay change and
no production message/model turn was needed.

## Periodic room check no longer blanks the panel — September 29 night

The operator still saw the current page flicker after `388d3d6`. A passive
`ui-bridge` subscriber recorded the installed 0.0.8 helper for 75 seconds:
every ~31 seconds `auth.rs` starts its joined-room check and publishes
`catalog=loading` with no rooms, `history=unavailable` and
`recipients=unavailable`, restoring them over the next ~2 seconds. The panel
mirrored each step: room list, messages, names, the open thread and the
composer disappeared, and the composer stayed in a stale reply mode. `388d3d6`
covered the 5-second history and 8-second thread polls, not this path.

`d0e5299` keeps the displayed snapshots within one authenticated helper scope
until the helper's views are re-established in order: catalog, history,
roster, open thread. Removal from the room list, failed checks, read errors,
disconnects and scope changes still clear. An unfinished check ends after 20
seconds. A submission made during the check is held and written once after
the helper can validate it; if the check fails it becomes a known failure with
the draft retained, never an uncertain send. Busy refreshes of an already
displayed history or roster no longer hide it.

Three earlier expectations changed deliberately: the default preview, activity
and room-activity fixtures asserted that `catalog=loading` empties the
conversation, roster and bar count. They now assert retention.

New checks: `scripts/preview --catalog-refresh` (rendered, replays the recorded
frame sequence plus removal, failure, read error, refused thread and
disconnect) and `scripts/preview --catalog-refresh-send` (Process fixture;
held submission order). All twelve preview modes pass.

Installed at `d0e5299` with a shell restart. Twelve captures of the real window
across two live room checks were pixel-identical. That live check ran in an
empty room, so it proves stable rooms, header and composer; message, scroll and
open-thread retention are proven by the synthetic rendered test only. No
message was sent and no helper, relay or agent change was made.

This is a UI-side accommodation. The helper should stop tearing down its views
for a background room check; until then sends and thread reads are unavailable
in the helper for the ~2 seconds of each check.

## Thread panel and denser layout — September 29 night

The operator confirmed the reference behavior: threads open to the right in
both Buzz Desktop and Slack, which keeps the room followable. They also asked
to keep this plugin's density rather than Slack's spacing, and to make refresh
actions small controls instead of rows.

`4b14cda` replaces the inline reply accordion with a right-hand thread panel
(root, reply count, replies, its own composer). At 1100 units and wider the
room list, room and thread show together; below that an open thread hides the
room list; below 640 the thread replaces the room with a back control. The
presentation is split into `BuzzMessage.qml`, `BuzzComposer.qml` and
`BuzzScroll.qml`.

The service still has one active destination. `composeScope`, `updateDraftFor`,
`canSendFor` and `submitFor` select it from whichever composer is used, so the
delivery ledger, scope fences and uncertain-send lock are unchanged. Closing a
thread from the panel returns the destination to the room; an involuntary loss
of the root still leaves the reply destination in place and unsendable.

Also changed: Enter sends and Shift+Enter adds a line; the conversation opens
at and follows the newest message unless the reader scrolled up; short times
with day dividers and grouped headers; `↻` header icons for refresh; status
rows reduced to one header line, captions and tooltips. The recipient picker
moved behind the composer's `@` control.

All twelve preview modes pass with no scene warnings. `--thread-replies` now
checks the panel position, follow-newest and reader-position rules, and the
close control. Installed at `4b14cda` with a shell restart; the real window
was captured rendering the new layout in an empty room. Opening a thread and
sending a reply against the real relay were not exercised by the maintainer:
no production message was sent and the operator's window was not driven.

Still helper-bound: reply counts on room messages (every message offers
`Thread ›` because the helper does not project thread summaries), more than
eight replies, older history, live updates, and direct messages. DMs remain
excluded by DESIGN.md; the catalog admits only `stream` rooms. The selected
room is not remembered across shell restarts.

## Helper re-checks joined rooms without blanking — September 29 night

Branch `quiet-room-check`, not installed. The helper's periodic joined-room check
now keeps the published catalog, history, roster, open thread and activity, and
their polls, while discovery runs; sends and thread reads stay available. Only
the first check after authentication publishes `catalog=loading`. On success a
room that left the joined set is handled like an access denial: its history,
roster and thread become `*_access_denied`, its jobs stop and a pending send in
it becomes delivery-unknown; other rooms keep everything. Tradeoff: a removed
room used to vanish the moment a check started (as part of the blank); it now
stays listed until the check completes, at most the 15-second discovery timeout.
A failed or timed-out check still clears every dependent view. The panel's own
retention logic is unchanged.

## Reply counts on room messages — September 29 night

Room history now requests NIP-CW `kind:39005` thread summaries. The helper
accepts one only when it is signed by the pinned relay identity, has exactly one
`e`, `d` and `h` tag (`e` = `d`, this room) and typed content, and names a row on
the same page; anything else rejects the whole page, as unmatched edits and
reactions already do. The newest summary per row is projected as a bounded reply
count (direct replies, matching the depth-1 thread panel), last reply time and
up to ten participants, behind the new `thread_summaries` capability. Room
messages then read `N replies ›` or `Reply ›`; an older helper keeps `Thread ›`.
Verified only with synthetic Rust fixtures and all preview modes; no live relay
response was fetched and the installed helper and plugin were not updated.

## Existing direct messages, synthetic only — September 29

Branch `direct-messages`, phase (a) of [DM_MAP.md](DM_MAP.md). The catalog admits `t=dm`
channels with 2–9 participant keys including self (pinned `dm.rs:109-118`; otherwise the
catalog is rejected). The DM `hidden` tag is an always-present list hint
(`side_effects.rs:1215-1219`), so hide state comes only from the NIP-DV snapshot; a
snapshot not relay-signed or not exactly shaped fails the catalog as `catalog_invalid_shape`.
DM names come from participant profiles with key-prefix fallback. The panel lists visible
DMs under Direct messages, without `#`; reading, threads and sending were unchanged.
Verified with locked helper tests and every `scripts/preview` mode only. No live relay
verification: no real DM was listed, read or sent, and nothing was installed.

## September 29, 2026 — threads read like Buzz Desktop

Branch `desktop-thread-mode`; not merged, installed or run against a relay.
The helper reads a thread with Desktop's legacy oldest-first filter
(`depth_limit` 64, pages of 50 with the composite `thread_cursor`) until a
short page or 200 replies. Each row carries `depth` and `parent`; the panel
indents nested replies (at most three steps) under a "↳ replying to" caption
and rejects any frame whose reply tree does not chain to the root through
earlier rows. Replies with an unknown parent are hidden and disclosed ("some
hidden"); a capped thread reads "First 200 replies · more exist". Completeness
is a heuristic in this mode: there is no signed bounds event. The IPC response
bound rose from 96 KiB to 512 KiB (worst case measured at ~428 KiB). Replies
are still sent to the root. Details: [THREAD_REPLY_READINESS.md](THREAD_REPLY_READINESS.md).
Evidence is synthetic only: helper unit tests and the offscreen preview modes.

## Starting a direct message, synthetic only — September 29

Branch `new-dm`, phase (b) of [DM_MAP.md](DM_MAP.md). New `open_dm` request
(1-8 distinct canonical keys, request UUID, generation and instance) and
`dm_open` capability. The helper signs kind 41010 as pinned `build_dm_open`
does and publishes it on the authenticated socket outside the send ledger
(why that is safe: [SENDING.md](SENDING.md)). `status.dmOpen` reports `idle`,
`sending`, `acknowledged` (with the relay's `channel_id` and `created`),
`rejected` or `unknown`; one open at a time. Allowed people are the verified
roster of the room on screen or participants of a DM already in the catalog,
never the viewer. Desktop searches the whole community directory; the helper
has no verified directory, so this is the smallest safe rule. An acknowledged
open re-checks joined rooms at once; the panel selects the DM once it is
listed. The panel's `+ New message` control under Direct messages opens a
picker of the current room's members (up to 8) with a Start action and one
status caption; it is hidden without the capability.
Verified with locked helper tests (loopback relay fixture: event shape and
signature, roster restriction, busy, OK acknowledged/rejected, timeout,
immediate re-check) and every `scripts/preview` mode, including the new
`--new-dm`. No live relay verification: no DM was opened on a real relay and
nothing was installed. Not verified: whether the relay's discovery events for a
new DM are visible to the immediate re-check (they are emitted best-effort after
commit); a slower emission is picked up by the regular 30-second check.

## Older room history — September 29, 2026

Branch `older-history`, section A of [PAGING_LIVE_MAP.md](PAGING_LIVE_MAP.md); not
merged, installed or run against a relay. The helper keeps the head page's signed
`next_cursor`. A new `fetch_older` command (room id only; the panel never names a
position) resends the same window filter with `until` = `next_cursor.created_at` and
`before_id` = `next_cursor.id`. The continued page is verified exactly like the head
page, plus: its `kind:39006` `d` tag must be `<room>:<until>:<before_id>` for that
request (the head binding is refused), every row must lie strictly past the request
cursor in `created_at DESC, id ASC` order, the new cursor must move past it, and no row
may lie past the page's own cursor (the head page is held to that too). Pages repeating
a held id are refused whole rather than merged. The room holds at most 100 rows: the
head plus four older pages of 20, within 200 events / 512 KiB per page and 800 events /
2 MiB across older pages. At the cap the view reports `history_older_unheld` and no
cursor. The 5-second head refresh replaces the head and keeps older pages: held rows
inside the new head's range are dropped (on the head, or deleted since), rows an earlier
head showed that newer messages pushed off it stay held with their last verified
projection, and deletion markers on any later page apply to held rows. A stale cursor
discards the page; room change, `fetch_recent`, re-authentication, revocation, a new
generation or connection, and any error that clears history drop all older pages. The
panel shows a muted "Load older messages" control while a cursor exists and keeps the
reader's top visible row in place when rows arrive above it. Status frames with 100
worst-case rows and 200 thread replies measure 818,238 bytes, under the 1 MiB bound.
Evidence is synthetic only: locked helper tests (unit, loopback NIP-98 and observer
fixtures) and every `scripts/preview` mode, including the new `--older-history`.
Helpers without the new `older_history` capability are read as having no cursor.

## Live updates for the open room — September 30, 2026

Branch `live-updates`, section C of [PAGING_LIVE_MAP.md](PAGING_LIVE_MAP.md); not
merged, installed or run against a relay. After a verified head page for the selected
room the helper sends one `["REQ", "omarchy-buzz-live-<uuid>", {"kinds":[9,40002,40003,5,9005,7,39005],
"#h":[room], "since": now}]` on its authenticated socket. The pinned relay requires
authentication and `messages:read` scope, caps a connection at 1024 subscriptions and
checks `#h` membership (`handlers/req.rs:52-210`); `kinds` is not required for an
`#h`-scoped WebSocket REQ (the p-gated check only guards global filters, `req.rs:232`;
the kindless rejection Desktop notes is for its `/query` thread read) but it is sent to
narrow traffic. Activity sampling of other rooms is unchanged.

Live events are triggers, never content. An event counts only if it is signed, of a
subscribed kind, under 64 KiB, and carries exactly one `h` equal to the room (a
deletion or reaction without `h` must reference a row the helper holds; a thread
summary must be signed by the pinned relay). It schedules a head refetch through the
verified `history::fetch` path, at most one per 300 ms (2 s after more than 20 events
in 10 s), and, if a thread is open and the event has an `e` tag, a thread refetch
through `thread::fetch` with the `fetch_thread` scope checks. Anything else is ignored
and counted; more than 200 in 60 s closes the subscription for five minutes. `EOSE`
primes it; relay `CLOSED` falls back to polling and re-arms after 5 s, 30 s, then
5 min; `NOTICE` is ignored. Before re-authenticating on a relay `AUTH` the helper sends
`CLOSE` first (see [WS_UPSTREAM.md](../helper/WS_UPSTREAM.md)) and re-arms only after
freshness and a new head page. Room change, `fetch_recent`, Retry, shutdown and any
connection exit close it.

While primed the head poll runs every 30 s instead of 5 s and the helper refreshes an
open thread every 30 s itself; unprimed, the old cadence applies. `history.live` is
true only while primed, behind the new `live_updates` capability (14 capabilities).
The panel then reads `Live · …` and slows its thread refresh from 8 to 30 s; a
refresh or loss of the subscription returns the old label.

Evidence is synthetic only: locked helper tests (unit tests of the trigger rules and
six loopback observer fixtures: exact REQ, one refetch per event and per burst,
rejected frames and the flood close, CLOSE before AUTH and re-arm, CLOSED fallback and
backoff, room change and Retry, the 30 s primed cadence, thread refetch on `e` tags and
the periodic thread refresh), `tests/helper_smoke.py`, and every `scripts/preview`
mode including the new `--live-updates`. Not verified: live delivery timing and
`CLOSED` reasons of a real relay, and behaviour under a real burst.

## Harness bundles and provider sign-in — September 30, 2026

Branch `agentbundle`; not merged, installed or run as an agent. Implements the
bundle and sign-in part of [AGENTS_SERVICE.md](AGENTS_SERVICE.md#bundles-and-sign-in).

`room-agent` accepts `--harness claude-code|codex`, 1–8 `--room`, `--respond-to
owner-only|mentions` (upstream `owner-only`/`anyone`), `--instructions <0600
file>` (bound read-only, `buzz-acp --system-prompt-file`) and `--model`
(`buzz-acp --model` for Codex, `ANTHROPIC_MODEL` for Claude Code, as Desktop).
The defaults render the September 29 Codex command byte for byte; a golden test
compares them. New `room-claude`/`room-claude-acp` wrappers point the stock
Claude adapter at the pinned CLI with `{"forceLoginMethod": "claudeai"}` flag
settings. `agent-bundle` assembles and checks `agent-<harness>` bundles;
`agent-login` opens the vendor login and reports `--status` from credential
file metadata.

Evidence: 45 synthetic unit tests pass (`python3 -B -m unittest
tests.test_room_sandbox tests.test_agent_bundle tests.test_agent_preview
tests.test_package_agent_preview`), including a real bubblewrap run proving the
instructions file is readable and not writable inside. A real Codex bundle
was assembled into an untracked directory from the installed stock bundle
(read-only source; pinned hashes matched, 1333 files, 608 MB, `--check` ready
in 0.5 s). A real Claude Code bundle was assembled with the opt-in locked
`npm ci` (public npm registry, scripts disabled) and the mise CLI 2.1.280,
whose hash equals the SDK 0.3.280 native CLI (6566 files, 490 MB, ready).
Inside the sandbox, with the network unshared and an empty synthetic
profile, the bundled CLI reported `2.1.280`, `auth status` reported logged out
with `forcedLoginMethod: "claudeai"` and `configDirectory: /profile/provider`,
and `buzz-acp auth-methods` initialized both stock adapters through the
wrappers. Both trial bundles were deleted. `scripts/preview` default passed.

Not verified: a real sign-in, a model turn, a relay connection, agent
execution, the browser hand-off from the login terminal, the Omarchy floating
terminal launch, and whether the Claude CLI refuses a Console login under the
forced setting. No installed bundle, profile, unit, keyring entry or login was
created or changed.

## Agents section in the panel — September 30, 2026

Branch `agentsui`; not merged, installed or run against the agent service, which is
being built separately. The panel implements its side of
[AGENTS_SERVICE.md](AGENTS_SERVICE.md). `plugin/AgentService.qml` is owned by
`Service.qml` (the manifest allows one service entry point) and exposed as
`service.agents`. It runs `<helper> agents-bridge` through `Process`, exactly as
`ui-bridge` is run, with the same 5-second handshake, and connects only where the
main service auto-connects (again on Retry or when the panel opens after a lost
session; nothing polls). Every frame is checked exactly: envelope keys, instance,
capabilities (only `agent_manager` is known), `harnesses`, `agents` (all 16 persona
and state fields with the contract's rules, UUID v4 ids, at most 16) and `pending`;
errors must carry a known category and this session's instance. Anything else ends
the session. A service without `agent_manager` is accepted but offers nothing.

Requests are validated locally with the contract's rules before they are written:
rooms must be 1–8 of the main helper's verified joined rooms (streams, not DMs), the
workspace absolute (empty on create for the service default), and only one mutating
request may be in flight, from this panel or reported `working` by the service. Each
carries a fresh UUID and is correlated by it; no answer within 60 s is shown as an
unknown outcome, never a failure. The panel sends no key, token or command line.

The left column shows `Agents` under Direct messages, one row per agent (`running`,
`stopped`, `failed`, `not enrolled` or `unknown`, and the harness), and `+ New agent`.
The editor replaces the room view (an open thread is hidden, not closed) and offers
the persona fields, start at login, Save/Create, Enroll, Start/Stop, Delete with a
confirming second click (the identity is kept), and `Sign in to <harness>` when the
service reports it signed out. Service categories are shown as short sentences. With
the helper connected but no usable agent service the sidebar says `Agent manager
unavailable`.

Interface choices the service must honour (the contract leaves them open): the
bridge subcommand is `agents-bridge`; persona fields travel as `fields` on
`create_agent` (all fields plus `startAtLogin` and `acpCommand`) and on
`update_agent` (only changed persona fields); the target agent is `agentId`, since
`id` is the request's UUID; `delete_agent` always carries `forget`; status frames
carry `id` as `null` or the UUID of the request they answer; `pending.category` is
non-null exactly when `state` is `failed`; `enrolled` implies a non-null `identity`.

Evidence is synthetic only: `scripts/preview --agents` (new) and every other
`scripts/preview` mode, including `--bridge` with a locally built helper. Not
verified: the real service, real sign-in, enrollment or units.

## Agent manager service — September 30, 2026

Branch `agentsvc`; not merged, installed or run against systemd, Secret Service
or a relay. `omarchy-buzz agents-daemon`/`agents-bridge` implement the service
side of [AGENTS_SERVICE.md](AGENTS_SERVICE.md) with the IPC shapes refined with
the panel and bundle work that day: a persona store at
`$XDG_STATE_HOME/omarchy-buzz/agents/personas.json` (0600, atomic, strictly
validated, at most 16), workspace refusals modeled on `room-sandbox`, rooms
checked against the helper's own verified catalog over `control.sock`, per-agent
units rendered from `service/agent.service.in` with a quoted argv `ExecStart`
and driven by fixed `systemctl --user` argv arrays, and enrollment that stores
the new agent key only in Secret Service, signs the owner's NIP-OA attestation
with the pinned SDK and publishes kind 30175, a secret-free kind 30177, kind
9000 `role=bot` per room and the agent's attested kind 0, each counted only
after the relay's `OK`. The service and socket unit files are source only.

Evidence is synthetic only: locked helper tests (store and workspace rules,
request and frame shapes, golden unit file, fake unit control, enrollment
against a loopback relay with OK/rejection/closed/timeout/refused-AUTH, sign-in
refusals, socket protocol) and `tests/agents_smoke.py` in fake-control mode.
Not verified: real unit control, keyring access and `secret-tool` lookup of the
stored key, relay acceptance of the published events, harness scripts. Open:
the launcher has no argument for the attestation (written to
`<agent dir>/auth-tag.json`), `agent-login` must detach from the service's
cgroup, and dropped rooms and deleted agents are not removed from the relay.

## Agent manager integration fixes — September 30, 2026

Branch `agent-integration` (from `5f33d47`); not installed or run against systemd,
Secret Service, a relay or a vendor CLI. `room-agent --auth-tag` checks the
owner attestation like `--instructions` and hands it to `buzz-acp` as
`BUZZ_AUTH_TAG` through the memfd options; `ExecStart` always passes it for an
enrolled agent. `agent-login` detaches the terminal with `systemd-run --user
--scope` (else `setsid -f`) and gets only session variables from the service.
Dropped rooms are left with the owner's kind 9001 and `delete_agent` leaves all
rooms first. Evidence is synthetic (helper tests, smoke, Python tests with a
real bubblewrap memfd run, every preview mode). Not verified: `buzz-acp` with
the tag, a real detached login, relay acceptance of 9001.

## ASCII avatars — September 30, 2026

Branch `ascii-avatars` (from `7e780f9`); QML and tests only, not installed. Every
person and agent gets a deterministic block-character identicon
(`plugin/Identicon.js`, `plugin/BuzzAvatar.qml`): a mirrored 5×3 glyph folded
from the public key's own hex digits (a persona id for agents not yet enrolled)
and a hue from the key, with lightness solved per hue to one relative luminance
so it reads on light and dark themes. Other values get a fixed neutral glyph in
the foreground color. Avatars appear on lead message rows and thread roots
(grouped rows keep the slot so text aligns), in the DM list (first participant
other than this identity), the Agents list and the agent editor header.

Agents may carry pasted ASCII art (at most 6 lines × 12 columns, control and
direction characters removed) edited in the agent editor with a live preview.
It is stored only on this machine in `$XDG_STATE_HOME/omarchy-buzz/avatars.json`
(atomic, keyed by persona id, damaged or out-of-contract files ignored) and never
sent to the agent service, whose persona record has no avatar field yet; it moves
there when the service gains one. No third-party art is bundled.

Evidence is synthetic: `scripts/preview --identicon`, the avatar checks added to
`--thread-replies` and `--agents`, and every other preview mode. Not verified:
rendering in the installed shell under real themes and fonts.

## First agent created from the panel — September 30 morning

With 0.0.13 installed, the owner signed in to Claude Code from the panel
(detached terminal, browser login; `agent-login --status` flipped to
`signed-in` about a minute later), created the agent `vClaude` (Claude Code
harness, one room, answers only the owner), enrolled it (identity in Secret
Service, kind 30175/30177/0 acknowledged, kind 9000 membership) and started it.
The unit came up as `buzz-acp → claude-agent-acp` inside the bubblewrap sandbox
(about 170 MB) and the agent answered the owner's exact-key mention in the
room. No maintainer message was sent.

Two things went wrong on the way and are now follow-ups:

- The helper's relay session reported `auth_rejected` on a mid-session
  re-authentication while the sign-in was in progress and stayed disconnected
  until a `retry_connection` was sent; the panel showed "Rooms unavailable"
  and the agent form could not be submitted. Follow-up: retry a rejected
  re-authentication automatically with backoff, and offer Reconnect in every
  view, not only the room view.
- A hand-typed `@vclaude` did not reach the agent because only the picker
  attaches the exact key. Follow-up: on send, resolve `@name` tokens that
  match exactly one roster name to that key, as Desktop does.
- Also: `harnesses[].signedIn` refreshes only every 60 s; re-check every
  5 s for two minutes after a `sign_in` request completes.

## Agent run follow-ups — September 30, 2026

Branch `agent-followups` (from `bef49ed`); not merged or installed. A rejected
mid-session re-authentication now reconnects on the network budget (1/2/4/8/16 s),
shown as `connecting`/`auth_rejected`, then waits for Retry; a rejected first
authentication still stops at once. On send, a typed `@name` adds the one key whose
name in this room's verified roster it matches (longest case-insensitive match,
spaces kept, removed or dashed, word boundaries), within 20 keys; ambiguous names
resolve nothing and the composer shows `Notifies: <names>`. After `sign_in` the
agent service re-reads harness status every 5 s for two minutes. Evidence is
synthetic (loopback and fake-spawner tests, `tests/Mentions.qml`, every preview).

## Onboarding step one: relay and identity from the panel — September 30

Branch `onboarding-identity`. A new user can now set the relay and create a
Buzz identity from the setup panel, without a terminal. Joining a community
or room is the next, separate step and is not built.

- Helper: `set_relay {url}` and `create_identity {}` on `control.sock`,
  capability `setup_assist`. Accepted only while `unconfigured`,
  `disconnected` or `unavailable`; refused while authenticated
  (`setup_not_allowed`) or connecting/unlocking (`setup_busy`). `set_relay`
  uses `config::canonical_relay` and `config::with_relay` (shared with
  `setup relay`). `create_identity` generates a key, runs
  `enrollment::check_then_store` against `catalog::relay_signer`, stores the
  secret through `enrollment::store_in` (Secret Service
  `omarchy-buzz.identity.v1`, account `relay|identity`) and saves the public
  key; the connection actor then publishes the new configuration and
  reconnects. Fixed error categories as listed in `docs/SECURITY.md`.
- Panel: relay field with **Use this relay**; with a saved relay and no
  identity, an "I already have a Buzz identity" note (terminal enrollment)
  and **Create a new identity on this device**; the public key short with the
  full key on hover and **Copy public key**; a notice that a new identity
  belongs to no community yet. Helpers without `setup_assist` keep the
  terminal instructions.
- Evidence (synthetic only): helper unit tests for request shapes, relay
  persistence, identity refusal/creation through a fake secret store,
  relay-signer refusal and discovery failures against loopback NIP-11
  fixtures, refusal while authenticated, and an IPC test asserting the
  secret never appears in any frame; `tests/helper_smoke.py` (bad relay
  refused, relay saved, creation fails at discovery on a closed port);
  `scripts/preview` (setup controls only with the capability) and
  `scripts/preview --onboarding`.
- Not verified: a real Secret Service write from the panel, a real relay's
  NIP-11 response, and whether a real relay admits a new identity that has no
  membership (it may report `auth_rejected` until invited). With
  `identity_missing` (identity configured, secret absent) the panel shows only
  the enrollment note; `create_identity` would answer `identity_exists`.

## ANSI art avatars — September 30, 2026

Branch `ansi-avatars` (from `404db2f`); QML and tests only, not installed.
Avatar art can now be true-color ANSI art (`.ans`) as well as the 6 × 12
pasted text.

- `plugin/AnsiArt.js` parses text into a grid of `{ch, fg, bg}` cells. It
  keeps SGR `0`, `39`, `49`, `30–37`/`90–97` and `40–47`/`100–107` (fixed
  mid-tone palette), `38;5;n`/`48;5;n` (xterm 256 table) and
  `38;2;r;g;b`/`48;2;r;g;b`, and ignores bold. Every other
  escape sequence (cursor movement, `ESC[K`, OSC, private modes, truncated
  sequences), `\r`, control, C1 and direction characters, and anything after
  the DOS end-of-file byte (SAUCE) is removed. Input is clipped to 256 KiB, 60
  rows and 120 columns. The stored form is the grid re-serialized with
  truecolor SGR only (`sanitize`, idempotent). A loaded plain `.txt` file is
  stored the same way, so a leading reset marks grid art.
- `BuzzAvatar` draws grid art as a `Canvas` thumbnail (`thumbnail(grid, 6,
  12)`: for each block the centre cell, or the nearest non-blank cell when
  the centre is blank, color kept, never averaged). Each cell is a filled
  block of 1:2 aspect inside the identicon's own 5 × 3 footprint, filled with
  a character's foreground or a blank's background (`blockColor`), so message
  slots keep one width. Message-row avatars are clickable and open a
  profile card (`AvatarCard.qml`, `buzzAvatarCard`) that draws the full grid,
  backgrounds first, in its own characters and colors at the largest cell size that fits (4–12
  px wide, at most 100 × 50 cells), with the display name and key prefix.
  Escape or a click outside closes it.
- **Set my avatar** in the sidebar (under the relay and room-list captions,
  shown once the helper reports an identity) takes an absolute path to a
  `.ans` or `.txt` file. `AvatarFileLoader.qml` refuses relative paths, `..`
  and other extensions, runs `stat` to require a regular file of at most 256
  KiB, reads it once with `FileView`, and checks the size again. It stores
  only the sanitized art, never the path, in the existing `avatars.json`
  keyed by the user's 64-hex public key. **Clear** removes it. This is local
  only until profile avatars are published to the relay: other people still
  see the identicon. The agent editor's **Load from file…** uses the same
  loader for an agent's art. The store now accepts persona ids and 64-hex keys
  (at most 32 entries) and writes synchronously.
- Brightness: `adjust(grid, {brightness})` auto-levels (the brightest
  foreground reaches lightness 0.95), then lifts lightness by the gamma
  1 / brightness, scaling each color as a whole so its hue is kept and
  clamping channels; backgrounds get the same curve. Grid art is stored as
  `{art, brightness}` (0.5–3 in steps of 0.25; new file art starts at 1.5);
  a plain string entry is still read and shown as stored. **Brightness −/+**
  sits under Set my avatar (applied at once, the sidebar thumbnail is the
  preview) and under the agent editor's avatar (a draft until Save). The
  thumbnail and the profile card use the same adjusted colors.
- Evidence (synthetic only): `scripts/preview --ansi-art`, which covers the
  parser, clipping, thumbnail determinism, `toArt`, the stored form, slot width
  with a colored avatar, the card opening on a real click and closing on
  Escape or an outside click, and my avatar loaded from a fixture file,
  persisted, restored by a fresh service, cleared, and refused on unsafe paths,
  an oversized or missing file, and damaged stored art; backgrounds in the
  parser, thumbnail and stored form; `adjust` monotonic, clamped, hue-keeping
  and auto-leveling a synthetic dark grid; brightness stepped, saved and
  restored, with damaged brightness entries refused. `--agents` covers
  colored art and its brightness in the editor. All other preview modes pass.
- Not verified: rendering in the installed shell under real themes and
  fonts; CP437-encoded `.ans` files (read as UTF-8, so their block
  characters are not converted); wide (double-column) characters, which count
  as one cell. The thumbnail of a 100 × 50 portrait at 12 × 6 cells reads
  as a head and shoulders with the right colors, not as a recognisable face.
  In art with a dark background behind every character, brightness 1.5 lifts
  the card's face only a little: the background fills most of each cell.

## Onboarding step two and agent direct messages — September 30

Branch `join-and-agent-dms` (from `404db2f`); not merged, installed or run
against a relay, systemd, Secret Service or an agent.

- Joining (capability `community_join`, details in [JOIN_MAP.md](JOIN_MAP.md)):
  `claim_invite {input}` and `accept_invite {code, policyVersion|null}` redeem
  an invite through the relay's HTTP API (join policy, acceptance receipt,
  NIP-98 claim), allowed while authenticated or `disconnected` with a relay and
  identity (a non-member cannot complete NIP-42, so a new identity redeems
  while refused and reconnects after the claim). An invite naming another relay
  is refused; the relay is never switched. `open_rooms` lists up to 50 open
  stream rooms from a signer-pinned unscoped 39000 read; `join_room` /
  `leave_room` publish kind 9021 / 9022 and resolve only on the exact `OK`.
  New status views `setup`, `openRooms`, `roomAction`; fixed categories
  `invite_invalid`, `invite_relay_mismatch`, `invite_rejected`,
  `invite_rate_limited`, `policy_required`, `relay_unavailable`,
  `setup_busy`, `setup_not_allowed`, `room_not_open`, `join_rejected`,
  `leave_rejected`. Panel: invite field and **Redeem**, the terms with
  **I accept**, **Open rooms** with **Join** and a no-approval note,
  **Leave** (second click confirms) beside the room's ↻.
- Direct messages now carry a `p` tag for every other participant, as in
  Desktop; `buzz-acp`'s mention subscription filters on `#p`.
- Agents: persona field `answersDms` (17th agent key; a store without it loads
  false). On, `ExecStart` carries `--answers-dms` instead of `--room`, and
  `room-agent` omits `--channels`, so the agent's memberships (its rooms and
  DMs opened with it) define the scope; upstream answers only the owner in a
  DM. Changing it stops a running agent like a rooms change. Editor toggle
  **Answers direct messages** with a one-line explanation.
- Evidence (synthetic): locked helper tests (invite grammar and refusals,
  loopback join-policy/accept/claim fixtures including 403/429/malformed
  answers and the NIP-98 proof, strict open-room pages and signer pin, 9021/9022
  through the production observer with OK, rejection and timeout, IPC gating
  and an offline redemption, unit rendering both ways, store migration),
  `tests/helper_smoke.py`, `tests/agents_smoke.py`, the Python launcher tests
  (argv golden without `--channels`), and every `scripts/preview` mode,
  including the extended `--onboarding` (invite → terms → claim → open room
  joined and left) and `--agents` (toggle round trip).
- Not verified: a real relay's invite endpoints, policy text, rate limit and
  9021/9022 handling; that `buzz-acp` without `--channels` picks up a DM opened
  after it started; an agent answering a real DM.

## 0.0.15 installed; agent answered a direct message — September 30 afternoon

0.0.15 (helper SHA256 `13533201810076b552de65d13b295644a5b51d4e9704879cd1571af5227c6ef5`,
ARM64 run 36748809963) is installed. Turning on `Answers direct messages` for
`vClaude` first failed: the unit exited with status 2 because the harness
bundles assembled under 0.0.13 carry their own copy of `room-agent`, which did
not know `--answers-dms`; `agent-bundle --check` compares a bundle only with
its own `bundle.json`, so it still reported `ready`. Both bundles were
reassembled from the current scripts with the already-present adapters (no
network) and swapped in; the agent started without `--channels` and answered
the owner's direct message with no mention. Follow-up: install the launcher
scripts with the helper package, make `--check` report `stale` when a bundle's
launcher differs from the installed scripts, and offer a refresh from the panel.

## Account menu and settings view — September 30

- Account control (`buzzAccount`) pinned to the bottom of the sidebar, as in
  Buzz Desktop: my avatar (identicon, or my local ANSI art), my roster name
  when a verified roster lists me (else `Me`; `Not connected` when not
  online), key prefix in the tooltip, and a dot: green authenticated, amber
  connecting, red disconnected/unavailable/locked, grey unconfigured. Shown
  whenever the service exists, including before a helper session, so Settings
  stays reachable when the helper is missing.
- Account menu (`buzzAccountMenu`), a bordered popover above the control:
  name with an `Online`/`Connecting`/`Offline`/`Not set up` pill, the relay
  host as **Community** (not interactive; switching communities is not
  available yet), **Send feedback** (opens the fixed
  `https://github.com/randymy/omarchy-buzz/issues/new` only on click) and
  **Settings · Ctrl+,**. Escape, an outside click or a choice closes it.
- Settings view (`buzzSettingsView`) replaces the room view like the agent
  editor; **‹ Back to rooms** returns with drafts and selection unchanged.
  Sections: Avatar (the loader, Clear and Brightness − / +, moved out of the
  sidebar; same object names), Notifications (**Alerts**, same
  `notificationsEnabled` preference), Window (**Overlay**/**Window**, shown only
  with the host switch), Shortcut (a note: QML cannot see Hyprland binds, so it
  names `scripts/desktop-shortcut install` instead of claiming a state), About
  (plugin version from the host-provided manifest, relay host, public key with
  **Copy public key**). The helper reports no version, so none is shown. The
  header keeps only the title, status and **Close · Esc**.
- Evidence (synthetic): new `scripts/preview --settings` (dot per state, menu
  open/Escape/outside click/keyboard, feedback URL recorded not opened,
  Settings and Back, Alerts both ways, presentation requests, 64-hex clipboard
  copy, Ctrl+,); `--ansi-art` now opens Settings from the account menu;
  `--presentation` switches from Settings on Wayland; every other mode and
  `--bridge` pass unchanged.
- Not verified: the menu and settings in the live shell; the `Qt.openUrlExternally`
  hand-off to a real browser.

## Stale harness bundles: detection and refresh — September 30 evening

Branch `bundle-refresh` (not installed). Follow-up to the entry above: a bundle
assembled before a launcher change kept running the old `room-agent` while
`--check` said `ready`.

- `agent-bundle <harness> --check [--scripts DIR]` also compares every
  `launcher/` file with the same-named script (default the installed
  `~/.local/share/omarchy-buzz/scripts`, else the checkout's `scripts/`) and
  prints `stale` (exit 3, `launcher_outdated`) on any difference or a file
  missing on either side; a `launcher/` file that differs from `bundle.json` is
  also `stale`, anything else still `missing`. Assembly records the source
  script hashes in `bundle.json` (`scriptSources`).
- `agent-bundle <harness> --refresh-launcher` replaces only `launcher/`
  (`room-agent`, `room-sandbox`, `agent-login`, `agent-bundle`): staged inside
  the bundle, swapped in with `renameat2(RENAME_EXCHANGE)`, then `bundle.json`
  replaced with one rename. It refuses a missing bundle, any mismatch outside
  `launcher/`, and a linked, foreign-owned or group/other-writable script
  source or scripts directory.
- Service: `harnesses[].bundle` is `ready|stale|missing`, read with the
  **installed** `agent-bundle` (no longer the bundle's own copy, which cannot
  know the comparison); `refresh_bundle {harness}` runs the refresh and
  re-reads readiness; `start_agent` refuses a stale bundle with `bundle_stale`.
- Panel: the agent editor shows `Harness bundle needs a refresh` with a
  `Refresh bundle` control and holds Start (tooltip gives the reason); the
  harness chooser labels it `· needs refresh`.

Not verified: a refresh of a real installed bundle, the service reading
`stale` from real scripts, and the panel against the real service. The service
now needs `agent-bundle` in `~/.local/share/omarchy-buzz/scripts/` (the
installer change is the maintainer's); until it is there every bundle reads
`missing`. `bin/room-agent-entry` and the `bin/` wrapper copies are not
compared or refreshed; a change to them still needs a reassembled bundle.

## 0.0.16 installed; the `auth_rejected` episodes were clock drift — September 30 evening

Both `auth_rejected` disconnections today (morning, and again after the owner's
afternoon absence) had the same cause: the VM's system clock stops while the VM
is suspended and `systemd-timesyncd` does not step a large offset, so NIP-42
AUTH events were signed 73 minutes in the past and the relay refused them. The
RTC was correct. `pkexec systemctl restart systemd-timesyncd` stepped the clock
and the helper authenticated at once. 0.0.16 (helper SHA256
`305d45fbbc6b6bffbf6bab649661aa3ad1626034f82fcbaa332c22fa19783449`, ARM64 run
36754066288) is installed; the launcher scripts are now in
`~/.local/share/omarchy-buzz/scripts/`, both bundles reported `stale` and were
refreshed in place with `agent-bundle --refresh-launcher`. Follow-up: the helper
should detect a clock offset (compare the relay's HTTP `Date` header or NIP-11
against local time) and report `clock_skew` instead of `auth_rejected`.

## Invite people from Settings — September 30

Branch `invite-people` (not merged or installed; no real relay contacted).
Upstream references are to the pinned Buzz `781d3951`.

- Relay contract (`crates/buzz-relay/src/api/invites.rs:48-83,278-412`,
  `router.rs:337`; Desktop `desktop/src/shared/api/invites.ts` `mintInvite`):
  `POST /api/invites`, NIP-98 with a payload hash, callable only by the
  tenant's `owner` or `admin` (403 `only relay owners and admins can create
  invites`). Body `{ttl_secs?, max_uses?}` (60 s–30 days, 1–10 000); there is
  no role field and every claim grants `member`. Answer `{code, expires_at,
  max_uses, uses_remaining, url}` with a `v2.` code and
  `url = http(s)://<tenant host>/invite/<code>`. No list or revoke route
  exists at this revision, so the helper has none.
- Helper (`helper/src/invites.rs`, capability `invite_mint`): `mint_invite
  {maxUses 1–100, expiresInHours 1–720}` with a UUID id, only while
  authenticated (`relay_unavailable` otherwise, `setup_busy` while one is
  running). It sends exactly `{"max_uses":n,"ttl_secs":h*3600}` and accepts
  only the five documented keys, a canonical v2 code, the requested
  `max_uses` and `uses_remaining`, an expiry within 15 minutes of the one
  requested and the landing URL on the configured host.
  `status.invites = {state: idle|minting|minted|failed, code, expiresAt,
  maxUses, role, category}`; categories `invite_forbidden` (403),
  `invite_rejected` (400/401), `invite_rate_limited` (429),
  `relay_unavailable`, `setup_busy`. The code is never logged; a relay or
  identity change clears the view.
- Panel: Settings → **Invite people** (`buzzInviteSection`, only with the
  capability): 1/5/25 people, 1/7/30 days, **Create invite**
  (`buzzMintInvite`), then the `buzz://join?relay=<wss://host>&code=<code>`
  link (the form Buzz's web invite page opens, `web/src/features/invite/ui/InvitePage.tsx:248`),
  the `https://<host>/invite/<code>` link and a message for newcomers
  (`buzzInviteBlurb`), each with **Copy**. `invite_forbidden` reads "Only the
  relay's owner or admins can create invites."
- Evidence (synthetic): Rust loopback tests for the signed request and exact
  body, 403/429/400/401/404/5xx/302 and malformed answers, strict parsing and
  IPC gating; `scripts/preview --invites` (refusal sentence, both links, the
  message with code and host, the three copies, exact requests); `--settings`
  checks the section is hidden without the capability.
- Not verified: minting on a real relay (owner and non-owner), the relay's
  `url` host behind a proxy (a different host is refused as malformed), and
  opening the `buzz://` link in Buzz Desktop. A panel older than this one
  refuses a helper announcing 17 capabilities: update both together.

## File attachments: show, download and upload — September 30

Branch `attachments` (not merged or installed; no real relay contacted).
Upstream references are to the pinned Buzz `781d3951`; the research map is
[ATTACHMENTS_MAP.md](ATTACHMENTS_MAP.md).

- Rows (`history`, older pages, thread replies) carry `attachments` (always
  present, at most four, from the event supplying the content, so an edit's
  tags replace the original's) and `attachmentsUnavailable`. Each is
  `{name, mime, size, url, hash, dim, kind}` parsed strictly from `imeta`
  (`crates/buzz-relay/src/handlers/imeta.rs:10-200`): relay keys only, `url, m,
  x, size` required, `url` exactly `<relay http origin>/media/<hash>.<ext>` with
  the hash equal to `x`, size 1 B–1 GiB, `dim` ≤ 16384², the relay's filename
  rule; `kind` `image` only for JPEG/PNG/GIF/WebP. A malformed tag makes that
  row's list empty and unavailable, never the page. Desktop's redundant last
  markdown lines (`![image](url)`, `![video](url)`, `[label](url)`,
  `imetaMediaMarkdown.ts:282-312`) are removed from the shown text.
- Frame budget: four attachments on each of 300 rows would not fit the 1 MiB
  status frame (the baseline worst case was already ≈1.0 MB). At most 48
  attachments are projected across held channel rows and 48 across thread
  replies, newest rows first; later ones read `attachmentsUnavailable`. The
  largest-frame test now measures 996 642 bytes (thread replies in that test no
  longer carry the reaction/summary fields `auth` never gives them).
- Capability `attachments` (18th). Requests `download_attachment {eventId,
  hash}`, `thumbnail_attachment {eventId, hash}`, `open_download {path}`,
  `upload_attachment {roomId, rootId?, path}` (the draft scope needs the room
  and thread, both composers being visible), `remove_pending_attachment {hash}`.
  Status `download {state, eventId, hash, path, received, size, category}`,
  `thumbnails [{hash, path}]` (≤ 64), `pendingAttachments [{scope, name, mime,
  size, url, hash, dim}]` (scope `<room>` or `<room>:<root>`, ≤ 4 per scope,
  ≤ 16), `upload {state, scope, name, category}` (added for progress captions).
  Categories `attachment_unknown`, `attachment_forbidden`, `attachment_mismatch`,
  `attachment_too_large`, `attachment_invalid`, `attachment_type_refused`,
  `attachment_storage_unavailable` (local disk; added), `relay_unavailable`,
  `setup_busy`. One download, one upload, one preview at a time (preview queue
  16); all need an authenticated session and end with the connection. A relay or
  identity change clears every attachment view.
- Tokens (`helper/src/media.rs`): kind 24242, content `Get buzz-media` /
  `Upload buzz-media`, tags `t`, `x`, `expiration` (now + 600 for get, + 300 or
  + 3600 for video uploads, Desktop's values:
  `desktop/src-tauri/src/commands/media.rs:300,311-339,362-381,420-424`),
  `server` = `host[:port]` (`extract_server_authority`, `media.rs:50-57`),
  `Authorization: Nostr <base64url, no padding>` (`media.rs:330-333,430-433`;
  the relay also accepts standard base64, `api/media.rs:1093`). Desktop's get
  token is server-scoped only; ours adds `x` (the relay accepts `x` or
  `server`, `crates/buzz-media/src/auth.rs:207-239`). Download: `GET` the URL,
  200 only; 401/403 `attachment_forbidden`; any other status or redirect
  `relay_unavailable`. Upload: `PUT <origin>/upload` with `X-SHA-256`,
  `Content-Type` (advisory, by extension), `Content-Length`, the file streamed
  (`api/media.rs:248-343`); 401/403 forbidden, 413 too large, 415/422 type
  refused (`crates/buzz-media/src/error.rs:112-167`); the `BlobDescriptor` must
  have known keys only, the same `sha256` and `size`, a media URL on the origin
  with that hash, and for images the declared type (`types.rs:1-29`). No
  `/media/upload` fallback.
- Where files land: partial downloads `$XDG_STATE_HOME/omarchy-buzz/downloads/
  <uuid>.part` (0700 directory, 0600 files, removed on any failure); verified
  saves `~/Downloads/<name>` (hard link, or copy across file systems; 0600);
  previews `$XDG_STATE_HOME/omarchy-buzz/thumbs/<hash>.<ext>`.
- `send_message` adds the draft's pending attachments as `imeta` tags in
  Desktop's order `url, m, x, size, dim, filename` (`buildImetaTags`,
  `imetaMediaMarkdown.ts:89-107`; passed to `buzz_sdk::build_message`'s
  `media_tags`, `builders.rs:208-213,240-263`) and appends Desktop's markdown
  line per attachment (`buildOutgoingMessage`, `:326-341`). The text may be
  empty when attachments are pending. The relay's exact-ID acceptance removes
  exactly those attachments from the draft; rejection or unknown keeps them.
- Panel: cards under the text (`buzzAttachment`: icon, name, `12.3 KB`,
  **Download**, **Open** with the saved path as tooltip after a verified save,
  progress and refusal captions), the verified preview at most `Style.space(180)`
  high (click downloads), `attachment unavailable` for malformed metadata; the
  composer's 📎 next to `@` reveals a path field and **Attach**, lists pending
  files with ×, and Send includes them. Service validates every new field
  exactly (URL against the configured relay's origin, names, scopes, paths).
  Attach/Download stay enabled while busy (the service refuses): an `Ui.Button`
  disabled under the pointer keeps its tooltip over the next control.
- Evidence (synthetic): Rust `attachments_tests` (valid, missing keys, off-relay
  URLs, hash mismatch, sizes/dims/types/keys, fifth ignored, names, markdown
  stripping, reducer rows, frame budget), `media_tests` (token shape, saved
  download with unique name and 0600, mismatch/403/401/cut-off/short/redirect/
  404 leave nothing, oversized length, save-name refusals, preview cache and
  LRU, upload candidate checks, descriptor strictness, exact upload request and
  status mapping, replaced file refused), sending (exact `imeta` tags and
  content lines, blank text only with attachments, acceptance releases exactly
  the draft's), IPC gating, largest frame; `scripts/preview --attachments`;
  extended `Preview.qml` validation; every preview mode, `--bridge` and
  `tests/helper_smoke.py` pass.
- Not verified: any transfer against a real relay (token acceptance, NIP-43
  membership on media routes, the descriptor URL host behind a proxy — a
  different host is refused), relay acceptance of our `imeta` tags and of images
  carrying metadata (Desktop re-encodes images to strip it; the helper does not,
  so such an image may be refused as `attachment_type_refused`), `xdg-open`
  from the systemd user service (it needs `WAYLAND_DISPLAY` etc. in that
  environment), the observer wiring end to end (covered by unit, IPC and
  fixture tests only), and the panel in the live shell. A panel older than this
  one refuses a helper announcing 18 capabilities: update both together.

## File chooser for attachments and avatars — September 30

- Branch `file-chooser`. QML only; no helper, service or protocol change.
- `plugin/BuzzFileChooser.qml`: a `Ui.Button` (**Browse…**, `objectName`
  `buzzBrowse`) that opens `QtQuick.Dialogs` `FileDialog` (`OpenFile`) with a
  `title` and `nameFilters`, starting in `folder` (default `file://$HOME` from
  `Quickshell.env`, then the folder of the last file chosen with that button,
  for the session). The dialog is created lazily from a `Component` on the first
  real click (`dialog` stays `null` until then), so nothing is made or shown in
  offscreen tests. On accept it emits `chosen(path)` with a plain absolute path:
  `file://` (and `localhost`) stripped, percent-escapes decoded; other schemes,
  relative paths, `..` segments, control characters and bad escapes are refused
  with `refused(reason)` (and `problem`). Cancel emits `canceled()`. `stub`
  (null in production) replaces the dialog: `open()` calls `stub.open()` and the
  stub's `accepted(path)`/`rejected()` drive the same handling.
- Composer: **Browse…** sits after **Attach** in the 📎 row (filters `All files`
  and `Images (*.png *.jpg *.jpeg *.gif *.webp)`); a chosen file fills the path
  field and runs the same attach as **Attach**; a refusal shows
  `buzzComposerBrowseProblem` until the field changes. The typed field stays.
- Avatar loader (Settings and the agent editor): **Browse…** beside **Apply**
  (filter `ANSI or text art (*.ans *.txt)`); a chosen file fills the field and
  runs Apply; a refusal fails the loader closed with its reason. The field stays
  the loader's direct child, so existing lookups are unchanged.
- Evidence (synthetic, stub chooser): `--attachments` (Browse opens the stub and
  makes no dialog; cancel, relative, `..`, `%2E%2E` and non-file URLs leave the
  field and send nothing; `file:///home/fixture/shot%202.png` fills the field
  with `/home/fixture/shot 2.png` and uploads it) and `--ansi-art` (the same
  refusals leave the field and avatar; a chosen `%61vatar.ans` URL fills the
  decoded fixture path and loads it). Every preview mode, including
  `--presentation` and `--bridge` with a freshly built helper, passes.
- Not verified here: the real dialog. The maintainer opened one once from a
  Quickshell `FloatingWindow` on Wayland through xdg-desktop-portal (a harmless
  "Failed to register with host portal … app ID" warning is printed); this
  branch was not tried in the live shell, including from the overlay
  (`PanelWindow`) presentation and the returned URL form for names with
  non-ASCII characters.

## File chooser moved out of the shell (`scripts/pick-file`) — September 30

- Live result of the section above: clicking **Browse…** brought omarchy-shell
  down (SIGABRT in a GLib "dconf worker" thread, `coredumpctl` on the
  maintainer's machine, twice). A `QtQuick.Dialogs` `FileDialog` inside the
  shell process is not viable; a dialog from a standalone `qs` window had
  worked, which is why it was not caught earlier.
- Replacement: `scripts/pick-file` (Python, `Gio` from python-gobject, which
  every Omarchy install has through `uwsm`) asks xdg-desktop-portal
  `org.freedesktop.portal.FileChooser.OpenFile` for one file, with a fresh
  `handle_token`, subscribes to the request's `Response` (re-subscribing when
  an older portal picks its own handle), passes `current_folder` and the
  button's `nameFilters` as portal `filters` (`"Label (*.a *.b)"` parsed to
  glob patterns; the first is `current_filter`), and prints the chosen file's
  absolute path (`file://` and `localhost` URLs only, no `..`, no controls).
  Exit 0 chosen, 1 cancelled (also after a 15-minute timeout, when it asks the
  portal to `Close` the dialog), 2 portal missing or failed (a reason on
  stderr). The dialog is the portal's own process (xdg-desktop-portal-gtk on
  Omarchy); killing the script closes it.
- `plugin/BuzzFileChooser.qml` now runs that script through `Quickshell.Io`
  `Process` (`/usr/bin/python3 <plugin>/../scripts/pick-file TITLE FOLDER
  FILTER...`, path from `Qt.resolvedUrl`) and reads stdout with a
  `StdioCollector`; `picking` is true while the process runs (button reads
  "Choosing…" and is disabled); exit 0 → `take(path)`, 1 → `canceled()`, else
  `problem`/`refused` with the first stderr line in the console log. `folder`
  is now a plain path. The `stub` path, `localPath`/`take`, signals and object
  name are unchanged; tests assert `!chooser.picking` instead of
  `dialog === null`. `tests/pick_file.py` (in `validate.yml`) covers filter
  parsing and URL acceptance without a bus.
- Verified: the script alone opens a portal dialog titled as asked, in
  `~/Downloads`, with filters; `--attachments` and `--ansi-art` pass; the live
  shell check follows the plugin update.

## Clock skew detection (`clock_skew`) — September 30

Branch `clock-skew` (not merged or installed; no real relay contacted, the
system clock was not changed). Follows up the evening's `auth_rejected`
episodes, which were a suspended VM's clock 73 minutes behind.

- Measurement (`helper/src/clock.rs`): the relay's HTTP `Date` header, parsed
  strictly as an RFC 7231 IMF-fixdate (`Sun, 06 Nov 1994 08:49:37 GMT`, weekday
  checked; obsolete forms, other zones, a repeated header refused), minus the
  local clock, round trip ignored, clamped to ±10 years. Read in two places
  only: `catalog::relay_info` (the NIP-11 `GET /info` catalog discovery already
  makes for the signer pin; no extra request) and `auth::explain_rejection`
  (one `HEAD /info`, 5 s deadline, after each rejected first or
  re-authentication; any status carries `Date`).
- `status.clockSkewSeconds: integer|null` (signed, `relay − local`) keeps the
  last measurement; a failed measurement keeps the previous one, a relay change
  clears it. Informational only (see SECURITY.md).
- A rejected authentication whose last measurement is at least 120 s either way
  publishes `clock_skew` instead of `auth_rejected`, first or re-authentication.
  It retries on the network budget (1/2/4/8/16 units, shared): `connecting`/
  `clock_skew` while retrying, `disconnected`/`clock_skew` once spent, until
  Retry (which starts a fresh budget). A small offset keeps `auth_rejected`
  with its previous behaviour (a first-authentication rejection waits for Retry).
- `protocol::CONNECTION_CATEGORIES` lists every connection category; tests
  assert each published one is listed and that the panel's `acceptFrame` list
  is identical. **Co-update:** a panel older than this one refuses a frame with
  `clock_skew` (it fails the session as `invalid_response`); install the plugin
  and helper together. The new panel accepts helpers without
  `clockSkewSeconds`.
- Panel: `statusLabel` `Clock is off by 73 min behind` (`ahead` when the local
  clock is fast; hours from 120 min; `Clock is off` when unknown), bar `Buzz ·
  Clock` / `!`, and setup instructions: the clock disagrees with the relay's,
  often after suspend; on Omarchy `sudo systemctl restart systemd-timesyncd`
  (or check `timedatectl`), then Retry.
- Evidence (synthetic): `clock` unit tests (valid, malformed and other-form
  dates, missing/repeated headers, signed bounded skew, threshold);
  `catalog_tests` reads `Date` from the NIP-11 response; `auth_reauth_tests`
  with a loopback relay that answers HTTP with a configurable `Date`: skewed
  first authentication reads `clock_skew` and recovers without a command,
  skewed re-authentication (local clock ahead) likewise, a 30 s offset keeps
  `auth_rejected` and is not retried, five skewed retries stop at
  `disconnected`/`clock_skew` with exactly one `HEAD` per rejection and Retry
  reconnects; no `Date` leaves the offset null. `Preview.qml` covers the
  labels, instructions, bar, invalid values and old helpers. `test --locked`
  (290 passed, 2 ignored), `fmt --check`, `tests/helper_smoke.py` and every
  `scripts/preview` mode pass.
- Not verified: a real relay's `Date` header and its answer to `HEAD /info`
  (any status with a `Date` suffices; a proxy may strip or rewrite it), how far the pinned relay
  tolerates AUTH `created_at` drift (the 120 s threshold is ours), the catalog
  path publishing a measurement end to end (unit-tested at `relay_info` only),
  and the panel in the live shell.

## Model check: harness model names and a live probe — September 30

Branch `model-check` (not merged or installed; no vendor CLI turn, provider or
relay was contacted). Until now any `Model` string was saved and a wrong or
unavailable model failed silently on the agent's first turn. Contract in
[AGENTS_SERVICE.md](AGENTS_SERVICE.md#model-check-added-september-30-branch-model-check).

- Static check (`helper/src/agents_service/models.rs`): Claude Code takes the
  aliases `opus`, `sonnet`, `haiku`, `fable` or `claude-[a-z0-9-]+`; Codex
  `gpt-[a-z0-9.-]+`, `o[0-9][a-z0-9-]*` or `codex-[a-z0-9.-]+`; empty is the
  harness default. `create_agent`, and `update_agent` when `model` or `harness`
  changes, refuse anything else with `agent_invalid` and the new
  `pending.detail` `model_not_for_harness`. Stored legacy models load and stay.
- Live probe: `probe_model {agentId}` runs the harness launcher's new
  `room-agent --probe-model <model>` in a transient `systemd-run --user
  --scope` (agent unit limits), 90 s, 4 KiB of merged output, classified into
  `status.modelProbe` (`idle|running|ok|unavailable|not_signed_in|failed`)
  with one fixed sentence; the output is never kept. Gated like `start_agent`
  (`harness_missing`, `bundle_stale`, `not_signed_in`), one mutation at a time.
- `room-agent --probe-model`: the agent's `bwrap` view with a throwaway 0700
  workspace, no relay, no fd 3 key or attestation, no `buzz-acp`, no Secret
  Service lookup; `claude -p "Reply with exactly OK" --model <m> --max-turns 1
  --output-format text --tools "" --no-session-persistence` or `codex exec
  --model <m> --sandbox read-only --skip-git-repo-check --ephemeral --color
  never "Reply with exactly OK"` through the bundle's forced-subscription
  wrappers; its own 80 s deadline (exit 124) and cleanup. Flags were read from
  `claude --help` (2.1.280; `--max-turns` is a hidden option in that build,
  found in the CLI's option table) and `codex exec --help` (0.158.0).
- Panel: alias chips under Model for Claude Code (a click fills the field), a
  hint for Codex, inline refusal of the other harness's models, and `Test
  model` (saved model, signed-in harness, ready bundle) with "A real model
  turn: it may count toward the harness's usage." and the result sentence.
- **Co-update:** status frames gain `modelProbe` and `pending.detail`; an
  older panel refuses them (`invalid_response`), and this panel refuses an
  older service. Install helper and plugin together. The launcher changed, so
  installed bundles read `stale` until `Refresh bundle`.
- Evidence (synthetic): Rust `models` tests (patterns per harness, panel
  constants identical, classification of ok/unavailable/not signed in/busy/
  timeout/refusal/garbage, bounded merged output and deadline kill, probe
  environment), service tests (save-time refusal with detail, legacy model
  kept, probe gating, exact argv, each outcome through the spawner fake,
  `running` blocks other mutations, reset on edit/delete), request shapes;
  Python: probe argv golden for both harnesses against the agent's own view,
  a real `bwrap` run of a synthetic CLI (argv, `/workspace`, no key/relay
  variables, merged stderr, workspace removed), bad model and extra-argument
  refusals, deadline; `tests/Agents.qml` + fixture (chips, refused models,
  probe states and fixed sentences, malformed probe frames); `agents_smoke.py`.
- Not verified: a real probe turn with either CLI (so the exact vendor error
  texts behind the patterns, whether `--max-turns 1` and `--tools ""` combine as
  intended in 2.1.280, and Codex's `exec` output inside the sandbox),
  `systemd-run --user --scope` from the socket-activated service, and the panel
  against the real service.

## Installer records what it installed — September 30

- `scripts/helper-install install` refused the 0.0.20 upgrade with "modified
  or unrecognized unit: …/scripts/room-agent": `inspect_existing` compared
  every installed reviewed file with the current checkout's copy, so the first
  release to change a shipped script could not be installed over the previous
  one (earlier upgrades only added files, which the check allowed).
- Now the installer writes `~/.local/share/omarchy-buzz/installed.json`
  (mode 600; `{name: sha256}` for every reviewed file) after putting the
  files, backs it up beside the files, restores or removes it with them, and
  accepts an installed file that matches either the checkout's copy or its
  recorded hash. A damaged or oversized record reads as empty; an edit nobody
  recorded is still refused. `tests/helper_install.py` gains
  `test_upgrade_accepts_its_own_recorded_copy_but_not_an_edit` (12 tests).
- This machine had no record: it was bootstrapped after verifying all 13
  installed reviewed files byte-for-byte against commit `01e5a74` (0.0.19),
  then 0.0.20 installed normally.

## Default presentation is the window — September 30

- Randy: "change the default of super+B to window not overlay." `Panel.qml`
  and `PanelContent.qml` start with `windowMode: true`, so a bare summon (the
  Super+B toggle, `'{}'`) opens the normal resizable window; `{"mode":"overlay"}`
  or **Overlay** in Settings switches for the session, as before. No shortcut,
  helper or service change. `--presentation` (a bare open is a window; a
  `window` re-summon keeps it) and `--settings` (Window shown as current, both
  switches still requested) updated and green; default, `--onboarding` and
  `--bridge` pass. README and `docs/NATIVE.md` say the default.

## The overlay steps aside for the file chooser — September 30

- Randy: "the file selection crashed again" after the portal picker shipped.
  The journal shows no coredump and the shell alive across four portal
  dialogs (17:57–18:00; xdg-desktop-portal-gtk logs only "Unhandled parent
  window type", from the empty parent handle). Buzz was in the overlay then:
  the portal's dialog is a normal window, so the Overlay-layer Buzz surface
  (exclusive keyboard focus) covered it, and closing Buzz with Escape unloaded
  the panel, killed the picker process and so the dialog — nothing visible,
  everything gone. The last attempt (18:00:35) also coincided with the
  maintainer's shell restart for the window-default change.
- Fix: `Service.filePickersOpen` counts choosers with a dialog up
  (`BuzzFileChooser.service`, wired from the composer and both avatar loaders
  through `AvatarFileLoader.service` and `AgentEditor.service`; decremented on
  finish and on destruction). `Panel.qml` hides the overlay window while it is
  above zero (`overlayShown` alias for tests) and shows it again after; the
  window presentation, now the default, is unaffected. `--presentation`
  checks the step-aside and return; `--attachments`, `--ansi-art`, `--agents`,
  `--settings` pass.

- Live verdict (maintainer, 18:20 CDT): Browse… from the window opened the
  portal dialog and the chosen file attached — "it worked".

## Bounded WebSocket client adopted (`relay_resource_limit`) — September 30

- Marketplace issue omacom/omarchy-plugin-marketplace#9414: the reviewer asked
  for a dependency revision with enforced frame/message and replay-buffer
  limits and a demonstration of bounded rejection of pre-authentication
  floods, since the pinned `buzz-ws-client` buffers unrelated relay messages
  without bound while it waits for `AUTH`/`OK` (`helper/WS_UPSTREAM.md`).
- `helper/Cargo.toml` takes `buzz-ws-client` from the maintainer's fork at
  the reviewed commit behind draft PR block/buzz#7976 (same manifest and
  dependency versions as the pin; `buzz-sdk` unchanged).
  `auth::connection_options` sets the budgets (256 KiB frame/message, 128
  messages / 2 MiB buffered, 20/40/10/5 s deadlines);
  `WsClientError::ResourceLimit` maps to the new connection category
  `relay_resource_limit` (13 categories; retried on the network budget; the
  panel's category list and setup text updated; the Rust/QML parity test
  covers the list).
- `auth_wire_tests.rs`: three loopback flood tests through `connect_identity`
  (small-frame flood before AUTH, oversized frame, 100 KiB flood during the OK
  wait) assert the category, rejection under five seconds and the relay's
  writes stopping within budget plus `SOCKET_SLACK` (8 MiB of loopback socket
  buffering, stated in the test).
- The maintainer ran `cargo update -p buzz-ws-client` (one package changed,
  ten unchanged). Measured on this machine (`--nocapture`): small-frame flood
  — the relay wrote 254 frames / 257 302 bytes before the socket closed, in
  1.9 ms (budget 128 messages); byte flood during the OK wait — 24 frames /
  2 457 912 bytes in 16.5 ms (budget 2 MiB); oversized frame — 125 small
  frames absorbed by socket buffers after it, then closed. Full helper suite
  301 passed (`RUST_TEST_THREADS=1`), `cargo fmt --check` clean, helper and
  agents smoke tests, `--bridge` and default previews pass, read-only relay
  check unchanged. Released as 0.0.21.

- Installed 0.0.21 on the maintainer's machine (helper SHA256
  `a4017c4b…`, run 36798105802); the panel authenticated through the bounded
  client at once, bundles `ready`, one shell restart.

## Release workflow and x86-64 builds — October 1

Built on the `distribution` branch; **none of the new or changed workflows has
run yet**, and no release, tag or x86-64 binary exists.

- `.github/workflows/helper-build.yml` is a reusable workflow (`workflow_call`:
  `runner`, `arch`, `target`, `artifact`) holding every step of the former ARM64
  preview: toolchain 1.95.0, `fmt --check` and `test --locked --release`, the
  smoke/send/activation tests, the keyring test under `dbus-run-session` with
  `gnome-keyring`, the D-Bus linkage check, the notices inventory (for the
  `target` input) with `tests/helper_notices.py`, provenance `build.json` (its
  `architecture` from the input, asserted against `uname -m` and
  `platform.machine()`), `scripts/package-helper` and the upload. The cache key
  stays per architecture; the ARM64 key is unchanged, so existing caches apply.
- `helper-arm64.yml` is now a thin manual caller that keeps the
  `helper-arm64-preview` artifact name; `helper-x86_64.yml` is the same on
  `ubuntu-24.04` with artifact `helper-x86_64-preview`.
- `release.yml` (manual, `main` only, input `version`): a read-only preflight
  checks the version against `manifest.json` and `helper/Cargo.toml` and that
  tag `v<version>` does not exist; both architectures build through the
  reusable workflow (`contents: read`); the release job (`contents: write`,
  plus `actions: read` to download this run's artifacts with `gh run download`)
  verifies each artifact with the new `scripts/verify-package` against the
  dispatched commit, writes `omarchy-buzz-<version>-checksums.txt`, renders
  notes with the new `scripts/release-notes` (version, both Buzz pins, the
  install and `sha256sum -c` commands, and the `docs/CHECKPOINT.md` headings
  added since the previous `v*` tag, or "first tagged release"), re-checks the
  tag and existing releases, and runs `gh release create --draft`. It never
  publishes; a maintainer reviews and publishes the draft by hand.
- Draft assets: `omarchy-buzz-<v>-linux-aarch64.tar.gz`,
  `omarchy-buzz-<v>-linux-x86_64.tar.gz`, their two `.sha256.json` sidecars,
  `build-aarch64.json`, `build-x86_64.json`, `notices-aarch64.tar.gz`,
  `notices-x86_64.tar.gz`, `LICENSE` and `omarchy-buzz-<v>-checksums.txt`.
- `scripts/verify-package` reuses `scripts/helper-install`'s `read_package`
  (which gained an optional architecture argument so one host can check both
  packages) and checks `build.json`, the loose binary, `LICENSE` and the notices
  directory against the package; `tests/verify_package.py` covers it and the
  notes script, and `validate.yml` runs it.
- `scripts/helper-install fetch <version>` downloads this machine's package and
  sidecar from `https://github.com/randymy/omarchy-buzz/releases/download/v<version>/`
  into `~/.cache/omarchy-buzz/helper/releases/<version>/` (urllib over HTTPS,
  redirects only to `github.com`, `objects.githubusercontent.com` and
  `release-assets.githubusercontent.com`, archive bounded by `MAX_ARCHIVE` and
  sidecar by 64 KiB, one 60-second deadline, files saved `0600`), then runs the
  unchanged checks and installation. `install <tar.gz>` is unchanged. Offline
  tests mock urllib (happy path, checksum mismatch, oversized body, wrong and
  unsupported architecture, redirects off GitHub, unsafe versions).

Verified here: `tests/helper_install.py` (18), `tests/verify_package.py` (7),
`tests/package_helper.py`, `tests/helper_notices.py`, `scripts/validate`, every
workflow parsed as YAML, the shell and embedded Python of the new workflows
syntax-checked, and the release job's verify/assemble/notes steps run locally on
synthetic artifacts for both architectures (`sha256sum -c` passes). Not verified:
any workflow run (actionlint was unavailable); the x86-64 build, tests,
keyring check and notices inventory on a real x86-64 runner;
`gh run download` of artifacts from the same, still-running workflow run;
`gh release create --draft`; and `fetch` against real GitHub downloads (the
asset redirect host is assumed from GitHub's current behavior).

- Verified after the merge (`7446113`): the refactored ARM64 caller (run
  36804043638) and the first x86-64 preview (run 36804041261) both pass;
  `scripts/verify-package --arch x86_64 --source-revision 7446113` accepts
  the x86-64 artifact (binary SHA256 `f1b3ae4e…`, helper 0.0.21, backend
  `781d395`, `ld-linux-x86-64.so.2` plus the same four libraries as ARM64,
  245 notice packages, 14 flagged for review as before). `release.yml` has
  not been run; it creates only a draft release and waits for the
  maintainer's say-so.
## Update your status (`user_status`) — October 1

Branch `user-status` (not merged or installed; no real relay contacted, no
real status published). Design brief: [PRESENCE_MAP.md](PRESENCE_MAP.md) §6;
upstream references are to the pinned Buzz `781d3951`. Presence
(online/away, kind 20001) is not part of this change.

- What: Buzz Desktop's account popover entry. The account menu gains
  **Update your status** directly above Settings (`buzzAccountStatus`),
  showing the current status (emoji + text) or the placeholder; it opens a
  compact view in the Settings style (`buzzStatusView`): text field (200
  characters), a free emoji field, 12 preset emoji chips, **Clear after**
  1 hour / 4 hours / 1 day / 1 week, **Set status**, **Clear status** and a
  failure line from a fixed message map. An accepted change closes the view;
  Escape or **‹ Back to rooms** return to the room unchanged. The account
  control shows the status emoji next to the name (tooltip: emoji and text).
  Others' status emoji (tooltip: text) follows message author names, DM rows
  (the partner, when the open room's roster includes them), new-DM candidates
  and the composer's recipient picker — all from the verified roster
  projection; no new timer or subscription.
- Helper (`helper/src/user_status.rs`, capability `user_status`, 19th):
  `set_status {id: UUID, text, emoji?, expiresInHours?}` and `clear_status
  {id: UUID}`. Shape checks in `protocol.rs` (text ≤ 1024 bytes, no NUL;
  emoji a non-empty string ≤ 128 bytes, never null; hours a number, never
  null; neither field allowed on any other request), exact bounds in
  `user_status::check` → `status_invalid`: text ≤ 200 bytes after trim, no
  controls or bidi; emoji 1–8 scalar values with no ASCII, controls,
  whitespace, bidi, zero-width or private-use characters and not starting
  with a joiner/modifier, or `:[A-Za-z0-9_+-]{1,32}:`; hours 1–168 (default
  24); text or emoji required (clearing is `clear_status`). The event is
  pinned `buzz_sdk::build_user_status` (trimmed content, `["d","general"]`,
  optional `["emoji", e]`) plus Desktop's `["expiration", "<now + hours ×
  3600>"]` (`relayClientSession.ts:388-394`); clear is the empty replacement
  with the `d` tag only. Signed with the helper's identity, sent with
  `send_raw`, resolved only by the relay's `OK` for that exact event id
  (15 s, then unknown). One publication at a time and at most one per 5 s
  process-wide (`status_rate_limited`; a reconnect does not reset it).
  Categories: `status_invalid`, `status_rate_limited`, `status_rejected`,
  `relay_unavailable` (not authenticated, or no answer: the relay may have
  stored it).
- Reads: `QueryRequest::UserStatuses {authors ≤ 20}` →
  `{"kinds":[30315],"authors":[…],"#d":["general"],"limit":n}`, one batched
  read added to `recipients::fetch` after the profile reads; its failure
  leaves statuses unknown, never "none". `recipients::status()` is the only
  verification routine: signature, kind 30315, exactly one `d` tag
  `general`, author inside the verified roster, `created_at` at most 60 s
  ahead — any failure rejects the whole read. Per author the newest
  `created_at` wins, the lower id on a tie (NIP-01; Desktop's
  `statusVersionIsAtLeast`); it counts as none when expired (`expiration`
  ≤ now; the relay never expires 30315), when an `emoji`/`expiration` tag is
  malformed or repeated, or when empty after the text is sanitized like
  `name()` (controls and bidi → spaces, ≤ 200 bytes). An accepted
  publication passes through the same routine.
- Status frame: each `recipients.entries[]` gains `status: {text, emoji} |
  null`; new `userStatus: {state: unavailable|ready|sending|failed, mine:
  {text, emoji, expiresAt} | null, category}`. The own status comes from the
  roster read (which includes this identity), is set from the accepted event
  at once, and is confirmed by a single own read one second after each
  accepted set/clear (retried up to three times on failure). Expiry is
  re-evaluated locally on each joined-room check (about every 30 s) for the
  own status and the shown roster. Deviation from the brief: there is no
  periodic recipients refresh in the helper, so the own status is unknown
  (`unavailable`) until the first roster read of a session; a first-session
  own read was tried and removed because it would add an unscripted query to
  every existing fixture's exact request sequence.
- Panel (`Service.qml`): strict validation of `userStatus` and of each
  roster `status` (exact keys, state enum, category map, bounded text, the
  same emoji rule), `canSetStatus`, `setStatus(text, emoji, hours)` (hours
  only 1/4/24/168), `clearStatus()`, `userStatusLabel`/`userStatusMessages`
  (named so because `statusLabel` is the connection line), sample mode shows
  a fixture status and publishes nothing; the capability list now allows 19.
- Evidence (synthetic only): Rust unit tests for the builder shape against
  the pinned SDK, every input bound, the emoji rule, the rate gate, the
  publisher (exact-ID `OK`, reject, unknown, one at a time) and the
  verification routine (forged signature, wrong kind, `d` missing/other/
  repeated/extra, outside the roster, future, newest and tie order, expired,
  malformed tags, sanitization); query body/scope; protocol shapes; IPC
  gating (`statuses_need_an_authenticated_session_and_one_at_a_time`); and
  `status_integration` through the production observer on the loopback
  fixture: exactly one signed 30315 with `d`/`emoji`/`expiration` tags,
  acknowledged on its exact `OK`, the 5 s gate, the roster read carrying both
  members' statuses, the empty clear, `status_rejected`, and an unanswered
  publication becoming `failed`/`relay_unavailable` after 15 s. Full helper
  suite 314 passed, 2 ignored (`RUST_TEST_THREADS=1`), `cargo fmt --check`
  clean; `helper_smoke.py` (now also the unconfigured `set_status`/
  `clear_status` refusals and the `userStatus` default), `helper_send_ipc.py`,
  `helper_activation.py` and the 108 Python unit tests pass; every
  `scripts/preview` mode passes, including the new `--status`
  (`tests/Status.qml` + `tests/status_fixture.py`) and `--bridge`.
- Not verified: any publication or read on a real relay (scope
  `UsersWrite`, the relay's answer text, NIP-33 replacement on tie), Buzz
  Desktop showing a status set here (and the reverse), custom-emoji
  `:shortcode:` images (shown as text here), and the visual result on the
  installed shell. A panel older than this one refuses a helper announcing 19
  capabilities: update both together.

## Presence (`presence`) — October 1

Branch `presence` (not merged or installed; no real relay contacted, nothing
real published). Design brief: [PRESENCE_MAP.md](PRESENCE_MAP.md) §1, §3–§5;
upstream references are to the pinned Buzz `781d3951`. Same structure as
`user_status`: the helper derives, signs, publishes and verifies; the panel
sends a preference and an idle hint and presents validated projections.

- What: Buzz Desktop's presence. The account menu gains **Set yourself as…**
  (Auto / Away / Appear offline, the current one marked) directly below
  **Update your status**; the account avatar carries your own state as a small
  corner dot (green online, amber away, grey offline; the connection dot stays
  at the end of the row). Others' state is a dot before the name in DM rows,
  new-DM candidates, the composer's recipient picker and message authors
  (tooltip Online / Away / Offline); no dot when unknown.
- Request: `set_presence {id: UUID, mode: "auto"|"away"|"offline", active:
  bool}` (both required, never null, on no other request). Refused with
  `relay_unavailable` unless authenticated (the panel sends it again on
  connect); otherwise answered at once (`status` frame), the relay's answer
  arriving in the view. An unchanged `(mode, active)` is a no-op.
- Helper (`helper/src/presence.rs`, capability `presence`, 20th): derived
  state `offline` (mode offline), `away` (mode away, or auto and not active),
  `online` (auto and active). Event: pinned `buzz_sdk::build_presence_update`
  (exists at the pin, `builders.rs:1898-1910`): kind 20001, content the state,
  `["status", state]`; sent with `send_raw`, resolved only by the relay's `OK`
  for that exact id (15 s, then `relay_unavailable`). Re-published every 60 s
  while online or away and fresh; offline is published once and never
  repeated. One publication in flight; at most one per 5 s process-wide
  (`presence::GATE`); a change inside the gap is sent when the gap ends (not
  refused). A refused or unanswered heartbeat is a view category only; the
  connection is unaffected. When the last UI bridge disconnects the daemon
  sends `PresenceDetach` (offline once, if anything else was published, then
  nothing until the next `set_presence`); on SIGTERM/idle exit it sends
  `PresenceShutdown` and waits at most 2 s (`ipc::PRESENCE_SHUTDOWN`) for the
  offline `OK` before stopping the session (an unanswered heartbeat is
  abandoned; the 5 s gate still applies).
- Reads: `QueryRequest::Presence {authors ≤ 20}` →
  `{"kinds":[20001],"authors":[…],"limit":n}`, the filter the relay's
  `synthesize_presence` intercepts (`bridge.rs:2539-2631`). Only after the
  panel's first `set_presence` on the connection (no existing fixture issues
  one), on the joined-room check (about every 30 s), after a roster read, and
  once on the first preference; one read in flight, batches of 20 run one after
  another, at most 60 subjects: the selected room's verified roster and the
  partners of listed DMs, without this identity. `presence::verify` is the only
  routine (fail closed, the whole read rejected): signature, kind 20001, signer
  equal to the pinned NIP-11 `self` key (`relay_pin`), exactly one `p` tag with
  canonical 64-hex inside the queried subjects. Per subject the newest event;
  `created_at` more than 240 s from now reads offline; content `online` /
  `away` / `offline` or the legacy `{"status": …}` JSON up to 128 bytes, else
  that subject is unknown; a subject absent from the answer is offline (the
  relay's empty answer is authoritative). Self-signed peer events are never
  used. A failed read keeps the last states until they are 240 s old.
- Status frame: each `recipients.entries[]` gains `presence: "online"|"away"|
  "offline"|null` (this identity's own entry shows what the relay accepted);
  new `presence: {state: unavailable|ready|failed, mode, published,
  lastPublishedAt, category, peers: [{key, presence}]}` (`peers` ≤ 60, sorted,
  never this identity; categories `presence_rejected`, `relay_unavailable`).
- Panel (`Service.qml`): strict validation of `presence` (exact keys, enums,
  `published` and `lastPublishedAt` both or neither, `ready` needs `published`,
  `failed` needs a category, peers canonical, distinct, not this identity) and
  of each roster `presence`; `IdleMonitor` from `Quickshell.Wayland` (installed
  Quickshell 0.3.1: `enabled`, `timeout` in seconds, `respectInhibitors`,
  `isIdle`), 600 s, enabled only on the Wayland platform outside sample mode;
  when it is unavailable (offscreen, or `enabled` turns false because the
  compositor lacks ext-idle-notify-v1) the hint is "active while the panel is
  open". The preference is kept in `presence.json` (`{"version":1,"mode":…}`,
  beside `view.json`, whose exact keys the last-room check pins). `set_presence`
  is sent on connect, on a preference change and when idleness flips, never
  twice for the same `(mode, active)` in a session; a refusal is retried after
  5 s. Sample mode shows fixture states and publishes nothing. The capability
  list now allows 20. `PresenceDot.qml` draws every dot.
- Fixed on the way: `PanelContent.dmPartner` used `Array.isArray` on a
  Repeater's `modelData.participants`, which is an array-like there, so every
  DM row's partner was empty (identicon key, status emoji). It now copies the
  array-like first.
- Evidence (synthetic only): Rust unit tests for the event against the pinned
  builder, the derivation table, heartbeat scheduling and the 5 s gate on a
  fake clock (including a panel flipping idleness every 500 ms), offline on
  detach and shutdown (also with a heartbeat in flight), exact-id `OK`,
  re-authentication, legacy content, and every verification rejection (forged
  signature, self-signed, non-relay signer, missing / extra / bare /
  non-canonical / short `p`, subject outside the roster, wrong kind, stale
  either way, malformed content); NIP-11 (`self` only; a document with only an
  operator `pubkey` yields no signer); protocol shapes; IPC gating
  (`presence_needs_an_authenticated_session_and_reaches_the_actor_as_sent`);
  and `presence_integration` through the production observer on the loopback
  fixture: exactly one signed 20001 `online` with `["status","online"]`
  acknowledged on its exact `OK`, the relay-signed read (`peers`, roster
  entries, own entry), the no-op, away after the gap, the heartbeat, a refusal
  (`presence_rejected`, still authenticated), offline not repeated, a read
  signed by another key ignored, offline on shutdown within 2 s, and offline
  once when the last panel leaves. Every `scripts/preview` mode passes,
  including the new `--presence` (`tests/Presence.qml` +
  `tests/presence_fixture.py`, which also checks the saved `presence.json`).
- Deviation from the brief: the relay's signing key is NIP-11 `self`, not
  `pubkey` (pinned `nip11.rs:36-38,70-72`: `pubkey` is the operator's contact
  and `None` in Buzz; `synthesize_presence` signs with `state.relay_keypair`,
  which `self` advertises). The helper already parses `self` into the pinned,
  per-relay `relay_pin` (`catalog::info_signer`), so no new NIP-11 field was
  added; without `self` there is no pin and no relay-signed read at all.
- Not verified: any publication or read on a real relay (the relay's answer
  text, Redis TTL, whether the deployed relay intercepts the filter), Buzz
  Desktop showing a state set here (and the reverse), the idle flip after 10
  real minutes (on this Hyprland session `IdleMonitor` is created and stays
  enabled), and the visual result on the installed shell. A panel older than
  this one refuses a helper announcing 20 capabilities: update both together.

## Marketplace listing approved — October 1

- omacom/omarchy-plugin-marketplace#9414: after the bounded-client reply, the
  reviewer re-reviewed the complete plugin at `4692efa` and accepted the
  reported remote-build, service-management, installer, privilege and
  package-manager capabilities within the documented explicit setup and
  user-service scope ("this decision applies only to this commit"). The
  marketplace bot published it: https://omarchyplugins.com/plugin.html?id=community.buzz
  (labels `listed`, `manual-setup`, `approved-and-verified`; verification
  method `maintainer-reviewed`). Commits after `4692efa` (0.0.22 onwards) are
  not covered by that review; a listing update goes through the
  marketplace's own re-validation.

- Live verdict (maintainer, October 1, ~22:00 CDT, 0.0.22 installed): "status
  works" — the first real kind-30315 publish from the account menu was
  accepted by the relay and shown back in the panel.

- `release.yml` ran for the first time on the maintainer's word (run
  36807823465, from `main` at 0.0.22): preflight, both native builds, package
  verification and the release job all passed; draft release `v0.0.22` holds
  all ten assets with generated notes. Publishing the draft is the
  maintainer's action on GitHub; the tag appears on publication.

## Model probe runs as a transient service — October 1

- The maintainer's first live **Test model** (vClaude, `opus`) came back
  "The probe failed." The same launcher argv succeeds from a shell; under the
  agent manager's own unit settings it fails with `bwrap: Can't open source
  /usr: Function not implemented`. Bisecting the unit properties:
  `RestrictSUIDSGID=yes` alone reproduces it (systemd's seccomp filter answers
  a syscall bubblewrap uses with ENOSYS); `NoNewPrivileges`, `LockPersonality`
  and `LimitNOFILE=256` are harmless. A `systemd-run --scope` child stays in
  the manager's process tree and inherits that filter; the per-agent units are
  services of their own and never had the problem.
- Fix: `models::probe_argv` now runs the probe as a transient *service* —
  `systemd-run --user --pipe --wait --collect --quiet -p MemoryMax=2G -p
  TasksMax=128 -p RuntimeMaxSec=90 --setenv=… --` — with the four-variable
  environment passed explicitly through `--setenv` (a transient unit does not
  inherit `systemd-run`'s own environment) and the output still arriving on
  the manager's pipe; `RuntimeMaxSec` ends the unit even if the manager gives
  up first. The service unit's hardening is unchanged. Verified by running
  the exact new argv from a transient unit carrying every restriction of
  `omarchy-buzz-agents.service`: `OK`, exit 0. `service_tests` assert the new
  argv including the `--setenv` entries; `docs/AGENTS_SERVICE.md` updated.

## Marketplace preview card — October 1

- The listing showed the marketplace's fallback image ("No supported root
  preview detected"). `SUBMISSION.md` upstream: one optional root
  `preview.png|jpg|jpeg|webp|avif`, ≤ 50 MB and ≤ 40 megapixels; the
  marketplace strips metadata and derives the card and detail images itself.
- Added `preview.png` (1600×900, 59 KB): original text art — a block-letter
  BUZZ wordmark and a small bee in yellow on the shell's dark background,
  "for Omarchy" and a one-line feature list — rendered by
  `scripts/render-preview` from `assets/preview/wordmark.txt` and `bee.txt`
  with ImageMagick and JetBrainsMono Nerd Font. No Block artwork or logo is
  used; the maintainer owns the asset as the submission checklist requires.
- The listing picks it up only through the marketplace's "verify or update a
  listed plugin" form (newer-commit path: fresh validation, security
  baseline and maintainer approval); until then the card stays as listed.

## Header navigation: Back to rooms, Esc order, × — October 1

Branch `navigation` (QML, tests and docs only; not merged or installed; no
relay, helper process or agent service contacted). The maintainer found
"Close · Esc" confusing while another page (for example the vClaude agent)
was open, with the in-page "Back to rooms" link too easy to miss.

- Header shows where you are. On the room view: **Buzz**, the room title
  (`buzzHeaderPlace`), the connection status (`buzzHeaderStatus`) and **×**
  (`buzzHeaderClose`). Every view that replaces the room view — Settings,
  Update your status, an agent's editor and New agent (`subView` =
  `settings`, `status`, `agent`, `new-agent`) — swaps **Buzz** for a bordered,
  keyboard-focusable **← Back to rooms** (`buzzHeaderBack`, room-title size)
  followed by the view's title (`← Back to rooms · vClaude`). Settings opens
  with focus on Back. The in-page links (`buzzSettingsBack`,
  `buzzStatusBack`, `buzzAgentBack`) and the duplicate Settings/status title
  rows are removed; the tests click `buzzHeaderBack`. Invites, joining rooms
  and new direct messages are not separate views: Invite people is a Settings
  section and the other two expand in the sidebar.
- Back (`backToRooms()`) returns the room, drafts and any open thread
  unchanged and puts focus in the composer in use (else the panel). Closing
  Settings or the status view by any route does the same; it used to focus
  the account control.
- Escape is one function, `PanelContent.escapeKey()` (QML reserves the name
  `escape`), called by the panel's Escape handler and by the thread
  composer. One step per press, in order: (1) an open menu, card or picker —
  account menu, profile card, the composer's mention list, recipient picker
  or attach field, the new-message picker, the sidebar's join section;
  (2) the thread panel; (3) the open view, back to rooms; (4) otherwise close
  Buzz. The account menu, profile card, mention list and attach field still
  take Escape themselves while focused, with the same result.
- **×** replaces **Close · Esc** (`buzzClose` is gone) in both the window and
  the overlay; its tooltip is "Close Buzz", plus " · Esc" when Escape would
  close Buzz (the room view with no thread open). The thread panel keeps its
  own ✕ and narrow-window ‹.
- Tests: new `scripts/preview --navigation` (`tests/Navigation.qml`,
  synthetic helper and agent-service frames, no processes) covers the room
  header, each view's Back and title, Back by click and by Enter with focus
  returning to the composer, the Escape order (mention list, recipient
  picker, account menu, profile card, new-message picker, join section,
  thread, view, close), Escape from inside the agent editor and status
  fields, × from a view, both tooltips, and the header fitting at
  720 × 500. `BUZZ_NAVIGATION_CAPTURE_DIR` saves `navigation-rooms.png` and
  `navigation-agent.png`. `--settings`, `--status`, `--agents`,
  `--ansi-art` and `--presentation` now use `buzzHeaderBack`/`buzzHeaderClose`.
  The header keeps one height on every view so opening a view never moves
  the page. `--ansi-art` clicked Browse… in the same tick Settings opened,
  before layout, and only passed because the stale point happened to land on
  the button; it now waits for rendering first (its timer skips ticks during
  that wait).
- Not verified: the overlay on a real desktop (only `--presentation`'s
  synthetic Wayland check), a physical keyboard, and the maintainer's own
  look at the new header.

## Release 0.0.23 — October 1

- Merges `presence` (`13a1310`) and `navigation` (`a8ff282`) on top of the
  probe fix (`747874e`) and the preview card (`5298f15`). After the merge the
  header no longer repeats the room's name on the room view (the timeline row
  keeps it); `--navigation` adjusted. Known flaky tests, both HTTP-fixture
  timing with one-second or six-second windows, seen once each during these
  merges and green on rerun: `auth::history_integration_tests::
  failed_background_refresh_clears_stale_rows` and
  `auth::activity_integration_tests::denied_background_room_is_removed_
  without_changing_selected_history` (1 failure in ~10 runs alone).
- Verified on the merged tree: Rust 328 passed (`RUST_TEST_THREADS=1`), fmt
  clean; Python unittest 108; helper and agents smoke; package, installer,
  verify-package, notices and `check-upstream --self-test`; manifest
  validation; default plus all 26 named preview modes with no `WARN scene` or
  `ERROR`. Capabilities are now 20 (`presence`); helper and plugin must be
  installed together.

- Replaced on the maintainer's request ("the Buzz icon in yellow ASCII"):
  `preview.png` now shows the Buzz app icon as half-block text art
  (`assets/preview/icon.txt`, traced from block/buzz's Apache-2.0
  `desktop/src-tauri/icons/128x128@2x.png` at 64×40 with a 50 % threshold —
  wings, eyes and stripes survive) above a small block-letter BUZZ wordmark,
  in the icon's yellow (`#e3d62e`). The Buzz name and icon are Block's; the
  plugin remains independent, as the README says. The earlier hand-drawn bee
  is gone. `scripts/render-preview` rebuilds it.

## Presence reads tolerate subject-less relay events (0.0.24) — October 1

- 0.0.23 installed and live: helper 0.0.24-to-be's predecessor logged
  `presence read failed: presence_invalid` every 30 s on the maintainer's
  relay. A private-runtime diagnostic (temporary local `eprintln`, not
  committed) showed the relay answering a three-subject read with three
  relay-signed kind-20001 events, valid signatures, one of them with **no
  `p` tag** beside two correct ones. Both the pinned relay source and
  upstream main's `synthesize_presence` always tag, so that relay runs
  another build; the origin of the extra event is unknown.
- `presence::verify` now ignores a relay-signed event that names no usable
  subject (no, several, bare, non-canonical or short `p`) or a subject it
  was not asked for, and still rejects the whole read on a bad signature,
  another kind or a non-relay signer. The closed world holds: only asked-for
  subjects are ever shown. `presence_tests` move those six cases from
  "rejected" to "ignored beside a good event" (14 presence tests, full
  suite 328). Verified against the real relay: every room and the DM read
  cleanly (peers 1, 3, 4, 1), no failures.

## Marketplace update request and draft v0.0.24 — October 1

- Filed omacom/omarchy-plugin-marketplace#9501 on the maintainer's word:
  "Verify and publish a newer upstream commit", `community.buzz` at
  `7d5faf24eb6f6784f8db5790de4b5016d7fefafa`, manual setup kept. The bots
  passed validation (preview detected at this commit) and the baseline is
  `review-required` with the same capability set accepted for the original
  listing (remote-build, service-management, installer, privilege — the
  clock-skew help text naming `sudo systemctl restart systemd-timesyncd` —
  package-manager) and no findings; awaiting a maintainer's
  `approved-and-verified`.
- Draft `v0.0.22` deleted; draft `v0.0.24` cut from the same commit
  (release run 36821877929, ten assets), unpublished until the maintainer
  publishes it.

## Communities: join, switch, leave (`communities`) — October 1

Branch `communities` (not merged or installed; no real relay contacted,
nothing real published, no keyring touched by tests). Design brief:
[COMMUNITY_MAP.md](COMMUNITY_MAP.md) §5–§6; upstream references are to the
pinned Buzz `781d3951` (`leaveCommunity.ts`, `AddCommunityDialog.tsx`,
`InviteRedeemForm.tsx`, `CommunitySwitcher.tsx`, `communityStorage.ts`).
Desktop's order: **Join an existing community** first, then **Create a new
community**. One identity for every community, as Desktop.

- Configuration (`helper/src/config.rs`), format 2:
  `version = 2`, `identity = "<hex>"`, `activeRelay = "<relay>"`, then
  `[[communities]]` tables `{relay, name, joinedAt}` (at most 16, canonical
  relays, unique, labels sanitized to 64 bytes, the active one listed;
  anything else is `invalid_config`, fail closed, nothing rewritten). A
  format-1 file (`relay`, `identity`) is migrated in place on first load: its
  bytes are copied to `config.v1.toml` (0600, a timestamped name if a
  different backup exists), then the format-2 file replaces it atomically;
  if that cannot be written the migrated view is still used and the old file
  stays. `Config` keeps `relay` (the active one) and `identity` for every
  existing caller. `omarchy-buzz setup relay` keeps its old meaning (another
  relay clears the identity and the list). Secret Service entries are
  unchanged (`relay|identity` per community); the secret is stored under a
  community's account before the configuration names it, and no entry is ever
  deleted (leaving keeps it).
- Requests (capability `communities`, 21st): `join_community {id: UUID,
  input, generation, instanceId}`, `switch_community {id: UUID, relay,
  generation, instanceId}`, `rename_community {id: UUID, relay, name}`,
  `leave_community {id: UUID, relay, generation, instanceId}`. Refused before
  the actor with `join_busy` for another scope, another community request,
  a send/DM open/upload/invite still running or while connecting; a leave
  without an identity is `relay_unavailable`. Answered with a `status` frame
  or a fixed category: `join_invalid`, `join_rejected`, `join_rate_limited`,
  `join_busy`, `join_last`, `join_full`, `policy_required`,
  `relay_unavailable`, `identity_unavailable`, `config_unavailable`,
  `community_unknown`, `name_invalid`, `leave_rejected`, `leave_owner`.
- Status: `communities: {state: ready|joining|switching|renaming|leaving|
  failed, active, entries: [{relay, name, host, active, hint}], category,
  pendingInvite, notice}`. `hint` is the relay's NIP-11 `name` (sanitized and
  bounded like a profile name, cached per helper process, never a label);
  `notice` is `already_absent` after a leave the relay answered "not a relay
  member"; `pendingInvite` marks a first-setup join from an invite link.
- Join (`helper/src/communities.rs`): the input is an invite link
  (`https://<relay>/invite/<code>`, `buzz://join?relay=…&code=…`, parsed by
  `join::parse_invite`), a community URL (`wss://`, `https://` → `wss://`,
  `http://` → `ws://` for this computer only, a bare host → `wss://`), or a
  bare code for the active community; every relay goes through
  `config::canonical_relay`. One join at a time, at least 5 s apart. An
  already listed community without an invite is a switch. Otherwise the
  relay's NIP-11 is read (its signer may not be this identity); an invite
  reads the join policy and, without one, makes the NIP-98 claim with the same
  key against that relay (`join::check_relay` is unchanged: it still binds
  `claim_invite` to the active relay; joining another relay goes through this
  path). With terms, the community is added and switched to and
  `status.setup` shows the policy for `accept_invite` (**Accept and join**). A
  URL without an invite is added only if the relay accepts this identity's
  NIP-42 sign-in (a refusal is `join_rejected`). With no identity yet (first
  setup) only the relay is checked and saved. Every change of the active
  relay goes through `auth::apply_loaded_config`: new generation, full status
  reset, reconnect.
- Leave: the last community is refused (`join_last`). If the relay's NIP-11
  lists NIP 43, Desktop's event is published on its own authenticated
  connection: kind 28936, empty content, tags `[["-"]]`, signed by the
  identity (`nostr::EventBuilder`, `Tag::protected()`; no pinned buzz-sdk
  builder exists), resolved by the `OK` for that id: accepted → removed;
  "not a relay member" (in the `OK` or the NIP-42 refusal) → removed with the
  notice; "owner cannot leave" → `leave_owner`; anything else
  `leave_rejected`; no answer `relay_unavailable` (kept; leaving again shows
  whether it applied). A relay without NIP 43 is removed without a request.
  Leaving the active community switches to the next one listed (else the one
  before).
- Panel: the account menu's Communities block (current community with host,
  the others to switch to, **Join an existing community…**, **Create a new
  community…**) sits above Send feedback / Update your status. **Join an
  existing community** (header `← Back to rooms · Join an existing community`)
  uses Desktop's copy: "Use the community URL or invite link you received.",
  "Community URL or invite link", placeholder "https://community.example.com
  or paste an invite link", **Join community** disabled until text is
  entered, a joining line and fixed failure sentences (`join_invalid` is
  Desktop's "Please enter a valid invite link or community URL",
  `join_rejected` its "Not a member yet…"). Success returns to the rooms.
  **Create a new community** says in two sentences that communities are
  created at buzz.xyz in the browser and this panel cannot create one, offers
  **Open buzz.xyz**, then "Paste your new community's URL or invite link"
  into the same join. Settings → **Communities** lists them with inline
  **Rename** and **Leave community** (second click **Confirm leave**),
  disabled with a note for the only one. First setup offers the same Join /
  Create choice (Join selected) with the same components; an invite link
  entered before the identity exists is redeemed right after **Create a new
  identity on this device**. Older helpers without `communities` keep the
  relay-only first setup. Sample mode has two fixture communities (switching
  is presentation only). `view.json` is now version 2, `{rooms: {"relay|
  identity": roomId}}` for up to 16 communities (version 1 still read), so
  each community keeps its last room across switches.
- Evidence (synthetic only): Rust `config::tests` (migration with backup,
  idempotence, unwritable directory, different existing backup, 14 damaged
  files), `communities::tests` (every input shape and 24 hostile ones, NIP-11
  name sanitization, invite claim to a new loopback relay with the same
  identity and NIP-98 proof, refused claims and a relay-signer key adding
  nothing, terms left for acceptance, URL join only after NIP-42 acceptance,
  first setup, rate limit, switch, rename bounds, leave event shape and every
  leave outcome, last-community refusal, generation bump with old state
  cleared, request shapes); `tests/helper_smoke.py` (unconfigured refusals,
  format-2 file); `scripts/preview --communities` (`tests/Communities.qml` +
  `tests/communities_fixture.py`, also checking `view.json`).
- Not verified: anything against a real relay (claim on a second relay, the
  NIP-42 refusal text of a deployed relay, NIP-43 leave on the deployed
  relay), migration of the installed configuration, Buzz Desktop seeing the
  same membership, and the rendered menu on the installed shell. A panel
  older than this one refuses a helper announcing 21 capabilities: update
  both together.

## Release 0.0.25 — October 1

- Merges `communities` (`b7d695b`). Before the merge, the main checkout held
  uncommitted work by a Codex agent the maintainer had started and then
  stopped (a single-relay `switch_community` with capability
  `community_switch`, 13 files); on the maintainer's word it was parked on a
  branch, found to be a subset of the merged feature, and deleted.
- `tests/agents_smoke.py` now writes a format-2 config fixture (the old
  format-1 fixture was migrated on load and left `config.v1.toml`, which the
  test's write check did not expect).
- Verified on the merged tree: Rust 348 passed (`RUST_TEST_THREADS=1`), fmt
  clean; Python unittest 108; helper and agents smoke; package, installer,
  verify-package, notices; default plus all 27 named preview modes green.
  Capabilities are now 21 (`communities`); helper and plugin install together.
  The installed `config.toml` (format 1) will be migrated on first start,
  with `config.v1.toml` kept beside it.

- Live verdict (maintainer, October 1, ~16:45 CDT, 0.0.25 installed): a
  plain-URL join of a second, separately hosted community was first refused
  (`join_rejected`, "Not a member yet…" — the identity was not a member
  there); after the maintainer added the plugin's public key as a member
  from Buzz Desktop (owner identity), the same join succeeded: the community
  was added, switched to and authenticated with the same identity — "it
  worked". The migrated config holds two entries. One `presence read
  failed: query_busy` line appeared once at the first start after the
  install (overlap with the initial catalog load) and did not repeat.

## Post-join welcome and empty states — October 1

Branch `welcome` (QML, tests and docs only; not merged or installed; no relay,
helper process, keyring or unit contacted). After a live join of a second
community the maintainer saw an empty room pane titled "Connect Buzz", a
header reading "Authenticated · history unavailable", "Partial list · 0 shown
(limit 20)" in the sidebar, "Me" on the account control and vClaude's avatar
as a few stray characters: "there should be some kind of success and next
step after joining".

- **"Connect Buzz"** was the room pane's title fallback for "no room
  selected" (`PanelContent.qml`, the timeline's title row). It was meant for
  setup but showed whenever a connected community had no room. That row is
  now hidden while the welcome pane shows, and the fallback text is used only
  when not connected (the setup pane keeps it).
- **Success line.** `Service.communityArrived(kind, name)` fires after a join
  or switch the panel asked for: `joined` when the now-active community was
  not listed before the request, `switched` when it was (a join of an already
  listed URL), never in first setup (no identity) and, for a join that shows
  terms, only once they are accepted and claimed. The panel shows "You joined
  <name>." or, for a switch chosen from the account menu only, "Switched to
  <name>." (`buzzCommunityJoined`, dismissible with ✕
  `buzzCommunityJoinedDismiss`) at the top of the room pane. It hides after
  8 s (`arrivalTimeout`), on opening any view, opening a thread, or choosing
  another room (the room a new community selects by itself does not count).
  Switches nobody chose there — startup, the helper moving on after leaving
  the active community, a direct `service.switchCommunity` — say nothing.
  Sample data's presentation-only switch says "Switched to …" at once.
- **Welcome pane** (`buzzWelcomePane`) replaces the empty room view when the
  helper is authenticated, the catalog is `partial` or `ready` and lists no
  stream room (`Service.noRoomsJoined`) and no direct message is selected:
  "Welcome to <local label>" (`buzzWelcomeTitle`), the host underneath when it
  differs (`buzzWelcomeHost`), "Pick a room to get started."
  (`buzzWelcomeLead`), the open rooms inline (the same `JoinCommunity`
  component, model, Join buttons, refusals, loading and failure wording, with
  `buzzWelcome…` object names: `buzzWelcomeOpenRooms`, `buzzWelcomeOpenRoom`,
  `buzzWelcomeOpenRoomJoin`, `buzzWelcomeOpenRoomsStatus`), then "Have an
  invite? Paste it below" with the invite field (`buzzWelcomeInviteInput`,
  same redeem/terms path), then **Switch community** (`buzzWelcomeSwitch`),
  which opens the account menu. Joining a room selects it through the
  existing `joinTarget`/`selectJoinedRoom` path, so the pane goes by itself.
  `JoinCommunity` gained `prefix`, `showInvite` and `inviteCaption`; the
  sidebar's copy keeps its `buzz…` names. The sidebar's open-rooms section
  stays expanded by default with no rooms (unchanged), so the open rooms
  appear twice on a wide window; both copies share one model and state.
- **Open rooms once per community.** The automatic `open_rooms` request on
  "no rooms" now waits for the catalog (`noRoomsJoined`, not merely an empty
  list while loading) and is made again after a generation change; before,
  the one-shot flag was reset only on disconnect, so a second empty
  community never asked.
- **Wording.** Header: "Authenticated · no rooms joined yet" in that state;
  "history unavailable" stays for a selected room without history. Sidebar:
  "Rooms · none joined" instead of the empty partial count.
- **Account control.** Without a profile name on the active community's
  verified roster it shows the key's short form (`identity.slice(0, 12)` +
  "…", as message authors without a name), tooltip starting "No profile name
  on this community yet". "Me" remains only for sample data (no key). Note:
  the roster is per selected room, so the name also falls back while no room
  is selected or before the roster loads.
- **vClaude's avatar.** Not a relay or fallback failure: agent avatar art is
  stored only on this machine (`avatars.json`, keyed by persona id, read
  unchanged in every community; the 30175 persona record carries no art).
  The installed store holds, for vClaude's persona, a 33-character plain
  pasted sketch (`x`, `\`, `_`, starting with an empty line); the yellow ANSI
  portrait is stored under the maintainer's own public key (the account
  avatar). The sidebar drew exactly that sketch. `BuzzAvatar` now drops
  leading blank lines of plain art when rendering (the stored form is
  unchanged, so existing files stay valid); grid art whose thumbnail is empty
  and agents without art show the key's identicon. To give vClaude the
  portrait, choose the `.ans` file in its editor.
- Tests: new `scripts/preview --welcome` (`tests/Welcome.qml` +
  `tests/welcome_fixture.py`; synthetic helper and agent frames): success
  line, its timeout and dismissal by room change and by Settings; welcome
  pane with open rooms loading then listed, Join wiring, invite field and
  Switch community; header and sidebar wording; pane gone after a room join;
  menu switch announced, a direct switch silent; account fallback and
  tooltip; one agent without art (identicon), one with the installed sketch's
  shape (shown without its blank line), empty grid art (identicon), the same
  in both communities. `BUZZ_WELCOME_CAPTURE_DIR` saves `welcome.png`.
  Default plus all 28 named preview modes pass (`--bridge` against a local
  debug helper build).
- Not verified: the installed shell, a real relay's join and open-rooms
  timing, and the maintainer's look at the pane.
- After the merge (`c7209b9`): the sidebar's open-rooms section now stays
  folded while the welcome pane lists the same rooms (it still opens on
  request, and on its own when there is no welcome pane); `--welcome` and
  `--onboarding` updated to the pane's copies. Sweep note: a preview sweep
  can leave a crashed mode's `quickshell` behind, which then fails later
  modes (`--ansi-art`, `--navigation`, `--settings` here); each passes alone
  once the stray instance is killed by PID.

## Agents belong to a community — October 1

Branch `agent-community` (not merged or installed; no relay, keyring, systemd
or real agent state touched; synthetic fixtures and loopback relays only).
Found live: after the maintainer joined a second community and switched to
it, the agent manager's `scope()` returned the *active* community's relay, so
any create, start, update or probe would have bound an agent to a relay where
it was never enrolled, and the editor offered the wrong community's rooms.
The running unit of the one real agent (vClaude) is still correct only
because it was generated before the switch.

- **Record.** Persona gains `relay`, the canonical relay of the community the
  agent belongs to: the active one when it is created (refused with
  `relay_unavailable` when there is no identity or the configuration does not
  list the active relay), never changed afterwards. `scope()` is gone: every
  path takes the persona's `relay` — rooms check, enrollment, republication
  (30175/30177/9000/9001/0) with that community's owner key
  (`<relay>|<identity>`), unit `--relay` (`unit::exec_argv` no longer takes a
  relay argument), start at login, the 9001 removals of `delete_agent`; only
  the owner identity comes from the configuration. `probe_model` never used a
  relay and still does not. Rooms are checked only in the helper's verified
  catalog, which exists for the active community: a rooms change or
  `enroll_agent` of another community's agent is refused with
  `relay_unavailable` until it is active again (nothing is asked of the
  catalog); start, stop, start at login, republishing edits, the probe and
  delete work for any agent.
- **Migration** (`Store::open_with`, once, when the service opens): a persona
  without `relay` takes the `--relay` of its generated unit file
  (`omarchy-buzz-agent-<id>.service`, read only: user-owned, unlinked,
  regular, ≤ 64 KiB, exactly one `ExecStart=` in the generator's quoting,
  exactly one canonical relay), else the configuration's first community
  (asked at most once). An unsafe or ambiguous unit file, or no community,
  refuses the store (`store_invalid`, nothing written, the next start tries
  again); the migrated store is validated and written back atomically before
  use. For this machine: vClaude's unit names the first community, which is
  also the first listed, so both rules give the same relay.
- **IPC.** Status gains `activeRelay` (string or null); each agent gains
  `relay` and `community` (the configuration's local name, or `host[:port]`
  when it is no longer listed): 19 keys. No new request.
- **Panel.** The Agents section lists the agents of the community the helper
  shows; the others follow under a muted **In other communities** heading as
  "vClaude · in <community>" with no Start or direct message. Their editor is
  read-only: "Community: <name>", "Enrolled in <community>. Switch to that
  community to manage it.", no Save/Enroll/Start/Stop/Test/Delete, fields
  disabled, only the agent's own saved rooms ("Room 1234abcd…"), and every
  mutation is refused in `AgentService` as well. Every editor names its
  community (a new agent's: the current one), and the room picker offers only
  that community's verified rooms. The current community is the main
  helper's relay (the agent service's `activeRelay` when the helper has
  none); the panel re-sends `subscribe` to the agent service when the active
  community changes so `activeRelay` follows. A direct message with an agent
  exists only in the community where it was opened (the helper's catalog is
  per community), which `--communities` now shows.
- Evidence: Rust `store_tests` (field rule, migration from a real generated
  unit file plus the first community with a single configuration read,
  idempotence, unit file untouched, a persona's own relay kept, eight unsafe or
  ambiguous unit files and a symlink refused with the store untouched, the
  quoting parser), `unit_tests` (launch relay is the persona's; bad relays
  refused), `service_tests` (two loopback relays: create binds to the active
  community, enrollment on it only; after a switch the unit, start at login,
  republication and owner-key lookups use the agent's relay, rooms change and
  re-enroll refused without asking the catalog, the probe has no relay, a new
  agent binds to the new community, delete leaves the agent's own rooms,
  unlisted community shown by host; create refused without a listed active
  community or identity; the service migrating a store through its config
  loader; status keys), `tests/agents_smoke.py` (relay round trip; a store
  without `relay` migrated from a unit file and from the first community),
  `scripts/preview --agents` (grouping, read-only editor, room scoping, 12
  new refused frames) and `--communities` (agent service following the
  switch both ways, room lists per community, the DM row only in vClaude's
  community); `--welcome` and `--navigation` fixtures updated.
- Not verified: the migration against the installed store and vClaude's real
  unit file (by design: never read here), the installed shell, and a real
  relay. Update the helper and the plugin together: an older panel refuses
  the new status keys, and an older service's frames lack them.

### Not built: "Add to this community" (step 2) — design

`enroll_agent_in {agentId, relay}` (the same agent identity in a second
community) needs a persona-record redesign that would touch every path this
section just bound to one relay, so it stops here. Design:

- **Record (store version 2).** A persona keeps the definition and identity
  (`id`, `name`, `description`, `instructions`, `harness`, `model`,
  `acpCommand`, `respondTo`, `answersDms`, `identity`, `authTag`) and gains
  `instances: [{relay, rooms, workspace, startAtLogin, published,
  memberRooms, publishedAt, lastError}]`; version 1 is wrapped into one
  instance on load (atomic, once, as above). Relays unique per persona,
  identities still unique across personas.
- **Units and workspaces.** The first instance keeps
  `omarchy-buzz-agent-<id>.service` (vClaude's running unit keeps its name);
  others are `omarchy-buzz-agent-<id>-<h>.service`, `h` = the first 12 hex
  digits of SHA-256 of the canonical relay; `unit::checked_unit` accepts
  exactly those two forms. Default workspace `…/omarchy-buzz-room-workspaces/
  <id>-<h>`; the workspace rules treat instances as separate agents. The
  attestation and instructions files are shared: the NIP-OA tag binds owner
  and agent, not a relay.
- **Requests.** `enroll_agent_in {agentId, relay, rooms}` — the contract
  sketch has no `rooms`, but an instance needs 1–8 rooms verified in that
  community's catalog, so the relay must be the active one and the rooms come
  from the editor (`answersDms` alone could allow none; that is a separate
  decision). It admits the agent key there (kind 9000 per room with the
  owner's key for that community, the existing `enroll.rs` path), publishes
  30175/30177 and the kind-0 profile there, and creates the instance.
  `start_agent`, `stop_agent`, `set_start_at_login` and a rooms `update_agent`
  gain an optional `relay` (default: the first instance);
  `leave_agent_community {agentId, relay}` removes one instance (9001 per
  room, unit removed); `delete_agent` removes all and forgets the key only
  with the last.
- **Status.** Each agent gains `instances: [{relay, community, rooms, unit,
  startAtLogin, published, lastError}]`; the top-level `relay`/`community`
  stay the first instance's for compatibility.
- **Panel.** The editor's **Communities** list shows the instances; **Add to
  <active community>** appears when the agent is enrolled, has no instance
  there and the main helper is authenticated there (the owner is a member).
- **Shared key, trade-off.** One Secret Service entry for every community:
  the agent is the same pubkey everywhere (recognizable, one avatar, one
  attestation), but a leaked key speaks in every community at once and a
  revocation must reach every relay; per-community keys would isolate that
  at the cost of separate identities and attestations.

## Release 0.0.26 — October 1

- Merges `agent-community` (`ba7073c`): agents belong to a community (persona
  `relay`, migration from the unit file, every relay path per agent, the
  Agents section grouped by community). "Add to this community" (one agent,
  several community instances) is designed in the checkpoint and built next.
- `tests/Navigation.qml`: the 720×500 agent-editor header measurement now
  waits one more stage tick for layout; it had failed about one run in three
  across several merges and passes 6/6 after the change.
- Verified on the merged tree: Rust 355 passed (`RUST_TEST_THREADS=1`), fmt
  clean; Python 108; helper and agents smoke; packaging; default plus all 28
  named previews. Helper and plugin install together (new status keys).

## Agent instances per community — October 1

Branch `agent-instances` (not merged or installed; no relay, keyring, systemd
or real agent state touched; synthetic fixtures and loopback relays only).
Builds step 2 of "Agents belong to a community": one agent (one identity) in
several communities, following the design above; decisions it left open are
marked **Decided**.

- **Store version 2** (`docs/AGENTS_SERVICE.md` "Store version 2"): an agent
  keeps its definition, identity and attestation once, and `instances[]`, one
  per community (`relay`, `primary`, `rooms`, `workspace`, `startAtLogin`,
  `published`, `memberRooms`, `publishedAt`, `lastError`). A version 1 store
  is wrapped on load, once: the relay migration first, then each persona
  becomes one primary instance with every field as it was; the store is
  validated, the version 1 bytes kept in `personas.v1.json`, the version 2
  store written atomically, all before use; any failure refuses the store and
  writes nothing more. **Decided:** keep that backup (a downgrade needs it:
  older helpers refuse version 2).
- **Names.** Primary instance: `omarchy-buzz-agent-<id>.service` and
  workspace `<id>` (vClaude's running unit and workspace are its primary
  instance's); others `<id>-<h>`, `h` = first 12 hex of SHA-256 of the
  canonical relay. `unit::checked_unit` accepts exactly those two forms.
  **Decided:** `primary` is stored, not derived from position, so leaving the
  first community does not rename the others' units; the default workspace of
  every instance is named by the same key (the design's `<id>-<h>` for
  further instances, the legacy `<id>` for the primary).
- **Requests.** `enroll_agent_in {agentId, relay, rooms}` (relay = the active
  community, 1–8 rooms verified there; refusals: unknown or never-enrolled
  agent, already there, four instances, unverified rooms → `agent_invalid`;
  another community or no catalog → `relay_unavailable`; an attestation not
  the current owner's → `enroll_failed`). **Decided:** no zero-room instance,
  even with `answersDms` (no membership this service made or can verify
  there). **Decided:** a failed publication keeps the instance unpublished
  for a retry with `enroll_agent {agentId, relay}` rather than rolling it
  back (acknowledged 9000s are recorded). Optional `relay` on `start_agent`,
  `stop_agent`, `set_start_at_login`, `enroll_agent` and `update_agent`
  (rooms/workspace of that instance; definition edits republish in every
  community and harness/answering changes stop every running instance).
  `leave_agent_community {agentId, relay}`: 9001 per room, unit removed,
  instance dropped, workspace and 30175/30177 kept; never the last.
  `delete_agent` leaves every community's rooms and removes every unit; the
  key goes only with `forget: true`. **Decided:** at most 4 instances per
  agent — the largest valid store (16 × 4, every field at its limit) is
  1 013 060 bytes of the 1 MiB bound.
- **Status.** Each agent gains `instances: [{relay, community, rooms, unit
  (name), startAtLogin, published, lastError, state}]` (20 agent keys, 8 per
  instance); top-level fields stay the first instance's. **Decided:** the
  instance workspace is not reported (the panel edits only the first
  community's workspace and shows the others' default path).
- **Panel.** An agent is listed and managed in every community it has an
  instance in (the sidebar no longer looks only at its first); others stay
  under "In other communities" as "· in <communities>". The editor edits the
  current community's rooms (requests name its relay), and lists
  **Communities**: each instance's state, rooms (names for this community's
  verified rooms, short ids otherwise), Start/Stop/Bring online for the other communities
  (this one's are the editor's buttons), **Bring online** for this community
  when unpublished or its runner is offline, and a confirmed **Leave <community>** while
  there are two or more ("Its only community cannot be left; delete the agent
  instead."). **Add to <community>** (with this community's verified rooms)
  shows for an enrolled agent with no instance here when the helper is
  authenticated here and the agent service's active relay is this one.
- Evidence: Rust `store_tests` (wrap with and without `relay`, a realistic
  running vClaude-like record keeping its unit name, workspace, rooms,
  memberships and byte-identical unit file; backup; failed wrap writes
  nothing; instance rules and names; worst-case size), `unit_tests` (suffixed
  names accepted, eight malformed ones refused; a further instance's argv and
  `Description=`), `request` tests (new shapes, malformed rooms/relays),
  `service_tests` (two loopback relays: every refusal, the join's exact
  events with the same identity and that community's owner key, per-instance
  start/stop/start-at-login/rooms, definition republication in both, leaving
  the primary, the last refused, a new suffixed instance, delete across both
  with `forget`; a failed join kept and retried; a version 1 store with a
  running unit keeps being managed under the same unit name), status keys and
  the 1 MiB worst case with instances; `tests/agents_smoke.py` (version 2
  store, wrap with backup and unit names, instances reported and left,
  refusals); `scripts/preview --agents` (instance frame validation, an agent
  in two communities listed here, Communities list, Add gating) and
  `--communities` (Add to second end to end, an agent in two communities
  listed under both, Leave with confirmation, the last kept).
- Not verified: the wrap against the installed store and vClaude's real unit
  (never read here), a real relay accepting a kind 9000 for an agent key that
  was first admitted elsewhere, two units of one identity running at once
  against two relays, and the installed shell. Update the helper and plugin
  together: an older panel refuses `instances`; an older helper refuses a
  version 2 store (restore `personas.v1.json` before downgrading).

## Release 0.0.27 — October 1

- Merges `agent-instances` (`5f5a642`): one agent in several communities
  (store version 2 with `personas.v1.json` backup, per-instance units and
  workspaces, `enroll_agent_in`, `leave_agent_community`, the editor's
  Communities list and **Add to <community>**), plus `docs/AGENTS_QUICKSTART.md`
  for a different person's fresh machine. Findings for that path: harness
  bundles are ARM64-only today (`agent-bundle` refuses other architectures;
  the Codex pin is linux-arm64), and admitting an agent to a room needs the
  person to be that room's owner or admin (kind 9000 signed by the owner).
- Verified on the merged tree: Rust 363 passed (`RUST_TEST_THREADS=1`), fmt
  clean; Python 108; helper and agents smoke; packaging; default plus all 28
  named previews (`--agents` timed out once inside the sweep at its 15 s
  budget and passed 3/3 alone). Helper and plugin install together: an older
  panel refuses `instances`, an older helper refuses a version-2 store
  (downgrade = restore `personas.v1.json` first).

## Members re-read after agent changes and for unknown authors; × only in the overlay — October 1

- Live: vClaude answered in the second community (its first instance there),
  but the panel showed the reply's author as the hex key and the `@` picker
  did not know it: the room's member list is read when a room is opened and
  nothing re-read it after the agent was added. Two re-reads now exist, both
  only with `room_recipients`: `AgentService.membershipChanged` (after
  `enroll_agent`, `enroll_agent_in`, `leave_agent_community`, `delete_agent`,
  `update_agent` complete) makes `Service` fetch the open room's members
  again; and `Service.noteUnknownAuthors` re-reads them when history or
  thread rows carry an author the list does not know, at most once per 30 s
  per room. `--agents` asserts exactly one extra request after an update;
  `--author-names` covers the unknown-author rule and the capability gate.
- Maintainer: "let's remove the × to close the Buzz plugin. The user can use
  super + w like other windows." `buzzHeaderClose` is now visible only in the
  overlay (no frame there); Esc from the room view still closes either
  presentation. `--navigation` and `--settings` assert the rule; the
  navigation header-fit check measures the status text when × is hidden, and
  the main-window agent-header measurement moved one tick later (the same
  race the 720×500 check had).

## Release 0.0.28 — October 2

- Merges `x86_64-agent-bundle` (#4, `9af23d6`): harness bundles for x86-64 as
  well as ARM64. Pins are per architecture (Claude Code 2.1.280 from
  `claude-agent-sdk-linux-<arch>` 0.3.280, `@openai/codex` 0.158.0 native
  package, stock Buzz binaries from runs 36639519388 for ARM64 and 37077396263
  for x86-64), and `bundle.json` records `architecture` (absent = aarch64).
  `agent-login` and `room-codex` choose the Codex binary by architecture, and
  the stock-agent workflow builds both. Reported in #3.
- `room-sandbox` links `/lib64` like the host. x86-64 binaries name their
  loader `/lib64/ld-linux-x86-64.so.2`; without the link nothing could start
  inside the agent sandbox on x86-64 (`execvp … No such file or directory`).
  `--check` cannot detect this because it never starts the sandbox.
- Includes `3a63500` (re-read room members after agent changes and unknown
  authors).
- Verified on x86-64 (Omarchy, the first non-ARM64 machine): Python 111 (adds
  architecture, pin and `/lib64` loader tests), `helper_install.py`; a Claude
  Code bundle assembled from the CI artifact reports `ready` and
  `agent-login --dry-run` returns the terminal command. Not yet verified on
  x86-64: sign-in through the panel, enrollment, start and a room reply; a
  Codex bundle. The Rust suite, helper smoke and packaging for both
  architectures run in the release workflow.

## ASCII avatar gallery — October 3, 2026

Branch `ascii-avatar-gallery` (from `0a90ac3`); QML and tests only, no helper,
service or Rust change, not installed.

- `plugin/AvatarLibrary.js`: 140 original plain-ASCII avatars in ten categories
  (animals, faces and characters, robots and tech, nature, objects, symbols and
  abstract, food, space, geometric patterns, retro and game). Each is at most 6
  lines of 12 columns, printable ASCII, in the exact form `AnsiArt.storedArt`
  keeps, so every avatar renders as text in the bar, messages and profile card.
  `tests/avatar_library.cjs` checks every entry against the real validator.
- `plugin/AvatarGallery.qml`, placed under the avatar controls in Settings:
  Previous/Next, Left/Right keys, Shuffle (never repeats the current one), a
  category filter, a counter such as `1 / 140 · Animals`, previews with the real
  `BuzzAvatar` at bar, message and profile size, and Save through the existing
  `setOwnAvatarArt` (local `avatars.json`, not published). **Create your own**
  takes pasted or typed art and checks it live with `AnsiArt.check` (new): too
  wide, too tall, invalid characters, too large; colored `.ans` art is accepted
  with its own limits and stored sanitized. **Edit a copy** moves a library
  avatar into that box. The file loader is unchanged.
- Evidence: `scripts/preview --avatar-gallery`, `node tests/avatar_library.cjs`.
- Not done: the agent editor's avatar field does not offer the gallery yet.

## Automatic reconnection — October 3

- Reported: after a VPN switch Buzz stayed disconnected until **Retry
  connection**, and the community connection was lost "once in a while"; three
  helper reinstalls left the panel's bridge ended overnight.
- Helper `Backoff`: `relay_timeout`, `relay_unavailable`, `relay_resource_limit`
  and now `relay_protocol_error` are retried without limit (1, 2, 4… s, capped
  at 30 s, jittered to 75–125 % and never above the cap). Delays start over
  only after 60 s of fresh session (`Backoff::healthy`), not on the first probe
  answer. Rejected re-authentication and `clock_skew` keep their five retries
  (counted separately, so network failures no longer spend them); a rejected
  first authentication, configuration and identity failures still wait for
  Retry. This replaces the shared 1/2/4/8/16 budget described above.
- `status.reconnecting` (new, boolean) is true while an automatic retry is
  scheduled or under way (`disconnected`/`connecting` with the failure's
  category) and never while `authenticated`. The panel shows "Reconnecting…"
  (bar "Reconnecting", amber account dot). Older panels ignore the field;
  older helpers omit it. No capability or category was added.
- Liveness: a `CLOSED` reply to the exact COUNT probe ("rate-limited:",
  "error:") now counts as an answer and keeps the session; only
  "auth-required:" reconnects (with backoff). Undecodable frames on an
  authenticated connection are dropped instead of ending it. Passive liveness
  from relay pings was not built: the pinned ws-client answers pings inside
  `recv_one` and never surfaces them.
- A background joined-room check that fails transiently (timeout, unavailable,
  busy, rate-limited) keeps the last verified catalog, history, thread and
  roster; a changed relay identity, a denial or an invalid answer still clears
  them. A 401/403 from the relay's `/info` is `discovery_denied` (formerly
  `discovery_unavailable`), so a refusal is never mistaken for an outage; the
  panel still shows `room_catalog_unavailable`.
- Panel: an ended `ui-bridge` restarts after 1, 2, 5, 10 s, then every 30 s
  (`autoRestart`, on with `autoConnect`; not for `incompatible_response`); the
  delays start over after a bridge that lived 60 s. Opening the panel retries
  at once, at most every 5 s, when the relay connection or the bridge is lost.
  `--bridge` now restarts the daemon and expects the bridge back without Retry.
- Not built: reacting to network changes (`ip monitor`, NetworkManager). The
  30 s cap bounds the delay after a VPN or Wi-Fi change.

## Notifications over D-Bus, none in argv — October 3

- Finding (omacom/omarchy-plugin-marketplace#9501): default DM notifications put
  up to 100 characters of private text, plus the sender and room name, in the
  arguments of `omarchy notification send` and its `busctl` call, readable by
  other local users on systems without `/proc` hidepid.
- New helper capability `desktop_notify` (listed in `protocol.rs`,
  `Service.qml` `knownCapabilities` and `tests/helper_smoke.py`) and request
  `notify`: `title`, `body`, `roomId`, optional `rootId`, `generation`,
  `instanceId` and a UUID `id`. A stale scope is refused with
  `notify_scope_changed`; the title is at most 200 bytes and the body 300
  after sanitizing (controls and bidi become spaces); an empty title is
  invalid. The helper (`helper/src/notify.rs`) calls
  `org.freedesktop.Notifications.Notify` on the session bus directly, with the
  same arguments and hints as `omarchy-notification-send`, and escapes the body
  (`& < >`) once; `Notifications.js` no longer escapes. The reply is the usual
  status frame as soon as the request is accepted; delivery runs in the
  background (one at a time, 3 s call timeout, 5 s deadline) and a failure is a
  category on the daemon's stderr, never text.
- Dependency: `dbus = "=0.9.12"`, the crate `keyring` already pulled in
  (default features, system `libdbus`); `Cargo.lock` gains only the direct
  edge. `zbus` was not needed.
- Panel: with the capability, `sendNextNotification` writes the request to the
  bridge and starts no process. Without it (older helper) it sends the fixed
  "New Buzz message" with no body through `omarchy notification send`, with
  only the click target in argv. Modes, text on/off, suppression and the
  queue's revalidation are unchanged. `Notifications.arg` (the leading-dash
  guard) is kept but no longer used.
- Evidence: Rust unit tests for request validation, scope refusal, the Notify
  argument and hint construction (including the `omarchy-exec-argv` JSON),
  and real `Notify` calls against a fake notification server on a private
  `dbus-daemon` (skipped when `dbus-daemon` is missing), including server
  error, no owner and no bus; `scripts/preview --notifications` (IPC requests
  carry the text and no process does; the fallback argv is content-free);
  one real notification sent to the user session bus and seen on
  `busctl --user monitor` with its returned id.
- Not verified: how Omarchy's notification UI renders the toast and what a
  click does (not visible to the agent); a failed `Notify` is not shown in the
  panel.

## Release 0.0.29 — October 4

Everything since 0.0.28, merged through PRs #6–#19, each reviewed by Codex
until clean:

- **Security:** every tooltip renders as plain text (#13; marketplace finding,
  a status `<img>` contacted a remote host on hover). Notifications are sent
  by the helper straight to `org.freedesktop.Notifications` over D-Bus; no
  message text, sender or room ever appears in process arguments, and queued
  notices are rechecked against the session and room access right before
  delivery (#16; marketplace finding). Older helpers get a content-free
  fallback.
- **Connection:** reconnects without limit after network changes or relay
  restarts (1 s → 30 s with jitter); a busy relay or an undecodable frame no
  longer ends the session; temporary catalog failures keep the views; the
  panel restarts its helper bridge itself (#10).
- **Messaging:** New message picks people from the relay directory with
  search, like Desktop (#7); edit and delete your own messages and react with
  any emoji (#12); notifications name the sender and room and open it on click
  (#11).
- **Rooms:** create rooms, room settings (topic, details, members for owners
  and admins, every change bound to the displayed session), and paging past 20
  rooms up to 200 with a bounded activity poll (#15).
- **Names:** a per-community name cache persisted to disk, continued retries
  of a member list a busy relay refused, and signed profile lookup for authors
  outside the member list, threads included (#9, #19).
- **Avatars:** a gallery of 140 ASCII avatars and a paste-your-own box (#8),
  with a color for the shape, contrast-checked against the theme (#17).
- **Agents:** sign-in pages open in the user's own browser session (#6).
- **Tests:** preview timers guarded against nested ticks (#14, ended about 30
  Quickshell coredumps a day in test runs); identicon test updated for escaped
  tooltips (#18). Release smoke now checks the full capability list.
- **Downgrade note:** an older plugin rejects an avatar file containing a
  `color` record, and an older helper lacks `desktop_notify` (the panel then
  sends only a content-free notification).
- **Verified:** see the release PR for the full sweep. Live on x86-64 against
  the user's relay: reconnect after helper restart, names after the busy-relay
  fix, one D-Bus notification. The maintainer used the installed build and
  reported it ready; individual flows were not itemized.

## Release 0.0.30 — October 6

Since 0.0.29 (`d75ab57`):

- **Clickable links** (#22): `http(s)` links in messages open through the
  helper into the user's Omarchy default browser, a floating app window
  (Shift-click; class `org.omarchy.buzz-link`), or the user's default agent
  with the link marked untrusted; Copy link reuses the message copy path.
  Message text stays inert: `plugin/LinkText.qml` is the only rich-text
  component, everything outside links is escaped, anchors carry an index
  (`buzz-link:N`) never the URL, and `tests/test_no_rich_text.py` enforces
  it. The helper re-validates every URL (http(s), ASCII host equal to the
  typed host, no credentials, bounded) and launches a fixed argv with no
  shell; non-ASCII hosts are shown as text and never linkified
  (anti-lookalike). New capability `open_link`.
- **Preview test stability** (#23): re-entrancy guards on the remaining
  stage timers (MessageActions aborted Quickshell 9/14 runs before) and
  `tests/test_preview_timer_guard.py` against unguarded ones.
- **Avatar gallery test race:** `Qt.quit()` is asynchronous, so a stage tick
  after PASS could fail the run; a `finished` flag ends the stage timer
  (0/8 failures after, 1/4 before).
- **Verified:** see the release PR for the full sweep, single-threaded and
  in parallel `--release` as CI runs it.
