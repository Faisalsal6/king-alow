# REPUBLIK ROLEPLAY — Source and runtime audit (2026-12-07)

## Scope and evidence

Reviewed branch `rebuild-from-zero`, including:
- `server.cfg`
- `pawn.json`
- `gamemodes/republik.pwn` (startup, connect/login/register, spawn, commands, HUD, save/SQLite and rate-limit helpers)
- `BR9LO_DEPLOYMENT.md`
- `QA_CHECKLIST.md`
- `CRASHDETECT_BINARY_AUDIT.md`
- Latest owner-provided Br9lo startup output (2026-12-07).

Latest documentation commit: `fa8c7dc5b3d5e8d9a4cd2a53afb9aa4fb3e96276`.
Latest code commit inspected: `1d83ae55b54688bef5155933d1b1401b6c2bd0e0`.

## Findings table

| Priority | Finding | Evidence / impact | Action and status |
|---|---|---|---|
| P0 | Br9lo process exits during startup | Latest owner-provided console ends with `Server marked as offline`, `Detected server process in a crashed state`, `Exit code: 1`, and `Out of memory: false` immediately after `exec ./samp03svr`. | OPEN — confirmed process exit, but root cause is not identifiable from wrapper output alone. Need complete fresh `server_log.txt`, actual post-wrapper `server.cfg`, and file/runtime checks. |
| P0 | Legacy filterscript `antiddos.amx` is missing | Earlier owner-provided log says `Unable to load filterscript 'antiddos.amx'`. | OPEN — inspect actual Br9lo config and remove only stale missing filterscript references after backup. Do not create a dummy AMX. |
| P1 | Host config differs from repository baseline | Br9lo wrapper forces `announce 0`, substitutes `port` and `maxplayers`, and may inject `crashdetect.so`. Latest observed startup reports port 7803 and maxplayers 1000. | OPEN — confirm panel allocation and environment values. Do not change provider-managed port blindly. |
| P1 | Uploaded CrashDetect binary is not host-verified | Static audit identifies Linux ELF32 x86 CrashDetect 4.19.4; exact host architecture and C++ dependencies remain unknown. | OPEN — require provider/runtime confirmation and successful plugin-load line. Diagnostic plugin is not a crash fix. |
| P1 | Public UDP reachability not evidenced | Intended endpoint is `45.154.98.154:7803`; no external-network probe result is attached. | OPEN — test from a genuinely different internet connection after process stays online. |
| P1 | Password salt generation is not cryptographically strong | Source derives salt from GetTickCount(), Pawn PRNG outputs and playerid, then hashes with a fixed secret. These are not a cryptographic random source. | OPEN SECURITY FINDING — requires a reviewed secure-random implementation compatible with the host and a migration plan; do not silently rewrite existing account hashes. |
| P1 | Password hashing uses SHA256_PassHash directly | A single fast hash is not a modern password KDF with a configurable work factor. | OPEN SECURITY FINDING — requires compatible KDF/plugin choice and backward-compatible account migration. |
| P2 | Successful login ignores failure to clear old login throttle row | `ClearLoginAttempts(playerid)` return value was previously ignored before authentication. | RESOLVED IN SOURCE — login now refuses authentication and kicks safely if persistent throttle cleanup fails; in-memory attempts reset only after successful cleanup. Regression assertion added. Not established as the current server-offline cause. |
| P2 | HUD update work runs from OnPlayerUpdate | HUD refresh is called on client update events while visible. Existing cache avoids redraw unless values change, but call frequency should be profiled with multiple players. | OPEN PERFORMANCE CHECK — measure on Br9lo before redesigning. |
| P2 | Runtime persistence and gameplay remain incompletely evidenced | CI tests SQLite logic and source invariants, but not a live SA-MP process or production DB. | OPEN — follow QA_CHECKLIST.md with disposable/test data and backup production DB first. |

## Verified positive checks

Latest GitHub Actions push run for documentation commit `fa8c7dc5b3d5e8d9a4cd2a53afb9aa4fb3e96276`:
- Workflow: Pawn build
- Run: #273
- Run ID: `47743822726`
- Job: Compile REPUBLIK ROLEPLAY (job ID `146380944665`)
- Status: completed successfully
- Steps succeeded: 32-bit compiler runtime install, pinned sampctl install, pinned Pawn dependency resolution, SQLite regression tests, gamemode compile, and AMX artifact upload.

Prior code-build evidence for code commit `1d83ae55b54688bef5155933d1b1401b6c2bd0e0`:
- Run: #267 (Run ID `47740334782`)
- Regression tests: 40 passed, 0 failed
- Pawn compiler: 3.10.10
- Compiler diagnostics: 0
- Artifact: `republik-roleplay-amx` (Artifact ID `16025651121`)
- Artifact ZIP SHA-256: `9c9febbe578acd174c4ab2277595e8ebcc094f35f5d9f4f6fd24ba1149a5a2de`

These checks establish that the source passed automated tests and compiled. They do **not** establish that Br9lo stays online, plugins load, UDP is reachable, or live gameplay is crash-free. Run #273 was triggered by a documentation-only commit; it is not a new runtime test or a code fix for the reported exit code 1.

## Required next diagnostic evidence

1. Download/copy the complete fresh `server_log.txt` from the failed attempt, from its first line to its last line.
2. Copy the actual `server.cfg` from Br9lo after the startup wrapper has modified it. Redact the RCON password and any secrets.
3. In Br9lo file manager/console, inspect:
   - `ls -l samp03svr gamemodes/republik.amx plugins/crashdetect.so`
   - `file samp03svr`
   - whether `scriptfiles/` exists and is writable.
4. Confirm the exact configured filterscripts and plugins. For the clean rebuild, keep both lists empty unless a plugin is explicitly required and verified.
5. Back up `server.cfg`, `gamemodes/republik.amx`, and `scriptfiles/republik.db` before any changes. Never delete the database.
6. Once the process remains online, run persistence, reconnect, gameplay, external UDP and staged load tests from `QA_CHECKLIST.md`.

No production database was changed. No Br9lo files were deployed or modified by this audit. The precise cause of exit code 1 remains undetermined until the requested host evidence is inspected. No claim of crash-free or production-ready status is made.


## Addendum — CI verification refresh (2026-12-07)

This addendum supersedes the older workflow-run references above for the current branch head.

Branch: `rebuild-from-zero`  
Branch head inspected: `32717cca80284fe533c3ce2c3a3ae8ad9bf25022`  
Latest startup-diagnostics document commit: `32717cca80284fe533c3ce2c3a3ae8ad9bf25022`

| Trigger | Workflow run | Job | Result |
|---|---:|---:|---|
| push | #277 / `47745008805` | `146384700235` | success |
| pull_request | #278 / `47745015474` | `146384723251` | success |

For both runs, all listed steps completed successfully: checkout, 32-bit compiler runtime installation, pinned sampctl installation, pinned Pawn dependency resolution, SQLite regression tests, gamemode compilation, and AMX artifact upload.

These are CI results for the documentation update at the branch head. They confirm the configured pipeline still passes; they are not evidence of a new Pawn source change, a successful Br9lo deployment, or a live SA-MP process remaining online.

## Release gate remains blocked

The latest owner-provided Br9lo output still reports process exit code 1 and `Out of memory: false`. The root cause remains unknown because no fresh complete `server_log.txt`, actual post-wrapper `server.cfg`, executable/library inspection, or host-side process evidence has been supplied since that report.

No source-code change is justified solely by the wrapper's exit-code line. Continue with the diagnostic evidence request in `BR9LO_STARTUP_DIAGNOSTICS.md`. Preserve `scriptfiles/republik.db`; back up before any host-side changes. Do not declare crash-free, production-ready, externally reachable, or deployed until the corresponding runtime checks pass.
