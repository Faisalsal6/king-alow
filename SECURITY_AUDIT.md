# REPUBLIK ROLEPLAY — Security and runtime audit

This file records known limitations that must be resolved or explicitly accepted before a public release. A successful Pawn compile is not a security certification.

## Confirmed current limitations

### Password salt entropy
The current gamemode derives a per-account salt from `GetTickCount()`, Pawn `random()` outputs, and `playerid`, then hashes that seed with the fixed string `REPUBLIK-ACCOUNT-SALT`. These are not cryptographically secure entropy sources. The account password is processed with `SHA256_PassHash`, but this is not a modern, configurable password KDF with a tunable work factor.

**Release blocker:** replace salt generation and password storage with a reviewed cryptographic design backed by a trusted secure-random source and a password KDF available in the actual hosting environment. Do not add an unverified native/plugin dependency just to make this appear fixed. Existing account hashes require a planned versioned migration and password rehash flow.

### SQLite affected-row verification
The current account-save path treats a successful SQLite query result as sufficient, but it does not verify that the `UPDATE accounts` statement actually changed an existing account row. A deleted/missing account row could therefore allow a bank update to commit without a matching cash update.

**Release blocker:** verify the pinned SA-MP SQLite API's exact affected-row semantics and add a checked account-row invariant. Do not guess an API name or assume query success means one row was updated.

### Runtime behavior not covered by CI
The CI pipeline runs Python SQLite regression tests and compiles the Pawn gamemode. It does not execute the gamemode under a live SA-MP server. The following still require host testing:
- SQLite native behavior and transaction rollback inside SA-MP.
- Dialog registration/login flow, reconnects, and duplicate account edge cases.
- Deposit/withdraw rollback behavior under real database errors.
- Save-on-disconnect, save-on-shutdown, and abrupt process termination.
- Multiple concurrent players and repeated transactions.
- Android and PC client compatibility.
- Hosting restart, file permissions, database lock and disk-full behavior.

## Release gate

Do not describe the server as crash-free or production-ready until the blockers above are addressed and the runtime checklist is completed with actual server logs. Preserve a backup before any live database migration. Never run the offline migration tool while the SA-MP server is using the database.
