# REPUBLIK ROLEPLAY — Source and runtime audit (2026-12-07)

## Scope and evidence

Reviewed branch `rebuild-from-zero`, including:
- `server.cfg`
- `pawn.json`
- `gamemodes/republik.pwn` (startup, connect/login/register, spawn, commands, HUD, save/SQLite and rate-limit helpers)
- `BR9LO_DEPLOYMENT.md`
- `QA_CHECKLIST.md`
- `CRASHDETECT_BINARY_AUDIT.md`

Latest inspected source commit: `1d83ae55b54688bef5155933d1b1401b6c2bd0e0`.

## Findings table

| Priority | Finding | Evidence / impact | Action and status |
|---|---|---|---|
| P0 | Br9lo process still reported offline by owner | Hosting console reaches `exec ./samp03svr`, but that line alone does not prove the process remains alive. | OPEN — requires the complete fresh console and server_log.txt after exec. No remote Br9lo panel access is available from this repository connection. |
| P0 | Legacy filterscript `antiddos.amx` is missing | Owner-provided log says `Unable to load filterscript 'antiddos.amx'`. | OPEN — disable stale legacy filterscript entry in the actual Br9lo startup/config. Do not create a dummy AMX. |
| P1 | Host config differs from repository baseline | Br9lo wrapper forces `announce 0`, substitutes `port` and `maxplayers`, and may inject `crashdetect.so`. Observed runtime maxplayers was 1000 while repository baseline is 50. | OPEN — confirm panel allocation and environment values. Do not change provider-managed port blindly. |
| P1 | Uploaded CrashDetect binary is not host-verified | Static audit identifies Linux ELF32 x86 CrashDetect 4.19.4; exact host architecture and C++ dependencies remain unknown. | OPEN — require provider/runtime confirmation and successful plugin-load line. Diagnostic plugin is not a crash fix. |
| P1 | Public UDP reachability not evidenced | Intended endpoint is `45.154.98.154:7803`; no external-network probe result is attached. | OPEN — test from a genuinely different internet connection. |
| P1 | Password salt generation is not cryptographically strong | Source derives salt from GetTickCount(), Pawn PRNG outputs and playerid, then hashes with a fixed secret. These are not a cryptographic random source. | OPEN SECURITY FINDING — requires a reviewed secure-random implementation compatible with the host and a migration plan; do not silently rewrite existing account hashes. |
| P1 | Password hashing uses SHA256_PassHash directly | A single fast hash is not a modern password KDF with a configurable work factor. | OPEN SECURITY FINDING — requires compatible KDF/plugin choice and backward-compatible account migration. |
| P2 | Successful login ignores failure to clear old login throttle row | `ClearLoginAttempts(playerid)` return value was previously ignored before authentication. | RESOLVED IN SOURCE — login now refuses authentication and kicks safely if persistent throttle cleanup fails; in-memory attempts reset only after successful cleanup. Regression assertion added. Not established as the current server-offline cause. |
| P2 | HUD update work runs from OnPlayerUpdate | HUD refresh is called on client update events while visible. Existing cache avoids redraw unless values change, but call frequency should be profiled with multiple players. | OPEN PERFORMANCE CHECK — measure on Br9lo before redesigning. |
| P2 | Runtime persistence and gameplay remain incompletely evidenced | CI tests SQLite logic and source invariants, but not a live SA-MP process or production DB. | OPEN — follow QA_CHECKLIST.md with disposable/test data and backup production DB first. |

## Verified positive checks

The latest GitHub Actions push run for the inspected source commit completed successfully:
- Workflow: Pawn build
- Run: #267
- Run ID: 47740334782
- Job: Compile REPUBLIK ROLEPLAY (job ID `146369822465`)
- Python SQLite/regression tests: 40 passed, 0 failed
- Pawn compiler: 3.10.10
- Compiler diagnostics: 0
- Artifact: `republik-roleplay-amx`
- Artifact ID: 16025651121
- Artifact ZIP SHA-256: `9c9febbe578acd174c4ab2277595e8ebcc094f35f5d9f4f6fd24ba1149a5a2de`

These checks establish that the source passed the automated test suite and compiled. They do **not** establish that Br9lo stays online, that plugins load, that UDP is reachable, or that live gameplay is crash-free.

## Safe next actions

1. On Br9lo, disable only stale legacy filterscript entries that reference missing AMX files; preserve a backup first.
2. Keep the clean baseline plugin and filterscript lists empty unless a specific plugin is confirmed compatible and needed.
3. Verify actual panel allocation and set the runtime port to the assigned UDP port.
4. Capture the complete startup output after `exec ./samp03svr` and the fresh `server_log.txt`.
5. Only then isolate plugin/runtime failure versus gamemode/database failure.
6. Run persistence, reconnect, gameplay, external UDP and staged load tests from `QA_CHECKLIST.md`.

No production database was changed. No Br9lo files were deployed or modified by this audit. No claim of crash-free or production-ready status is made.
