-- REPUBLIK ROLEPLAY clean rebuild - initial SQLite schema
-- The gamemode creates this table automatically in scriptfiles/republik.db.
-- Keep this reference in sync with gamemodes/republik.pwn.

CREATE TABLE IF NOT EXISTS accounts (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    salt TEXT NOT NULL,
    passhash TEXT NOT NULL,
    password_scheme TEXT NOT NULL DEFAULT 'legacy_sha256_v1',
    cash INTEGER NOT NULL DEFAULT 500 CHECK(cash >= 0 AND cash <= 2000000000),
    created_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS bank_accounts (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    balance INTEGER NOT NULL DEFAULT 0 CHECK(balance >= 0 AND balance <= 2000000000)
);

CREATE TABLE IF NOT EXISTS player_needs (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    hunger INTEGER NOT NULL DEFAULT 100 CHECK(hunger >= 0 AND hunger <= 100),
    thirst INTEGER NOT NULL DEFAULT 100 CHECK(thirst >= 0 AND thirst <= 100),
    stamina INTEGER NOT NULL DEFAULT 100 CHECK(stamina >= 0 AND stamina <= 100)
);

CREATE TABLE IF NOT EXISTS player_spawn (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    x REAL NOT NULL,
    y REAL NOT NULL,
    z REAL NOT NULL,
    angle REAL NOT NULL,
    interior INTEGER NOT NULL DEFAULT 0,
    world INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS character_profiles (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    age INTEGER NOT NULL DEFAULT 18 CHECK(age >= 18 AND age <= 80),
    gender INTEGER NOT NULL DEFAULT 0 CHECK(gender >= 0 AND gender <= 2),
    origin INTEGER NOT NULL DEFAULT 0 CHECK(origin >= 0 AND origin <= 5)
);

CREATE TABLE IF NOT EXISTS player_inventory (
    name TEXT NOT NULL COLLATE NOCASE,
    item_id INTEGER NOT NULL CHECK(item_id >= 1 AND item_id <= 3),
    quantity INTEGER NOT NULL CHECK(quantity >= 0 AND quantity <= 100),
    PRIMARY KEY(name, item_id)
);


CREATE TABLE IF NOT EXISTS login_attempts (
    name TEXT NOT NULL COLLATE NOCASE,
    ip TEXT NOT NULL,
    attempts INTEGER NOT NULL DEFAULT 0 CHECK(attempts >= 0 AND attempts < 5),
    window_started TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    locked_until TEXT,
    PRIMARY KEY(name, ip)
);

CREATE TABLE IF NOT EXISTS player_jobs (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    job_id INTEGER NOT NULL DEFAULT 0 CHECK(job_id >= 0 AND job_id <= 3),
    last_work_at TEXT
);

CREATE TABLE IF NOT EXISTS player_job_progress (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    xp INTEGER NOT NULL DEFAULT 0 CHECK(xp >= 0 AND xp <= 1000000000),
    level INTEGER NOT NULL DEFAULT 1 CHECK(level BETWEEN 1 AND 20),
    completed_jobs INTEGER NOT NULL DEFAULT 0 CHECK(completed_jobs >= 0),
    total_earned INTEGER NOT NULL DEFAULT 0 CHECK(total_earned >= 0 AND total_earned <= 2000000000)
);

CREATE TABLE IF NOT EXISTS factions (
    faction_id INTEGER PRIMARY KEY CHECK(faction_id BETWEEN 1 AND 4),
    faction_name TEXT NOT NULL UNIQUE COLLATE NOCASE,
    faction_type TEXT NOT NULL
);
INSERT OR IGNORE INTO factions(faction_id,faction_name,faction_type) VALUES (1,'San Andreas Police Department','law');
INSERT OR IGNORE INTO factions(faction_id,faction_name,faction_type) VALUES (2,'San Andreas Medical Department','medical');
INSERT OR IGNORE INTO factions(faction_id,faction_name,faction_type) VALUES (3,'Pemerintah Los Santos','government');
INSERT OR IGNORE INTO factions(faction_id,faction_name,faction_type) VALUES (4,'Bengkel Resmi Los Santos','service');

CREATE TABLE IF NOT EXISTS faction_members (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    faction_id INTEGER NOT NULL CHECK(faction_id BETWEEN 1 AND 4),
    faction_rank INTEGER NOT NULL DEFAULT 1 CHECK(faction_rank BETWEEN 1 AND 10),
    joined_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS faction_audit (
    audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
    actor_name TEXT NOT NULL COLLATE NOCASE,
    target_name TEXT NOT NULL COLLATE NOCASE,
    old_faction_id INTEGER NOT NULL DEFAULT 0,
    new_faction_id INTEGER NOT NULL DEFAULT 0,
    old_rank INTEGER NOT NULL DEFAULT 0,
    new_rank INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS owned_vehicles (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    model_id INTEGER NOT NULL CHECK(model_id >= 400 AND model_id <= 611),
    purchase_price INTEGER NOT NULL CHECK(purchase_price >= 0 AND purchase_price <= 2000000000),
    purchased_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Additive saved parking state; existing owned vehicle records remain valid.
CREATE TABLE IF NOT EXISTS vehicle_state (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    x REAL NOT NULL,
    y REAL NOT NULL,
    z REAL NOT NULL,
    angle REAL NOT NULL,
    interior INTEGER NOT NULL DEFAULT 0,
    world INTEGER NOT NULL DEFAULT 0
);

-- Append-only audit trail for player-to-player cash transfers.
CREATE TABLE IF NOT EXISTS money_transactions (
    transaction_id INTEGER PRIMARY KEY AUTOINCREMENT,
    sender_name TEXT NOT NULL COLLATE NOCASE,
    receiver_name TEXT NOT NULL COLLATE NOCASE,
    amount INTEGER NOT NULL CHECK(amount > 0 AND amount <= 2000000000),
    transaction_type TEXT NOT NULL CHECK(transaction_type IN ('player_transfer','job_payout','vehicle_purchase','vehicle_sale','house_purchase','bank_deposit','bank_withdraw','vehicle_repair','vehicle_tax')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS businesses (
    business_id INTEGER PRIMARY KEY CHECK(business_id BETWEEN 1 AND 3),
    business_name TEXT NOT NULL,
    owner_name TEXT UNIQUE COLLATE NOCASE,
    purchase_price INTEGER NOT NULL CHECK(purchase_price > 0 AND purchase_price <= 2000000000),
    balance INTEGER NOT NULL DEFAULT 0 CHECK(balance >= 0 AND balance <= 2000000000),
    x REAL NOT NULL,
    y REAL NOT NULL,
    z REAL NOT NULL
);

INSERT OR IGNORE INTO businesses (business_id, business_name, purchase_price, x, y, z) VALUES (1, 'Toko 24/7 Idlewood', 250000, 1833.0, -1842.0, 13.0);
INSERT OR IGNORE INTO businesses (business_id, business_name, purchase_price, x, y, z) VALUES (2, 'SPBU Idlewood', 350000, 1940.0, -1772.0, 13.0);
INSERT OR IGNORE INTO businesses (business_id, business_name, purchase_price, x, y, z) VALUES (3, 'Burger Shot', 300000, 1199.0, -918.0, 43.0);

CREATE TABLE IF NOT EXISTS business_stock (
    business_id INTEGER NOT NULL,
    item_id INTEGER NOT NULL CHECK(item_id BETWEEN 1 AND 3),
    quantity INTEGER NOT NULL DEFAULT 0 CHECK(quantity >= 0 AND quantity <= 10000),
    PRIMARY KEY(business_id, item_id)
);

INSERT OR IGNORE INTO business_stock (business_id, item_id, quantity) VALUES (1,1,100);
INSERT OR IGNORE INTO business_stock (business_id, item_id, quantity) VALUES (1,2,100);
INSERT OR IGNORE INTO business_stock (business_id, item_id, quantity) VALUES (1,3,20);
INSERT OR IGNORE INTO business_stock (business_id, item_id, quantity) VALUES (2,1,50);
INSERT OR IGNORE INTO business_stock (business_id, item_id, quantity) VALUES (2,2,150);
INSERT OR IGNORE INTO business_stock (business_id, item_id, quantity) VALUES (2,3,10);
INSERT OR IGNORE INTO business_stock (business_id, item_id, quantity) VALUES (3,1,150);
INSERT OR IGNORE INTO business_stock (business_id, item_id, quantity) VALUES (3,2,100);
INSERT OR IGNORE INTO business_stock (business_id, item_id, quantity) VALUES (3,3,30);

CREATE TABLE IF NOT EXISTS business_transactions (
    transaction_id INTEGER PRIMARY KEY AUTOINCREMENT,
    business_id INTEGER NOT NULL,
    actor_name TEXT NOT NULL COLLATE NOCASE,
    transaction_type TEXT NOT NULL CHECK(transaction_type IN ('purchase', 'deposit', 'withdraw')),
    amount INTEGER NOT NULL CHECK(amount > 0 AND amount <= 2000000000),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS business_sales (
    sale_id INTEGER PRIMARY KEY AUTOINCREMENT,
    business_id INTEGER NOT NULL,
    buyer_name TEXT NOT NULL COLLATE NOCASE,
    item_id INTEGER NOT NULL CHECK(item_id BETWEEN 1 AND 3),
    quantity INTEGER NOT NULL CHECK(quantity BETWEEN 1 AND 100),
    total_amount INTEGER NOT NULL CHECK(total_amount > 0 AND total_amount <= 2000000000),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS vehicle_damage (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    panels INTEGER NOT NULL DEFAULT 0,
    doors INTEGER NOT NULL DEFAULT 0,
    lights INTEGER NOT NULL DEFAULT 0,
    tires INTEGER NOT NULL DEFAULT 0,
    updated_at INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS vehicle_tax (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    paid_until INTEGER NOT NULL DEFAULT 0 CHECK(paid_until >= 0),
    updated_at INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS vehicle_maintenance (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    fuel INTEGER NOT NULL DEFAULT 100 CHECK(fuel BETWEEN 0 AND 100),
    health REAL NOT NULL DEFAULT 1000 CHECK(health BETWEEN 0 AND 1000),
    updated_at INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS vehicle_service_history (
    service_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL COLLATE NOCASE,
    service_type TEXT NOT NULL CHECK(service_type IN ('repair')),
    cost INTEGER NOT NULL CHECK(cost >= 0 AND cost <= 2000000000),
    health_before REAL NOT NULL CHECK(health_before BETWEEN 0 AND 1000),
    health_after REAL NOT NULL CHECK(health_after BETWEEN 0 AND 1000),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_vehicle_service_owner
    ON vehicle_service_history(name, service_id DESC);

CREATE TABLE IF NOT EXISTS vehicle_odometer (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    total_meters INTEGER NOT NULL DEFAULT 0 CHECK(total_meters >= 0 AND total_meters <= 2000000000),
    updated_at INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS vehicle_service_schedule (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    last_service_meters INTEGER NOT NULL DEFAULT 0 CHECK(last_service_meters >= 0 AND last_service_meters <= 2000000000),
    updated_at INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS houses (
    house_id INTEGER PRIMARY KEY CHECK(house_id = 1),
    owner_name TEXT NOT NULL UNIQUE COLLATE NOCASE,
    purchase_price INTEGER NOT NULL CHECK(purchase_price >= 0 AND purchase_price <= 2000000000),
    purchased_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE IF NOT EXISTS player_reports (
    report_id INTEGER PRIMARY KEY AUTOINCREMENT,
    player_name TEXT NOT NULL COLLATE NOCASE,
    message TEXT NOT NULL CHECK(length(message) BETWEEN 3 AND 120),
    status TEXT NOT NULL DEFAULT 'open' CHECK(status IN ('open', 'closed')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    closed_by TEXT
);
CREATE INDEX IF NOT EXISTS idx_player_reports_status_id
    ON player_reports(status, report_id DESC);

-- Staff roles and persistent moderation records; additive and safe for existing databases.
CREATE TABLE IF NOT EXISTS staff_roles (
    name TEXT PRIMARY KEY COLLATE NOCASE,
    level INTEGER NOT NULL CHECK(level BETWEEN 1 AND 3),
    assigned_by TEXT NOT NULL,
    assigned_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS player_punishments (
    punishment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    target_name TEXT NOT NULL COLLATE NOCASE,
    punishment_type TEXT NOT NULL CHECK(punishment_type IN ('mute','ban')),
    reason TEXT NOT NULL,
    actor_name TEXT NOT NULL COLLATE NOCASE,
    created_at INTEGER NOT NULL,
    expires_at INTEGER NOT NULL DEFAULT 0,
    active INTEGER NOT NULL DEFAULT 1 CHECK(active IN (0,1))
);
CREATE INDEX IF NOT EXISTS idx_punishments_target_type
    ON player_punishments(target_name, punishment_type, active, expires_at);
CREATE TABLE IF NOT EXISTS admin_audit (
    audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
    actor_name TEXT NOT NULL COLLATE NOCASE,
    target_name TEXT NOT NULL COLLATE NOCASE,
    action TEXT NOT NULL,
    reason TEXT NOT NULL,
    duration_seconds INTEGER NOT NULL DEFAULT 0,
    created_at INTEGER NOT NULL
);
