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

## What the current repository wrapper changes

The current `br9lo-start.sh` at branch head `02cffb3fed3622a8332d70f47ca6d34d5738e66f` performs these checks and changes before starting `samp03svr`:

- Waits while the Br9lo `.installing` marker exists.
- Requires `samp03svr`, `server.cfg`, and a non-empty `gamemodes/republik.amx`.
- Validates the allocated `SERVER_PORT` and `MAX_PLAYERS` values; player capacity is capped at 1000.
- Creates `server.cfg.br9lo-backup` once and preserves that original backup on later starts.
- Requires exactly one `gamemode0 republik 1` directive.
- Rewrites `port` and `maxplayers`.
- Clears `plugins` and `filterscripts` because this clean rebuild has no verified third-party plugin dependency.
- Removes any `sv_port` line left by an older panel command.
- Requires writable `scriptfiles/`, makes `samp03svr` executable, and then runs `exec ./samp03svr`.

Important: the current wrapper does **not** force `announce 0`, does **not** inject CrashDetect, and does **not** add `sv_port`. Older log interpretation that assumed those actions is stale. These changes apply only if the Br9lo panel actually invokes `bash ./br9lo-start.sh`; the current panel Startup Command has not been verified.

## Safe diagnostic sequence

1. Back up `server.cfg`, `gamemodes/republik.amx`, and `scriptfiles/republik.db` before changes. Never delete the database to troubleshoot startup.
2. Inspect the actual hosting `server.cfg` and confirm whether it contains legacy filterscript entries such as `antiddos`, `Weaponholder`, or Anti VPN. The clean rebuild does not depend on them. Remove only confirmed stale entries after making a backup.
3. Verify the Br9lo panel Startup Command is exactly `bash ./br9lo-start.sh` and inspect the actual post-wrapper `server.cfg`. The intended clean configuration has empty `plugins` and `filterscripts` directives.
4. Do not upload CrashDetect or another third-party plugin as a speculative crash fix. The current clean gamemode is configured to run without third-party plugins; only investigate plugin loading if the actual host config or server log proves a plugin is being loaded.
5. Confirm that the actual panel allocation is UDP 7803 and that the server process is configured to listen on that exact port. The extra `sv_port 8803` line is not the SA-MP game port and is not used by this gamemode; ask the host before changing provider-managed startup settings.
6. If the panel exposes `MAX_PLAYERS`, set a conservative supported value such as 50 only if that value is allowed by the hosting plan. A reported value of 1000 is a configuration mismatch to clarify, not proof of a crash.
7. Copy the complete fresh `server_log.txt` from the failed attempt and the actual `server.cfg` after the wrapper edits it. Redact RCON passwords and secrets before sharing.
8. Check file/executable availability from the hosting console:
   ```sh
   ls -l samp03svr gamemodes/republik.amx br9lo-start.sh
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

GitHub Actions run #454 (Run ID `47824511128`) completed successfully for commit `f365f874928da697f1a824d5c3c2184c66e3bf29`:
- 194 Python regression tests passed.
- Startup wrapper Bash syntax validation passed.
- Pawn compiler 3.10.10 completed with 0 diagnostics.
- AMX and deployment-package artifacts were created.
- SFTP deployment uploaded `gamemodes/republik.amx` and `br9lo-start.sh` successfully.

This confirms that the repository's deployment workflow transferred those files to the SFTP destination. It does **not** confirm that the Br9lo panel uses `bash ./br9lo-start.sh` as its Startup Command. The server owner must verify/set that panel field and restart the server before wrapper markers can be expected. The earlier owner-provided crash report remains the latest host-console evidence available in this repository; no fresh live process state or external UDP connection test is available.

Historical failure runs remain in GitHub Actions. The recent failures traced during this audit were followed by successful builds: #435 → #436, #441 → #442, #447 → #448, #449/#450 → #451, #451 → #452, #452 → #453, and #453 → #454. A green CI run confirms repository tests, compilation, and file upload only. It does not prove that Br9lo stays online, that the actual gamemode loaded, that the live money-ledger migration has run, that SQLite persistence works in SA-MP, or that public UDP reachability is available. Do not label the server crash-free or production-ready until the host runtime checklist is completed.

## Current schema migration note

The AMX uploaded by workflow #454 includes SQLite schema v2 and the additive accounts.password_scheme migration. Existing accounts are labeled legacy_sha256_v1 without modifying salt or passhash. The migration has passed Python SQLite regression tests but has not yet been observed on the live Br9lo database; it will run only when the gamemode starts with that AMX. The current login algorithm remains SHA256_PassHash.

## Binary and shared-library preflight — deployed by workflow #459

The current startup wrapper writes a host preflight record to `scriptfiles/br9lo-startup-diagnostics.log` before launching SA-MP. It records UTC timestamp, kernel architecture, the `file samp03svr` output, and `ldd samp03svr` output when those utilities are available.

If `ldd` reports a shared library as `not found`, the wrapper stops before `exec ./samp03svr` and prints a clear error. This makes an ELF/loader failure distinguishable from a gamemode crash. If `ldd` is not installed, it records a warning and continues; that case still needs host-side inspection.

Workflow #459 passed 195 regression tests, Bash syntax validation, Pawn compilation with 0 diagnostics, and SFTP. The remote listing confirmed `gamemodes/republik.amx` (445152 bytes) and `br9lo-start.sh` (4592 bytes) at the SFTP destination. This is file-transfer evidence, not proof the panel restarted the container.

After the next Br9lo start attempt, retrieve:
- `scriptfiles/br9lo-startup-diagnostics.log`
- the complete fresh `server_log.txt`
- the complete panel console output after the wrapper's `exec`

Do not add a plugin or change the database to troubleshoot a missing shared library.


## Latest status — workflow #459 (2026-12-07)

- Commit: `4eb03a78d42fdf3c9d3ea345b005e7a109a7a20f`
- Workflow: [#459](https://github.com/Faisalsal6/king-alow/actions/runs/47826575055) — success
- Regression tests: 195 passed.
- Pawn compiler: 3.10.10, 0 diagnostics.
- Startup wrapper: Bash syntax passed.
- SFTP: successful; remote AMX size 445152 bytes and startup wrapper size 4592 bytes.
- Host restart and runtime log: still not evidenced.

The failed intermediate workflow runs were not ignored: #456 failed because the first diagnostic block had a broken Bash quote; #457 corrected that syntax and passed 195 tests plus SFTP. #458 then exposed an unset-variable error in the missing-library failure branch; #459 removed that reference and passed all checks. Failed history remains visible in GitHub Actions.


## Latest host-access probe — workflow #462 (2026-12-07)

Workflow: https://github.com/Faisalsal6/king-alow/actions/runs/47827631660

- CI/build, 195 regression tests, Pawn compile, and SFTP deployment completed successfully.
- SFTP readback attempted to retrieve `scriptfiles/br9lo-startup-diagnostics.log`, but the host replied that the file was not found.
- Optional read-only SSH attempt returned `exec request failed on channel 0`; this Br9lo account allows SFTP transfers but does not provide a shell session.
- Therefore no host architecture, `ldd` output, running-process state, live schema-v2 confirmation, or fresh server startup log is currently available.

**P0 remains open.** The hosting panel must start the server with Startup Command `bash ./br9lo-start.sh`. Once started, dispatch the Pawn build workflow again; its SFTP step will attempt to read the startup diagnostics file and print it into the Actions log. Do not claim the earlier crash is fixed until that evidence exists.

## Confirmed gamemode startup blocker — faction bootstrap (2026-12-07)

The Br9lo `server_log.txt` read through SFTP showed a repeatable failure after the additive `password_scheme` migration:

```text
[REPUBLIK] Kolom password_scheme ditambahkan; semua akun lama tetap legacy_sha256_v1.
[REPUBLIK] ERROR: gagal mengisi data awal factions.
```

The old startup code treated this optional organization seed as fatal, closed the shared SQLite handle, and returned failure from `OnGameModeInit`. That made every subsequent player connection fail the database-ready check, even though the account tables had opened successfully. The exact legacy table shape/error has not yet been conclusively identified.

The source fix now isolates the faction subsystem:
- faction table/seed/membership/audit initialization failures mark only `gFactionsAvailable=false`;
- the shared SQLite connection remains open;
- player authentication loads a zero/no-faction state when this optional subsystem is unavailable;
- `/factions`, `/faction`, and `/setfaction` report that the feature is temporarily disabled rather than issuing incompatible queries;
- `PRAGMA table_info(factions)` column metadata is written to the server log when the seed fails, without exposing player records.

The actual faction schema migration remains pending until the new host log reveals its existing columns. This mitigation is specifically to restore the core account/login path without deleting or rewriting legacy faction/account data. It does not certify Android/PC login until a real post-deploy session succeeds.

## Additional safe SQLite startup diagnostics

After the faction fallback was deployed, the latest host log showed that it reached the end of faction initialization and accepted client joins, but the expected final SQLite/gamemode-ready markers were absent from the captured tail. A diagnostic-only source update now adds ordered `[REPUBLIK][BOOT_STAGE]` markers after:
- money-ledger migration;
- runtime table creation;
- schema-version check;
- SQLite integrity check;
- successful timer setup and full SQLite initialization.

When faction seeding fails, the diagnostic helper also reads the table's CREATE SQL, column definitions, indexes, triggers, and existing organization rows. These are schema/configuration records, not player account or password data. No table, row, account, or balance is modified by the diagnostics.

Use the next fresh Br9lo startup log to identify the last completed stage. Do not fix the legacy `factions` table by dropping it or wiping the database.

## Stage-by-stage startup trace

The follow-up diagnostics now emit ordered boot markers immediately after the faction fallback and after each subsequent schema group, including vehicles, houses, businesses, moderation, reports, the money ledger, schema versioning, integrity, and timer setup. This distinguishes a query failure from a silent callback/runtime interruption.

The faction diagnostic also records the SQLite library version and uses `EXPLAIN INSERT OR IGNORE` against the exact seed SQL. `EXPLAIN` parses the statement without inserting rows. It therefore helps verify whether the SQL syntax is accepted while leaving live data untouched.

## Legacy SQLite single-row seed compatibility

The Br9lo SQLite runtime rejected the four-row multi-values faction seed when parsing `EXPLAIN INSERT OR IGNORE ... VALUES (...),(...)`. The live table itself had the expected three columns, one automatic unique index, no seed rows, and no trigger. To avoid relying on newer multi-row INSERT syntax, the runtime seed now inserts each default faction, business, and stock item in its own idempotent single-row `INSERT OR IGNORE` statement. Registration starter inventory also inserts each item separately within its existing account-registration transaction; failure of either item still rolls the entire account registration back.

This change is additive and preserves any existing row or ownership/balance. No live table is dropped, altered, or cleared.

## Vehicle-table query checkpoints

The live log for the single-row seed revision reached `vehicle-tax-table-ready` but had not yet shown the complete vehicle-table group. The next diagnostic revision adds before/after markers around the vehicle-damage, service-history, odometer, service-schedule, and parked-state queries. It also marks the first single-row business seed query. These markers are observational only and do not modify the database.

## SQLite seed compatibility and vehicle-table trace — 2026-12-07

The Br9lo SQLite engine reports version 3.7.0.1. The live multi-row faction seed failed; single-row `INSERT OR IGNORE` statements are now used for the default factions, businesses, and stock rows. Registration starter supplies are also inserted as separate statements within the same account transaction, so partial registration is still rolled back.

The runtime source now emits pre/post markers around the vehicle-damage, service-history, odometer, service-schedule, and vehicle-state queries. This will show the last query completed on the actual host. Existing tables and player balances are preserved; no destructive schema operation was introduced.
