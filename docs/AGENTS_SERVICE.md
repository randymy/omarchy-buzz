# Agent manager — decision and interface

Decided by the owner on September 30, 2026: the plugin gains an **Agents**
section like Buzz Desktop's, for single agents (personas) that run on this
machine. Teams, sharing and import are on hold. Harnesses: Claude Code and
Codex, each with one shared provider login per harness (as Desktop shares the
vendor CLI login), used by every agent of that harness. Remote deployment is out
of scope. This supersedes DESIGN.md's first-release exclusion of agent
installation and identity administration for this one component.

## Components

- **Agent service** (`omarchy-buzz agents-daemon`, unit `omarchy-buzz-agents.service`
  + `omarchy-buzz-agents.socket`, socket `$XDG_RUNTIME_DIR/omarchy-buzz/agents.sock`).
  The only privileged component: it stores persona definitions, generates and
  enrolls agent identities, publishes owner-signed persona and managed-agent
  records, writes per-agent systemd user units from a fixed reviewed template,
  starts/stops/inspects them, and launches provider sign-in. It reuses the
  helper crate's config, keyring, relay auth and event code. It never accepts a
  command line, a path outside the rules below, a key or a token from IPC.
- **Panel**: an `Agents` section in the left column and an agent editor in the
  middle column. QML sends the structured requests below and renders status. It
  never holds keys or runs commands.
- **Harness bundles** under `~/.local/share/omarchy-buzz/agent-<harness>/`:
  official `buzz-acp`, the harness ACP adapter and vendor CLI, and the launch
  scripts (`room-agent`, `room-sandbox`, `room-agent-entry`), assembled by a
  reviewed script. Shared provider profile per harness under
  `~/.local/state/omarchy-buzz-agent-preview/<harness>/` (the existing Codex
  profile is `…/codex`). Each agent gets its own workspace and sandbox.

## Persona record (service store, `~/.local/state/omarchy-buzz/agents/personas.json`, mode 0600)

| field | rule |
| --- | --- |
| `id` | UUID v4 assigned by the service |
| `name` | 1–64 chars, no control or bidi characters |
| `description` | ≤ 256 chars, same sanitizing; shown on the agent's public profile |
| `instructions` | ≤ 16 KiB UTF-8 text |
| `harness` | `claude-code` or `codex` |
| `model` | ≤ 64 chars matching `[A-Za-z0-9._:-]+`, or empty for the harness default; on create, and on an update that changes `model` or `harness`, also a model of the harness (see Model check) |
| `acpCommand` | `buzz-acp` only (reserved for parity) |
| `rooms` | 1–8 channel UUIDs from the helper's verified joined-room list |
| `respondTo` | `owner-only` (default) or `mentions` (any member's mention) |
| `workspace` | absolute existing directory owned by the user; default `~/.local/state/omarchy-buzz-room-workspaces/<id>`; never `$HOME` itself, never under `~/.config`, `~/.ssh`, `~/.gnupg`, `~/.local/state/omarchy-buzz*` or another agent's workspace/profile |
| `identity` | agent public key once enrolled; the private key lives only in Secret Service (`omarchy-buzz.room-agent.v1` / account = public key) |
| `startAtLogin` | boolean, maps to `systemctl --user enable` |
| `answersDms` | boolean, default false: launch without a room filter so the agent also answers direct messages (see Units) |
| `relay` | canonical relay (`config::canonical_relay`) of the community the agent belongs to: the active community when it was created, never changed afterwards (see "Agents belong to a community") |

Since October 1 (branch `agent-instances`) the table above is the flat form of
**one agent in one community** (`store::Persona`, also a version 1 record).
The store keeps version 2, below.

### Store version 2: one agent, several communities (added October 1)

```
{"version": 2, "agents": [{
  "id", "name", "description", "instructions", "harness", "model", "acpCommand",
  "respondTo", "answersDms", "identity", "authTag",                    // the agent: shared
  "instances": [{"relay", "primary", "rooms", "workspace", "startAtLogin",
                 "published", "memberRooms", "publishedAt", "lastError"}]   // one per community
}]}
```

- **Shared** by every instance: the definition, the identity (one Secret
  Service key, one pubkey everywhere), the owner's NIP-OA attestation and the
  `agents/<id>/instructions.md` and `auth-tag.json` files. **Per instance**:
  the community (`relay`), its 1–8 rooms, workspace, start at login and the
  publication state of that relay (`published`, `memberRooms`, `publishedAt`,
  `lastError`).
- 1–4 instances (`MAX_INSTANCES`; the largest valid store, 16 agents × 4
  instances with every field at its limit, is 1 013 060 bytes against the
  1 MiB bound, `store_tests::the_largest_valid_store_fits_its_bound`), in
  distinct communities; at most one `primary`; an agent without an identity
  has exactly one. Every instance passes the persona rules above. Unknown keys,
  a missing key or another version are refused (`store_invalid`).
- **Names.** An instance's *key* is the agent id for the `primary` instance
  (the one the agent was created with, or a version 1 record) and
  `<id>-<h>` otherwise, `h` = the first 12 hex digits of SHA-256 of the
  canonical relay (`store::relay_hash`). The key names the unit
  `omarchy-buzz-agent-<key>.service` and the default workspace
  `~/.local/state/omarchy-buzz-room-workspaces/<key>`. When the primary
  instance is left, the others keep their suffixed names (`primary` is
  stored, not derived from the position). The *first* instance (position 0)
  is what a request without `relay` acts on and what the top-level status
  fields repeat.
- **Wrap from version 1** (`Store::open_with`, once, when the service
  opens): the `relay` migration of "Agents belong to a community" runs first;
  then each persona becomes an agent with one `primary` instance holding its
  relay, rooms, workspace, start at login and publication state unchanged, so
  a running agent keeps its unit name, unit file (the service renders it byte
  for byte the same), workspace and rooms
  (`store_tests::a_running_version_1_agent_keeps_its_unit_and_workspace`,
  `service_tests::the_service_keeps_managing_a_version_1_agents_running_unit`).
  The wrapped store is validated; the version 1 bytes are written to
  `personas.v1.json` (0600) and the version 2 store replaces `personas.json`
  atomically, both before use. A failure refuses the store and changes
  nothing else; the next start tries again. **Rollback**: a helper older than
  this change refuses a version 2 store (`store_invalid`); restore
  `personas.v1.json` as `personas.json` before downgrading (instances added
  since are then forgotten by the service, their units stay).

## IPC (line-delimited JSON, same envelope style as the helper)

Refined on September 30 with the panel and bundle work; these are the exact
shapes the service emits and accepts. The panel connects through
`omarchy-buzz agents-bridge` (stdio, like `ui-bridge`); the first frame is
`hello` (within 5 s), then the panel sends `subscribe`.

Frames from the service have exactly the keys
`{"version":1,"type":"hello"|"status","id":…,"instanceId":…,"capabilities":["agent_manager"],"status":{…}}`
(no `generation`). `id` is `null` or the UUID of the request being answered;
`instanceId` matches `[A-Za-z0-9_-]{1,128}`; `capabilities` is exactly
`["agent_manager"]`. `status` has exactly:

```
status: {
  activeRelay: string|null,
  harnesses: [{id:"claude-code"|"codex", bundle:"ready"|"stale"|"missing", signedIn:true|false|null}],
  agents: [{id,name,description,instructions,harness,model,acpCommand,rooms,respondTo,workspace,
            identity|null, enrolled:bool, unit:"active"|"inactive"|"failed"|"unknown",
            startAtLogin:bool, answersDms:bool, published:bool, lastError:string|null,
            relay:string, community:string,
            instances:[{relay, community, rooms, unit:"omarchy-buzz-agent-<id>[-<h>].service",
                        startAtLogin:bool, published:bool, lastError:string|null,
                        state:"active"|"inactive"|"failed"|"unknown"}]}],
  pending: {requestId,type,state:"working"|"done"|"failed",category:string|null,detail:string|null} | null,
  modelProbe: {agentId:uuid|null, state:"idle"|"running"|"ok"|"unavailable"|"not_signed_in"|"failed",
               model:string, detail:string|null}
}
```

Each agent has exactly those 20 keys (`relay` and `community` added October 1,
`instances` with the instances branch the same day); each instance exactly
those 8. `instances` lists every community the agent is enrolled in, the first
first; the top-level `relay`, `community`, `rooms`, `workspace`, `unit`
(= the first instance's `state`), `startAtLogin`, `published` and `lastError`
are the first instance's, for compatibility. An instance's `unit` is its unit
name and `state` that unit's state (an agent without an identity: `inactive`).
The instance's workspace is not reported (only the first's, at the top
level); another instance's is its default unless an `update_agent` naming its
relay changed it.
`activeRelay` is the configuration's active community (canonical relay) or null
when none is configured; an agent's `relay` is its own community's canonical
relay and `community` that community's local name from the configuration, or
the relay's `host[:port]` when the configuration no longer lists it; `id` is a lowercase UUID v4; `enrolled`
is true only with a non-null `identity`; at most 16 agents. `pending.type` is
one of the thirteen mutating types; `category` is non-null exactly when `state` is
`failed`; `detail` (added with the model check) is null or, only when `failed`,
a fixed code (so far only `model_not_for_harness`). `modelProbe` (see Model
check) is always present: `idle` with a null `agentId`, empty `model` and null
`detail`; `running` with a null `detail`; otherwise one of the fixed probe
sentences. Error frames have exactly `{"version":1,"type":"error","id":<request
UUID>,"instanceId":…,"category":…}`.

Requests carry `version:1`, a UUID `id`, the daemon's `instanceId` and `type`.
The target agent is `agentId` because `id` is the request UUID:

| type | other keys |
| --- | --- |
| `subscribe` | none |
| `create_agent` | `fields:{name, description, instructions, harness, model, rooms, respondTo, workspace, startAtLogin, answersDms, acpCommand:"buzz-acp"}` (all present; empty `workspace` = service default) |
| `update_agent` | `agentId`, `fields` with only the changed persona fields (never `startAtLogin`), `relay` (optional) |
| `delete_agent` | `agentId`, `forget` (optional, default false) |
| `enroll_agent`, `start_agent`, `stop_agent`, `bring_agent_online` | `agentId`, `relay` (optional) |
| `set_start_at_login` | `agentId`, `enabled`, `relay` (optional) |
| `enroll_agent_in` | `agentId`, `relay`, `rooms` (1–8 distinct canonical room UUIDs) |
| `leave_agent_community` | `agentId`, `relay` |
| `sign_in` | `harness` |
| `refresh_bundle` | `harness` |
| `probe_model` | `agentId` (never a model, harness or command: the saved persona's are used) |

`relay` (added October 1, see "Several communities") is a canonical relay
(`canonical_relay(r) == r`, else the request is refused) naming one of the
agent's instances; without it a request acts on the first instance.
`update_agent` stops a running agent first only when `harness`, `workspace`,
`rooms`, `respondTo` or `answersDms` change; other edits republish and take effect on next
start. A room dropped from an enrolled agent is left on the relay (the owner's
kind 9001 remove-member) during that republication. `delete_agent` removes an
enrolled agent from all its rooms, then stops, disables, removes the unit,
keeps the identity in Secret Service unless `forget: true`. `enroll_agent` generates the identity,
signs the NIP-OA attestation with the owner key, publishes kind 30175 persona
and kind 30177 managed-agent records, and adds the agent to each room as the
owner does in Desktop. `sign_in` opens a terminal running the vendor CLI login
against the shared harness profile. `refresh_bundle` (added September 30)
replaces a harness bundle's `launcher/` files with the installed scripts
(`agent-bundle --refresh-launcher`, see Bundles and sign-in) and re-reads
readiness: `done` when the bundle is then `ready`, `bundle_stale` when it is
still stale, `harness_missing` when the script is absent or the bundle is
missing or was refused. A `stale` bundle matches its own `bundle.json` but its
launcher differs from the installed scripts; `start_agent` refuses it with
`bundle_stale`. Running agents keep the launcher they started with until they
are restarted.

`bring_agent_online` is the panel's one-step recovery request. It enrolls or
re-enrolls the selected community instance when its identity or publication is
missing, then starts the per-agent systemd runner. An already active runner is
left running after its enrollment state is repaired. The panel reports
`runner online`, `runner offline`, `runner offline · failed`, or
`runner status unknown`; it never
claims that an active systemd unit proves a live provider response.

The outcome of a request is either an error frame with its `id` (malformed or
refused before it runs, `agent_busy`) or `status.pending` with its `requestId`
reaching `done`/`failed`; the service then also answers with a status frame
carrying the request `id`. The panel waits up to 60 s (120 s for
`probe_model`). Errors use the fixed
categories `agent_invalid`, `agent_busy`, `agent_limit`, `harness_missing`,
`bundle_stale`,
`not_signed_in`, `enroll_failed`, `unit_failed`, `workspace_refused`,
`relay_unavailable`. At most 16 personas. One mutating request at a time. Rooms
are stream-room UUIDs from the helper's verified catalog.

### Agents belong to a community (added October 1, branch `agent-community`)

An agent belongs to the community it was created in: `create_agent` binds the
new persona to the configuration's active community (`relay`), and refuses
with `relay_unavailable` when there is no identity, no active relay or the
community list does not name it. The binding never changes. Every path uses
the persona's `relay`, never the active one: the rooms check, enrollment and
every republication (kind 30175/30177/9000/9001/0 on that relay, with the
owner key Secret Service keeps for that community, account
`<relay>|<identity>`), the unit's `--relay`, start at login, stop, and the
kind 9001 removals of `delete_agent`. Only the owner identity comes from the
configuration (one identity for every community). Rooms can be checked only
in the helper's verified catalog, which exists for the active community only:
`update_agent` changing `rooms` and `enroll_agent` refuse an agent of another
community with `relay_unavailable` (nothing is asked of the catalog) until
that community is active again; start, stop, start at login, republishing
edits, `probe_model` (which never uses a relay) and `delete_agent` work for
any agent. The panel lists the active community's agents and shows the others
read-only under "In other communities" (see CHECKPOINT).
Since the instances branch (below, "Several communities") this binding is per
instance: an agent may gain further instances, each bound to its own
community in the same way.

**Migration.** A store written before `relay` existed is migrated once when
the service opens it (`Store::open_with`). Each persona without `relay` gets:
1. the relay its generated unit file names: `--relay <url>` in the only
   `ExecStart=` line of `~/.config/systemd/user/omarchy-buzz-agent-<id>.service`,
   read only (never changed), with every word in the generator's quoting
   (`"…"`, `\\`, `\"`, `%%`, `$$`); the file must be a user-owned, unlinked
   regular file of at most 64 KiB naming exactly one canonical relay;
2. otherwise the configuration's first community (`communities[0]`; the
   configuration is read at most once, and only when needed).

A unit file that exists but fails those rules, or a persona with neither, is
refused (`store_invalid`): the service does not open and nothing is written,
so the next start tries again. The migrated store passes the same validation
as any other and is written back once, atomically (0600, temporary file,
fsync, rename, directory fsync) before it is used; a failed write refuses it
(`store_unavailable`). A persona that already has a `relay` is never changed,
whatever its unit file says.

### Several communities (added October 1, branch `agent-instances`)

One agent (one identity) can be enrolled in up to four communities, each an
instance (see "Store version 2").

- **`enroll_agent_in {agentId, relay, rooms}`** adds the agent to the active
  community. Refused with `agent_invalid`: an unknown agent, one never
  enrolled (no identity or attestation), one already there, four instances
  already, rooms not 1–8 distinct canonical UUIDs (the request parser
  refuses those with an error frame), rooms not in that community's verified
  catalog. Refused with `relay_unavailable`: `relay` is not the
  configuration's active community (or the configuration does not list it, or
  has no identity), or the helper's catalog is unavailable; nothing is asked
  of a catalog for another community. `enroll_failed` when the owner key for
  that community or the agent key cannot be read, or the shared attestation
  is not the current owner's (enroll the agent again in its first community
  first). Then: the instance is created (not primary; default workspace
  `<id>-<h>`, created 0700 and checked like any workspace; start at login
  off), the instructions and attestation files are written, and the same
  publications as `enroll_agent` run on that relay with the owner key Secret
  Service keeps for that community: 30175, 30177, kind 9000 per room (the
  owner admits the agent's existing key there), and the kind-0 profile signed
  by the agent with the attestation. A failed publication keeps the instance,
  unpublished with `lastError`; `enroll_agent {agentId, relay}` retries it
  (its rooms are checked in the active community, as before).
- **Zero rooms are not allowed**, even with `answersDms`: an instance with no
  room would have no membership in that community that this service made or
  can verify, and whether the relay lets an agent with no membership
  authenticate or be found for a direct message is unverified.
- **`start_agent`, `stop_agent`, `set_start_at_login`** with `relay` act on
  that instance's unit (`omarchy-buzz-agent-<key>.service`, rendered from the
  same template with that instance's relay, rooms and workspace, and the
  shared identity, attestation and instructions); without, on the first.
  They work for any instance whatever community is active.
- **`update_agent`** with `relay`: `rooms` and `workspace` change that
  instance (rooms only while its community is active, as before); definition
  fields change the agent, so `name`, `description`, `instructions`,
  `harness`, `model` or `respondTo` republish 30175/30177/0 in **every**
  community (each instance's `published`/`lastError` its own; the first
  failure is the request's category), and `harness`, `respondTo` or
  `answersDms` stop every running instance; `rooms` or `workspace` stop only
  that one.
- **`leave_agent_community {agentId, relay}`**: the owner's kind 9001 for
  each room of that instance's `memberRooms` (as `delete_agent` does; a
  failure is recorded and nothing else changes, so it can be retried), then
  the instance's unit is stopped, disabled and removed (`daemon-reload`), and
  the instance dropped. Its workspace and the 30175/30177 records on that
  relay stay. It works whatever community is active. The last instance
  cannot be left (`agent_invalid`): delete the agent instead.
- **`delete_agent`** leaves every community's rooms (instance by instance;
  a failure stops it there with the rooms already left recorded), removes
  every instance's unit, then the agent; the key is forgotten only with
  `forget: true`, and only here (leaving one community never touches it).
- **Workspace rules** treat each instance as a separate agent: an instance's
  own default `<key>` is the only one allowed under
  `~/.local/state/omarchy-buzz*`, and no instance's workspace may overlap
  another instance's, of the same agent or another.
- **Shared key, trade-off** (design): the agent is the same pubkey in every
  community (one avatar, one attestation, recognizable), but a leaked key
  speaks in all of them at once and a revocation must reach every relay.

### Model check (added September 30, branch `model-check`)

**Static.** `create_agent` refuses a non-empty `model` that is not a model of
its `harness`, and `update_agent` does so when the update changes `model` or
`harness`, with `agent_invalid` and `pending.detail`
`model_not_for_harness` (a model saved before this check is kept until then;
the store's character rule is unchanged). Models of a harness
(`helper/src/agents_service/models.rs`; the panel applies the same rules):

| harness | aliases | ids |
| --- | --- | --- |
| `claude-code` | `opus`, `sonnet`, `haiku`, `fable` | `claude-[a-z0-9-]+` |
| `codex` | none | `gpt-[a-z0-9.-]+`, `o[0-9][a-z0-9-]*`, `codex-[a-z0-9.-]+` |

The aliases are Claude Code 2.1.280's own tier aliases (its `--help` names
`fable`, `opus` and `sonnet`; its alias list adds `haiku`, `best`,
`opusplan` and `[1m]` forms, which are not offered). Codex 0.158.0 takes any
`--model <MODEL>`. Buzz Desktop has no static catalog for these harnesses: it
lists models live through `buzz-acp models --json`
(`desktop/src-tauri/src/commands/agent_model_process.rs`).

**Live probe.** `probe_model {agentId}` is a mutating request (one at a time,
`agent_busy` otherwise). It refuses an unknown agent, an empty model (the
harness default is not probed) or a model that fails the static check with
`agent_invalid`; re-reads harness readiness and refuses like `start_agent`
(`harness_missing`, `bundle_stale`, `not_signed_in`); and refuses a missing or
unsafe bundle launcher with `harness_missing`. Otherwise it sets
`modelProbe` to `running` and runs, with a 90 s bound, no shell and an
environment of only `PATH`, `HOME`, `XDG_RUNTIME_DIR` and
`DBUS_SESSION_BUS_ADDRESS`:

```
/usr/bin/systemd-run --user --pipe --wait --collect --quiet -p MemoryMax=2G -p TasksMax=128
  -p RuntimeMaxSec=90 --setenv=PATH=… --setenv=HOME=… --setenv=XDG_RUNTIME_DIR=…
  --setenv=DBUS_SESSION_BUS_ADDRESS=… --
  ~/.local/share/omarchy-buzz/agent-<harness>/launcher/room-agent --probe-model <model>
  --harness <harness> --profile ~/.local/state/omarchy-buzz-agent-preview/<harness>
  --bundle ~/.local/share/omarchy-buzz/agent-<harness>
```

The scope gives the probe the agent unit's limits instead of the agent
service's own 256 MiB. Standard output and error are read together, at most
4 KiB (the rest is discarded), and reduced to a state and one fixed sentence;
the output is never stored, logged or sent:

| state | when (case-insensitive, first match) | detail |
| --- | --- | --- |
| `failed` | killed at 90 s, or exit 124 with `probe_timeout` | The probe did not finish in time. |
| `ok` | exit 0 and a line that is `OK` (quotes, `.`, `!`, `*` ignored) | The model answered. |
| `failed` | `room-agent: error:` (launcher refusal) | The sandbox launcher refused the probe. |
| `not_signed_in` | `not logged in`, `please run /login`, `invalid api key`, `authentication_error`, `oauth token has expired`, `token has expired`, `api error: 401`, `401 unauthorized`, `status 401`, `codex login`, `log in again`, `could not be refreshed`, `refresh_token` | The provider did not accept the harness sign-in. Sign in again. |
| `unavailable` | `issue with the selected model`, `may not exist or you may not have access`, `not_found_error`, `model_not_found`, `model is not supported`, `is not supported when using codex`, `unsupported model`, `does not exist or you do not have access`, `invalid model`, `unknown model`, `not available on your plan`, `does not have access to model` | The provider does not offer this model to this account. |
| `failed` | `rate_limit`, `rate limit`, `api error: 429`, `429 too many requests`, `overloaded`, `usage limit`, `hit your limit`, `api error: 529` | The provider is busy or a usage limit was reached. Try again later. |
| `failed` | exit 0 otherwise | The probe did not get the expected answer. |
| `failed` | anything else (also a spawn failure) | The probe failed. |

The request is then `done` whatever the outcome; the outcome is
`modelProbe`. It returns to `idle` when that agent's model or harness is
edited or the agent is deleted. A probe is a real model turn in the shared
harness login and may count toward its usage.

**Launcher.** `room-agent --probe-model <model> --harness <h> --profile <dir>
--bundle <dir>` (`--probe-model` first; no other argument is accepted) checks
the model (`model_invalid`: not `[A-Za-z0-9._:-]{1,64}`;
`model_not_for_harness`: not a model of `<h>` as above), the bundle's
adapter and CLI wrapper (`bundle_harness_mismatch`), the paths as for an
agent and, for Claude Code, the profile's `settings.json`
(`provider_settings_review_required`); refusals exit 2 before anything runs. It
creates a throwaway 0700 workspace (`omarchy-buzz-probe-*` in
`$XDG_RUNTIME_DIR` when that is a private directory, else the system
temporary directory), builds the agent's `bwrap` view with it at
`/workspace` (same profile binds, read-only bundle and `/etc` files, same
clean environment) but without `BUZZ_RELAY_URL`, the fd 3 identity options,
instructions or `ANTHROPIC_MODEL`, reads no Secret Service item and never
starts `buzz-acp`. Inside it runs exactly:

- Claude Code: `/opt/agent/bin/claude -p "Reply with exactly OK" --model <model>
  --max-turns 1 --output-format text --tools "" --no-session-persistence`
  (the bundle wrapper adds `--settings claude/subscription-settings.json`,
  i.e. `forceLoginMethod: claudeai`, as for the agent);
- Codex: `/opt/agent/bin/codex exec --model <model> --sandbox read-only
  --skip-git-repo-check --ephemeral --color never "Reply with exactly OK"` (the
  wrapper adds `-c forced_login_method=chatgpt`).

Standard error goes to standard output; after 80 s the sandbox is killed,
`room-agent: probe_timeout` printed and 124 returned. The workspace is removed
in every case the launcher itself survives.

## Units

`~/.config/systemd/user/omarchy-buzz-agent-<id>.service` (the agent's primary
instance) or `omarchy-buzz-agent-<id>-<h>.service` (an instance in a further
community, see "Store version 2"; its `Description=` names the same key), generated from the
template in `service/agent.service.in` (same limits as the existing Codex unit:
`MemoryMax=2G`, `TasksMax=128`, `LimitCORE=0`, `KillMode=control-group`,
`Restart=no`, no stdout/stderr). `ExecStart` is exactly (paths expanded, one
argv array, no shell):

```
~/.local/share/omarchy-buzz/agent-<harness>/launcher/room-agent --harness <claude-code|codex>
  --profile ~/.local/state/omarchy-buzz-agent-preview/<harness> --workspace <ws>
  --bundle ~/.local/share/omarchy-buzz/agent-<harness> --relay <the persona's relay>
  (--room <uuid> [--room <uuid> … up to 8] | --answers-dms) --owner <hex> --identity <hex>
  --respond-to <owner-only|mentions> --auth-tag <file> [--instructions <file>]
  [--model <name>]
```

With `answersDms` true, `ExecStart` has no `--room` arguments and carries
`--answers-dms` in their place (after `--relay`, before `--owner`).

`mentions` is passed literally (the launcher maps it to upstream `anyone`).
`--auth-tag` (added September 30 with the integration fixes) is always present
for an enrolled agent: `<agent dir>/auth-tag.json`, 0600 in the same private
directory, holding the owner's NIP-OA attestation for `--identity`; the service
refuses to render the unit when that attestation is not the current owner's.
`--instructions` is omitted when the instructions are empty; the file is 0600,
at most 16 KiB, inside the service's private 0700 per-agent directory (not
under the profile, workspace or bundle). `--model` only when set. Status is
read with `systemctl --user show`.

## Implementation notes (September 30, branch `agentsvc`; not installed)

Code: `helper/src/agents_service/` (`omarchy-buzz agents-daemon [--keep-running]`,
`omarchy-buzz agents-bridge`). The daemon listens on
`$XDG_RUNTIME_DIR/omarchy-buzz/agents.sock` through the helper's own IPC code
(`ipc.rs`: private 0700 runtime directory, 0600 socket or checked socket
activation, peer uid, 64 KiB request / 1 MiB response framing, at most 8
clients, idle exit after 30 s unless a request is still running).

**What is checked.**
- Requests: unknown keys, `null` values, keys a type does not take, missing
  required keys, a non-UUID `id`/`agentId`, `version` ≠ 1 and a foreign
  `instanceId` are refused (`agent_invalid`); a frame that is not a request
  object with a UUID `id` ends the session. The bridge refuses only non-request
  frames locally and forwards everything else.
- Persona fields, on every create/update and again on every load of the store:
  `id` lowercase UUID v4; `name` 1–64 characters, not blank; `description` ≤ 256
  characters; both without control, bidi (U+061C, U+200E/F, U+202A–E,
  U+2066–9), zero-width (U+200B–D, U+2060) or BOM characters; `instructions`
  ≤ 16384 UTF-8 bytes with no control characters except newline, CR and tab;
  `harness`; `model`; `acpCommand` = `buzz-acp`; 1–8 unique canonical room
  UUIDs, all present in the helper's verified catalog (read from the helper's
  own `control.sock`: authenticated, catalog `partial`/`ready`, same relay and
  owner, stream rooms only; otherwise `relay_unavailable`); `respondTo`;
  `relay` canonical (and, on create and on a rooms check, the active relay).
- Store: `$XDG_STATE_HOME/omarchy-buzz/agents/personas.json`, 0600 in a 0700
  directory, replaced atomically (temporary file, fsync, rename, directory
  fsync), ≤ 1 MiB, unknown keys refused (a missing `answersDms`, from a store
  written before that field, loads as false), a group/other-readable or invalid file
  refused rather than repaired; a missing `relay` is migrated once, see
  "Agents belong to a community". Unique ids and identities, at most 16.
- Workspace: absolute and normalized (no `.`, `..`, repeated or trailing
  separators, control characters), an existing directory with no symlinked
  component, owned by the user, with no group/other permission bits (the same
  test as `scripts/room-sandbox` `private_directory`; a 0755 project directory
  is refused rather than changed). Refused when equal to, inside or containing:
  `$HOME` (or any ancestor), `~/.config`/`$XDG_CONFIG_HOME`, `~/.ssh`,
  `~/.gnupg`, `~/.local/share/omarchy-buzz` (bundles), either harness profile,
  another agent's (or another instance's) workspace; and anything under
  `~/.local/state/omarchy-buzz*` (and `$XDG_STATE_HOME/omarchy-buzz*`) except
  this instance's own default `…/omarchy-buzz-room-workspaces/<key>` (`<id>`
  for the primary instance, `<id>-<h>` for the others). The default is created at 0700; its
  existing parent is never changed but must be an unlinked user directory that
  others cannot write. Workspaces are rechecked before every start.
- Unit files: every word is double-quoted with `\`, `"`, `%` and `$` escaped,
  control characters refused; relay, owner and agent keys, room UUIDs and paths
  are revalidated when rendering. Unit control uses only
  `/usr/bin/systemctl --user start|stop|enable|disable <unit>`,
  `daemon-reload` and `show --property=ActiveState <unit>`, for unit names
  `omarchy-buzz-agent-<uuid>.service` and `omarchy-buzz-agent-<uuid>-<12
  lowercase hex>.service` only (`unit::checked_unit`), with a 30 s bound and no shell.
  `ActiveState` `active`/`inactive`/`failed` map directly; any other state or
  failure is `unknown`. Agents without an identity report `inactive`.

**Enrollment** (`enroll.rs`). A new identity is `nostr::Keys::generate()`; its
64-hex secret goes only to Secret Service (`keyring` crate, service
`omarchy-buzz.room-agent.v1`, user = public key, plus an `account` = public key
attribute so `secret-tool lookup service … account …` in the launcher finds it).
The owner key is read with the helper's `auth::read_keys`. The attestation is
`buzz_sdk::nip_oa::compute_auth_tag(owner, agent, "")` as Desktop does; it is
stored in the persona file and written to `<agent dir>/auth-tag.json` (0600).
On an owner-authenticated connection (`auth::connect_identity`) the service
publishes, each counted only after the relay's `OK` for its id (15 s bound):
1. kind 30175, `["d", <persona id>]`, no `shared` tag, content in NIP-AP order
   `{"display_name","system_prompt","acp_command":"buzz-acp","runtime":<harness>,
   ["model"],"respond_to":"owner-only"|"anyone",["description"]}`;
2. kind 30177, `["d", <agent pubkey>]`, content
   `{"name","persona_id","parallelism":1,"respond_to"}` (never a secret, the
   attestation, environment or runtime fields);
3. kind 9000 per room not yet acknowledged, `["h",room],["p",agent],["role","bot"]`
   (`buzz_sdk::build_add_member`, as `buzz-cli` and Desktop's
   `attachManagedAgentToChannel`), so repeated enrollment does not re-add rooms;
4. kind 9001 per room whose membership was acknowledged but which is no longer
   in `rooms`, `["h",room],["p",agent]`, empty content (`buzz_sdk::build_remove_member`,
   next to `build_add_member` in `crates/buzz-sdk/src/builders.rs`; no role
   tag). The relay (`crates/buzz-relay/src/handlers/side_effects.rs`, 9001
   branch and `handle_remove_user`) lets a channel owner or admin remove any
   member, and a plain member remove an agent it owns (`is_agent_owner`, set
   when the agent authenticated with the owner's attestation);
then, on a connection authenticated as the agent with the attestation in its
AUTH event (`auth::connect_attested`), kind 0 `{"about","display_name"}` with the
`auth` tag, as Desktop's `build_profile_event`.
`member_rooms` (service-private) holds rooms whose add was acknowledged and
whose removal was not, so a dropped room stays there until its 9001 is
acknowledged and is retried on the next publication (any republishing edit or
`enroll_agent`); taking such a room back before that neither adds nor removes
it, and an acknowledged room is never added again. At most 64 entries.
30175/30177 (and that publication's 9000/9001) use a monotonic `created_at`
(`max(now, previous + 1)`). `published` is true only after all of these; a
rejection is `enroll_failed`, a missing answer, closed socket or unreachable
relay `relay_unavailable`; relay text is never reported. A retry reuses the
stored identity; if the owner identity changed, the attestation is reissued
and rooms are added again (memberships recorded under the previous owner are
forgotten, not left).

**Harness scripts** (through a spawner trait, argv only, 15 s bound):
`~/.local/share/omarchy-buzz/scripts/agent-bundle --check --output <bundle>
--scripts ~/.local/share/omarchy-buzz/scripts <harness>` (exit 0 and `ready` →
ready, exit 3 and `stale` → stale, anything else → `missing`; the installed
checker, never the bundle's own copy, which may predate the launcher
comparison), the same script with `--refresh-launcher` in place of `--check`
for `refresh_bundle` (its output is not read; `--check` decides the outcome),
`~/.local/share/omarchy-buzz/scripts/agent-login --status
<harness>` (`signed-in`/`signed-out`, anything else → `null`) and
`~/.local/share/omarchy-buzz/scripts/agent-login <harness>` for `sign_in`
(started without waiting, never read). `sign_in` gives the script a cleared
environment holding only `PATH`, `HOME`, `XDG_RUNTIME_DIR`, `WAYLAND_DISPLAY`,
`DISPLAY`, `DBUS_SESSION_BUS_ADDRESS`, `HYPRLAND_INSTANCE_SIGNATURE` and
`XDG_*` from the service's own environment. The socket-activated unit gets
those from the user manager, which the session fills through `systemctl --user
import-environment` / `dbus-update-activation-environment --systemd` (uwsm
does this on Omarchy); `omarchy-buzz-agents.service` names the ones it needs
with `PassEnvironment=` (`XDG_RUNTIME_DIR`, `DBUS_SESSION_BUS_ADDRESS`,
`WAYLAND_DISPLAY`, `DISPLAY`, `HYPRLAND_INSTANCE_SIGNATURE`,
`XDG_CURRENT_DESKTOP`, `XDG_SESSION_TYPE`, `XDG_DATA_DIRS`,
`XDG_CONFIG_DIRS`; `PATH` and `HOME` are always set for user units). A script must be an unlinked regular file owned
by the user, executable and not group/other-writable; otherwise `missing`/`null`
and `sign_in`/`refresh_bundle` answer `harness_missing`. `start_agent` rechecks
both and refuses with `harness_missing`/`bundle_stale`/`not_signed_in`.

**Other behaviour.** `start_agent` requires an enrolled, published agent,
writes the instructions and attestation files, renders and writes the unit
(0600), runs `daemon-reload`, `enable` when `startAtLogin`, then `start`.
`set_start_at_login` on an enrolled agent installs the unit and enables or
disables it; otherwise it only records the choice. `delete_agent` first
removes an enrolled agent from every room in `member_rooms` (kind 9001 per
room on one owner-authenticated connection, each counted only after its `OK`,
same categories as enrollment); if that fails, the acknowledged removals are
recorded, `lastError` is set and nothing else changes, so the delete can be
retried. Memberships attested by a previous owner identity are skipped (the
current owner has no authority over them). Only then does it stop and remove
the unit and files. It keeps the default workspace and does not publish
deletions of the 30175/30177 records.
Internal failures without a contract category (for example a store write
failure) are reported as `agent_invalid`. Unit states are refreshed on
`subscribe`, after unit operations and every 15 s while a client is connected;
harness readiness on `subscribe`, before `start_agent` and every 60 s, or every
5 s for two minutes after a successful `sign_in` until that harness reports
signed-in.

`OMARCHY_BUZZ_AGENTS_FAKE_CONTROL=1` makes unit control, the keyring, the
spawner and the room source in-memory fakes (rooms from
`OMARCHY_BUZZ_AGENTS_FAKE_ROOMS`, comma-separated). It exists for
`tests/agents_smoke.py` and development only.

**Tests.** `helper/src/agents_service/*_tests.rs` and the unit tests in
`request.rs`/`rooms.rs`: every field and workspace rule, the 16 limit, store
round trip and refusals, request shapes, status/error key sets and the 1 MiB
worst case, golden unit file (`testdata/agent.service`), argv and state mapping,
fake start/stop/enable/status, enrollment against a loopback relay (exact
events and tags, no secret material, OK/rejection/closed/timeout/refused-AUTH),
`sign_in` refusals, `stale` mapping, `refresh_bundle` (argv, re-inspection,
`bundle_stale`/`harness_missing`), `start_agent` refusing a stale bundle, and
the socket protocol over a socket pair (including `agent_busy` for
`refresh_bundle`).
`tests/agents_smoke.py <binary>` runs the real daemon and bridge in fake mode in
private directories (use a short `TMPDIR` such as `/tmp`: Unix socket paths are
limited to 108 bytes).

**Installation steps for later (human-reviewed, not performed).**
1. Review this branch, the unit files and the bundle/panel work together; build
   and package the helper as in `service/README.md`.
2. Extend `scripts/helper-install` (separately reviewed) to install
   `omarchy-buzz-agents.service` and `omarchy-buzz-agents.socket` into
   `~/.config/systemd/user/` and to place the reviewed `agent-login`,
   `agent-bundle` and launcher scripts (`room-agent`, `room-sandbox`,
   `room-agent-entry`, `room-codex`, `room-codex-acp`, `room-claude`,
   `room-claude-acp`) in `~/.local/share/omarchy-buzz/scripts/` (owner-only
   writable, executable). The service runs that `agent-bundle` for readiness
   and `refresh_bundle`: without it every bundle reads `missing`.
3. Install the harness bundles under `~/.local/share/omarchy-buzz/agent-<harness>/`
   (with `launcher/room-agent` and `launcher/agent-bundle`).
4. `systemctl --user daemon-reload` and
   `systemctl --user enable --now omarchy-buzz-agents.socket`; then enable the
   panel's Agents section.
5. Create one agent against an isolated test relay first; check the published
   events, the Secret Service item (`secret-tool search service
   omarchy-buzz.room-agent.v1` shows the account attribute, never print the
   secret), the generated unit and `systemctl --user show`.

**Unverified / left for others.**
- No real systemd, Secret Service, relay or script was used. Real
  `systemctl --user` behaviour of generated units, keyring access from the
  service unit and the `account` attribute lookup are unverified.
- `ExecStart` passes `--auth-tag <agent dir>/auth-tag.json`; the launcher
  hands it to `buzz-acp` as `BUZZ_AUTH_TAG` (see Bundles and sign-in). A real
  `buzz-acp` run with it is unverified.
- `agent-login` detaches the terminal into its own transient user scope
  (see Sign-in and status), so it outlives the service. A real
  `systemd-run --user --pipe --wait` launch from the socket-activated service, and
  whether the user manager's environment carries the display variables on a
  given login, are unverified.
- The relay's acceptance of kind 30175/30177/9000/9001 over WebSocket with these
  exact contents, the owner's permission to add members to each room, and the
  kind-0 publication through an owner attestation were checked against the
  pinned source only, not a live relay.
- Deletion of the 30175/30177 relay records on `delete_agent` is not
  implemented. A delete needs the relay and the owner key whenever the agent
  still has memberships.

## Bundles and sign-in

Implemented on branch `agentbundle` (September 30, 2026). Scripts:
`scripts/agent-bundle`, `scripts/agent-login`, `scripts/room-agent`,
`scripts/room-sandbox`, `scripts/room-claude`, `scripts/room-claude-acp`.

### Launch argv

The unit's `ExecStart` is exactly (one `--room` per room, 1–8, canonical
lowercase UUIDs, no duplicates):

```
<bundle>/launcher/room-agent --harness claude-code|codex
  --profile ~/.local/state/omarchy-buzz-agent-preview/<harness>
  --workspace <workspace> --bundle ~/.local/share/omarchy-buzz/agent-<harness>
  --relay <ws(s)://origin> (--room <uuid> [--room <uuid> …] | --answers-dms)
  --owner <hex> --identity <hex> --respond-to owner-only|mentions
  [--auth-tag <file>] [--instructions <file>] [--model <name>]
```

With `--answers-dms` (added September 30 for direct messages) `--room` may be
omitted; rooms given anyway are validated (at most 8, canonical, distinct) but
not passed on. `buzz-acp` then runs **without `--channels`**: it subscribes to
every channel its identity is a member of and follows memberships added later
(upstream `crates/buzz-acp/src/config.rs` `resolve_channel_filters` and
`resolve_dynamic_channel_filter`, which only filter when `--channels` is set).
**Membership defines the scope**: the rooms the service added the agent to at
enrollment, plus any direct message opened with it. `--subscribe mentions` and
`--respond-to` are unchanged; in a direct message upstream answers only the
owner (or an agent sharing its owner) whatever `--respond-to` says
(`crates/buzz-acp/src/lib.rs` `author_allowed`), and the mention filter is a
`#p` filter, which a DM message satisfies because clients tag every other
participant (Desktop `messageMentionPubkeys.ts`; the helper does the same since
this change). A room the agent was added to outside this service is also in
scope while the option is on.

`--harness` and `--model` are additions to the Units list above. Defaults
(`--harness codex`, `--respond-to owner-only`, no instructions, no model, one
room) render the same `buzz-acp` command as the September 29 Codex agent.
Every check fails with exit 2 and a category on stderr before Secret Service
is read: `separate_agent_and_owner_required`, `room_count_invalid`,
`duplicate_room`, `canonical_room_required`, `model_invalid` (not
`[A-Za-z0-9._:-]{1,64}`; an empty value means the harness default),
`bundle_harness_mismatch`, the existing `room-sandbox` path categories, and
`instructions_*`, `auth_tag_*` / `provider_settings_review_required` below.

Inside the sandbox `buzz-acp` runs with `--agent-command codex-acp` or
`claude-agent-acp` (both names are upstream standard adapters,
`crates/buzz-acp/src/acp.rs`), `--channels <rooms joined by commas>` (omitted
with `--answers-dms`),
`--subscribe mentions` and `--respond-to owner-only` or, for `mentions`,
`--respond-to anyone` (upstream values: `owner-only|allowlist|anyone|nobody`,
`crates/buzz-acp/src/config.rs`). Limits, permission mode and the memfd key
handoff are unchanged.

- **Instructions.** The file must be absolute, link-free, a regular 0600 file
  owned by the user, at most 16 KiB of UTF-8, in a 0700 user-owned directory,
  and not inside the profile, workspace or bundle. It is bound read-only at
  `/run/agent/instructions` and passed as `buzz-acp --system-prompt-file`. That
  is the file form of the `system_prompt` argument Desktop sets through
  `BUZZ_ACP_SYSTEM_PROMPT` (`desktop/src-tauri/src/managed_agents/runtime.rs`);
  it keeps the text out of process arguments.
- **Owner attestation.** `--auth-tag <file>` passes the same file checks as
  the instructions (categories `absolute_auth_tag_file_required`,
  `linked_auth_tag_path`, `auth_tag_path_overlap`, `auth_tag_file_missing`,
  `auth_tag_file_permissions_unsafe`, `auth_tag_file_too_large`, and the
  `private_directory` ones for its directory) with a 4 KiB limit; the file is
  opened once with `O_NOFOLLOW` and checked through that descriptor. Its
  content must be the NIP-OA tag `["auth","<owner hex>","<conditions>","<sig
  hex>"]`: exactly four strings, 64 and 128 lowercase hex characters,
  conditions empty or `&`-joined `kind=`/`created_at<`/`created_at>` clauses in
  canonical decimal (`buzz-sdk` `nip_oa.rs` `parse_auth_tag_fields` and
  `validate_conditions`), otherwise `auth_tag_file_invalid`; the owner must be
  `--owner` (`auth_tag_owner_mismatch`). The launcher does not verify the
  signature (`buzz-acp` does, and the service did when it wrote the file). The
  tag is re-encoded as compact JSON, exactly as `compute_auth_tag` emits it, and
  reaches `buzz-acp` as `BUZZ_AUTH_TAG` only through the memfd options on fd 3
  (`--setenv BUZZ_AUTH_TAG <json>` after `--setenv BUZZ_PRIVATE_KEY <key>`),
  never as a process argument or a mount. `buzz-acp` reads that variable to
  resolve its owner (`crates/buzz-acp/src/lib.rs` `resolve_agent_owner`), to
  put the tag in its relay AUTH (`HarnessRelay::connect`) and for its REST
  client (`run_task.rs`), and forwards it to its MCP tools.
- **Model.** Codex: `buzz-acp --model <name>` (the argument behind Desktop's
  `BUZZ_ACP_MODEL`). Claude Code: `ANTHROPIC_MODEL=<name>` in the sandbox
  environment and no `--model`, following Desktop's single startup model
  authority for Claude (`managed_agents/claude_config/mod.rs`).

### Bundle layout

`agent-bundle <harness> [--output DIR]` builds a new directory (default
`~/.local/share/omarchy-buzz/agent-<harness>`) and refuses to replace an
existing one. It stages next to the output and renames at the end.

| Path | Codex | Claude Code |
| --- | --- | --- |
| `bin/buzz-acp`, `bin/buzz`, `bin/buzz-admin` | official Buzz `781d395`, run 36639519388 hashes, or a CI `build.json` at that revision with no patches | same |
| `bin/node` | Node v22.23.3 ARM64 (version checked) | same |
| `bin/room-agent-entry` | unchanged | unchanged |
| `bin/<adapter command>` | `codex-acp` ← `room-codex-acp` | `claude-agent-acp` ← `room-claude-acp` |
| `bin/<cli wrapper>` | `codex` ← `room-codex` (`-c forced_login_method=chatgpt`) | `claude` ← `room-claude` (`--settings claude/subscription-settings.json`) |
| `adapter/` | `@agentclientprotocol/codex-acp` 2.0.0, `@openai/codex` 0.158.0 and its linux-arm64 native binary (hash pinned) | `@agentclientprotocol/claude-agent-acp` 0.82.0, `@anthropic-ai/claude-agent-sdk` 0.3.280, without the SDK's native CLI packages |
| `claude/claude`, `claude/subscription-settings.json` | — | Claude Code CLI 2.1.280 (SHA-256 `92f2b4fd…45a2`) and `{"forceLoginMethod": "claudeai"}` |
| `launcher/` | `room-agent`, `room-sandbox`, `agent-login`, `agent-bundle` | same |
| `licenses/`, `bundle.json` | plugin license (and Buzz's from a CI artifact) | same |

The adapter tree comes from `--adapter DIR` (a prepared npm tree; Codex
defaults to the installed stock bundle's `adapter/`) or, only with the opt-in
`--npm-ci --npm-cli FILE`, a locked `npm ci --ignore-scripts` of
`packaging/agent-<harness>/package-lock.json`. Those locks are dependency
subsets of the reviewed `tests/vendor-adapters/package-lock.json`. Either
way, pinned package versions and npm integrity values are checked against
`node_modules/.package-lock.json`, and links are refused.

Everything the agent runs is **copied**, nothing is bound from outside the
bundle. The Claude CLI is copied from the mise install (default
`~/.local/share/mise/installs/claude/latest/claude`, resolved) and must match
the pinned hash, which is byte-identical to the SDK 0.3.280 native CLI. Binding
the mise path would let `mise upgrade`/`prune` change or delete the binary
under a running agent and would add a host path to the sandbox. The CLI's
updater is off (`DISABLE_AUTOUPDATER=1`); the bundle is read-only inside.
Updating any pin is a reviewed source change followed by a new bundle.

`bundle.json` records `harness`, plugin revision, Buzz revision and
provenance, `versions`, `entrypoints`, `scriptSources` (SHA-256 of each source
script copied at assembly: `room-agent-entry`, the two wrappers and the four
launcher scripts; bundles assembled before September 30 evening lack it) and
`files` (SHA-256, size and mode of every file).

`agent-bundle <harness> --check [--output DIR] [--scripts DIR]` prints `ready`
(exit 0), `stale` (exit 3, `{"error": "launcher_outdated"}` on stderr) or
`missing` (exit 1, `{"error": category}` on stderr: `bundle_missing`,
`bundle_manifest_invalid`, `bundle_harness_mismatch`, `bundle_file_missing`,
`bundle_hash_mismatch`, `bundle_unexpected_file`, `bundle_link_refused`,
`launcher_source_missing` when no scripts directory can be found); unknown
harness exits 2 with `harness_unknown`. It first checks the bundle against its
own `bundle.json`; a difference outside `launcher/` is `missing`, a difference
inside `launcher/` (or a leftover `.launcher-refresh-*` directory) is `stale`.
It then compares every `launcher/` file with the same-named file in the scripts
directory: `--scripts`, else `~/.local/share/omarchy-buzz/scripts` when it
exists, else the checkout's `scripts/` when run from a checkout (never the
bundle's own `launcher/`). A difference, a launcher file missing on either
side, or a launcher set other than `room-agent`, `room-sandbox`, `agent-login`,
`agent-bundle` is `stale`. It hashes the whole bundle (about 0.5 s warm for
600 MB). The manifest is self-recorded: it detects changes, not a forged
bundle. `bin/room-agent-entry` and the `bin/` wrappers are script copies too,
but are not compared or refreshed (a change to them still needs a new bundle).

`agent-bundle <harness> --refresh-launcher [--output DIR] [--scripts DIR]`
replaces only `launcher/` (the four launcher scripts, as assembly copies them,
mode 0755) and rewrites their `files` entries, `scriptSources` entries and
`launcherRefreshedAt` in `bundle.json`; adapters, Node, CLIs, `bin/` and
profiles are never touched. It refuses (exit 1, category on stderr) a missing
bundle, any difference from `bundle.json` outside `launcher/`
(`bundle_hash_mismatch` etc.), and an unsafe script source
(`launcher_source_unsafe`: the scripts directory or a script is a link, not
owned by the user, or group/other-writable; `launcher_source_missing`). Each
script is read through one `O_NOFOLLOW` descriptor and checked with `fstat`.
The new `launcher/` and `bundle.json` are written and fsynced in
`<bundle>/.launcher-refresh-*/`, `launcher/` is swapped in with one
`renameat2(RENAME_EXCHANGE)`, then `bundle.json` is replaced with one rename
and the staging directory (holding the old launcher) is removed. An
interruption between the two renames leaves only launcher differences, which
`--check` reports as `stale` and the next refresh repairs (it removes leftover
staging directories first). On success it prints the new `--check` word
(`ready`, or `stale` with exit 3 if the scripts changed meanwhile).

### Subscription login

Codex is unchanged: the native CLI always runs with
`-c forced_login_method=chatgpt`. Claude Code: the adapter spawns the CLI named
by `CLAUDE_CODE_EXECUTABLE=/opt/agent/bin/claude`, which adds flag settings
`{"forceLoginMethod": "claudeai"}` to every invocation. An offline run in the
sandbox reported `"forcedLoginMethod": "claudeai"` and `configDirectory:
/profile/provider`. `forceLoginMethod` alone does not stop an API key in the
environment (see [CLAUDE_SUBSCRIPTION_READINESS.md](CLAUDE_SUBSCRIPTION_READINESS.md)),
so the other half is the environment: `bwrap --clearenv` passes no
`ANTHROPIC_*`, `CLAUDE_CODE_*` token, cloud-provider or proxy variable. Before
launch, `room-agent` refuses a profile `provider/settings.json` that is a link
or sets `apiKeyHelper`, `env`, `awsAuthRefresh`, `awsCredentialExport`,
`gcpAuthRefresh`, `modelOverrides` or a `forceLoginMethod` other than
`claudeai` (`provider_settings_review_required`). The stock adapter still
advertises its Console method; nothing in the service path invokes it, and the
forced setting is intended to make the CLI refuse it (not tested). This is not
a per-turn billing proof.

### Shared profiles

`~/.local/state/omarchy-buzz-agent-preview/<harness>/` with the 0700
`home`, `provider`, `config`, `data`, `cache`, `state` directories
`room-sandbox` requires. Inside the sandbox `HOME=/profile/home`,
`CODEX_HOME=/profile/provider` and, for Claude Code,
`CLAUDE_CONFIG_DIR=/profile/provider`. The existing Codex profile is reused
as is. The earlier `…/claude` preview profile is not used.

### Sign-in and status

`agent-login <harness>` validates the harness (`harness_unknown`, exit 2),
requires the bundle's native CLI (`harness_missing`), creates the profile
directories (`profile_unsafe` if they are links or not 0700), and opens a
terminal: `omarchy-launch-floating-terminal-with-presentation` from `PATH` or
`~/.local/share/omarchy/bin`, else `xdg-terminal-exec` (`terminal_unavailable`
otherwise). The terminal argv is run as `systemd-run --user --scope --collect
--quiet -- <terminal argv>` when `systemd-run` is on `PATH` (its own transient
user scope, outside the agent service's cgroup, so it survives the service's
idle exit or stop), else as `setsid -f <terminal argv>`. The Omarchy wrapper
itself execs `setsid uwsm-app -- xdg-terminal-exec …`, which reaches an app
scope only through uwsm's app daemon, and `xdg-terminal-exec` alone never
leaves the caller's cgroup, so the scope is always added. `--dry-run` prints
the final argv. It prints `launched` and does not wait. The terminal runs
`agent-login --in-terminal`, which requires a TTY and execs, outside any
sandbox, `codex -c forced_login_method="chatgpt" login` or `claude --settings
<subscription-settings.json> auth login --claudeai`, with `HOME`, `XDG_*_HOME`
and `CODEX_HOME`/`CLAUDE_CONFIG_DIR` in the shared profile, plus only
`DISPLAY`, `WAYLAND_DISPLAY`, `DBUS_SESSION_BUS_ADDRESS`, `XDG_RUNTIME_DIR`
and `TERM` from the caller. Vendor output stays in that terminal. Both CLIs
open their sign-in page through `$BROWSER`, set to `agent-login` itself: given
one `https://` address on a vendor sign-in host (`claude.com`, `claude.ai`,
`platform.claude.com`, `console.anthropic.com`, `auth.openai.com`,
`chatgpt.com`), it runs `xdg-open` detached, with the user's real `HOME` (from
the password database) and only the desktop session variables. The page
therefore opens in the browser the user is already signed in to, usually as a
new tab, and needs only an **Authorize** click; only the CLI's credentials stay
in the shared profile. Any other address is refused
(`sign_in_url_refused`) and the CLI's printed address remains the fallback.
Earlier builds opened the browser inside the profile, which started a separate,
empty browser profile under `config/`.

`agent-login --status <harness>` prints one word and exits 0. It never opens
the credential file; it uses `lstat` on `provider/auth.json` (Codex) or
`provider/.credentials.json` (Claude Code). A regular, user-owned, non-empty
file is `signed-in`; a missing profile, provider directory or file, or an empty
file, is `signed-out`; a link, another owner, a non-file or an unreadable path
is `unknown`. The service maps these to `true`/`false`/`null`. Presence does
not prove the login is valid, unexpired or a subscription: an expired or
revoked token, or a Codex API-key `auth.json`, still reads `signed-in` (the
forced login method stops the latter from being used).
