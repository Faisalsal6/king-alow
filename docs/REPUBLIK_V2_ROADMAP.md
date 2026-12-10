# REPUBLIK ROLEPLAY V2 — Rebuild Plan

Target server: `45.154.98.154:7803`

## Migration safety

- The V2 source is `gamemodes/republik_v2.pwn`.
- The build entry on this isolated branch points to V2.
- V2 opens the existing `scriptfiles/republic.db`.
- The existing `accounts`, `rp_characters`, and `rp_spawn_state` tables are reused.
- No table is dropped and no account rows are deleted.
- The V2 source is not deployed to the public server by this branch. Production remains on the current main branch until compile, regression, compatibility, and in-game tests pass.

## Foundation delivered in this branch

1. Nickname validation and account lookup.
2. Registration and password verification using the SA-MP SHA-256 password native.
3. Login dialog retry scheduling and authenticated-state gating.
4. Character creation (name, age, gender, skin).
5. Existing character-table compatibility.
6. Spawn choice and spawn-state persistence.
7. Basic `/help`, `/stats`, `/spawn`, and `/logout` commands.
8. Persistent cash/bank balances with validated `/cash`, `/bank`, `/deposit`, and `/withdraw` transactions.
9. Last-position restore with coordinate/interior/world bounds validation and safe SQLite result cleanup.

## Build and verification gates

- Run all repository Python regression tests.
- Compile with the pinned sampctl/Pawn toolchain in GitHub Actions.
- Inspect compiler warnings and errors; source-level tests alone are not runtime proof.
- Test new account, existing account, wrong password, reconnect, character creation, spawn, death, disconnect, and server restart on a staging server.
- Verify the database file is backed up before any production rollout.

## Next implementation phases

- Phase 2: character persistence and last-location spawn are implemented; cash/bank economy is implemented. Inventory remains pending.
- Phase 3: jobs, vehicles, dealerships, fuel, licenses and garages.
- Phase 4: factions, duty, police/EMS/mechanic workflows and dispatch.
- Phase 5: properties, businesses, housing and ownership.
- Phase 6: admin/owner security, audit logs, anti-abuse controls and performance.
- Phase 7: modern HUD/textdraws, mobile layout, dialogs, GPS and onboarding polish.

The server address is a target identity only; a successful GitHub build does not prove the game server is online or that this branch is active there.
