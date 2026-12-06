-- REPUBLIK ROLEPLAY clean rebuild - initial SQLite schema
-- The gamemode creates this table automatically in scriptfiles/republik.db.
-- Keep this reference in sync with gamemodes/republik.pwn.

CREATE TABLE IF NOT EXISTS accounts (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    salt TEXT NOT NULL,
    passhash TEXT NOT NULL,
    cash INTEGER NOT NULL DEFAULT 500 CHECK(cash >= 0 AND cash <= 2000000000),
    created_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS bank_accounts (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    balance INTEGER NOT NULL DEFAULT 0 CHECK(balance >= 0 AND balance <= 2000000000)
);
