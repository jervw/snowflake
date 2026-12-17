# Radicale on thor

## Intent

Move the calendar off Proton, which offers only read-only ICS share links, to a
self-hosted CalDAV server. Then the iPhone, Noctalia and Claude Code can all read
and write it. The main new capability is letting an LLM manage the calendar
("what's on Thursday", "add dentist Tuesday 14:00").

## Goals

- Radicale running on thor at `https://cal.jervw.dev`, reachable on the LAN and
  the tailnet only, like the other thor services.
- Claude Code on the desktops and on thor (claude-rc) can list, search, create
  and update events through ni-c/caldav-mcp.
- Noctalia reads the Radicale calendar, declared in Nix.
- The calendar data is backed up.

## Non-goals

- A claude.ai or mobile-app connector (public tunnel). It may come later, see
  "Later: connector".
- Contacts (CardDAV). Radicale serves them, but nothing here sets them up.
- Automated Proton sync. The move is a one-time manual export and import.

## Anti-goals

- Radicale reachable from the public internet.
- Any password or the htpasswd file in the Nix store or in plain text in the repo.
- The LLM able to delete events or calendars without a person confirming.
- Forward auth (tinyauth / Pocket ID) in front of Radicale: CalDAV clients
  cannot follow a login redirect.

## Approaches

**Server.** NixOS `services.radicale` (chosen) versus a quadlet container. The
native module exists and matches how Mealie, Pocket ID and others are run. A
container adds nothing.

**LLM bridge.**

1. **ni-c/caldav-mcp (chosen).** Node, published on npm as `@ni-c/caldav-mcp`.
   Its CI tests it against Radicale. `CALDAV_ALLOW_TOOLS=essential` registers
   seven tools with nothing destructive. Deletes and whole-series edits ask for
   confirmation. Calendar text is marked untrusted. The author's mcp-hub covers
   a future HTTP connector. Costs: needs Node 24 and npm packaging.
2. **calendar-mcp (Python).** Easier to package, since `python3Packages.caldav`
   is in nixpkgs. Rejected: less mature, no tool filtering or delete guards,
   and Radicale is not named as tested.

## Design

### Radicale service (thor)

- New module `modules/nixos/services/radicale/default.nix`, following the
  Mealie pattern. Options: `enable`, `host` (default `cal.jervw.dev`) and
  `port` (default 5232).
- Enabled through the server suite with `mkDefault enabled`, like the others.
- Listens on `127.0.0.1:<port>`. Caddy vhost with `reverse_proxy` and
  `import cloudflare`.
- Auth is `htpasswd` with bcrypt. The htpasswd file is an agenix secret
  (`secrets/radicale-htpasswd.age`, keys `users ++ [thor]`) readable by the
  radicale user.
- One account, `jervw`, shared by the iPhone, Noctalia and the MCP. Rights
  stay at the default `owner_only`, so no rights file is needed. The plain
  password is one agenix secret, `secrets/radicale-jervw.age` with keys
  `users ++ systems`, used by every client that runs from Nix.
- A separate LLM login was considered and dropped. Radicale points each login
  at its own `/<user>/` home. caldav-mcp and other clients only look for
  calendars there, so a second login would see none of `jervw`'s calendars
  without Radicale's runtime sharing feature or pinning it to one calendar's
  URL. Cost of dropping it: the LLM's access can't be revoked without changing
  the `jervw` password everywhere, and the MCP could read contacts if any are
  ever added (caldav-mcp has no CardDAV tools).
- Storage stays at the module default, under `/var/lib/radicale`. Thor's
  restic backup already covers `/var/lib` and thor has no impermanence, so
  nothing extra is needed.

### caldav-mcp package

- `packages/caldav-mcp/default.nix`, built from a pinned release tag with
  `buildNpmPackage` and Node 24. It exposes a `caldav-mcp` binary so `getExe`
  works.

### Claude Code on the desktops (home-manager)

- Add a `caldav` entry to `servers` in `modules/home/programs/tools/mcp`. It
  gets the same automatic toggle as the others and is on by default.
- Environment:
  - `CALDAV_URL=https://cal.jervw.dev`
  - `CALDAV_USERNAME=jervw`
  - `CALDAV_PASSWORD` from `radicale-jervw.age`, with the same explicit
    `path` workaround as `mcp-context7`
  - `CALDAV_TIMEZONE` set to the host's time zone
  - `CALDAV_ALLOW_TOOLS=essential`

### Claude Code on thor (claude-rc)

- Add `caldav` to `mcp.mcpServers` in `claude-rc/policy.nix`, using
  `withSecret` the same way as context7. It uses the same
  `radicale-jervw.age` secret, declared as `claude-rc-caldav` with owner
  `claude`.
- `CALDAV_URL=http://127.0.0.1:5232`. caldav-mcp accepts plain HTTP to
  loopback, which avoids depending on thor resolving its own public name.
- The claude-rc Bash sandbox's network allowlist does not apply to MCP
  servers. Confirm this during implementation.

### Noctalia

- Declare a CalDAV account in the Noctalia Nix settings pointing at
  `https://cal.jervw.dev` as user `jervw`, with `password_file` pointing to
  `radicale-jervw.age`. Nix has to hold it:
  `settings.toml` is wiped at every boot, so a GUI-added account would not
  last. The builder checks the exact Noctalia setting names against the v5
  calendar docs.
- Remove the Proton ICS account once the import is done. That account was
  added in the GUI, so it may already be gone after a reboot.

### Manual steps (not Nix)

1. Generate a password for `jervw`, build the bcrypt htpasswd file, and
   encrypt both the htpasswd file and the plain password with agenix.
2. Deploy to thor, then the desktops.
3. Export from Proton Calendar (Settings → Calendars → Export) and import the
   `.ics` into Radicale, through its web UI or a client.
4. iPhone: Settings → Calendar → Accounts → Add CalDAV account with
   `cal.jervw.dev`, user `jervw`. It syncs only while on the LAN or tailnet.

## Later: connector

The future claude.ai connector adds:

- mcp-hub (or `mcp-proxy`) on thor running the same `caldav-mcp` package over
  HTTP with OAuth or a bearer token;
- a Cloudflare tunnel limited to that path, like ZenNotes' `mcp.tunnel.id`
  option.

Radicale stays as it is. A public endpoint holding the `jervw` password is
the moment to revisit a separate login, likely through Radicale's sharing
feature.

## Left to the builder

- caldav-mcp version pin (latest is 0.2.2) and `npmDepsHash`. `nodejs_24` is
  in the pinned nixpkgs, and the nixpkgs Radicale (3.9.3) already includes
  bcrypt.
- Noctalia CalDAV setting names.
- Verification: a `curl` PROPFIND as `jervw` through Caddy succeeds and
  without credentials returns 401, then a `list_calendars` and a
  `create_event` from Claude Code.
