# Buzz for Omarchy

## Yo, Human! Read Me

This is Buzz chat for Omarchy: a bar widget and a panel that let you read and
send messages in your Buzz rooms, follow threads in a side panel, direct-message
people, and run an AI agent that answers in a room — all native, no browser.
It is a development preview: it works day to day, but rough edges remain. New
users are guided to the Omarchy community at
`https://omarchy-plugin.communities.buzz.xyz`, while custom relay URLs and
invite links remain available. The setup panel can save your relay address and
create a new Buzz identity on this device (or you can enroll an identity you
already have in a terminal). Joining now happens in the panel too: paste an
invitation link or code, read and accept the community's terms, and you are in;
once connected, the panel lists the open rooms you can join with one click, no
approval needed, and each room has a Leave button. An agent can also be set to answer your direct messages. Files
to attach to a message, and the art for your avatar, are picked with your
desktop's file dialog (**Browse…**), or you can type the file's path. Settings →
Avatar also has a gallery of 140 built-in ASCII avatars in ten categories
(rotate with Previous/Next or the Left and Right arrow keys, Shuffle, filter by
category, preview at bar, message and profile size, then **Save**), and a
**Create your own** box to paste or type art, checked as you type. Avatars
stay on this machine. If you
run the relay (or are one of its admins), Settings → Invite people makes an
invite link and a ready-to-paste message for anyone you want to bring in.

The easiest way to install it is to ask the coding agent on your Omarchy
machine (Claude Code or Codex) to install this repository, giving it the URL.
It runs `omarchy plugin add https://github.com/randymy/omarchy-buzz.git --enable`,
builds the small background helper, installs it with `scripts/helper-install`,
and points it at your Buzz relay. Published releases carry prebuilt helpers
for ARM64 and x86-64 (`scripts/helper-install fetch <version>`), so the helper
need not be built on your machine. If you prefer to do it by hand, the steps are
in [service/README.md](service/README.md) and the sections below. Either way you
need a community's relay address, and to take part, an invitation or an open
room in that community.

Everything below this line is written for maintainers and coding agents.

## Read Me Details

**Status: development preview, not yet a community release.** The manifest and helper report `0.0.13`, including the agent manager and its installation path. ARM64 CI and an installed manager/bridge check passed; creating, enrolling and starting the first agent through the panel still need real deployment acceptance. The native bar and panel provide authenticated room discovery, recent messages, a bounded reply view with thread composition, plain-text sending, and exact public-key mentions. Local activity badges cover the monitored joined rooms. A verified signed profile can identify a participant as a *self-described agent*; execution state remains unknown. Production UI never displays synthetic activity.

Open **View replies**, then **Reply in thread** to compose a reply. Room and thread drafts are kept separately. **Back to room** returns to a top-level message. A missing thread target disables sending until it can be verified again; it never silently turns your reply into a room message. Update the helper and plugin together for this feature.

Selected-room history refreshes about five seconds after a request finishes. A separate bounded worker checks other rooms in rotation, one every five seconds after completion, up to the catalog's 20-room limit. Slow requests and catalog refreshes increase that interval. Badges count newly observed messages since the local baseline, **not Buzz-synchronized unread messages**. Opening a room's snapshot clears its local badge. Counts are session-only and reset on gaps, failures, or reconnects; missed activity is possible.

**Notifications** (Settings → Notifications) follow Buzz Desktop's rules for what is worth a desktop alert. Choose **Mentions & DMs** (default: mentions of you, direct messages, and replies in threads you are in), **Mentions**, **DMs**, **All activity** (also general room messages) or **None**. The helper classifies each newly observed message from its signed tags, and the title names the sender and room: "Alex mentioned you in #general", "Alex replied in #general", "Alex (direct message)", "Alex in #general". The body is a one-line snippet of at most 100 characters; **Message text: off** shows only "New message from Alex". A burst in one room becomes a single notification ("3 new messages. Latest: ..."), at most one per room every 10 seconds. Alerts are suppressed for the room that is open in the focused panel. **Clicking a notification** opens the panel on that room, and on the thread for a thread reply (the root must be within the room's recent messages, otherwise only the room opens). The choice survives shell restarts and applies across communities; a saved on/off from older versions becomes All activity/None. Sender names are the room members' self-asserted profile names, and are left out when unknown, never replaced by a key. The notification is shown by the helper itself, which calls `org.freedesktop.Notifications.Notify` on the session bus, so message previews, sender and room names never appear in a process argument (other local users could read those with `ps` on systems without `/proc` hidepid). The helper escapes the text before it reaches Omarchy's notification server, which renders bodies as styled text, so tags and `<img>` in a message are shown literally and load nothing. With an older helper (without the `desktop_notify` capability) the panel falls back to a fixed "New Buzz message" notification with no text, sender or room name; update the helper to get previews. Counts in a notification, like badges, are what this session observed, not Buzz-synchronized unread counts. Initial snapshots, own messages, and edited/unavailable rows do not alert. These are best-effort hints, not a delivery guarantee. Thread replies are not in the room history page, so about every five seconds, with the existing room poll, the helper also reads the room's 20 newest messages without the top-level filter and keeps only replies; a reply is recognised as being in your thread when its root is a message of yours (or lists you among its participants) in the recent page, or when you replied there during the session, and a burst of more than 20 messages between polls can hide some. Queued notifications are dropped if the community, connection or room access changes before they are sent. Unlike Buzz Desktop there is no per-room mute yet, and a reply in someone else's thread alerts only under All activity.

**Join an existing community** (account menu → Communities, and the first setup step) takes the community URL or invite link you received, as Buzz Desktop does: the helper checks the relay, claims an invite with your one identity (NIP-98, the relay's terms shown first when it has them), adds the community and switches to it. Other communities are listed in the account menu (click one to switch; each keeps its own last room), and Settings → **Communities** renames them or offers **Leave community** (with a confirmation; your identity stays, and the last community cannot be left). Update the helper and plugin together (`communities`).

**Links.** `http://` and `https://` addresses in messages are clickable. A click opens the link in your Omarchy default browser; shift-click opens it in a floating app window (see the note on window rules below); right-click on a link offers **Open**, **Open floating** and **Copy link**. Hovering a link shows the host it really goes to and the full address. Addresses whose host has any non-ASCII character (international domain names, full-width or accented look-alikes) are shown as plain, copyable text and are not clickable, so the host you see is exactly the host that is opened and look-alike domains cannot pass as another. Message text is still plain text: only addresses the panel detected become links, every other character is shown literally (markup, `javascript:` and other schemes, entities and direction overrides included), and the label of a link is the address exactly as it was typed. The panel never opens anything itself: the helper (capability `open_link`) checks the address again (http/https only, no credentials, no control or direction characters, at most 2048 bytes) and starts Omarchy's own browser or floating web-app launcher. The plugin deliberately does not hand chat links to a coding agent because Omarchy's generic prompt launcher does not provide a common read-only boundary. The opened address (not message text) is an argument of the launched program, as it is whenever a link is opened on Linux. **Floating** uses Omarchy's web-app launcher, which needs a Chromium-family browser (Omarchy falls back to Chromium); the window gets the class `org.omarchy.buzz-link`, and a Hyprland window rule for that class makes it float, for example `o.window("org.omarchy.buzz-link", { float = true })` (plus `center` and a `size`) in `~/.config/hypr/`; without a rule it opens as an ordinary tiled window. Close it as any window (it is not an overlay, so Esc does not close it). See [security](docs/SECURITY.md#opening-links-open_link).

**Edit, delete and react.** Hover a message (or right-click) for its actions: React on any message with a small emoji picker or any single emoji, and Edit (inline; Enter saves, Esc cancels) or Delete (confirmed) on your own messages. Reaction chips under a message show counts and highlight yours; click one to toggle it. Each action is signed by the helper like Desktop, shown as sending, accepted, refused or unknown, and never as done before the relay accepts it. Only your own messages can be edited or deleted; edits of messages with attachments or shortened text are not offered, and 👀/💬 stay the agents' acknowledgements. See [sending](docs/SENDING.md#message-actions-edit-delete-and-reactions).

**Agents belong to a community.** An agent is created in, enrolled in and always runs against the community that was active when you created it, even after you switch: the Agents section lists the current community's agents, and the others under "In other communities" (read-only; switch to that community to edit, start or stop one). Agents saved before this change are bound to the community their running unit already uses, else to your first community. Update the helper and plugin together. An enrolled agent can also join further communities with the same identity (**Add to <community>** in its editor, up to four; **Leave <community>** for all but the last), and is then listed and managed in each; its existing unit and workspace are kept.

**New machine, own subscription?** The [agents quickstart](docs/AGENTS_QUICKSTART.md) walks a person from the marketplace plugin and a release helper through joining a community, building a harness bundle and signing in with their own Claude Code or Codex subscription to a running agent.

**Create a new community** opens buzz.xyz in your browser, where Buzz communities are created (this panel cannot create one itself), then joins the new community from the URL or invite link you paste.

**Rooms: more than 20, new rooms and room settings** (helper capability `room_manage`; update the helper and plugin together). The joined-room list (direct messages included) is read in pages of 50 with Desktop's cursor, up to 200 rooms; the first page shows at once and **Load more rooms** at the bottom of the list reads the next one, with a visible loading, failed (retry) or "showing the first N" state. The 30-second check re-reads every page you have loaded, so loading more never gets undone. **+ New room** takes a name, an optional description and open or private; the helper signs and publishes, and the new room is selected once the relay lists it. **Room settings** (room header) shows everyone the topic and the members with their roles; owners and admins (by the relay's roster) can also change the name, description and topic, add a member by public key or from a person you already message, and remove a member (second click confirms). The relay decides who may do what: when it refuses, its reason is shown as plain text. Details: [JOIN_MAP.md](docs/JOIN_MAP.md#rooms-paging-creation-and-settings).

**Update your status** (account menu, above Settings) sets or clears the same text-and-emoji status Buzz Desktop shows (1 hour to 1 week); the helper signs and publishes it, verifies every status it reads, and others' status emoji appears beside their names in the open room. Update the helper and plugin together (`user_status`).

**Set yourself as…** (account menu, below Update your status) chooses Auto, Away or Appear offline as Buzz Desktop does; the helper publishes the derived online/away/offline heartbeat (Auto turns away after 10 idle minutes), shows your state as a dot on your avatar and verified relay-signed states as dots before others' names. Update the helper and plugin together (`presence`).

Enrollment verifies the relay's signing identity before saving a human key and rejects the server signing key. The relay must be reachable. Update helper and plugin together: 0.0.5 adds `room_activity` and `agent_profiles` capabilities. See [ACP readiness](docs/ACP_READINESS.md) for the remaining real-agent launch blockers.

The helper owns identity access through Linux Secret Service. Enrollment uses hidden terminal input; QML receives bounded presentation data and never identity keys. Missing or failed helpers leave the panel usable with setup instructions and Retry; the panel restarts an ended helper bridge on its own (after 1, 2, 5 and 10 seconds, then every 30) and the helper reconnects a lost relay connection on its own, shown as "Reconnecting…". Authentication is not a claim that room synchronization works.

The community plugin will remain generic. A downstream project consumes it as a separate integration, described in the design, rather than a separate plugin fork. This project is independently maintained and is not presented as an official Block or Omarchy product.

## Compatibility

Development targets the built-in Omarchy bar and the shell interfaces inspected at [`7b336b1`](https://github.com/omacom/omarchy/tree/7b336b1b0da722e7bb864a7136f91e784ef731bf). Required runtime dependencies are Omarchy's Quickshell, QtQuick/Layouts/Controls, Wayland/Hyprland modules, and `qs.Ui`/`qs.Commons`; these come from the Omarchy installation. Other bar implementations may not expose the service facade. The panel can be summoned separately.

Manifest validation, a native sample-panel render, ARM64 helper tests, isolated Secret Service enrollment, inherited-socket idle reactivation, and actual QML/helper process integration have passed locally. The installed native setup panel and systemd socket activation also passed a live desktop check. Native plugin removal/reinstall and conflict-aware shortcut installation/removal passed. Physical keyboard and multi-monitor verification remain pending. Do not infer support for every 4.x snapshot from the package version.

For another user, see [sharing and room access](docs/SHARING.md).

## Try the local development preview

Use a disposable Omarchy session first. Clone the source using an account with
repository access (Git refuses to replace an existing directory):

```bash
git clone https://github.com/randymy/omarchy-buzz.git
cd omarchy-buzz
```

From this **committed checkout**, validate and install the UI:

```bash
omarchy plugin validate .
mkdir -p "$HOME/.config/omarchy/plugins"
git clone --no-hardlinks "$PWD" "$HOME/.config/omarchy/plugins/community.buzz"
omarchy-shell shell rescanPlugins
omarchy plugin enable community.buzz --section right
omarchy-shell shell summon community.buzz '{}'
```

Git refuses to replace an existing destination. Keep any existing plugin of this ID; do not overwrite it. `community.buzz` is a development ID pending marketplace acceptance; no active or retired collision was found on September 30, 2026. The owner made the repository public on September 30, 2026 for marketplace submission. The plugin has not been submitted to the marketplace.

Click **Buzz** to toggle the panel; **×** at the top right closes it. When
Settings, your status or an agent is open, the header shows **← Back to rooms**
and that page's title. Escape steps back one level at a time: an open menu or
picker, then the thread, then the page, and only then closes Buzz. An optional,
reversible [Super+B shortcut](docs/NATIVE.md) checks for conflicts before installation. Without the separately installed helper/socket, the panel shows an unavailable state. No menu entry, shortcut, service, or credentials are installed by the plugin itself. Omarchy's enable command changes its plugin configuration through the native manager.

Your account sits at the bottom left: avatar, name and a connection dot
(green online, amber connecting, red offline, grey not set up). Click it for
the community, **Send feedback** and **Settings** (also Ctrl+,). Settings holds
your avatar, **Alerts**, the **Overlay**/**Window** choice, the shortcut note
and the version and public key. **Window** (the default) keeps Buzz open as a
normal resizable desktop window, **Overlay** shows it above other windows
instead; both presentations share
the same view, draft and helper. See [native window and shortcut behavior](docs/NATIVE.md).

## Install the development helper

Build with Rust 1.95, a C compiler, pkg-config and D-Bus development headers on
Linux. On Arch, install `pkgconf` and `dbus`; the target also needs
`libdbus-1.so.3` and a working session Secret Service provider:

```bash
cargo build --release --locked --manifest-path helper/Cargo.toml
```

Package the local build and use the [helper installer](service/README.md) to preview and install or upgrade the binary, messaging and agent-manager user units, and sign-in script. Installation enables both sockets, including the agent manager. It keeps rollback copies during upgrades. There is no automatic binary download. A functioning Linux Secret Service is required for enrollment and authentication. The marketplace listing requires manual setup because the standard plugin command does not build or install this helper.

You do not need to run a relay. Choose **Buzz hosted** to create or join a
Block-hosted community through [buzz.xyz](https://buzz.xyz), or **Custom relay**
for a relay you or someone else operates. Hosted communities have their own
addresses and access rules; there is no shared public default relay. Complete
upstream account/invitation setup first, then use your community's assigned
relay URL. See [upstream hosted-community guidance](https://block.github.io/buzz/support.html).

The setup panel opens upstream hosted setup in your browser; automatic
account/identity handoff is not implemented. It never collects hosted account
passwords or bearer tokens in QML. With a helper built from this branch or
later (it reports `setup_assist`) that is not connected, the panel takes the relay address
(**Use this relay**) and then offers **Create a new identity on this device**:
the helper generates the key, checks it is not the relay's signing key, keeps
the secret in its Secret Service namespace and shows only the public key, which
can be copied. A new identity belongs to no community until an invitation or an
open room admits it; with a helper that reports `community_join` the panel
redeems invitations (**Redeem**, then **I accept** for the relay's terms) and
joins or leaves open rooms (see [JOIN_MAP.md](docs/JOIN_MAP.md)). To use an identity you already have, or with an older
helper, configure the relay and enroll in a terminal:

```bash
omarchy-buzz setup relay wss://your-relay.example
omarchy-buzz setup identity enroll
```

The enrollment prompt hides input; never pass a private key as an argument or paste it into QML. The helper uses its own Secret Service namespace, not Buzz Desktop's shared secret blob. Terminal enrollment never generates an identity; only the panel's explicit create control does, and only when no identity is configured for the relay. Select **Retry connection** after setup; the helper reloads configuration. TLS is required except for loopback development relays. Details and current limits are in [helper documentation](helper/README.md) and [security](docs/SECURITY.md).

This local clone can be updated after committing changes to the source checkout:

```bash
omarchy plugin update community.buzz
```

For direct UI iteration, edit the installed development copy; Omarchy watches user plugins. An update will refuse conflicting local changes. On the tested package, rescan and disable/re-enable retained old compiled QML after an update. If the UI remains stale, use the supported `omarchy restart shell` command; it restarts the bar/panels, not applications. Do not rename plugin entry points to bypass caching. See [development and validation](docs/DEVELOPMENT.md) for the full smoke procedure and pinned validator.

## Sending in this preview

Choose a discovered room, compose a plain-text message, and select **Send message**.
The panel reports the relay’s acknowledgement; it does not treat a socket write
as delivery. If the connection or receipt is lost, the draft remains and the
outcome is **unknown**. Nothing is resent automatically. A new submission after
an unknown outcome could duplicate a message already accepted by the relay.
Rejected messages require an explicit new submission before another attempt.

Drafts stay in memory. The helper stores only bounded request/event identifiers
and delivery outcomes, never message bodies, in its private state directory.
Keep that delivery record during updates. Type `@` in the composer, then select a room member with Tab/Enter or a click
to attach the exact identity. The separate recipient picker remains available.
A hand-typed `@name` is attached on send only when it matches exactly one name in the room's verified roster
(case-insensitive; see [sending semantics](docs/SENDING.md)); the composer shows `Notifies: …` before you send.
Ambiguous names are never resolved. Names are self-asserted hints beside public keys, and the roster is
explicitly partial. Agent execution still requires separately configured Buzz ACP.
For a verified thread, select **Reply in thread** to compose a reply; **Back to room** restores the room draft. This requires the matching 0.0.8 helper. Attachments are not supported. See [sending semantics](docs/SENDING.md).

## Staying current

Buzz dependencies are pinned and tested together. The [upstream workflow](docs/UPDATES.md)
is currently manual-only and can prepare draft updates for validation; it does not auto-merge.
Updating the plugin checkout does **not** replace the separate helper binary.
Install the matching helper build and use `omarchy-buzz --version` to inspect
its version and Buzz revision. Scheduled checks remain paused by user request.

## Remove

```bash
omarchy plugin disable community.buzz
omarchy plugin remove community.buzz
```

Before removing the UI or helper, stop and delete any managed room agents through the agent manager; separately configured agents need their own removal procedure. The helper uninstaller does not remove per-agent units or bundles. The native manager unloads the plugin and removes its Git checkout. Commit or save any development changes first. If you installed the helper separately, use its [preview and uninstall commands](service/README.md) too. Plugin removal does not remove the helper units or identity. The helper uninstaller preserves credentials, configuration, and the delivery ledger. The source repository is retained.

## Isolated room-agent preview

A separately supervised stock Codex agent has passed a real ChatGPT-subscription
room test: owner mention, isolated workspace read, and signed reply in the same
thread, verified by the installed helper. This is a manual operator setup, not
automatic agent installation. See [setup, controls and limits](docs/ROOM_AGENTS.md).
Claude room deployment and native agent-state controls remain unfinished.

## Architecture and next work

[DESIGN.md](DESIGN.md) records the inspected interfaces, security boundary, release gates, and milestones. The QML service consumes a versioned, bounded presentation protocol through the helper bridge. Signed room discovery and recent history are projected in Rust. History is a partial snapshot, with explicit truncation and unavailable-content markers; it does not claim complete edits/deletions or live synchronization. Synthetic rooms are available only in explicit test mode.

Real-relay messaging components and synthetic ACP mention routing have passed on disposable CI; see [recorded evidence](docs/CHECKPOINT.md#isolated-relay-progress-2026-09-26). Release gates still include full daemon/UI real-relay coverage, real agent validation, and bounded upstream WebSocket buffering. Local observed activity and self-described agent profiles are implemented; neither proves synchronized unread state or agent execution. Downstream-project-specific behavior remains in downstream configuration and separate integrations.

Upstream review artifacts are ready for the [WebSocket resource limits](docs/upstream/WS_RESOURCE_LIMITS.md)
and [ACP interactive authentication](docs/upstream/ACP_INTERACTIVE_LOGIN.md).
They are isolated proposals, not installed dependency patches. The
[authentication preview setup](docs/AGENT_PREVIEW_SETUP.md) keeps dedicated
provider profiles and native login outside the shell; it does not enable room
agents. Guarded Codex/ChatGPT and Claude native-subscription model smoke tests
have passed; a separate synthetic relay test verifies signed, persisted room
replies through Buzz's existing endpoint. These are separate checks, not a
complete production room-agent deployment. The [prepared marketplace submission](docs/MARKETPLACE_SUBMISSION.md)
describes only the messaging preview. Subscription support
is a first-class requirement; the [authentication matrix](docs/AGENT_AUTH_COMPATIBILITY.md)
separates native product support from actual ACP verification. The current
[checkpoint](docs/CHECKPOINT.md) tracks harness-owned replies, tool-request denial,
and membership-bound publication proposals. [Codex subscription enforcement](docs/CODEX_SUBSCRIPTION_ENFORCEMENT.md)
distinguishes startup login restrictions from actual Pro-account and billing verification.

## License

[Apache-2.0](LICENSE). The UI implementation is original; Omarchy components are imported at runtime. Upstream Omarchy and Buzz retain their own licenses and trademarks.
