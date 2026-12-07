> **Unified release flow:** Follow [`RELEASE_RUNBOOK.md`](RELEASE_RUNBOOK.md) for the ordered six-gate process covering account security, Pawn audit, startup, Br9lo deployment, runtime QA, and final release decision. This checklist is the detailed test inventory; it does not override the release gates.

# REPUBLIK ROLEPLAY — Runtime QA Checklist

A successful Pawn build is necessary but does not prove that a SA-MP server is crash-free. Complete these tests on a private Br9lo instance before public launch.

## Startup and database
- [ ] Upload the exact `republik.amx` artifact from the latest successful Actions run.
- [ ] Confirm `server.cfg` uses the port assigned by the hosting panel.
- [ ] Confirm `scriptfiles/` exists and is writable by the server process.
- [ ] Start with a fresh database and confirm the log reports SQLite ready and gamemode loaded.
- [ ] Confirm `scriptfiles/republik.db` is created.
- [ ] Stop and start the server again; confirm the database integrity check passes.

## Account flow
- [ ] Register a new account with a password of at least 6 characters.
- [ ] Disconnect and reconnect; confirm the account asks for login.
- [ ] Login with the correct password; confirm the player spawns.
- [ ] Enter an incorrect password five times; confirm the connection is closed.
- [ ] Try a nickname containing punctuation; confirm it is rejected safely.
- [ ] Confirm a player cannot use commands before authentication.

## Bank and economy
- [ ] Confirm a newly registered account starts with $500 cash and $0 bank.
- [ ] Check `/balance` and `/stats` show the correct balances.
- [ ] Deposit a valid amount and confirm cash decreases while bank increases.
- [ ] Withdraw a valid amount and confirm bank decreases while cash increases.
- [ ] Try zero, negative, alphabetic, malformed, over-balance, and excessively large amounts; confirm no balance changes.
- [ ] Disconnect and reconnect; confirm both cash and bank balances persist.
- [ ] Restart the server and confirm both balances persist.
- [ ] Run repeated deposit/withdraw cycles and confirm cash + bank always equal the expected total after reconnect and restart.
- [ ] On a disposable test copy only, simulate a failed SQLite write/commit and confirm rollback leaves both balances unchanged; never test failure injection on production data.

## Persistence and lifecycle
- [ ] Stay connected longer than five minutes; confirm autosave messages/errors in logs as applicable.
- [ ] Disconnect normally and reconnect; confirm the account still works.
- [ ] Restart the gamemode/server normally while players are online; confirm their saved account data remains.
- [ ] Back up `scriptfiles/republik.db` before updating the AMX.
- [ ] Verify that an intentionally damaged test database is rejected by the startup integrity check; never perform this test on production data.

## HUD and player status
- [ ] Confirm the HUD appears once after successful login and spawn.
- [ ] Confirm reconnect and respawn do not create duplicate PlayerTextDraws.
- [ ] Confirm cash and bank text refresh immediately after deposit/withdraw and after any cash-changing gameplay action.
- [ ] Confirm the health bar follows damage, healing, death, and respawn.
- [ ] Confirm hunger decreases by one point per 60 seconds and thirst by one point per 45 seconds while spawned.
- [ ] Confirm stamina decreases while sprinting and regenerates when sprint is released.
- [ ] Confirm stamina does not decrease or regenerate while dead, spectating, or inside a vehicle.
- [ ] Confirm bar widths stay between 0% and 100% at minimum and maximum values.
- [ ] Confirm HUD elements are destroyed on disconnect and do not remain after reconnect.
- [ ] Test HUD visibility and placement on Android and PC at different resolutions/aspect ratios.
- [ ] Monitor server responsiveness and packet/update behavior with multiple players; ensure no visible flicker or delayed bar updates.
- [ ] Reconnect and confirm hunger, thirst, and stamina load their previously saved values.
- [ ] Restart the server and confirm all three needs persist.
- [ ] Confirm a legacy account without a `player_needs` row receives 100/100/100 once, then persists normally.
- [ ] On a disposable database copy, simulate a failed needs update and confirm the whole cash/bank/needs save transaction rolls back.

## Client and load tests
- [x] Connect from SA-MP Android. (Confirmed tested by server owner.)
- [x] Connect from SA-MP PC. (Confirmed tested by server owner.)
- [x] Connect Android and PC clients at the same time. (Confirmed tested by server owner.)
- [ ] Test reconnects and repeated login dialogs.
- [ ] Gradually test multiple concurrent players and monitor CPU, memory, server log, and database errors.

## Release gate
Do not call the server production-ready until every applicable checkbox is completed and no unexpected errors or crashes occur. Record the SA-MP server build, hosting allocation port, test date, player count, and relevant log excerpts for each release.


## Public-network and account-abuse checks
- [ ] Confirm Br9lo explicitly allocates UDP port 7803 to this server instance.
- [ ] Confirm the uploaded `server.cfg` uses `port 7803` and the running process actually listens on that UDP port.
- [ ] Connect from a network outside the hosting provider (not only localhost/panel console) using `45.154.98.154:7803`.
- [ ] Confirm the public IP/port is reachable from both Android and PC clients.
- [ ] Confirm the RCON password is unique, strong, never committed to Git, and changed immediately if it was ever exposed.
- [ ] Confirm the server process has only the permissions it needs and `scriptfiles/republik.db` is not publicly downloadable.
- [ ] Test repeated wrong-password attempts across disconnect/reconnect cycles. The SQLite throttle is keyed by account name + client IP and should persist across reconnects; verify five failures within the five-minute window trigger a 60-second cooldown, and verify a successful login clears the record.
- [ ] Before unrestricted public launch, verify the implemented reconnect-resistant login cooldown on Br9lo, including shared-NAT behavior, expiry after 60 seconds, successful-login reset, and database-error fail-closed behavior. Assess account-lockout denial-of-service risk before increasing the cooldown.
- [ ] Test a full restart with multiple players online and confirm the host restarts cleanly without database corruption.
- [ ] Monitor server logs, CPU, memory, disk space, and SQLite errors during a staged player-load test.


## Operator-confirmed live tests (2026-12-07)
- [x] Direct server testing on Br9lo — confirmed tested by the server owner.
- [x] Simultaneous SA-MP Android + PC client testing — confirmed tested by the server owner.

Evidence note: These two statuses are recorded from the server owner's confirmation in the project conversation. No Br9lo console log, external probe result, test duration, player count, or crash/stability report was attached to this repository update. Keep the remaining runtime, persistence, abuse, and load-test items open until their results are recorded. Do not infer that every Br9lo network/security checklist item has passed from the general live-test confirmation alone.


## Automated build evidence (2026-12-07 — latest recorded CI)

- [x] GitHub Actions run #294 completed successfully for the repository branch build.
- [x] Python regression suite: 45 tests passed, 0 failed.
- [x] Pawn compiler: 0 compiler diagnostics.
- [x] Bash startup-script syntax check passed.
- [x] Compiled artifact `republik-roleplay-amx` uploaded successfully (artifact ID `16031894256`).
- [x] Server package artifact uploaded successfully (artifact ID `16032567152`).
- [ ] Upload and verify this exact AMX artifact on Br9lo; a successful CI build does not prove it is installed on the live server.
- [ ] Live runtime stability, crash resistance, Br9lo resource/load behavior, database persistence, and external UDP reachability remain open; CI does not run a live SA-MP server.
- [ ] Password salt entropy and password KDF release blocker remains open pending a compatible, reviewed cryptographic implementation and account migration plan.

Evidence: https://github.com/Faisalsal6/king-alow/actions/runs/47757927504

Note: The prior run #234 is historical and is superseded by run #294 above.


## Latest automated build evidence (2026-12-07 — run #296)

This section supersedes the older automated-build evidence above for the latest source revision.

- [x] GitHub Actions run #296 completed successfully on branch `rebuild-from-zero`.
- [x] Br9lo startup Bash syntax validation passed.
- [x] SQLite regression-test step passed.
- [x] Pawn gamemode compilation completed successfully.
- [x] Compiled AMX artifact uploaded: `republik-roleplay-amx` (artifact ID `16037647952`).
- [x] Br9lo deployment package uploaded: `republik-roleplay-br9lo-package` (artifact ID `16037442361`).
- [ ] Install the exact run #296 package/AMX on the Br9lo instance and verify the deployed file hashes/contents.
- [ ] Set the Br9lo Startup Command to `bash ./br9lo-start.sh`; the old panel command previously injected legacy plugin and `sv_port` settings.
- [ ] Confirm the allocated UDP port matches `SERVER_PORT` (default 7803) and verify external Android/PC connectivity.
- [ ] Record a clean gamemode-loaded startup log, SQLite integrity/persistence checks, and staged crash/load/stability tests.

Evidence: https://github.com/Faisalsal6/king-alow/actions/runs/47769213460

Important: CI success proves the source passed the listed automated build steps and that artifacts were produced. It does not prove those artifacts have been copied to Br9lo, that the panel startup command has changed, or that the live server is online or stable. Br9lo deployment and live runtime verification remain pending.


## Startup wrapper regression hardening — 2026-12-07

Latest code/test commit: \`0b84aa9d18884ef9043787e8fd911cda8f0a2a7f\`

Changes:
- Corrected startup wrapper log and config-append newline formatting so console messages and appended directives use real line breaks.
- Tightened directive matching so a key such as \`port\` only matches the actual \`port\` directive, not unrelated keys beginning with the same text.
- Added executable behavioral tests using a temporary server root and a fake \`samp03svr\`; no production server or database is touched by these tests.
- Tests verify legacy \`plugins\`, \`filterscripts\`, and \`sv_port\` cleanup; port and player-count normalization; preservation of similarly named directives; first-backup preservation; server execution only after validation; and rejection of an invalid port before backup/launch.

Latest automated evidence:
- [x] GitHub Actions run #300 completed successfully (run ID \`47769898017\`).
- [x] All 47 Python regression tests passed, including both new startup-wrapper behavior tests.
- [x] Bash startup syntax validation passed.
- [x] Pawn gamemode compiled successfully and both AMX and Br9lo package artifacts uploaded.
- [x] Artifact \`republik-roleplay-amx\`: ID \`16037542846\`.
- [x] Artifact \`republik-roleplay-br9lo-package\`: ID \`16037838128\`.
- [ ] Install these exact artifacts on Br9lo and confirm the panel Startup Command is \`bash ./br9lo-start.sh\`.
- [ ] Obtain fresh host logs showing SQLite ready and gamemode loaded, then verify external UDP connectivity and runtime stability.

Evidence: https://github.com/Faisalsal6/king-alow/actions/runs/47769898017

Intermediate note: run #299 failed because the first version of the new test fixture encoded literal backslash-n sequences in the test configuration. The fixture was corrected in the next commit; run #300 executed both startup tests successfully and is the current passing result.

This passing CI is source/build/test evidence only. It is not a live Br9lo deployment or a crash-free certification.

## Follow-up verification and source audit (2026-12-07 — run #301)

Latest observed CI for the unchanged `rebuild-from-zero` source revision:
- [x] GitHub Actions run #301 completed successfully (run ID `47770030989`).
- [x] All 47 Python regression tests passed, including startup-wrapper behavior tests.
- [x] Startup Bash syntax check passed.
- [x] Pawn compiler 3.10.10 completed with zero compiler diagnostics.
- [x] AMX artifact uploaded: `republik-roleplay-amx` (artifact ID `16036459274`; ZIP SHA-256 `5065b8c625c20d1707bc9b572932e51f08938bbd78e72b2bf48184836728bed3`).
- [x] Br9lo package uploaded: `republik-roleplay-br9lo-package` (artifact ID `16037631844`; ZIP SHA-256 `7a6a4408e9c4c229b5ab11669cc547977c4d84039db4b38def4e0ae6a0769406`).
- [ ] These artifacts still need to be installed and verified on the Br9lo host.

Additional source-level review covered the gamemode connect/login/register lifecycle, account-name validation before SQL interpolation, SQLite startup integrity check, timer setup/cleanup, account/bank/needs transaction rollback, money parsing bounds, HUD creation/destruction guards, and startup wrapper preflight. No new reproducible source defect was confirmed in this review, so no speculative gameplay or database code was changed.

Known release blockers/limits remain:
- Registration uses SQLite randomblob(32) in source, but its entropy behavior on Br9lo is not live-verified. Login still uses the fast legacy SHA256_PassHash, which is not a modern password KDF. Schema v2 now adds password_scheme=legacy_sha256_v1 without rewriting old hashes; bcrypt/KDF integration and safe rehash remain release blockers.
- The CI suite uses Python SQLite and static/source checks plus Pawn compilation; it does not execute the gamemode inside the live SA-MP process.
- Br9lo file deployment, Startup Command configuration, live SQLite behavior, external UDP reachability, Android/PC reconnects, and staged load/crash testing remain unverified.

Evidence: https://github.com/Faisalsal6/king-alow/actions/runs/47770030989

Security note: any hosting API key pasted into a chat or public repository should be revoked/rotated. Keep the replacement only in the hosting provider's secure secret store; never commit or paste it into source files or logs.


## Documentation verification build — 2026-12-07 (run #302)

- [x] GitHub Actions run #302 completed successfully for commit `2747bc9fadc5f962d148617a4097543f9734a87a`.
- [x] Br9lo startup Bash syntax validation passed.
- [x] SQLite regression-test workflow step passed.
- [x] Pawn gamemode compilation passed.
- [x] AMX and Br9lo deployment package artifacts uploaded successfully.
- [x] AMX artifact ID: `16036894292`; SHA-256: `115b7abf20a5268a730d9532af732bd094ef60a20240d586c683dd2718bb1032`.
- [x] Br9lo package artifact ID: `16036979480`; SHA-256: `9cf4c65a593b869b0b206d226f657d7343f7476a5cdc7741b5d342d28f25d9b7`.
- [ ] Install and verify these exact artifacts on Br9lo; CI completion is not proof of host deployment or live startup.
- [ ] Obtain fresh Br9lo logs, confirm gamemode/SQLite startup, and complete external UDP, persistence, reconnect, and staged load tests.

Evidence: https://github.com/Faisalsal6/king-alow/actions/runs/47770836496

Branch safety note: `main` and `rebuild-from-zero` have diverged. Do not merge automatically; review the separate Br9lo API-check workflow and other main-branch changes for compatibility before integrating them into the clean rebuild.

## Latest automated build evidence — run #303 (2026-12-07)

- [x] GitHub Actions run #303 completed successfully on commit `3c9c7dead10a749bb8baa1f53747c2b4018ac608`.
- [x] All 47 Python regression tests passed.
- [x] Br9lo startup Bash syntax and behavioral wrapper tests passed.
- [x] Pawn compiler 3.10.10 completed with zero compiler diagnostics.
- [x] Compiled AMX artifact uploaded: `republik-roleplay-amx` (artifact ID `16037534257`; ZIP SHA-256 `fd59ac87474f9ba4d8f8de08019ce549fa7d9a6794e18d8a0ea036343089f42a`).
- [x] Br9lo deployment package uploaded: `republik-roleplay-br9lo-package` (artifact ID `16037939659`; ZIP SHA-256 `1d85e2a5a7af4082b98c58a73226e726273aae4e28e4da2b1b4188efd47dfbd8`).
- [ ] Install the exact run #303 package on Br9lo, verify deployed file hashes, and confirm the panel Startup Command is `bash ./br9lo-start.sh`.
- [ ] Obtain fresh Br9lo logs showing SQLite ready and gamemode loaded; verify external UDP reachability, persistence, reconnect behavior, and staged load/crash stability.
- [ ] Password salt entropy and password KDF remain a security release blocker. Do not migrate or replace existing hashes without a compatible reviewed KDF and a versioned migration plan.

Evidence: https://github.com/Faisalsal6/king-alow/actions/runs/47771151361

This is automated source/build evidence only. It does not confirm deployment to Br9lo or prove live crash-free operation. The older run #302 record above is historical and superseded by this run #303 record.


## Latest automated build evidence — run #305 (2026-12-07)

This run validates the documentation-only QA checklist correction in commit `c1f660e6a90634f7559b4235edca7c872bead861`.

- [x] GitHub Actions run #305 completed successfully: https://github.com/Faisalsal6/king-alow/actions/runs/47774789020
- [x] 32-bit compiler runtime setup passed.
- [x] Pinned sampctl installation and dependency resolution passed.
- [x] Br9lo startup Bash syntax validation passed.
- [x] SQLite regression-test workflow step passed.
- [x] Pawn gamemode compilation passed.
- [x] AMX artifact uploaded: `republik-roleplay-amx` (artifact ID `16040345102`; SHA-256 `d0f32b6d51afd3259a075be38f39215039da463af7321fcb052927cc13b92896`).
- [x] Br9lo deployment package uploaded: `republik-roleplay-br9lo-package` (artifact ID `16038923591`; SHA-256 `9f5624f7395b1204c71010fc2723842da0eba50d7293c468432ed0d7be7eb678`).
- [ ] Download, install, and verify these exact artifacts on Br9lo; the artifact upload does not deploy them to the host.
- [ ] Confirm Br9lo Startup Command is `bash ./br9lo-start.sh`, allocated UDP port matches the runtime port, and a fresh log reports SQLite ready and gamemode loaded.
- [ ] Complete live account, reconnect, persistence, database-failure, Android/PC, external UDP, and staged load/crash tests.
- [ ] Resolve the password salt entropy/password KDF release blocker using a reviewed compatible cryptographic implementation and versioned account migration. Do not silently invalidate existing accounts.

Evidence is limited to the steps reported by GitHub Actions. It is not a live-host runtime or crash-free certification. The #305 code change only corrected QA documentation; it did not modify Pawn gameplay or server binaries.

## Latest password schema v2 verification — run #454 (2026-12-07)

- [x] Added accounts.password_scheme with default legacy_sha256_v1 to new schema.
- [x] Added idempotent startup migration for existing databases using PRAGMA table_info(accounts).
- [x] Preserved existing account salt, passhash, cash and player data in the migration fixture.
- [x] Increased SQLite PRAGMA user_version to 2 and reject unknown future versions.
- [x] Regression suite: 194 tests passed.
- [x] Pawn compiler 3.10.10: 0 compiler diagnostics.
- [x] SFTP upload of AMX and startup wrapper completed successfully.
- [ ] Restart Br9lo and confirm fresh server log shows schema v2 / SQLite ready; verify live DB has password_scheme.
- [ ] Confirm Br9lo panel Startup Command invokes bash ./br9lo-start.sh.
- [ ] Integrate and stage-test bcrypt, then implement transactional rehash for legacy accounts. Do not enable the plugin until its Linux x86 ABI is confirmed on the host.
- [ ] Complete external UDP, reconnect, persistence and staged load/crash tests.

Evidence: https://github.com/Faisalsal6/king-alow/actions/runs/47824511128

The SFTP job proves file transfer, not a server restart or a successful live database migration. All existing players remain on legacy_sha256_v1; authentication still uses the legacy verifier.

## Startup crash diagnostics — wrapper preflight (next deployment)

- [x] Record host kernel architecture and executable format before launching SA-MP.
- [x] Record `ldd samp03svr` output to `scriptfiles/br9lo-startup-diagnostics.log`.
- [x] Stop before server execution if a required shared library is reported as missing.
- [x] Add a behavioral regression test for missing-library detection and logging.
- [ ] Deploy this wrapper revision and start the server from the Br9lo panel.
- [ ] Inspect the resulting diagnostic log and full server log; identify and fix the actual exit cause.
- [ ] Confirm the new schema v2 startup messages and the live database column after restart.

A successful CI/SFTP run is not a runtime test. The diagnostic log only becomes available after the hosting startup command executes this wrapper.


## Current priority board — verified against latest repository state (workflow #459)

| Priority | Pekerjaan | Status | Evidence / next gate |
|---|---|---|---|
| P0 | Restart and verifikasi database Br9lo | Menunggu tindakan panel | AMX schema v2 sudah dikirim; migration only runs after gamemode start. Need fresh startup log and verify accounts.password_scheme in live DB |
| P0 | Diagnosis penyebab server crash | Diagnostik deployed; root cause open | Wrapper records architecture/file/ldd to scriptfiles/br9lo-startup-diagnostics.log; start once and inspect it plus full server_log.txt |
| P1 | Integrasi bcrypt | Belum diaktifkan | Candidate binary/ABI must be verified against actual samp03svr and staged before enabling plugin |
| P1 | Migrasi hash lama setelah login berhasil | Fondasi schema v2 selesai; rehash belum | Existing accounts stay legacy_sha256_v1; login still uses SHA256_PassHash |
| P1 | Pengujian login dan registrasi langsung | Belum diuji live | Requires Br9lo process online and a disposable test account |
| P1 | Pengujian koneksi UDP publik | Belum diuji | Requires process online and allocated UDP port confirmed; external network test |
| P2 | Pengujian beban dan crash | Belum diuji | Stage after login, persistence, reconnect and UDP checks pass |

### Latest evidence — workflow #459 (2026-12-07)

- [x] 195 Python regression tests passed.
- [x] Startup-wrapper Bash syntax passed.
- [x] Pawn compiler 3.10.10 completed with 0 diagnostics.
- [x] AMX and startup package uploaded as artifacts.
- [x] SFTP completed and remote file sizes were confirmed.
- [ ] Restart through Br9lo panel and inspect the newly generated startup diagnostics/server log.
- [ ] Verify live DB schema v2 and account table contents without changing old hashes.
- [ ] Keep bcrypt inactive until host ABI/load and staging tests pass.

Evidence: https://github.com/Faisalsal6/king-alow/actions/runs/47826575055


## Host access result — workflow #462

- [x] SFTP deployment completed successfully.
- [x] Optional SSH read-only probe ran.
- [x] Confirmed SSH shell is restricted: `exec request failed on channel 0`.
- [ ] SFTP could not find `scriptfiles/br9lo-startup-diagnostics.log`; server startup wrapper has not produced a readable diagnostic file yet.
- [ ] Start from Br9lo panel with Startup Command `bash ./br9lo-start.sh`.
- [ ] Re-run the workflow to collect diagnostics and verify database schema v2 from startup log evidence.
- [ ] Diagnose and fix the original exit-code-1 failure using the actual host output.

Evidence: https://github.com/Faisalsal6/king-alow/actions/runs/47827631660

The green workflow indicates build and SFTP only. It does not indicate the game process is online.
