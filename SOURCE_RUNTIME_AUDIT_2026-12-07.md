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

Latest branch head inspected: `02cffb3fed3622a8332d70f47ca6d34d5738e66f`.
Latest gameplay-code commit preceding this documentation refresh: `e49bcae99a211788b7c9de0c773e5825c0e018d9`.

## Findings table

| Priority | Finding | Evidence / impact | Action and status |
|---|---|---|---|
| P0 | Br9lo process exits during startup | Latest owner-provided console ends with `Server marked as offline`, `Detected server process in a crashed state`, `Exit code: 1`, and `Out of memory: false` immediately after `exec ./samp03svr`. | OPEN — confirmed process exit, but root cause is not identifiable from wrapper output alone. Need complete fresh `server_log.txt`, actual post-wrapper `server.cfg`, and file/runtime checks. |
| P0 | Legacy filterscript `antiddos.amx` was missing in an earlier direct-start attempt | Earlier owner-provided log says `Unable to load filterscript 'antiddos.amx'`. The current `br9lo-start.sh` clears `filterscripts` before launch. | CONDITIONALLY MITIGATED — resolved only when the Br9lo Startup Command actually runs `bash ./br9lo-start.sh`; the panel setting and resulting host config still need confirmation. Do not create a dummy AMX. |
| P1 | Host startup configuration is not yet verified | Current `br9lo-start.sh` sets `port` from `SERVER_PORT`, caps `maxplayers` at 1000, clears `plugins` and `filterscripts`, and removes the injected `sv_port` line. | OPEN — confirm the panel invokes this wrapper, confirm the final config and UDP allocation, and capture the server's own startup log. The wrapper no longer injects CrashDetect or forces `announce 0`. |
| P1 | Third-party plugin compatibility is unverified | The current clean startup wrapper deliberately empties the plugin list, so CrashDetect is not part of the intended clean runtime. | NOT REQUIRED FOR CURRENT CLEAN BOOT — do not add an unverified plugin just for diagnostics. Revisit only if a documented plugin becomes a verified requirement. |
| P1 | Public UDP reachability not evidenced | Intended endpoint is `45.154.98.154:7803`; no external-network probe result is attached. | OPEN — test from a genuinely different internet connection after process stays online. |
| P1 | SQLite salt source is not live-host verified | Current registration requests 32 bytes through SQLite `randomblob(32)` and stores the hex-encoded result. This replaces the older predictable tick/PRNG/player-ID construction. | OPEN RUNTIME VERIFICATION — verify the actual SQLite build on Br9lo; do not describe the current source as still deriving salts from Pawn PRNG. |
| P1 | Password hashing uses SHA256_PassHash directly | A single fast hash is not a modern password KDF with a configurable work factor. Schema v2 now labels accounts legacy_sha256_v1 without changing existing hashes, but login still uses the legacy verifier. | OPEN SECURITY FINDING — KDF integration, safe rehash, host-compatible plugin verification, and staging tests remain required. |
| P2 | Successful login ignores failure to clear old login throttle row | `ClearLoginAttempts(playerid)` return value was previously ignored before authentication. | RESOLVED IN SOURCE — login now refuses authentication and kicks safely if persistent throttle cleanup fails; in-memory attempts reset only after successful cleanup. Regression assertion added. Not established as the current server-offline cause. |
| P2 | HUD update work runs from OnPlayerUpdate | HUD refresh is called on client update events while visible. Existing cache avoids redraw unless values change, but call frequency should be profiled with multiple players. | OPEN PERFORMANCE CHECK — measure on Br9lo before redesigning. |
| P2 | Runtime persistence and gameplay remain incompletely evidenced | CI tests SQLite logic and source invariants, but not a live SA-MP process or production DB. | OPEN — follow QA_CHECKLIST.md with disposable/test data and backup production DB first. |

## Verified positive checks

Latest GitHub Actions push run for branch head `02cffb3fed3622a8332d70f47ca6d34d5738e66f`:
- Workflow: Pawn build
- Run: #452
- Run ID: `47821249596`
- Compile job: `146636030391`; deployment job: `146636399713`
- Status: both jobs completed successfully
- 194 Python regression tests passed; Pawn compiler 3.10.10 reported 0 diagnostics; AMX and startup package artifacts were uploaded; SFTP transfer of `gamemodes/republik.amx` and `br9lo-start.sh` completed successfully.

Prior code-build evidence for code commit `1d83ae55b54688bef5155933d1b1401b6c2bd0e0`:
- Run: #267 (Run ID `47740334782`)
- Regression tests: 40 passed, 0 failed
- Pawn compiler: 3.10.10
- Compiler diagnostics: 0
- Artifact: `republik-roleplay-amx` (Artifact ID `16025651121`)
- Artifact ZIP SHA-256: `9c9febbe578acd174c4ab2277595e8ebcc094f35f5d9f4f6fd24ba1149a5a2de`

These checks establish that the repository passed automated tests, compiled, and transferred the two runtime files over SFTP. They do **not** establish that the Br9lo panel starts the wrapper, that the SA-MP process stays online, that SQLite migrations ran against the live database, that UDP is reachable, or that gameplay is crash-free.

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

At the time of the original source/runtime audit no production database was modified. Later workflow #454 and subsequent repository update workflows successfully transferred the AMX and startup wrapper by SFTP. The live database was not inspected or edited directly, and the precise cause of the earlier exit code 1 remains undetermined without fresh host diagnostics. No claim of crash-free or production-ready status is made.


## Addendum — CI verification refresh (2026-12-07)

This addendum supersedes the older workflow-run references above for the current branch head.

Branch: `rebuild-from-zero`  
Branch head inspected: `32717cca80284fe533c3ce2c3a3ae8ad9bf25022`  
Latest startup-diagnostics and binary-preflight commit: `4eb03a78d42fdf3c9d3ea345b005e7a109a7a20f`

| Trigger | Workflow run | Job | Result |
|---|---:|---:|---|
| push | #277 / `47745008805` | `146384700235` | success |
| pull_request | #278 / `47745015474` | `146384723251` | success |

For both runs, all listed steps completed successfully: checkout, 32-bit compiler runtime installation, pinned sampctl installation, pinned Pawn dependency resolution, SQLite regression tests, gamemode compilation, and AMX artifact upload.

These are CI results for the documentation update at the branch head. They confirm the configured pipeline still passes; they are not evidence of a new Pawn source change, a successful Br9lo deployment, or a live SA-MP process remaining online.

## Release gate remains blocked

The latest owner-provided Br9lo output still reports process exit code 1 and `Out of memory: false`. The root cause remains unknown because no fresh complete `server_log.txt`, actual post-wrapper `server.cfg`, executable/library inspection, or host-side process evidence has been supplied since that report.

No source-code change is justified solely by the wrapper's exit-code line. Continue with the diagnostic evidence request in `BR9LO_STARTUP_DIAGNOSTICS.md`. Preserve `scriptfiles/republik.db`; back up before any host-side changes. Do not declare crash-free, production-ready, externally reachable, or deployed until the corresponding runtime checks pass.


## Audit refresh — branch head 2026-12-07

The current `br9lo-start.sh` was re-read at branch head `02cffb3fed3622a8332d70f47ca6d34d5738e66f`. It now:
- backs up the original `server.cfg` once;
- writes the allocated `SERVER_PORT` and bounded `MAX_PLAYERS`;
- clears plugin and filterscript directives for the clean rebuild;
- removes any `sv_port` line injected by an older wrapper;
- checks the gamemode AMX and writable `scriptfiles/` directory before `exec ./samp03svr`.

Therefore older notes describing automatic CrashDetect injection, forced `announce 0`, or a persistent `sv_port` line are stale for the current wrapper.

The latest verified repository workflow is #459. The latest Br9lo process-state evidence is still the earlier owner-provided exit-code-1 report. Workflow #462 confirmed the SFTP account has no SSH shell (`exec request failed on channel 0`) and the SFTP readback found no `scriptfiles/br9lo-startup-diagnostics.log`. No fresh server log or post-wrapper host config has been observed. The live-server crash cause remains unknown.

## Password scheme schema v2 — source and CI verification (2026-12-07)

Commit: f365f874928da697f1a824d5c3c2184c66e3bf29  
Workflow: https://github.com/Faisalsal6/king-alow/actions/runs/47824511128

- Added accounts.password_scheme TEXT NOT NULL DEFAULT 'legacy_sha256_v1' to the reference/new-database schema.
- Added an idempotent startup helper that checks PRAGMA table_info(accounts) and alters legacy account tables only when the column is absent.
- Increased SQLite user_version to 2; versions greater than 2 fail closed.
- Preserved legacy salt/hash/cash fields; the current registration and login verifier are still SHA256_PassHash.
- Added migration regression coverage: the existing account salt/hash remain unchanged, default scheme is legacy, and repeat startup does not duplicate the column.
- CI evidence for schema v2 itself: 194 tests passed, Pawn compiler 3.10.10 had 0 diagnostics, and SFTP deployment completed successfully.
- Latest wrapper diagnostics workflow #459: 195 tests passed, Pawn compiler 3.10.10 had 0 diagnostics, and SFTP deployment completed successfully; remote SFTP listing confirmed the new AMX and wrapper file sizes.

The live database migration has not yet been observed. It executes only after the server starts the new gamemode. The KDF change and rehash are not implemented in this commit.

## Host binary preflight — added to startup wrapper

The wrapper now records host architecture, executable format, and dynamic-library resolution to `scriptfiles/br9lo-startup-diagnostics.log` before starting the process. It fails closed when `ldd` explicitly reports a missing shared library. This diagnostic has been added to the source and behaviorally tested with a fake missing-library result; it has not yet run on Br9lo because the process must be started from the hosting panel.


## Latest crash-diagnostic wrapper deployment — workflow #459

Commit `4eb03a78d42fdf3c9d3ea345b005e7a109a7a20f`:
- 195 regression tests passed.
- `bash -n br9lo-start.sh` passed.
- Pawn compiler 3.10.10 reported 0 diagnostics.
- SFTP replaced `gamemodes/republik.amx` (445152 bytes) and `br9lo-start.sh` (4592 bytes).

The wrapper now writes `scriptfiles/br9lo-startup-diagnostics.log` and detects missing shared libraries with `ldd` before executing the SA-MP process. The live log does not exist in evidence until the Br9lo Startup Command runs this revision.

The failed runs #456 and #458 were analyzed and fixed in later commits; #457 and #459 both passed CI and SFTP. The earlier exit-code-1 event is still not explained until a fresh host startup is performed and its diagnostic/server logs are read.


## Host access limitation confirmed — workflow #462

Workflow #462 (https://github.com/Faisalsal6/king-alow/actions/runs/47827631660) passed build and SFTP deployment. The optional read-only SSH probe returned `exec request failed on channel 0`, confirming no shell execution channel is available through this Br9lo SFTP account. SFTP readback did not find `scriptfiles/br9lo-startup-diagnostics.log`.

Consequences:
- We can transfer files and read/write permitted files through SFTP.
- We cannot execute `bash ./br9lo-start.sh`, restart the Pterodactyl container, inspect live processes, run `ldd` on the host, or query the open SQLite database through this account.
- Start the server from the Br9lo panel using `bash ./br9lo-start.sh`. Then run the GitHub Actions workflow again so the optional SFTP readback can retrieve the newly generated diagnostic file.
- Preserve the database. Do not enable bcrypt or run schema changes manually while the live server is using the DB.
