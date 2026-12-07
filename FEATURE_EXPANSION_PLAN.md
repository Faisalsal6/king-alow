# REPUBLIK ROLEPLAY — Feature Expansion Plan

This plan expands the existing SA-MP 0.3.7 R2 SQLite foundation into a complete Indonesian roleplay gamemode. It is an implementation backlog, not a claim that the listed systems are already implemented.

## Existing baseline (verified in repository source/docs)

- Nickname-based registration/login, SHA-256 password hash + per-account salt (security upgrade remains a release blocker).
- SQLite accounts, cash, bank, login-attempt throttle, and player needs.
- Basic cash/bank commands, autosave, disconnect/shutdown persistence.
- Basic spawn, /help, /stats, HUD for hunger/thirst/health/stamina/cash/bank.
- CI compiles Pawn and runs SQLite regression tests.

### Current implementation snapshot (source and CI verified)

- **CI PASS:** character profile fields and commands (/profile, /setage, /setgender, /setorigin).
- **CI PASS:** local roleplay chat and emote commands (/me, /do, /try, /b, /low, /shout).
- **CI PASS:** SQLite inventory and consumable use (/inventory, /useitem).
- **CI PASS:** persistent job selection; /work now starts a server-side checkpoint mission and pays only after arrival, with cooldown and disconnect/respawn cleanup. Build #366 passed SQLite regressions and Pawn compilation.
- **CI PASS:** basic vehicle ownership, purchase, spawn, and sale (/buyvehicle, /myvehicle, /sellvehicle); additive parked-position persistence (/park) restores location/interior/world and clears stale state atomically on sale. Build #366 passed.
- **CI PASS:** first single-house ownership and private interior entry/exit (/buyhouse, /myhouse, /enterhouse, /exithouse).
- **CI PASS:** proximity-checked player cash transfer (/pay), with atomic sender/receiver balance updates and an append-only audit record in the same SQLite transaction. Build #337 passed.
- **CI PASS:** bank deposit/withdraw now updates wallet, bank balance, and audit ledger in one SQLite transaction; rollback is tested.
- **CI PASS:** job checkpoint missions and persistent vehicle parking state. Build #366 passed SQLite regression tests, Pawn compilation, startup validation, and both deployment artifact uploads.
- **CI PASS (new-account salt generation):** new registrations obtain a 256-bit hex salt from SQLite `randomblob(32)` instead of a tick-count/player-ID/Pawn-PRNG-derived seed; salt-query failure fails closed. Legacy accounts and the existing SHA256 verification path remain compatible. Regression tests cover salt length/format, variation, fail-closed behavior, and legacy verification. This improves salt unpredictability but **does not upgrade the fast SHA-256 password KDF**.
- **CI PENDING (vehicle lifecycle increment):** `/vehinfo` reports model, health, engine, lock, and position with owner proximity/world checks. `/despawnvehicle` requires the owner to drive their own vehicle, saves its location first, and fails closed if persistence fails. Runtime validation remains outstanding.
- **IN PROGRESS (inventory item transfer):** `/giveitem [playerid] [itemid] [jumlah]` implements online/authenticated recipient checks, same interior/world, 3-metre proximity, bounded stacks, cooldown, and atomic SQLite debit/credit. Automated tests and compile are pending.
- **NOT YET IMPLEMENTED:** versioned slow password KDF migration (Argon2id/bcrypt/scrypt or an appropriately supported alternative); multiple house listings/keys/storage/rent; vehicle locks/fuel/health/mileage/keys/impound and advanced garage features; business system; factions; staff permission tiers and moderation; player-to-player item transfer; expanded multi-stop job routes and anti-teleport checks; live Br9lo runtime verification.

These labels distinguish code presence from automated verification. CI PASS does not imply live runtime validation.

## Product scope — target feature set

### A. Character and player experience
- Character profiles: first/last name, age, gender presentation, origin, biography, playtime, last login, and character slot.
- Character creation/selection with validation and safe migration from the existing one-account/one-character model.
- Spawn selection, last position, interior/virtual-world persistence, death/respawn, and hospital recovery.
- Player stats, skill progression, playtime rewards with anti-AFK safeguards.
- Roleplay commands: /me, /do, /try, /b, /low, /shout, /pm, /report, /help, /stats.
- Local chat range, whisper/shout range, command cooldowns, mute and block controls.

### B. Economy, inventory, and items
- Inventory with item definitions, stack limits, weight/capacity, unique item IDs where required.
- Give/drop/pickup/use/equip item flows; validate proximity, ownership, capacity, and item state.
- Consumables: food/drink restore needs; medical items; repair/fuel items only when corresponding systems exist.
- Cash wallet, bank account, ATM/bank locations, deposits/withdrawals/transfers, transaction history.
- Player-to-player cash/item transfers with distance checks, confirmation, cooldown, and atomic database transactions.
- Shops with catalog, stock, prices, purchase receipts, and server-side validation.
- Economy sinks/sources and admin-configurable limits to reduce inflation/exploits.

### C. Jobs and civilian activities
- Job center and job selection with cooldowns and job levels.
- Initial jobs: delivery driver, garbage collector, farmer, mechanic, taxi driver, trucker, fisherman.
- Missions with server-side checkpoints, route state, payout rules, anti-teleport/anti-farm checks.
- Job progress and payout audit history.
- Legal side activities and daily/weekly tasks only after core economy is stable.

### D. Vehicles and transport
- Persistent owned vehicles with model, owner, plate, color, health, fuel, mileage, position, lock state, and parking state.
- Vehicle purchase, spawn/despawn, park, lock/unlock, keys, transfer/sale, impound, insurance.
- Fuel stations and repair mechanics.
- Server-side ownership and distance checks; prevent duplicate active spawns and invalid model/state writes.
- Vehicle persistence and recovery after restart; never trust client-side vehicle state.

### E. Properties and businesses
- Houses: purchase, ownership, keys, lock, storage, interior, rent, sale, taxes/upkeep.
- Business ownership, employee roles, stock, pricing, cash register, income ledger, open/closed state.
- Property interaction points and interiors with safe ID allocation and cleanup.
- Atomic purchase/transfer and ownership audit trail.

### F. Factions and organizations
- Faction membership, ranks, permissions, invitations, roster, faction chat.
- Government/police, medical services, mechanic, civilian groups, criminal organizations as configurable roleplay groups.
- Duty state, uniform/skin, service vehicles, armory/storage, salary, dispatch.
- Arrest, jail, fines, evidence/warrants only after permission model and audit log exist.
- Rank-based server-side authorization for every privileged action.

### G. Admin, moderation, and support
- Permission tiers with least privilege; separate helper/moderator/admin/owner capabilities.
- /report queue, staff replies, spectate, goto/gethere, freeze, kick, ban/unban, mute.
- Admin action audit log with actor, target, reason, timestamp, and action metadata.
- Offline-safe punishments and expiry handling; protect staff commands from spoofed IDs.
- Server announcements, maintenance mode, player lookup, and basic operational status.
- No hidden backdoor commands; all staff actions permission-checked and logged.

### H. Roleplay world and quality of life
- Dynamic doors, labels, 3D text, checkpoints, pickups, map icons with per-entity ownership.
- ATM, bank, hospital, police station, job center, dealerships, shops, fuel stations.
- Weather/time controls, configurable safe zones, anti-spam, AFK handling.
- Tutorials, newcomer guidance, language/help text, settings and HUD toggles.
- Localization-ready message constants (Indonesian first).

### I. Security, observability, and operations
- Versioned password scheme migration with verified CSPRNG + password KDF on the actual Br9lo Linux runtime; preserve legacy account verification.
- Centralized validation for IDs, ranges, distances, ownership, permissions, cooldowns, and state transitions.
- Prepared/escaped SQL strategy supported by the pinned SA-MP SQLite API; no raw untrusted string interpolation.
- Database schema version table and additive migrations; backup/restore tool with integrity verification.
- Structured operational logs that never contain passwords, tokens, or full sensitive credentials.
- Rate limits for chat, commands, dialogs, interactions, and expensive queries.
- Runtime metrics and staged load tests; recovery behavior for database busy, disk full, failed commit, and process restart.

## Delivery order and dependency gates

| Phase | Deliverable | Prerequisites | Required tests |
|---|---|---|---|
| 0 | Stabilize foundation and security | Existing CI, current schema, host capability inventory | Compile, all SQLite regressions, legacy DB fixtures, Br9lo runtime startup |
| 1 | Character profile and spawn persistence | Schema versioning, account compatibility | Existing account login, character create/select, reconnect/restart, invalid input |
| 2 | Roleplay chat and moderation basics | Auth/session state, command dispatcher, permission model | Chat range, spam limits, command auth, mute/report audit |
| 3 | Inventory and item framework | Transaction helpers, item catalog, capacity rules | Ownership, stack, give/drop/use, rollback, duplicate/race attempts |
| 4 | Shops and complete economy | Inventory + transaction layer | Purchase atomicity, stock limits, transfer abuse, ledger reconciliation |
| 5 | Jobs and missions | Checkpoint/state manager, economy ledger | Abandon/reconnect, payout validation, cooldown, teleport abuse |
| 6 | Vehicles | Entity registry, persistent IDs, ownership model | Duplicate spawn, park/restart, transfer, destroyed/invalid state |
| 7 | Houses and businesses | Entity registry, ownership and economy transactions | Buy/sell/keys/storage/stock, restart persistence, concurrent purchase |
| 8 | Factions and emergency services | Permission framework, audit log, dispatch | Rank authorization, duty transitions, jail/arrest, staff abuse checks |
| 9 | Admin panel and live operations | Audit log, secure permissions, moderation workflow | Unauthorized command denial, offline target, expiry, audit completeness |
| 10 | Release hardening | All previous phases | Android/PC, external UDP, soak/load, backup restore, crash/restart, no fatal logs |

## Engineering rules

1. Implement one phase at a time. Do not land all systems in one giant untestable Pawn change.
2. Keep the current SQLite database and legacy account data. Schema changes must be additive or use a tested migration with a verified backup.
3. Use a single server-side source of truth for player identity, money, inventory, permissions, and entity ownership.
4. Every money/item/property/vehicle transfer must be atomic and must roll back in-memory state if persistence fails.
5. Validate authentication, permission, ownership, range, cooldown, and state before any mutation.
6. Every timer, player slot, dynamic entity, and dialog must have explicit lifecycle cleanup.
7. Every feature phase must add regression tests, pass Pawn compile, and include a manual Android + PC runtime checklist.
8. Do not add third-party plugins until host binary, architecture, version, dependencies, and load behavior are verified on Br9lo.
9. Keep backward compatibility for existing accounts and player data. Never reset the production database to make a new feature work.
10. Mark a feature complete only after source, automated tests, compile, and runtime evidence all exist.

## Latest security hardening update\n\n- New-account salt generation now uses SQLite `randomblob(32)` and validates a 64-character hexadecimal salt before hashing. Existing accounts retain their original salt/hash and can still authenticate. The registration flow aborts if salt generation fails.\n- Automated regression coverage was added in `tests/test_account_salt.py`.\n- This is an interim entropy improvement only: `SHA256_PassHash` remains a fast hash and the versioned password-KDF migration remains a release blocker until compatible KDF support is verified on Br9lo.\n\n## Immediate next implementation milestone

Start with **Phase 0 + Phase 1 design**:
- Inventory the actual Br9lo server build, available native functions, and plugin-free capabilities.
- Introduce a schema-versioning strategy and legacy database fixtures.
- Design character profile fields as an additive table keyed to the existing account name.
- Keep one character slot initially so the existing account model remains compatible; add multi-character only after the single-character migration is proven.
- Implement profile creation/selection and last-known spawn persistence only after tests can exercise the migration and rollback.

## Completion reporting

Use these states for each feature:
- **PLANNED** — specified, no implementation.
- **IN PROGRESS** — code exists, incomplete tests.
- **CI PASS** — automated tests and compile pass.
- **RUNTIME PASS** — tested on Br9lo with recorded logs and client evidence.
- **RELEASED** — all dependency gates and release checks pass.

A successful compile alone never means a feature is runtime-ready or crash-free.


## Implemented follow-up — personal vehicle access control

- Added `/lockvehicle` and `/unlockvehicle` for the owner's currently spawned personal vehicle.
- The command rejects unauthenticated players, missing/invalid owned vehicle handles, players outside the vehicle's virtual world, and players farther than 5 metres when on foot.
- SA-MP vehicle door parameters are per-player, so the server applies the selected state to every connected client rather than only the owner.
- Vehicle lock state is intentionally session/world state: a vehicle destroyed on disconnect is recreated unlocked on the next spawn. Persistent lock preferences are not claimed.
- Automated regression coverage checks ownership binding, range/world guards, all-client application, command registration, and help text.


## Implemented follow-up — personal vehicle engine controls

- Added `/engine` to toggle the engine of the player's own spawned vehicle.
- The command requires an authenticated owner and the player must be the driver of that exact owned vehicle; passengers, on-foot players, and other vehicles are rejected.
- Existing lights, alarm, door, bonnet, boot, and objective parameters are read and preserved when toggling the engine.
- Engine state is a live vehicle state and is not represented as persistent across vehicle destruction/restart.
- Automated source regression tests cover command registration and owner/driver authorization.


## Implemented follow-up — player support reports and RCON moderation

- Added additive `player_reports` table and indexed open-report lookup; no existing account, balance, inventory, or vehicle row is rewritten.
- Players can submit a 3–120 character report with `/report [pesan]`; server-side cooldown is 60 seconds per connected session.
- Text is escaped for SQLite single-quoted literals; control characters and SA-MP tilde color injection are rejected.
- Only authenticated players who are also RCON admins can use `/reports` and `/reportclose [ID]`.
- Admin list shows at most the five newest open reports; closing records the admin account name and retains report history.
- Automated tests cover schema constraints/index, persistence, escaping and command permission gates.
- This is a support/report queue, not a complete admin rank, ban, mute, or staff audit framework.


## Implemented follow-up — player-owned businesses (CI pending)
- Added three seeded business locations with fixed IDs, prices, and world coordinates.
- Added `/business`, `/buybiz [ID]`, `/bizdeposit [jumlah]`, and `/bizwithdraw [jumlah]`.
- Purchase requires authenticated account, proximity within 5 metres, main interior/world, available ownership, and one-business-per-account rule.
- Purchase and cash movement use SQLite `BEGIN IMMEDIATE` / `COMMIT` / `ROLLBACK` with a separate append-only business transaction ledger.
- Schema changes are additive; `INSERT OR IGNORE` does not overwrite existing owner or balance fields.
- Customer sales, stock, employee payroll, business upgrades, and business resale remain future work.


## Implemented follow-up — business shops and sales (CI pending)
- Added persistent per-business item stock for bread, water, and medkits.
- Added `/shop [ID]` and `/buyitem [item ID] [quantity]` with location/interior/world checks.
- Atomic purchase updates player cash, inventory, store stock, business revenue, and sales ledger.
- Existing inventory stack cap and business cash ceiling are enforced; stock seed is idempotent and does not replenish sold stock on restart.
- Next: job levels and payout progression, then factions/permissions, moderation, vehicle fuel/damage/tax, password KDF migration, and load/stability tests.


## Implemented in the job progression stage
- Additive `player_job_progress` table, independent of existing job assignments/cooldowns.
- 25 XP per completed mission, levels 1–20, increasing XP threshold (100 × current level).
- 2% wage bonus per level above level 1.
- XP, level, completion count, lifetime earnings, wage and audit record are updated inside the existing payout transaction.
- `/job` displays progress. Existing accounts receive a default progress row on job load.


## Implemented in the faction foundation stage
- Persistent faction catalog, membership, ranks (1–10), and append-only change audit.
- Four seeded organizations (law enforcement, medical, government, mechanics).
- `/factions`, `/faction`, and RCON-only `/setfaction` commands.
- Membership is loaded on authentication; existing accounts remain faction-free until assigned.
