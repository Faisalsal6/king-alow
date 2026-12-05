-- Skema referensi REPUBLIK ROLEPLAY.
-- Gamemode membuat tabel dan data awal ini secara otomatis saat OnGameModeInit.
-- File ini untuk dokumentasi/inspeksi; jangan jalankan pada database produksi tanpa backup.

CREATE TABLE IF NOT EXISTS accounts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE,
    password TEXT NOT NULL,
    cash INTEGER NOT NULL DEFAULT 500,
    bank INTEGER NOT NULL DEFAULT 5000,
    level INTEGER NOT NULL DEFAULT 1,
    job INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS rp_profiles (
    name TEXT PRIMARY KEY,
    faction INTEGER NOT NULL DEFAULT 0,
    jail INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS rp_faction_apps (
    name TEXT PRIMARY KEY,
    faction INTEGER NOT NULL,
    status INTEGER NOT NULL DEFAULT 0,
    submitted_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS rp_business_income (
    name TEXT PRIMARY KEY,
    last_collect INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS rp_needs (
    name TEXT PRIMARY KEY,
    hunger INTEGER NOT NULL DEFAULT 100,
    thirst INTEGER NOT NULL DEFAULT 100,
    stamina INTEGER NOT NULL DEFAULT 100
);

CREATE TABLE IF NOT EXISTS rp_inventory (
    owner TEXT NOT NULL,
    item_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY(owner, item_id)
);

CREATE TABLE IF NOT EXISTS rp_driving_licenses (
    owner TEXT PRIMARY KEY,
    status INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS rp_vehicle_trunk (
    owner TEXT NOT NULL,
    item_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY(owner, item_id)
);

CREATE TABLE IF NOT EXISTS rp_characters (
    account TEXT PRIMARY KEY,
    fullname TEXT NOT NULL,
    age INTEGER NOT NULL,
    gender INTEGER NOT NULL,
    skin INTEGER NOT NULL DEFAULT 60
);

CREATE TABLE IF NOT EXISTS rp_spawn_state (
    account TEXT PRIMARY KEY,
    x REAL NOT NULL,
    y REAL NOT NULL,
    z REAL NOT NULL,
    a REAL NOT NULL,
    interior INTEGER NOT NULL DEFAULT 0,
    world INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS houses (
    id INTEGER PRIMARY KEY,
    price INTEGER NOT NULL,
    owner TEXT NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS businesses (
    id INTEGER PRIMARY KEY,
    price INTEGER NOT NULL,
    owner TEXT NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS rp_assets (
    name TEXT PRIMARY KEY,
    house_id INTEGER NOT NULL DEFAULT 0,
    business_id INTEGER NOT NULL DEFAULT 0,
    vehicle_model INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS rp_owned_vehicles (
    owner TEXT PRIMARY KEY,
    model INTEGER NOT NULL,
    x REAL NOT NULL,
    y REAL NOT NULL,
    z REAL NOT NULL,
    angle REAL NOT NULL,
    color1 INTEGER NOT NULL DEFAULT 1,
    color2 INTEGER NOT NULL DEFAULT 1,
    fuel REAL NOT NULL DEFAULT 100,
    health REAL NOT NULL DEFAULT 1000,
    locked INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS rp_service_history (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    owner TEXT NOT NULL,
    mechanic TEXT NOT NULL,
    model INTEGER NOT NULL,
    cost INTEGER NOT NULL,
    health_before INTEGER NOT NULL,
    serviced_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS rp_house_locks (
    house_id INTEGER PRIMARY KEY,
    locked INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS rp_house_keys (
    house_id INTEGER NOT NULL,
    owner TEXT NOT NULL,
    guest TEXT NOT NULL,
    granted_at TEXT NOT NULL,
    PRIMARY KEY(house_id, guest)
);

CREATE TABLE IF NOT EXISTS admin_levels (
    name TEXT PRIMARY KEY,
    level INTEGER NOT NULL DEFAULT 0,
    granted_by TEXT NOT NULL DEFAULT 'RCON'
);

CREATE TABLE IF NOT EXISTS server_audit (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    event_time TEXT NOT NULL,
    actor TEXT NOT NULL,
    target TEXT NOT NULL,
    action TEXT NOT NULL,
    details TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS server_settings (
    id INTEGER PRIMARY KEY,
    world_time INTEGER NOT NULL DEFAULT 12,
    weather INTEGER NOT NULL DEFAULT 10
);

CREATE TABLE IF NOT EXISTS rp_emergency_calls (
    ticket INTEGER PRIMARY KEY AUTOINCREMENT,
    caller TEXT NOT NULL,
    call_type INTEGER NOT NULL,
    description TEXT NOT NULL,
    x REAL NOT NULL,
    y REAL NOT NULL,
    z REAL NOT NULL,
    status INTEGER NOT NULL DEFAULT 1,
    responder TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    closed_at TEXT NOT NULL DEFAULT ''
);

-- Data katalog awal. INSERT OR IGNORE menjaga data kepemilikan yang sudah ada.
INSERT OR IGNORE INTO server_settings (id, world_time, weather) VALUES (1, 12, 10);
INSERT OR IGNORE INTO houses (id, price, owner)
VALUES (1, 25000, ''), (2, 40000, ''), (3, 65000, '');
INSERT OR IGNORE INTO rp_house_locks (house_id, locked)
VALUES (1, 0), (2, 0), (3, 0);
INSERT OR IGNORE INTO businesses (id, price, owner)
VALUES (1, 75000, ''), (2, 120000, '');
