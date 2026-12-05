-- Skema referensi; gamemode juga membuat tabel ini otomatis saat startup.
CREATE TABLE IF NOT EXISTS accounts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE,
    password TEXT NOT NULL,
    cash INTEGER NOT NULL DEFAULT 500,
    bank INTEGER NOT NULL DEFAULT 5000,
    level INTEGER NOT NULL DEFAULT 1,
    job INTEGER NOT NULL DEFAULT 0
);
