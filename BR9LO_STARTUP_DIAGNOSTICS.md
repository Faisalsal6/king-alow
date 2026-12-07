# Br9lo startup-wrapper diagnostics — REPUBLIK ROLEPLAY

This note records behavior visible in the Br9lo startup command supplied by the server owner on 2026-12-07. It is not a live inspection of the Br9lo container.

## What the supplied wrapper changes

Before executing `./samp03svr`, the wrapper:

- Rewrites `port` to the panel's `SERVER_PORT` (the observed value is 7803).
- Rewrites `maxplayers` to `MAX_PLAYERS`, falling back to 32. The owner's console line reported 1000, so the panel environment currently overrides the fallback.
- Forces `announce 0`, regardless of the repository's `announce 1`.
- Rewrites or adds several performance/logging settings.
- If a `plugins` line exists and the text `crashdetect` is not found anywhere in `server.cfg`, it rewrites the first `plugins ` line to include `crashdetect.so`.
- Appends or rewrites `sv_port` to `SERVER_PORT + 1000` (8803 when the game port is 7803).
- Finally executes `./samp03svr`.

Therefore, the repository's empty `plugins` line does **not** guarantee that the running configuration has no plugin. The wrapper may inject `crashdetect.so`.

## Safe diagnostic sequence

1. Back up `server.cfg`, `gamemodes/republik.amx`, and `scriptfiles/republik.db` before changes. Never delete the database to troubleshoot startup.
2. In the Br9lo File Manager, verify that `plugins/crashdetect.so` exists (exact spelling and case) and is the Linux SA-MP-compatible build expected by this host. Do not upload an arbitrary binary from an unknown source.
3. If the file is absent or incompatible, ask Br9lo support whether their startup wrapper requires crashdetect and whether the host-provided plugin can be disabled. Do not assume a missing plugin is the cause until the console/log confirms a plugin load error.
4. Temporarily remove legacy filterscripts from the panel configuration: `antiddos`, `Weaponholder`, and Anti VPN. The clean rebuild does not depend on them.
5. Confirm that the actual panel allocation is UDP 7803 and that the server process is configured to listen on that exact port. The extra `sv_port 8803` line is not the SA-MP game port and is not used by this gamemode; ask the host before changing provider-managed startup settings.
6. If the panel exposes `MAX_PLAYERS`, set it to a conservative supported value such as 50 only if that value is allowed by the hosting plan. A reported value of 1000 is a configuration mismatch to clarify, not proof of a crash.
7. Start once and capture the **complete** console output after `exec ./samp03svr`, plus the new `server_log.txt`. Record whether the panel remains Running or changes to Offline and, if available, the process exit code.

## Interpreting evidence

- `Started server on port...` from the panel wrapper proves only that the wrapper reached its launch step; it does not prove the SA-MP process stayed alive.
- The gamemode's markers `[REPUBLIK] Database SQLite siap.` and `[REPUBLIK] Gamemode bersih berhasil dimuat.` prove that the gamemode reached those code paths. They do not prove external UDP reachability or crash-free gameplay.
- A missing `antiddos.amx` should be fixed by removing that legacy filterscript entry, not by creating a placeholder AMX.
- `announce 0` disables masterlist announcement; it does not by itself prevent Direct Connect.
- A public connection test must be performed from a network outside the hosting provider against the allocated endpoint `45.154.98.154:7803` (UDP).

## Current release gate

The latest recorded CI evidence for commit `a5459ba29df5d4130759bbaf89d7751560976fff` is Pawn build run #257, successful, with the previously recorded regression suite passing. This is source/build evidence only. Live Br9lo process survival, SQLite persistence under runtime load, and public UDP reachability remain unverified. Do not label the server crash-free or production-ready until the runtime checklist is completed.
