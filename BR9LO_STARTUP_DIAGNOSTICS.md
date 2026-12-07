# Br9lo startup-wrapper diagnostics — REPUBLIK ROLEPLAY

This note records behavior visible in the Br9lo startup command supplied by the server owner on 2026-12-07. It is not a live inspection of the Br9lo container.

## What the supplied wrapper changes

Before executing `./samp03svr`, the wrapper:

- Rewrites `port` to the panel's `SERVER_PORT` (the observed value is 7803).
- Rewrites `maxplayers` to `MAX_PLAYERS`, falling back to 32. The owner's console line reported 1000, so the panel environment currently overrides the fallback.
- Forces `announce 0`, regardless of the repository's `announce 1`.
- Rewrites or adds several performance/logging settings.
- Attempts to inject `crashdetect.so` only when `grep -qE "^[[:space:]]*plugins " server.cfg` matches and the text `crashdetect` is not found anywhere in `server.cfg`. Important: a bare line containing only `plugins` (no trailing space or plugin name) does not match that exact grep expression. The repository baseline currently has a bare `plugins` line.
- Appends or rewrites `sv_port` to `SERVER_PORT + 1000` (8803 when the game port is 7803).
- Finally executes `./samp03svr`.

The supplied wrapper therefore explains the observed `maxplayers: 1000` and `announce 0`. Whether it injects CrashDetect depends on the exact whitespace/content of the actual hosting `plugins` line; do not assume it did without inspecting the resulting configuration and plugin-load log.

## Safe diagnostic sequence

1. Back up `server.cfg`, `gamemodes/republik.amx`, and `scriptfiles/republik.db` before changes. Never delete the database to troubleshoot startup.
2. Inspect the actual hosting `server.cfg` and confirm whether it contains legacy filterscript entries such as `antiddos`, `Weaponholder`, or Anti VPN. The clean rebuild does not depend on them. Remove only confirmed stale entries after making a backup.
3. In the Br9lo File Manager, verify whether `plugins/crashdetect.so` exists (exact spelling and case) and is the Linux SA-MP-compatible build expected by this host. Do not upload an arbitrary binary from an unknown source.
4. If the file is absent or incompatible, ask Br9lo support whether their startup wrapper requires CrashDetect and whether the host-provided plugin can be disabled. Do not assume a missing plugin is the cause until the console/log confirms a plugin load error.
5. Confirm that the actual panel allocation is UDP 7803 and that the server process is configured to listen on that exact port. The extra `sv_port 8803` line is not the SA-MP game port and is not used by this gamemode; ask the host before changing provider-managed startup settings.
6. If the panel exposes `MAX_PLAYERS`, set a conservative supported value such as 50 only if that value is allowed by the hosting plan. A reported value of 1000 is a configuration mismatch to clarify, not proof of a crash.
7. Start once and capture the complete console output after `exec ./samp03svr`, the fresh `server_log.txt`, panel state after 30 seconds, and process exit code if available.

## Interpreting evidence

- `Started server on port...` from the panel wrapper proves only that the wrapper reached its launch step; it does not prove the SA-MP process stayed alive.
- The gamemode's markers `[REPUBLIK] Database SQLite siap.` and `[REPUBLIK] Gamemode bersih berhasil dimuat.` prove that the gamemode reached those code paths. They do not prove external UDP reachability or crash-free gameplay.
- A missing `antiddos.amx` should be fixed by removing that legacy filterscript entry, not by creating a placeholder AMX.
- `announce 0` disables masterlist announcement; it does not by itself prevent Direct Connect.
- A public connection test must be performed from a network outside the hosting provider against the allocated endpoint `45.154.98.154:7803` (UDP).

## Current release gate

Latest inspected source commit: `1d83ae55b54688bef5155933d1b1401b6c2bd0e0`.
Latest recorded GitHub Actions evidence for that commit:
- Workflow: Pawn build
- Run: #267 (Run ID `47740334782`), completed successfully
- Regression tests: 40 passed, 0 failed
- Pawn compiler: 3.10.10; compiler diagnostics: 0
- Artifact: `republik-roleplay-amx` (Artifact ID `16025651121`)

This is source/build evidence only. The Br9lo process still has not been shown to stay online, live SQLite persistence and gameplay are unverified, and public UDP reachability has not been tested. Do not label the server crash-free or production-ready until the runtime checklist is completed.
