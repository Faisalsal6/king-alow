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

## Client and load tests
- [ ] Connect from SA-MP Android.
- [ ] Connect from SA-MP PC.
- [ ] Connect both clients at the same time.
- [ ] Test reconnects and repeated login dialogs.
- [ ] Gradually test multiple concurrent players and monitor CPU, memory, server log, and database errors.

## Release gate
Do not call the server production-ready until every applicable checkbox is completed and no unexpected errors or crashes occur. Record the SA-MP server build, hosting allocation port, test date, player count, and relevant log excerpts for each release.
