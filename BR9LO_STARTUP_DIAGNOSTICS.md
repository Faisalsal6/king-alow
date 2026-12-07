# Br9lo startup-wrapper diagnostics — REPUBLIK ROLEPLAY

This note records behavior visible in the Br9lo startup command and console output supplied by the server owner on 2026-12-07. It is not a live inspection of the Br9lo container.

## Latest confirmed failure

The latest owner-provided attempt ends with:

```text
container@br9lo~ Server marked as offline...
[Br9lo Daemon]: ---------- Detected server process in a crashed state! ----------
[Br9lo Daemon]: Exit code: 1
[Br9lo Daemon]: Out of memory: false
[Br9lo Daemon]: Aborting automatic restart, last crash occurred less than 60 seconds ago.
```

This confirms the launched process exited with status 1 and Br9lo classified it as a crash. It rules out the daemon's out-of-memory classification for this attempt. It does **not** identify whether the exit came from a missing/incompatible executable or library, plugin loading, invalid/missing configuration, or gamemode startup. The wrapper text ending at `exec ./samp03svr` does not contain the server's own stderr or complete startup log.

## What the supplied wrapper changes

Before executing `./samp03svr`, the wrapper:

- Rewrites `port` to the panel's `SERVER_PORT` (observed value 7803).
- Rewrites `maxplayers` to `MAX_PLAYERS`, falling back to 32. The owner's console line reported 1000, so the panel environment currently overrides the fallback.
- Forces `announce 0`, regardless of the repository's `announce 1`.
- Rewrites or adds several performance/logging settings.
- Attempts to inject `crashdetect.so` only when `grep -qE "^[[:space:]]*plugins "` matches and the text `crashdetect` is not found anywhere in `server.cfg`. A bare line containing only `plugins` (no trailing space or plugin name) does not match that exact grep expression. The repository baseline currently has a bare `plugins` line.
- Appends or rewrites `sv_port` to `SERVER_PORT + 1000` (8803 when the game port is 7803).
- Finally executes `./samp03svr`.

The supplied wrapper therefore explains the observed `maxplayers: 1000` and `announce 0`. Whether it injects CrashDetect depends on the exact whitespace/content of the actual hosting `plugins` line; do not assume it did without inspecting the resulting configuration and plugin-load log.

## Safe diagnostic sequence

1. Back up `server.cfg`, `gamemodes/republik.amx`, and `scriptfiles/republik.db` before changes. Never delete the database to troubleshoot startup.
2. Inspect the actual hosting `server.cfg` and confirm whether it contains legacy filterscript entries such as `antiddos`, `Weaponholder`, or Anti VPN. The clean rebuild does not depend on them. Remove only confirmed stale entries after making a backup.
3. In Br9lo File Manager, verify whether `plugins/crashdetect.so` exists (exact spelling and case) and is the Linux SA-MP-compatible build expected by this host. Do not upload an arbitrary binary from an unknown source.
4. If the file is absent or incompatible, ask Br9lo support whether their startup wrapper requires CrashDetect and whether the host-provided plugin can be disabled. Do not assume a missing plugin is the cause until the console/log confirms a plugin load error.
5. Confirm that the actual panel allocation is UDP 7803 and that the server process is configured to listen on that exact port. The extra `sv_port 8803` line is not the SA-MP game port and is not used by this gamemode; ask the host before changing provider-managed startup settings.
6. If the panel exposes `MAX_PLAYERS`, set a conservative supported value such as 50 only if that value is allowed by the hosting plan. A reported value of 1000 is a configuration mismatch to clarify, not proof of a crash.
7. Copy the complete fresh `server_log.txt` from the failed attempt and the actual `server.cfg` after the wrapper edits it. Redact RCON passwords and secrets before sharing.
8. Check file/executable availability from the hosting console:
   ```sh
   ls -l samp03svr gamemodes/republik.amx plugins/crashdetect.so
   file samp03svr
   ```
   If `plugins/crashdetect.so` does not exist, `ls` may report that one path missing; this is diagnostic information, not a reason to upload an arbitrary binary.
9. Start once and capture the complete console output after `exec ./samp03svr`, fresh `server_log.txt`, panel state after 30 seconds, and process exit code if available.

## Interpreting evidence

- `Started server on port...` from the panel wrapper proves only that the wrapper reached its launch step; it does not prove the SA-MP process stayed alive.
- Exit code 1 confirms an unsuccessful process exit, but without the server's own log it does not reveal the root cause.
- The gamemode's markers `[REPUBLIK] Database SQLite siap.` and `[REPUBLIK] Gamemode bersih berhasil dimuat.` prove that the gamemode reached those code paths. They do not prove external UDP reachability or crash-free gameplay.
- A missing `antiddos.amx` should be fixed by removing that legacy filterscript entry, not by creating a placeholder AMX.
- `announce 0` disables masterlist announcement; it does not by itself prevent Direct Connect.
- A public connection test must be performed from a network outside the hosting provider against the allocated endpoint `45.154.98.154:7803` (UDP).

## Latest repository deployment and current release gate

GitHub Actions run #451 (Run ID `47820045185`) completed successfully for commit `e49bcae99a211788b7c9de0c773e5825c0e018d9`:
- 192 Python regression tests passed.
- Startup wrapper Bash syntax validation passed.
- Pawn compile completed without diagnostics.
- SFTP deployment of the compiled `gamemodes/republik.amx` and `br9lo-start.sh` completed successfully.

This confirms that the repository's deployment workflow transferred those files to the SFTP destination. It does **not** confirm that the Br9lo panel uses `bash ./br9lo-start.sh` as its Startup Command. The server owner must verify/set that panel field and restart the server before wrapper markers can be expected. The earlier owner-provided crash report remains the latest host-console evidence available in this repository; no fresh live process state or external UDP connection test is available.

Historical failure runs remain in GitHub Actions. The recent failures traced during this audit were followed by successful builds: #435 → #436, #441 → #442, #447 → #448, and #449/#450 → #451. A green CI run confirms repository tests, compilation, and file upload only. It does not prove that Br9lo stays online, that the actual gamemode loaded, that the live money-ledger migration has run, that SQLite persistence works in SA-MP, or that public UDP reachability is available. Do not label the server crash-free or production-ready until the host runtime checklist is completed.
