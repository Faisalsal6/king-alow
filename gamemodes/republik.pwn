#include <a_samp>
#include <string>

#define DIALOG_REGISTER 5100
#define DIALOG_LOGIN 5101
#define COLOR_WHITE 0xFFFFFFFF
#define COLOR_GREEN 0x42D66BFF
#define COLOR_RED 0xE74C3CFF
#define COLOR_GREY 0xBFC7D5FF

new DB:gDatabase;
new bool:gFactionsAvailable;
new gAutoSaveTimer;
new gHUDTimer;
new bool:gHUDVisible[MAX_PLAYERS];
new bool:gPlayerSprinting[MAX_PLAYERS];
new gPlayerHunger[MAX_PLAYERS];
new gPlayerThirst[MAX_PLAYERS];
new gPlayerStamina[MAX_PLAYERS];
new gHungerTicks[MAX_PLAYERS];
new gThirstTicks[MAX_PLAYERS];
new PlayerText:gHUDLabel[MAX_PLAYERS][4];
new PlayerText:gHUDBack[MAX_PLAYERS][4];
new PlayerText:gHUDFill[MAX_PLAYERS][4];
new PlayerText:gHUDMoney[MAX_PLAYERS];
new gHUDLastValue[MAX_PLAYERS][4];
new gHUDLastCash[MAX_PLAYERS];
new gHUDLastBank[MAX_PLAYERS];

forward AutoSaveAccounts();
forward UpdatePlayerHUDs();
forward DBResult:RunDatabaseQuery(const query[]);
forward FlushVehicleOdometer(playerid);
forward SpawnAuthenticatedPlayer(playerid);
new bool:gAuthenticated[MAX_PLAYERS];
new bool:gLegacyPasswordColumn;
new gSpawnTimer[MAX_PLAYERS];
new gSpawnAttempts[MAX_PLAYERS];
new bool:gSpawnPending[MAX_PLAYERS];
new bool:gAuthenticatedSpawned[MAX_PLAYERS];
new gLoginAttempts[MAX_PLAYERS];
new gPlayerCash[MAX_PLAYERS];
new gPlayerBank[MAX_PLAYERS];
new gAccountName[MAX_PLAYERS][MAX_PLAYER_NAME + 1];
new gAccountSalt[MAX_PLAYERS][65];
new gAccountHash[MAX_PLAYERS][65];
new gPlayerIP[MAX_PLAYERS][16];
new bool:gHasSavedSpawn[MAX_PLAYERS];
new Float:gSavedSpawnX[MAX_PLAYERS];
new Float:gSavedSpawnY[MAX_PLAYERS];
new Float:gSavedSpawnZ[MAX_PLAYERS];
new Float:gSavedSpawnAngle[MAX_PLAYERS];
new gSavedSpawnInterior[MAX_PLAYERS];
new gSavedSpawnWorld[MAX_PLAYERS];
new gCharacterAge[MAX_PLAYERS];
new gCharacterGender[MAX_PLAYERS];
new gCharacterOrigin[MAX_PLAYERS];
new gPlayerJob[MAX_PLAYERS];
new gPlayerFaction[MAX_PLAYERS];
new gPlayerFactionRank[MAX_PLAYERS];
new bool:gWorkMissionActive[MAX_PLAYERS];
new gWorkMissionStartedAt[MAX_PLAYERS];
new Float:gWorkMissionX[MAX_PLAYERS];
new Float:gWorkMissionY[MAX_PLAYERS];
new Float:gWorkMissionZ[MAX_PLAYERS];
new gOwnedVehicle[MAX_PLAYERS];
new bool:gOwnedVehicleLocked[MAX_PLAYERS];
new gOwnedVehicleFuel[MAX_PLAYERS];
new gVehicleFuelTick[MAX_PLAYERS];
new Float:gVehicleOdoPendingMeters[MAX_PLAYERS];
new Float:gVehicleOdoLastX[MAX_PLAYERS];
new Float:gVehicleOdoLastY[MAX_PLAYERS];
new Float:gVehicleOdoLastZ[MAX_PLAYERS];
new gVehicleOdoLastTick[MAX_PLAYERS];
new gVehicleOdoLastSaveTick[MAX_PLAYERS];
new gLastReportAt[MAX_PLAYERS];
new gLastItemTransferAt[MAX_PLAYERS];
new gLastPrivateMessageFrom[MAX_PLAYERS];
new gLastPrivateMessageAt[MAX_PLAYERS];
new bool:gInsideHouse[MAX_PLAYERS];
new Float:gHouseExitX[MAX_PLAYERS];
new Float:gHouseExitY[MAX_PLAYERS];
new Float:gHouseExitZ[MAX_PLAYERS];
new Float:gHouseExitAngle[MAX_PLAYERS];
new gHouseExitInterior[MAX_PLAYERS];
new gHouseExitWorld[MAX_PLAYERS];

main()
{
    print("======================================");
    print(" REPUBLIK ROLEPLAY - CLEAN REBUILD");
    print(" SA-MP 0.3.7 R2 | Linux | SQLite");
    print("======================================");
}

public OnGameModeInit()
{
    SetGameModeText("REPUBLIK ROLEPLAY | Indonesian RP");
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_OFF);
    ShowNameTags(true);
    SetNameTagDrawDistance(25.0);
    SetWorldTime(12);
    SetWeather(10);
    UsePlayerPedAnims();
    // Keep a valid default class available for SA-MP clients.
    AddPlayerClass(60, 1481.0, -1771.0, 18.8, 90.0, 0, 0, 0, 0, 0, 0);

    new databaseName[] = "republik.db";
    gDatabase = db_open(databaseName);
    if (gDatabase == DB:0)
    {
        print("[REPUBLIK] ERROR: gagal membuka database republik.db");
        return 0;
    }

    new schemaVersionQuery[] = "PRAGMA user_version";
    new DBResult:schemaVersionResult = db_query(gDatabase, schemaVersionQuery);
    if (schemaVersionResult == DBResult:0 || db_num_rows(schemaVersionResult) == 0)
    {
        print("[REPUBLIK] ERROR: gagal membaca versi skema database.");
        if (schemaVersionResult != DBResult:0) db_free_result(schemaVersionResult);
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    new currentSchemaVersion = db_get_field_int(schemaVersionResult, 0);
    db_free_result(schemaVersionResult);
    if (currentSchemaVersion > 2)
    {
        printf("[REPUBLIK] ERROR: versi database %d lebih baru dari gamemode ini (maksimum 2).", currentSchemaVersion);
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }

    new createTableQuery[] = "CREATE TABLE IF NOT EXISTS accounts (name TEXT PRIMARY KEY COLLATE NOCASE, salt TEXT NOT NULL, passhash TEXT NOT NULL, password_scheme TEXT NOT NULL DEFAULT 'legacy_sha256_v1', cash INTEGER NOT NULL DEFAULT 500 CHECK(cash >= 0 AND cash <= 2000000000), created_at TEXT DEFAULT CURRENT_TIMESTAMP)";
    new DBResult:tableResult = db_query(gDatabase, createTableQuery);
    if (tableResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel accounts.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(tableResult);
    if (!EnsurePasswordSchemeColumn())
    {
        print("[REPUBLIK] ERROR: migrasi password_scheme gagal; akun lama tidak boleh diproses dengan skema tidak jelas.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    new bankTableQuery[] = "CREATE TABLE IF NOT EXISTS bank_accounts (name TEXT PRIMARY KEY COLLATE NOCASE, balance INTEGER NOT NULL DEFAULT 0 CHECK(balance >= 0 AND balance <= 2000000000))";
    new DBResult:bankTableResult = db_query(gDatabase, bankTableQuery);
    if (bankTableResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel bank_accounts.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(bankTableResult);

    new needsTableQuery[] = "CREATE TABLE IF NOT EXISTS player_needs (name TEXT PRIMARY KEY COLLATE NOCASE, hunger INTEGER NOT NULL DEFAULT 100 CHECK(hunger >= 0 AND hunger <= 100), thirst INTEGER NOT NULL DEFAULT 100 CHECK(thirst >= 0 AND thirst <= 100), stamina INTEGER NOT NULL DEFAULT 100 CHECK(stamina >= 0 AND stamina <= 100))";
    new DBResult:needsTableResult = db_query(gDatabase, needsTableQuery);
    if (needsTableResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel player_needs.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(needsTableResult);

    // Additive, backward-compatible storage for each account's last safe spawn.
    new spawnTableQuery[] = "CREATE TABLE IF NOT EXISTS player_spawn (name TEXT PRIMARY KEY COLLATE NOCASE, x REAL NOT NULL, y REAL NOT NULL, z REAL NOT NULL, angle REAL NOT NULL, interior INTEGER NOT NULL DEFAULT 0, world INTEGER NOT NULL DEFAULT 0)";
    new DBResult:spawnTableResult = db_query(gDatabase, spawnTableQuery);
    if (spawnTableResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel player_spawn.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(spawnTableResult);

    new profileTableQuery[] = "CREATE TABLE IF NOT EXISTS character_profiles (name TEXT PRIMARY KEY COLLATE NOCASE, age INTEGER NOT NULL DEFAULT 18 CHECK(age >= 18 AND age <= 80), gender INTEGER NOT NULL DEFAULT 0 CHECK(gender >= 0 AND gender <= 2), origin INTEGER NOT NULL DEFAULT 0 CHECK(origin >= 0 AND origin <= 5))";
    new DBResult:profileTableResult = db_query(gDatabase, profileTableQuery);
    if (profileTableResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel character_profiles.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(profileTableResult);

    // Persistent item stacks; account names are validated before SQL interpolation.
    new inventoryTableQuery[] = "CREATE TABLE IF NOT EXISTS player_inventory (name TEXT NOT NULL COLLATE NOCASE, item_id INTEGER NOT NULL CHECK(item_id >= 1 AND item_id <= 3), quantity INTEGER NOT NULL CHECK(quantity >= 0 AND quantity <= 100), PRIMARY KEY(name, item_id))";
    new DBResult:inventoryTableResult = db_query(gDatabase, inventoryTableQuery);
    if (inventoryTableResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel player_inventory.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(inventoryTableResult);

    // Persistent job assignment and server-side work cooldown.
    new jobsTableQuery[] = "CREATE TABLE IF NOT EXISTS player_jobs (name TEXT PRIMARY KEY COLLATE NOCASE, job_id INTEGER NOT NULL DEFAULT 0 CHECK(job_id >= 0 AND job_id <= 3), last_work_at TEXT)";
    new DBResult:jobsTableResult = db_query(gDatabase, jobsTableQuery);
    if (jobsTableResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel player_jobs.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(jobsTableResult);

    // Additive job progression: never alter or replace existing player_jobs rows.
    new jobProgressQuery[] = "CREATE TABLE IF NOT EXISTS player_job_progress (name TEXT PRIMARY KEY COLLATE NOCASE, xp INTEGER NOT NULL DEFAULT 0 CHECK(xp >= 0 AND xp <= 1000000000), level INTEGER NOT NULL DEFAULT 1 CHECK(level BETWEEN 1 AND 20), completed_jobs INTEGER NOT NULL DEFAULT 0 CHECK(completed_jobs >= 0), total_earned INTEGER NOT NULL DEFAULT 0 CHECK(total_earned >= 0 AND total_earned <= 2000000000))";
    new DBResult:jobProgressResult = db_query(gDatabase, jobProgressQuery);
    if (jobProgressResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel player_job_progress.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(jobProgressResult);

    // Factions are optional for account login. A legacy factions table must
    // never close the shared database or prevent unrelated players from joining.
    gFactionsAvailable = true;
    new factionsTableQuery[] = "CREATE TABLE IF NOT EXISTS factions (faction_id INTEGER PRIMARY KEY CHECK(faction_id BETWEEN 1 AND 4), faction_name TEXT NOT NULL UNIQUE COLLATE NOCASE, faction_type TEXT NOT NULL)";
    new DBResult:factionsTableResult = db_query(gDatabase, factionsTableQuery);
    if (factionsTableResult == DBResult:0)
    {
        print("[REPUBLIK] PERINGATAN: tabel factions tidak kompatibel; sistem fraksi dinonaktifkan sementara.");
        gFactionsAvailable = false;
    }
    else db_free_result(factionsTableResult);

    if (gFactionsAvailable)
    {
        new factionSeedQuery[192];
        new DBResult:factionSeedResult;
        format(factionSeedQuery, sizeof(factionSeedQuery), "INSERT OR IGNORE INTO factions(faction_id,faction_name,faction_type) VALUES(1,'San Andreas Police Department','law')");
        factionSeedResult = db_query(gDatabase, factionSeedQuery);
        if (factionSeedResult == DBResult:0)
        {
            print("[REPUBLIK] PERINGATAN: seed faction ID 1 gagal; login akun tetap diaktifkan tanpa sistem fraksi.");
            LogFactionTableSchema();
            gFactionsAvailable = false;
        }
        else db_free_result(factionSeedResult);

        if (gFactionsAvailable)
        {
            format(factionSeedQuery, sizeof(factionSeedQuery), "INSERT OR IGNORE INTO factions(faction_id,faction_name,faction_type) VALUES(2,'San Andreas Medical Department','medical')");
            factionSeedResult = db_query(gDatabase, factionSeedQuery);
            if (factionSeedResult == DBResult:0)
            {
                print("[REPUBLIK] PERINGATAN: seed faction ID 2 gagal; sistem fraksi dinonaktifkan sementara.");
                LogFactionTableSchema();
                gFactionsAvailable = false;
            }
            else db_free_result(factionSeedResult);
        }
        if (gFactionsAvailable)
        {
            format(factionSeedQuery, sizeof(factionSeedQuery), "INSERT OR IGNORE INTO factions(faction_id,faction_name,faction_type) VALUES(3,'Pemerintah Los Santos','government')");
            factionSeedResult = db_query(gDatabase, factionSeedQuery);
            if (factionSeedResult == DBResult:0)
            {
                print("[REPUBLIK] PERINGATAN: seed faction ID 3 gagal; sistem fraksi dinonaktifkan sementara.");
                LogFactionTableSchema();
                gFactionsAvailable = false;
            }
            else db_free_result(factionSeedResult);
        }
        if (gFactionsAvailable)
        {
            format(factionSeedQuery, sizeof(factionSeedQuery), "INSERT OR IGNORE INTO factions(faction_id,faction_name,faction_type) VALUES(4,'Bengkel Resmi Los Santos','service')");
            factionSeedResult = db_query(gDatabase, factionSeedQuery);
            if (factionSeedResult == DBResult:0)
            {
                print("[REPUBLIK] PERINGATAN: seed faction ID 4 gagal; sistem fraksi dinonaktifkan sementara.");
                LogFactionTableSchema();
                gFactionsAvailable = false;
            }
            else db_free_result(factionSeedResult);
        }
    }

    new factionMembersQuery[] = "CREATE TABLE IF NOT EXISTS faction_members (name TEXT PRIMARY KEY COLLATE NOCASE, faction_id INTEGER NOT NULL CHECK(faction_id BETWEEN 1 AND 4), faction_rank INTEGER NOT NULL DEFAULT 1 CHECK(faction_rank BETWEEN 1 AND 10), joined_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)";
    new DBResult:factionMembersResult = db_query(gDatabase, factionMembersQuery);
    if (factionMembersResult == DBResult:0)
    {
        print("[REPUBLIK] PERINGATAN: tabel faction_members tidak kompatibel; pemain tetap dapat login tanpa fraksi.");
        gFactionsAvailable = false;
    }
    else db_free_result(factionMembersResult);

    new factionAuditQuery[] = "CREATE TABLE IF NOT EXISTS faction_audit (audit_id INTEGER PRIMARY KEY AUTOINCREMENT, actor_name TEXT NOT NULL COLLATE NOCASE, target_name TEXT NOT NULL COLLATE NOCASE, old_faction_id INTEGER NOT NULL DEFAULT 0, new_faction_id INTEGER NOT NULL DEFAULT 0, old_rank INTEGER NOT NULL DEFAULT 0, new_rank INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)";
    new DBResult:factionAuditResult = db_query(gDatabase, factionAuditQuery);
    if (factionAuditResult == DBResult:0)
    {
        print("[REPUBLIK] PERINGATAN: tabel faction_audit tidak kompatibel; sistem fraksi dinonaktifkan sementara.");
        gFactionsAvailable = false;
    }
    else db_free_result(factionAuditResult);

    if (gFactionsAvailable)
        print("[REPUBLIK] Sistem organisasi/fraksi siap.");
    else
        print("[REPUBLIK] Sistem fraksi sementara nonaktif; database inti dan login tetap berjalan.");
    print("[REPUBLIK][BOOT_STAGE] faction-subsystem-complete");

    new vehiclesTableQuery[] = "CREATE TABLE IF NOT EXISTS owned_vehicles (name TEXT PRIMARY KEY COLLATE NOCASE, model_id INTEGER NOT NULL CHECK(model_id >= 400 AND model_id <= 611), purchase_price INTEGER NOT NULL CHECK(purchase_price >= 0 AND purchase_price <= 2000000000), purchased_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)";
    new DBResult:vehiclesTableResult = db_query(gDatabase, vehiclesTableQuery);
    if (vehiclesTableResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel owned_vehicles.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(vehiclesTableResult);
    print("[REPUBLIK][BOOT_STAGE] owned-vehicles-table-ready");

    // Parked vehicle location is additive and leaves existing ownership rows untouched.
    new vehicleStateTableQuery[] = "CREATE TABLE IF NOT EXISTS vehicle_state (name TEXT PRIMARY KEY COLLATE NOCASE, x REAL NOT NULL, y REAL NOT NULL, z REAL NOT NULL, angle REAL NOT NULL, interior INTEGER NOT NULL DEFAULT 0, world INTEGER NOT NULL DEFAULT 0)";
    new vehicleMaintenanceQuery[] = "CREATE TABLE IF NOT EXISTS vehicle_maintenance (name TEXT PRIMARY KEY COLLATE NOCASE, fuel INTEGER NOT NULL DEFAULT 100 CHECK(fuel BETWEEN 0 AND 100), health REAL NOT NULL DEFAULT 1000 CHECK(health BETWEEN 0 AND 1000), updated_at INTEGER NOT NULL DEFAULT 0)";
    new DBResult:vehicleMaintenanceResult = db_query(gDatabase, vehicleMaintenanceQuery);
    if (vehicleMaintenanceResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel vehicle_maintenance.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(vehicleMaintenanceResult);
    print("[REPUBLIK][BOOT_STAGE] vehicle-maintenance-table-ready");

    new vehicleTaxQuery[] = "CREATE TABLE IF NOT EXISTS vehicle_tax (name TEXT PRIMARY KEY COLLATE NOCASE, paid_until INTEGER NOT NULL DEFAULT 0 CHECK(paid_until >= 0), updated_at INTEGER NOT NULL DEFAULT 0)";
    new DBResult:vehicleTaxResult = db_query(gDatabase, vehicleTaxQuery);
    if (vehicleTaxResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel vehicle_tax.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(vehicleTaxResult);
    print("[REPUBLIK][BOOT_STAGE] vehicle-tax-table-ready");

    print("[REPUBLIK][BOOT_STAGE] vehicle-damage-query-start");
    new vehicleDamageQuery[] = "CREATE TABLE IF NOT EXISTS vehicle_damage (name TEXT PRIMARY KEY COLLATE NOCASE, panels INTEGER NOT NULL DEFAULT 0, doors INTEGER NOT NULL DEFAULT 0, lights INTEGER NOT NULL DEFAULT 0, tires INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL DEFAULT 0)";
    new DBResult:vehicleDamageResult = db_query(gDatabase, vehicleDamageQuery);
    print("[REPUBLIK][BOOT_STAGE] vehicle-damage-query-returned");
    if (vehicleDamageResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel vehicle_damage.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(vehicleDamageResult);
    print("[REPUBLIK][BOOT_STAGE] vehicle-damage-table-ready");

    // Append-only workshop history; created additively for existing player databases.
    new vehicleServiceHistoryQuery[] = "CREATE TABLE IF NOT EXISTS vehicle_service_history (service_id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL COLLATE NOCASE, service_type TEXT NOT NULL CHECK(service_type IN ('repair')), cost INTEGER NOT NULL CHECK(cost >= 0 AND cost <= 2000000000), health_before REAL NOT NULL CHECK(health_before BETWEEN 0 AND 1000), health_after REAL NOT NULL CHECK(health_after BETWEEN 0 AND 1000), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)";
    print("[REPUBLIK][BOOT_STAGE] vehicle-service-history-query-start");
    new DBResult:vehicleServiceHistoryResult = db_query(gDatabase, vehicleServiceHistoryQuery);
    print("[REPUBLIK][BOOT_STAGE] vehicle-service-history-query-returned");
    if (vehicleServiceHistoryResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel vehicle_service_history.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(vehicleServiceHistoryResult);
    print("[REPUBLIK][BOOT_STAGE] vehicle-service-history-table-ready");

    new vehicleOdometerQuery[] = "CREATE TABLE IF NOT EXISTS vehicle_odometer (name TEXT PRIMARY KEY COLLATE NOCASE, total_meters INTEGER NOT NULL DEFAULT 0 CHECK(total_meters >= 0 AND total_meters <= 2000000000), updated_at INTEGER NOT NULL DEFAULT 0)";
    print("[REPUBLIK][BOOT_STAGE] vehicle-odometer-query-start");
    new DBResult:vehicleOdometerResult = db_query(gDatabase, vehicleOdometerQuery);
    print("[REPUBLIK][BOOT_STAGE] vehicle-odometer-query-returned");
    if (vehicleOdometerResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel vehicle_odometer.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(vehicleOdometerResult);
    print("[REPUBLIK][BOOT_STAGE] vehicle-odometer-table-ready");

    new vehicleServiceScheduleQuery[] = "CREATE TABLE IF NOT EXISTS vehicle_service_schedule (name TEXT PRIMARY KEY COLLATE NOCASE, last_service_meters INTEGER NOT NULL DEFAULT 0 CHECK(last_service_meters >= 0 AND last_service_meters <= 2000000000), updated_at INTEGER NOT NULL DEFAULT 0)";
    print("[REPUBLIK][BOOT_STAGE] vehicle-service-schedule-query-start");
    new DBResult:vehicleServiceScheduleResult = db_query(gDatabase, vehicleServiceScheduleQuery);
    print("[REPUBLIK][BOOT_STAGE] vehicle-service-schedule-query-returned");
    if (vehicleServiceScheduleResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel vehicle_service_schedule.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(vehicleServiceScheduleResult);
    print("[REPUBLIK][BOOT_STAGE] vehicle-service-schedule-table-ready");

    print("[REPUBLIK][BOOT_STAGE] vehicle-state-query-start");
    new DBResult:vehicleStateTableResult = db_query(gDatabase, vehicleStateTableQuery);
    print("[REPUBLIK][BOOT_STAGE] vehicle-state-query-returned");
    if (vehicleStateTableResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel vehicle_state.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(vehicleStateTableResult);
    print("[REPUBLIK][BOOT_STAGE] vehicle-state-table-ready");
    print("[REPUBLIK][BOOT_STAGE] vehicle-runtime-tables-ready");

    new housesTableQuery[] = "CREATE TABLE IF NOT EXISTS houses (house_id INTEGER PRIMARY KEY CHECK(house_id = 1), owner_name TEXT NOT NULL UNIQUE COLLATE NOCASE, purchase_price INTEGER NOT NULL CHECK(purchase_price >= 0 AND purchase_price <= 2000000000), purchased_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)";
    new DBResult:housesTableResult = db_query(gDatabase, housesTableQuery);
    if (housesTableResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel houses.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(housesTableResult);
    print("[REPUBLIK][BOOT_STAGE] house-table-ready");

    // Additive player-owned business registry. Seed rows never overwrite live ownership or balances.
    new businessesTableQuery[] = "CREATE TABLE IF NOT EXISTS businesses (business_id INTEGER PRIMARY KEY CHECK(business_id BETWEEN 1 AND 3), business_name TEXT NOT NULL, owner_name TEXT UNIQUE COLLATE NOCASE, purchase_price INTEGER NOT NULL CHECK(purchase_price > 0 AND purchase_price <= 2000000000), balance INTEGER NOT NULL DEFAULT 0 CHECK(balance >= 0 AND balance <= 2000000000), x REAL NOT NULL, y REAL NOT NULL, z REAL NOT NULL)";
    new DBResult:businessesTableResult = db_query(gDatabase, businessesTableQuery);
    if (businessesTableResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel businesses.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(businessesTableResult);
    print("[REPUBLIK][BOOT_STAGE] businesses-table-ready");
    new businessSeedQuery[256];
    new DBResult:businessSeedResult;
    format(businessSeedQuery, sizeof(businessSeedQuery), "INSERT OR IGNORE INTO businesses (business_id, business_name, purchase_price, x, y, z) VALUES (1, 'Toko 24/7 Idlewood', 250000, 1833.0, -1842.0, 13.0)");
    print("[REPUBLIK][BOOT_STAGE] business-seed-row-1-start");
    businessSeedResult = db_query(gDatabase, businessSeedQuery);
    print("[REPUBLIK][BOOT_STAGE] business-seed-row-1-returned");
    if (businessSeedResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: seed lokasi bisnis ID 1 gagal.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(businessSeedResult);
    format(businessSeedQuery, sizeof(businessSeedQuery), "INSERT OR IGNORE INTO businesses (business_id, business_name, purchase_price, x, y, z) VALUES (2, 'SPBU Idlewood', 350000, 1940.0, -1772.0, 13.0)");
    businessSeedResult = db_query(gDatabase, businessSeedQuery);
    if (businessSeedResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: seed lokasi bisnis ID 2 gagal.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(businessSeedResult);
    format(businessSeedQuery, sizeof(businessSeedQuery), "INSERT OR IGNORE INTO businesses (business_id, business_name, purchase_price, x, y, z) VALUES (3, 'Burger Shot', 300000, 1199.0, -918.0, 43.0)");
    businessSeedResult = db_query(gDatabase, businessSeedQuery);
    if (businessSeedResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: seed lokasi bisnis ID 3 gagal.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(businessSeedResult);
    print("[REPUBLIK][BOOT_STAGE] business-seed-ready");
    new businessLedgerQuery[] = "CREATE TABLE IF NOT EXISTS business_transactions (transaction_id INTEGER PRIMARY KEY AUTOINCREMENT, business_id INTEGER NOT NULL, actor_name TEXT NOT NULL COLLATE NOCASE, transaction_type TEXT NOT NULL CHECK(transaction_type IN ('purchase','deposit','withdraw')), amount INTEGER NOT NULL CHECK(amount > 0 AND amount <= 2000000000), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)";
    new DBResult:businessLedgerResult = db_query(gDatabase, businessLedgerQuery);
    if (businessLedgerResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel business_transactions.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(businessLedgerResult);
    new businessSalesQuery[] = "CREATE TABLE IF NOT EXISTS business_sales (sale_id INTEGER PRIMARY KEY AUTOINCREMENT, business_id INTEGER NOT NULL, buyer_name TEXT NOT NULL COLLATE NOCASE, item_id INTEGER NOT NULL CHECK(item_id BETWEEN 1 AND 3), quantity INTEGER NOT NULL CHECK(quantity BETWEEN 1 AND 100), total_amount INTEGER NOT NULL CHECK(total_amount > 0 AND total_amount <= 2000000000), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)";
    new DBResult:businessSalesResult = db_query(gDatabase, businessSalesQuery);
    if (businessSalesResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel business_sales.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(businessSalesResult);
    new businessStockQuery[] = "CREATE TABLE IF NOT EXISTS business_stock (business_id INTEGER NOT NULL, item_id INTEGER NOT NULL CHECK(item_id BETWEEN 1 AND 3), quantity INTEGER NOT NULL DEFAULT 0 CHECK(quantity >= 0 AND quantity <= 10000), PRIMARY KEY(business_id, item_id))";
    new DBResult:businessStockResult = db_query(gDatabase, businessStockQuery);
    if (businessStockResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel business_stock.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(businessStockResult);
    new stockSeedQuery[192];
    new DBResult:stockSeedResult;
    format(stockSeedQuery, sizeof(stockSeedQuery), "INSERT OR IGNORE INTO business_stock (business_id,item_id,quantity) VALUES (1,1,100)");
    stockSeedResult = db_query(gDatabase, stockSeedQuery);
    if (stockSeedResult == DBResult:0) { print("[REPUBLIK] ERROR: seed stok bisnis 1/1 gagal."); db_close(gDatabase); gDatabase = DB:0; return 0; }
    db_free_result(stockSeedResult);
    format(stockSeedQuery, sizeof(stockSeedQuery), "INSERT OR IGNORE INTO business_stock (business_id,item_id,quantity) VALUES (1,2,100)");
    stockSeedResult = db_query(gDatabase, stockSeedQuery);
    if (stockSeedResult == DBResult:0) { print("[REPUBLIK] ERROR: seed stok bisnis 1/2 gagal."); db_close(gDatabase); gDatabase = DB:0; return 0; }
    db_free_result(stockSeedResult);
    format(stockSeedQuery, sizeof(stockSeedQuery), "INSERT OR IGNORE INTO business_stock (business_id,item_id,quantity) VALUES (1,3,20)");
    stockSeedResult = db_query(gDatabase, stockSeedQuery);
    if (stockSeedResult == DBResult:0) { print("[REPUBLIK] ERROR: seed stok bisnis 1/3 gagal."); db_close(gDatabase); gDatabase = DB:0; return 0; }
    db_free_result(stockSeedResult);
    format(stockSeedQuery, sizeof(stockSeedQuery), "INSERT OR IGNORE INTO business_stock (business_id,item_id,quantity) VALUES (2,1,50)");
    stockSeedResult = db_query(gDatabase, stockSeedQuery);
    if (stockSeedResult == DBResult:0) { print("[REPUBLIK] ERROR: seed stok bisnis 2/1 gagal."); db_close(gDatabase); gDatabase = DB:0; return 0; }
    db_free_result(stockSeedResult);
    format(stockSeedQuery, sizeof(stockSeedQuery), "INSERT OR IGNORE INTO business_stock (business_id,item_id,quantity) VALUES (2,2,150)");
    stockSeedResult = db_query(gDatabase, stockSeedQuery);
    if (stockSeedResult == DBResult:0) { print("[REPUBLIK] ERROR: seed stok bisnis 2/2 gagal."); db_close(gDatabase); gDatabase = DB:0; return 0; }
    db_free_result(stockSeedResult);
    format(stockSeedQuery, sizeof(stockSeedQuery), "INSERT OR IGNORE INTO business_stock (business_id,item_id,quantity) VALUES (2,3,10)");
    stockSeedResult = db_query(gDatabase, stockSeedQuery);
    if (stockSeedResult == DBResult:0) { print("[REPUBLIK] ERROR: seed stok bisnis 2/3 gagal."); db_close(gDatabase); gDatabase = DB:0; return 0; }
    db_free_result(stockSeedResult);
    format(stockSeedQuery, sizeof(stockSeedQuery), "INSERT OR IGNORE INTO business_stock (business_id,item_id,quantity) VALUES (3,1,150)");
    stockSeedResult = db_query(gDatabase, stockSeedQuery);
    if (stockSeedResult == DBResult:0) { print("[REPUBLIK] ERROR: seed stok bisnis 3/1 gagal."); db_close(gDatabase); gDatabase = DB:0; return 0; }
    db_free_result(stockSeedResult);
    format(stockSeedQuery, sizeof(stockSeedQuery), "INSERT OR IGNORE INTO business_stock (business_id,item_id,quantity) VALUES (3,2,100)");
    stockSeedResult = db_query(gDatabase, stockSeedQuery);
    if (stockSeedResult == DBResult:0) { print("[REPUBLIK] ERROR: seed stok bisnis 3/2 gagal."); db_close(gDatabase); gDatabase = DB:0; return 0; }
    db_free_result(stockSeedResult);
    format(stockSeedQuery, sizeof(stockSeedQuery), "INSERT OR IGNORE INTO business_stock (business_id,item_id,quantity) VALUES (3,3,30)");
    stockSeedResult = db_query(gDatabase, stockSeedQuery);
    if (stockSeedResult == DBResult:0) { print("[REPUBLIK] ERROR: seed stok bisnis 3/3 gagal."); db_close(gDatabase); gDatabase = DB:0; return 0; }
    db_free_result(stockSeedResult);
    print("[REPUBLIK][BOOT_STAGE] business-stock-ready");

    // Append-only audit trail for player-to-player cash transfers.
    new moneyTransactionsTableQuery[] = "CREATE TABLE IF NOT EXISTS money_transactions (transaction_id INTEGER PRIMARY KEY AUTOINCREMENT, sender_name TEXT NOT NULL COLLATE NOCASE, receiver_name TEXT NOT NULL COLLATE NOCASE, amount INTEGER NOT NULL CHECK(amount > 0 AND amount <= 2000000000), transaction_type TEXT NOT NULL CHECK(transaction_type IN ('player_transfer','job_payout','vehicle_purchase','vehicle_sale','house_purchase','bank_deposit','bank_withdraw','vehicle_repair','vehicle_tax')), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)";
    new DBResult:moneyTransactionsTableResult = db_query(gDatabase, moneyTransactionsTableQuery);
    if (moneyTransactionsTableResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel money_transactions.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(moneyTransactionsTableResult);
    if (!EnsureMoneyTransactionsSchema())
    {
        print("[REPUBLIK] ERROR: migrasi money_transactions gagal; gamemode tidak akan berjalan dengan ledger tidak kompatibel.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    print("[REPUBLIK][BOOT_STAGE] money-ledger-ready");

    new loginAttemptsTableQuery[] = "CREATE TABLE IF NOT EXISTS login_attempts (name TEXT NOT NULL COLLATE NOCASE, ip TEXT NOT NULL, attempts INTEGER NOT NULL DEFAULT 0 CHECK(attempts >= 0 AND attempts < 5), window_started TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, locked_until TEXT, PRIMARY KEY(name, ip))";
    new DBResult:loginAttemptsTableResult = db_query(gDatabase, loginAttemptsTableQuery);
    if (loginAttemptsTableResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel login_attempts.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(loginAttemptsTableResult);

    // Staff roles, persistent punishments, and append-only moderation audit.
    new staffRolesQuery[] = "CREATE TABLE IF NOT EXISTS staff_roles (name TEXT PRIMARY KEY COLLATE NOCASE, level INTEGER NOT NULL CHECK(level BETWEEN 1 AND 3), assigned_by TEXT NOT NULL, assigned_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)";
    new DBResult:staffRolesResult = db_query(gDatabase, staffRolesQuery);
    if (staffRolesResult == DBResult:0) { print("[REPUBLIK] ERROR: gagal membuat tabel staff_roles."); db_close(gDatabase); gDatabase = DB:0; return 0; }
    db_free_result(staffRolesResult);
    new punishmentsQuery[] = "CREATE TABLE IF NOT EXISTS player_punishments (punishment_id INTEGER PRIMARY KEY AUTOINCREMENT, target_name TEXT NOT NULL COLLATE NOCASE, punishment_type TEXT NOT NULL CHECK(punishment_type IN ('mute','ban')), reason TEXT NOT NULL, actor_name TEXT NOT NULL COLLATE NOCASE, created_at INTEGER NOT NULL, expires_at INTEGER NOT NULL DEFAULT 0, active INTEGER NOT NULL DEFAULT 1 CHECK(active IN (0,1)))";
    new DBResult:punishmentsResult = db_query(gDatabase, punishmentsQuery);
    if (punishmentsResult == DBResult:0) { print("[REPUBLIK] ERROR: gagal membuat tabel player_punishments."); db_close(gDatabase); gDatabase = DB:0; return 0; }
    db_free_result(punishmentsResult);
    new punishmentIndexQuery[] = "CREATE INDEX IF NOT EXISTS idx_punishments_target_type ON player_punishments(target_name, punishment_type, active, expires_at)";
    new DBResult:punishmentIndexResult = db_query(gDatabase, punishmentIndexQuery);
    if (punishmentIndexResult == DBResult:0) { print("[REPUBLIK] ERROR: gagal membuat index player_punishments."); db_close(gDatabase); gDatabase = DB:0; return 0; }
    db_free_result(punishmentIndexResult);
    new adminAuditQuery[] = "CREATE TABLE IF NOT EXISTS admin_audit (audit_id INTEGER PRIMARY KEY AUTOINCREMENT, actor_name TEXT NOT NULL COLLATE NOCASE, target_name TEXT NOT NULL COLLATE NOCASE, action TEXT NOT NULL, reason TEXT NOT NULL, duration_seconds INTEGER NOT NULL DEFAULT 0, created_at INTEGER NOT NULL)";
    new DBResult:adminAuditResult = db_query(gDatabase, adminAuditQuery);
    if (adminAuditResult == DBResult:0) { print("[REPUBLIK] ERROR: gagal membuat tabel admin_audit."); db_close(gDatabase); gDatabase = DB:0; return 0; }
    db_free_result(adminAuditResult);
    print("[REPUBLIK][BOOT_STAGE] moderation-tables-ready");

    new reportsTableQuery[] = "CREATE TABLE IF NOT EXISTS player_reports (report_id INTEGER PRIMARY KEY AUTOINCREMENT, player_name TEXT NOT NULL COLLATE NOCASE, message TEXT NOT NULL CHECK(length(message) BETWEEN 3 AND 120), status TEXT NOT NULL DEFAULT 'open' CHECK(status IN ('open','closed')), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, closed_by TEXT)";
    new DBResult:reportsTableResult = db_query(gDatabase, reportsTableQuery);
    if (reportsTableResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat tabel player_reports.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(reportsTableResult);
    new reportsIndexQuery[] = "CREATE INDEX IF NOT EXISTS idx_player_reports_status_id ON player_reports(status, report_id DESC)";
    new DBResult:reportsIndexResult = db_query(gDatabase, reportsIndexQuery);
    if (reportsIndexResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: gagal membuat index player_reports.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    db_free_result(reportsIndexResult);
    print("[REPUBLIK][BOOT_STAGE] reports-tables-ready");
    print("[REPUBLIK][BOOT_STAGE] runtime-tables-ready");

    if (currentSchemaVersion < 2)
    {
        new setSchemaVersionQuery[] = "PRAGMA user_version = 2";
        new DBResult:setSchemaVersionResult = db_query(gDatabase, setSchemaVersionQuery);
        if (setSchemaVersionResult == DBResult:0)
        {
            print("[REPUBLIK] ERROR: gagal menetapkan versi skema database.");
            db_close(gDatabase);
            gDatabase = DB:0;
            return 0;
        }
        db_free_result(setSchemaVersionResult);
        print("[REPUBLIK] Database schema berhasil diperbarui ke versi 2 (password scheme).");
    }
    print("[REPUBLIK][BOOT_STAGE] schema-version-checked");

    // Refuse to start with a corrupted SQLite file.
    new integrityQuery[] = "PRAGMA integrity_check";
    new DBResult:integrityResult = db_query(gDatabase, integrityQuery);
    if (integrityResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: pemeriksaan integritas SQLite gagal dijalankan.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    new integrityStatus[16];
    db_get_field(integrityResult, 0, integrityStatus, sizeof(integrityStatus));
    db_free_result(integrityResult);
    if (strcmp(integrityStatus, "ok", true) != 0)
    {
        printf("[REPUBLIK] ERROR: integritas database gagal: %s", integrityStatus);
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    print("[REPUBLIK][BOOT_STAGE] sqlite-integrity-ok");

    new autoSaveCallback[32];
    format(autoSaveCallback, sizeof(autoSaveCallback), "AutoSaveAccounts");
    gAutoSaveTimer = SetTimer(autoSaveCallback, 300000, true);
    if (gAutoSaveTimer == 0)
    {
        print("[REPUBLIK] ERROR: gagal mengaktifkan timer auto-save; startup dibatalkan.");
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    new hudCallback[32];
    format(hudCallback, sizeof(hudCallback), "UpdatePlayerHUDs");
    gHUDTimer = SetTimer(hudCallback, 500, true);
    if (gHUDTimer == 0)
    {
        print("[REPUBLIK] ERROR: gagal mengaktifkan timer HUD; startup dibatalkan.");
        KillTimer(gAutoSaveTimer);
        gAutoSaveTimer = 0;
        db_close(gDatabase);
        gDatabase = DB:0;
        return 0;
    }
    print("[REPUBLIK] HUD kebutuhan aktif; pembaruan setiap 500ms.");
    print("[REPUBLIK] Database SQLite siap.");
    print("[REPUBLIK] Auto-save akun aktif setiap 5 menit.");
    print("[REPUBLIK][BOOT_STAGE] sqlite-initialization-complete");
    print("[REPUBLIK] Gamemode bersih berhasil dimuat.");
    return 1;
}

public OnGameModeExit()
{
    // Persist connected authenticated accounts before closing SQLite.
    if (gAutoSaveTimer) { KillTimer(gAutoSaveTimer); gAutoSaveTimer = 0; }
    if (gHUDTimer) { KillTimer(gHUDTimer); gHUDTimer = 0; }
    if (gDatabase != DB:0)
    {
        for (new playerid = 0; playerid < MAX_PLAYERS; playerid++)
        {
            if (IsPlayerConnected(playerid) && gAuthenticated[playerid])
            {
                SavePlayerAccount(playerid);
                if (GetPlayerState(playerid) == PLAYER_STATE_DRIVER && GetPlayerVehicleID(playerid) == gOwnedVehicle[playerid])
                    SaveOwnedVehicleState(playerid, false);
            }
        }
        db_close(gDatabase);
        gDatabase = DB:0;
    }
    return 1;
}

public OnPlayerConnect(playerid)
{
    GetPlayerName(playerid, gAccountName[playerid], MAX_PLAYER_NAME + 1);
    GetPlayerIp(playerid, gPlayerIP[playerid], sizeof(gPlayerIP[]));
    gAuthenticated[playerid] = false;
    if (gSpawnTimer[playerid]) KillTimer(gSpawnTimer[playerid]);
    gSpawnTimer[playerid] = 0;
    gSpawnAttempts[playerid] = 0;
    gSpawnPending[playerid] = false;
    gAuthenticatedSpawned[playerid] = false;
    gLoginAttempts[playerid] = 0;
    gPlayerCash[playerid] = 500;
    gPlayerBank[playerid] = 0;
    gAccountSalt[playerid][0] = EOS;
    gAccountHash[playerid][0] = EOS;
    gHasSavedSpawn[playerid] = false;
    gSavedSpawnX[playerid] = 1481.0;
    gSavedSpawnY[playerid] = -1771.0;
    gSavedSpawnZ[playerid] = 18.8;
    gSavedSpawnAngle[playerid] = 90.0;
    gSavedSpawnInterior[playerid] = 0;
    gSavedSpawnWorld[playerid] = 0;
    gCharacterAge[playerid] = 18;
    gCharacterGender[playerid] = 0;
    gCharacterOrigin[playerid] = 0;
    gPlayerJob[playerid] = 0;
    gPlayerFaction[playerid] = 0;
    gPlayerFactionRank[playerid] = 0;
    gWorkMissionActive[playerid] = false;
    gWorkMissionX[playerid] = 0.0;
    gWorkMissionY[playerid] = 0.0;
    gWorkMissionZ[playerid] = 0.0;
    gOwnedVehicle[playerid] = INVALID_VEHICLE_ID;
    gOwnedVehicleLocked[playerid] = false;
    gOwnedVehicleFuel[playerid] = 100;
    gVehicleFuelTick[playerid] = gettime();
    gVehicleOdoPendingMeters[playerid] = 0.0;
    gVehicleOdoLastX[playerid] = 0.0;
    gVehicleOdoLastY[playerid] = 0.0;
    gVehicleOdoLastZ[playerid] = 0.0;
    gVehicleOdoLastTick[playerid] = 0;
    gVehicleOdoLastSaveTick[playerid] = gettime();
    gLastReportAt[playerid] = 0;
    gLastItemTransferAt[playerid] = 0;
    gLastPrivateMessageFrom[playerid] = INVALID_PLAYER_ID;
    gLastPrivateMessageAt[playerid] = 0;
    // Door parameters are per-client: inherit locks from vehicles already in the world.
    for (new ownerid = 0; ownerid < MAX_PLAYERS; ownerid++)
    {
        if (ownerid == playerid || !IsPlayerConnected(ownerid)) continue;
        if (gOwnedVehicleLocked[ownerid] && gOwnedVehicle[ownerid] != INVALID_VEHICLE_ID)
            SetVehicleParamsForPlayer(gOwnedVehicle[ownerid], playerid, 0, 1);
    }
    gInsideHouse[playerid] = false;
    gHouseExitInterior[playerid] = 0;
    gHouseExitWorld[playerid] = 0;
    gPlayerHunger[playerid] = 100;
    gPlayerThirst[playerid] = 100;
    gPlayerStamina[playerid] = 100;
    gHungerTicks[playerid] = 0;
    gThirstTicks[playerid] = 0;
    gPlayerSprinting[playerid] = false;
    gHUDVisible[playerid] = false;
    TogglePlayerSpectating(playerid, true);

    if (gDatabase == DB:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database belum siap. Silakan coba lagi nanti.");
        Kick(playerid);
        return 1;
    }

    if (!IsValidAccountName(gAccountName[playerid]))
    {
        SendClientMessage(playerid, COLOR_RED, "Nama akun hanya boleh memakai huruf, angka, dan underscore.");
        Kick(playerid);
        return 1;
    }

    new banStatus = IsAccountBanned(gAccountName[playerid]);
    if (banStatus != 0)
    {
        SendClientMessage(playerid, COLOR_RED, banStatus < 0 ? "Status ban gagal diperiksa. Hubungi admin." : "Akun ini sedang diblokir dari server.");
        Kick(playerid);
        return 1;
    }

    new query[160];
    format(query, sizeof(query), "SELECT salt, passhash, cash FROM accounts WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database sedang bermasalah. Silakan coba lagi nanti.");
        Kick(playerid);
        return 1;
    }

    if (db_num_rows(result) > 0)
    {
        db_get_field_assoc(result, "salt", gAccountSalt[playerid], 65);
        db_get_field_assoc(result, "passhash", gAccountHash[playerid], 65);
        new cashText[16];
        db_get_field_assoc(result, "cash", cashText, sizeof(cashText));
        gPlayerCash[playerid] = strval(cashText);
        if (gPlayerCash[playerid] < 0) gPlayerCash[playerid] = 0;
        if (gPlayerCash[playerid] > 2000000000) gPlayerCash[playerid] = 2000000000;
        new bankQuery[160];
        format(bankQuery, sizeof(bankQuery), "INSERT OR IGNORE INTO bank_accounts (name, balance) VALUES ('%s', 0)", gAccountName[playerid]);
        new DBResult:bankInsertResult = db_query(gDatabase, bankQuery);
        if (bankInsertResult == DBResult:0)
        {
            db_free_result(result);
            SendClientMessage(playerid, COLOR_RED, "Data bank gagal disiapkan.");
            Kick(playerid);
            return 1;
        }
        db_free_result(bankInsertResult);
        format(bankQuery, sizeof(bankQuery), "SELECT balance FROM bank_accounts WHERE name='%s' LIMIT 1", gAccountName[playerid]);
        new DBResult:bankLoadResult = db_query(gDatabase, bankQuery);
        if (bankLoadResult == DBResult:0 || db_num_rows(bankLoadResult) == 0)
        {
            if (bankLoadResult != DBResult:0) db_free_result(bankLoadResult);
            db_free_result(result);
            SendClientMessage(playerid, COLOR_RED, "Data bank gagal dimuat.");
            Kick(playerid);
            return 1;
        }
        new bankText[16];
        db_get_field_assoc(bankLoadResult, "balance", bankText, sizeof(bankText));
        gPlayerBank[playerid] = strval(bankText);
        if (gPlayerBank[playerid] < 0) gPlayerBank[playerid] = 0;
        if (gPlayerBank[playerid] > 2000000000) gPlayerBank[playerid] = 2000000000;
        db_free_result(bankLoadResult);

        // Create a default needs row for legacy accounts, then load persisted values.
        new needsQuery[192];
        format(needsQuery, sizeof(needsQuery), "INSERT OR IGNORE INTO player_needs (name, hunger, thirst, stamina) VALUES ('%s', 100, 100, 100)", gAccountName[playerid]);
        new DBResult:needsInsertResult = db_query(gDatabase, needsQuery);
        if (needsInsertResult == DBResult:0)
        {
            db_free_result(result);
            SendClientMessage(playerid, COLOR_RED, "Data kebutuhan karakter gagal disiapkan.");
            Kick(playerid);
            return 1;
        }
        db_free_result(needsInsertResult);
        format(needsQuery, sizeof(needsQuery), "SELECT hunger, thirst, stamina FROM player_needs WHERE name='%s' LIMIT 1", gAccountName[playerid]);
        new DBResult:needsLoadResult = db_query(gDatabase, needsQuery);
        if (needsLoadResult == DBResult:0 || db_num_rows(needsLoadResult) == 0)
        {
            if (needsLoadResult != DBResult:0) db_free_result(needsLoadResult);
            db_free_result(result);
            SendClientMessage(playerid, COLOR_RED, "Data kebutuhan karakter gagal dimuat.");
            Kick(playerid);
            return 1;
        }
        new needsText[16];
        db_get_field_assoc(needsLoadResult, "hunger", needsText, sizeof(needsText));
        gPlayerHunger[playerid] = strval(needsText);
        db_get_field_assoc(needsLoadResult, "thirst", needsText, sizeof(needsText));
        gPlayerThirst[playerid] = strval(needsText);
        db_get_field_assoc(needsLoadResult, "stamina", needsText, sizeof(needsText));
        gPlayerStamina[playerid] = strval(needsText);
        db_free_result(needsLoadResult);
        gHungerTicks[playerid] = 0;
        gThirstTicks[playerid] = 0;
        new rateLimitStatus = IsLoginRateLimited(playerid);
        if (rateLimitStatus != 0)
        {
            if (rateLimitStatus > 0)
                SendClientMessage(playerid, COLOR_RED, "Terlalu banyak percobaan login dari koneksi ini. Coba lagi setelah 60 detik.");
            else
                SendClientMessage(playerid, COLOR_RED, "Status keamanan login gagal diperiksa. Silakan coba lagi nanti.");
            db_free_result(result);
            Kick(playerid);
            return 1;
        }
        ShowPasswordDialog(playerid, DIALOG_LOGIN,
            "REPUBLIK ROLEPLAY | LOGIN",
            "Akun ditemukan. Masukkan password untuk melanjutkan.",
            "Masuk", "Keluar");
    }
    else
    {
        ShowPasswordDialog(playerid, DIALOG_REGISTER,
            "REPUBLIK ROLEPLAY | REGISTRASI",
            "Selamat datang! Buat password minimal 6 karakter untuk membuat akun baru.",
            "Daftar", "Keluar");
    }
    db_free_result(result);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    #pragma unused reason
    if (gSpawnTimer[playerid]) KillTimer(gSpawnTimer[playerid]);
    gSpawnTimer[playerid] = 0;
    gSpawnPending[playerid] = false;
    gAuthenticatedSpawned[playerid] = false;
    if (gAuthenticated[playerid])
    {
        FlushVehicleOdometer(playerid);
        SavePlayerAccount(playerid);
        if (GetPlayerState(playerid) == PLAYER_STATE_DRIVER && GetPlayerVehicleID(playerid) == gOwnedVehicle[playerid])
            SaveOwnedVehicleState(playerid, false);
    }
    CancelPlayerWorkMission(playerid);
    if (gOwnedVehicle[playerid] != INVALID_VEHICLE_ID)
    {
        DestroyVehicle(gOwnedVehicle[playerid]);
        gOwnedVehicle[playerid] = INVALID_VEHICLE_ID;
    }
    gOwnedVehicleLocked[playerid] = false;
    DestroyPlayerHUD(playerid);
    gAuthenticated[playerid] = false;
    for (new recipient = 0; recipient < MAX_PLAYERS; recipient++)
        if (gLastPrivateMessageFrom[recipient] == playerid) gLastPrivateMessageFrom[recipient] = INVALID_PLAYER_ID;
    gLastPrivateMessageFrom[playerid] = INVALID_PLAYER_ID;
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    #pragma unused listitem
    if (gAuthenticated[playerid]) return 0;
    if (gDatabase == DB:0) return 0;

    if (dialogid == DIALOG_REGISTER)
    {
        if (!response) { Kick(playerid); return 1; }
        if (strlen(inputtext) < 6 || strlen(inputtext) > 64)
        {
            ShowPasswordDialog(playerid, DIALOG_REGISTER,
                "REPUBLIK ROLEPLAY | REGISTRASI",
                "Password harus 6 sampai 64 karakter. Silakan coba lagi.",
                "Daftar", "Keluar");
            return 1;
        }

        // Generate a 256-bit per-account salt using SQLite's randomblob().
        // This avoids predictable salts derived from tick count, player ID, or
        // Pawn's non-cryptographic random() PRNG. Existing account salts remain
        // untouched; only newly registered accounts use this generation path.
        new saltQuery[] = "SELECT lower(hex(randomblob(32))) AS salt";
        new DBResult:saltResult = db_query(gDatabase, saltQuery);
        if (saltResult == DBResult:0 || db_num_rows(saltResult) == 0)
        {
            if (saltResult != DBResult:0) db_free_result(saltResult);
            SendClientMessage(playerid, COLOR_RED, "Generator keamanan registrasi gagal. Silakan coba lagi nanti.");
            Kick(playerid);
            return 1;
        }
        db_get_field_assoc(saltResult, "salt", gAccountSalt[playerid], sizeof(gAccountSalt[]));
        db_free_result(saltResult);
        if (strlen(gAccountSalt[playerid]) != 64)
        {
            SendClientMessage(playerid, COLOR_RED, "Salt keamanan tidak valid. Registrasi dibatalkan.");
            Kick(playerid);
            return 1;
        }
        SHA256_PassHash(inputtext, gAccountSalt[playerid], gAccountHash[playerid], 65);

        new query[320];
        if (gLegacyPasswordColumn)
        {
            // The previous REPUBLIK schema requires accounts.password NOT NULL.
            // Keep that legacy column populated while the new verifier uses salt/passhash.
            format(query, sizeof(query),
                "INSERT INTO accounts (name, salt, passhash, password, cash) VALUES ('%s','%s','%s','%s',500)",
                gAccountName[playerid], gAccountSalt[playerid], gAccountHash[playerid], gAccountHash[playerid]);
        }
        else
        {
            format(query, sizeof(query),
                "INSERT INTO accounts (name, salt, passhash, cash) VALUES ('%s','%s','%s',500)",
                gAccountName[playerid], gAccountSalt[playerid], gAccountHash[playerid]);
        }

        // Create the account and its bank row atomically. This prevents a
        // half-registered account if either SQLite insert or commit fails.
        new DBResult:registrationBegin = RunDatabaseQuery("BEGIN IMMEDIATE");
        if (registrationBegin == DBResult:0)
        {
            SendClientMessage(playerid, COLOR_RED, "Database sedang sibuk. Silakan coba registrasi kembali.");
            Kick(playerid);
            return 1;
        }
        db_free_result(registrationBegin);

        new DBResult:result = db_query(gDatabase, query);
        if (result == DBResult:0)
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Registrasi gagal karena database bermasalah.");
            Kick(playerid);
            return 1;
        }
        db_free_result(result);

        gPlayerCash[playerid] = 500;
        gPlayerBank[playerid] = 0;
        new bankInsertQuery[160];
        format(bankInsertQuery, sizeof(bankInsertQuery), "INSERT INTO bank_accounts (name, balance) VALUES ('%s', 0)", gAccountName[playerid]);
        new DBResult:newBankResult = db_query(gDatabase, bankInsertQuery);
        if (newBankResult == DBResult:0)
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Rekening bank gagal dibuat. Registrasi dibatalkan.");
            Kick(playerid);
            return 1;
        }
        db_free_result(newBankResult);

        new needsInsertQuery[192];
        format(needsInsertQuery, sizeof(needsInsertQuery), "INSERT INTO player_needs (name, hunger, thirst, stamina) VALUES ('%s', 100, 100, 100)", gAccountName[playerid]);
        new DBResult:newNeedsResult = db_query(gDatabase, needsInsertQuery);
        if (newNeedsResult == DBResult:0)
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Data kebutuhan karakter gagal dibuat. Registrasi dibatalkan.");
            Kick(playerid);
            return 1;
        }
        db_free_result(newNeedsResult);
        // Starter supplies are granted once, only during new-account registration.
        new starterItemsQuery[192];
        format(starterItemsQuery, sizeof(starterItemsQuery), "INSERT INTO player_inventory (name, item_id, quantity) VALUES ('%s', 1, 2)", gAccountName[playerid]);
        new DBResult:starterItemsResult = db_query(gDatabase, starterItemsQuery);
        if (starterItemsResult == DBResult:0)
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Paket awal inventaris gagal dibuat. Registrasi dibatalkan.");
            Kick(playerid);
            return 1;
        }
        db_free_result(starterItemsResult);
        format(starterItemsQuery, sizeof(starterItemsQuery), "INSERT INTO player_inventory (name, item_id, quantity) VALUES ('%s', 2, 2)", gAccountName[playerid]);
        starterItemsResult = db_query(gDatabase, starterItemsQuery);
        if (starterItemsResult == DBResult:0)
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Paket awal inventaris gagal dibuat. Registrasi dibatalkan.");
            Kick(playerid);
            return 1;
        }
        db_free_result(starterItemsResult);
        gPlayerHunger[playerid] = 100;
        gPlayerThirst[playerid] = 100;
        gPlayerStamina[playerid] = 100;
        gHungerTicks[playerid] = 0;
        gThirstTicks[playerid] = 0;

        new DBResult:registrationCommit = RunDatabaseQuery("COMMIT");
        if (registrationCommit == DBResult:0)
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Registrasi gagal disimpan. Silakan hubungi admin.");
            Kick(playerid);
            return 1;
        }
        db_free_result(registrationCommit);
        AuthenticatePlayer(playerid);
        return 1;
    }

    if (dialogid == DIALOG_LOGIN)
    {
        if (!response) { Kick(playerid); return 1; }
        if (strlen(inputtext) == 0 || strlen(inputtext) > 64)
        {
            ShowLoginDialog(playerid);
            return 1;
        }

        new enteredHash[65];
        SHA256_PassHash(inputtext, gAccountSalt[playerid], enteredHash, sizeof(enteredHash));
        if (strcmp(enteredHash, gAccountHash[playerid], false) == 0)
        {
            // Do not authenticate if the persistent throttle record cannot be
            // cleared. Otherwise a stale lock/counter can survive a valid login.
            if (!ClearLoginAttempts(playerid))
            {
                SendClientMessage(playerid, COLOR_RED, "Status keamanan login gagal diperbarui. Silakan coba lagi nanti.");
                Kick(playerid);
                return 1;
            }
            gLoginAttempts[playerid] = 0;
            AuthenticatePlayer(playerid);
        }
        else
        {
            if (!RecordFailedLogin(playerid))
            {
                // Fail closed: do not allow repeated guesses when the persistent
                // throttle cannot record this failed authentication attempt.
                SendClientMessage(playerid, COLOR_RED, "Keamanan login sedang bermasalah. Silakan coba lagi nanti.");
                Kick(playerid);
                return 1;
            }
            gLoginAttempts[playerid]++;
            if (gLoginAttempts[playerid] >= 5)
            {
                SendClientMessage(playerid, COLOR_RED, "Terlalu banyak percobaan login. Koneksi ditutup.");
                Kick(playerid);
                return 1;
            }
            ShowLoginDialog(playerid);
            SendClientMessage(playerid, COLOR_RED, "Password salah. Silakan coba kembali.");
        }
        return 1;
    }
    return 0;
}

public OnPlayerSpawn(playerid)
{
    if (gWorkMissionActive[playerid]) CancelPlayerWorkMission(playerid);
    if (!gAuthenticated[playerid])
    {
        TogglePlayerSpectating(playerid, true);
        return 1;
    }
    gAuthenticatedSpawned[playerid] = true;
    gSpawnPending[playerid] = false;
    if (gSpawnTimer[playerid]) KillTimer(gSpawnTimer[playerid]);
    gSpawnTimer[playerid] = 0;
    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, gPlayerCash[playerid]);
    if (gHasSavedSpawn[playerid])
    {
        SetPlayerInterior(playerid, gSavedSpawnInterior[playerid]);
        SetPlayerVirtualWorld(playerid, gSavedSpawnWorld[playerid]);
        SetPlayerPos(playerid, gSavedSpawnX[playerid], gSavedSpawnY[playerid], gSavedSpawnZ[playerid]);
        SetPlayerFacingAngle(playerid, gSavedSpawnAngle[playerid]);
    }
    else
    {
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
    }
    CreatePlayerHUD(playerid);
    RefreshPlayerHUD(playerid);
    return 1;
}

public OnPlayerEnterCheckpoint(playerid)
{
    if (!gAuthenticated[playerid] || !gWorkMissionActive[playerid]) return 1;
    if (GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Selesaikan misi di dunia luar yang benar.");
        return 1;
    }
    if (GetPlayerDistanceFromPoint(playerid, gWorkMissionX[playerid], gWorkMissionY[playerid], gWorkMissionZ[playerid]) > 8.0)
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu belum berada di lokasi tujuan.");
        return 1;
    }
    // Reject instant checkpoint completion; GetTickCount subtraction is wrap-safe for short missions.
    if (GetTickCount() - gWorkMissionStartedAt[playerid] < 10000)
    {
        SendClientMessage(playerid, COLOR_RED, "Misi terlalu cepat diselesaikan. Lanjutkan perjalanan terlebih dahulu.");
        return 1;
    }
    CancelPlayerWorkMission(playerid);
    CompletePlayerWork(playerid);
    return 1;
}

public OnVehicleDamageStatusUpdate(vehicleid, playerid)
{
    #pragma unused playerid
    for (new ownerid = 0; ownerid < MAX_PLAYERS; ownerid++)
    {
        if (!gAuthenticated[ownerid] || gOwnedVehicle[ownerid] != vehicleid) continue;
        new panels, doors, lights, tires;
        GetVehicleDamageStatus(vehicleid, panels, doors, lights, tires);
        new query[320];
        format(query, sizeof(query), "UPDATE vehicle_damage SET panels=%d,doors=%d,lights=%d,tires=%d,updated_at=%d WHERE name='%s'", panels, doors, lights, tires, gettime(), gAccountName[ownerid]);
        new DBResult:result = RunDatabaseQuery(query);
        if (result != DBResult:0) db_free_result(result);
        break;
    }
    return 1;
}

public OnPlayerUpdate(playerid)
{
    if (gAuthenticated[playerid] && gOwnedVehicle[playerid] != INVALID_VEHICLE_ID &&
        GetPlayerState(playerid) == PLAYER_STATE_DRIVER &&
        GetPlayerVehicleID(playerid) == gOwnedVehicle[playerid])
    {
        new engine, lights, alarm, doors, bonnet, boot, objective;
        GetVehicleParamsEx(gOwnedVehicle[playerid], engine, lights, alarm, doors, bonnet, boot, objective);
        new now = gettime();
        if (engine == 1)
        {
            if (gVehicleOdoLastTick[playerid] == 0)
            {
                GetVehiclePos(gOwnedVehicle[playerid], gVehicleOdoLastX[playerid], gVehicleOdoLastY[playerid], gVehicleOdoLastZ[playerid]);
                gVehicleOdoLastTick[playerid] = now;
            }
            else if (now - gVehicleOdoLastTick[playerid] >= 5)
            {
                new Float:x, Float:y, Float:z;
                GetVehiclePos(gOwnedVehicle[playerid], x, y, z);
                new Float:dx = x - gVehicleOdoLastX[playerid];
                new Float:dy = y - gVehicleOdoLastY[playerid];
                new Float:dz = z - gVehicleOdoLastZ[playerid];
                new Float:distance = floatsqroot(dx * dx + dy * dy + dz * dz);
                // Ignore implausible position jumps instead of counting teleports as mileage.
                if (distance <= 350.0) gVehicleOdoPendingMeters[playerid] += distance;
                gVehicleOdoLastX[playerid] = x;
                gVehicleOdoLastY[playerid] = y;
                gVehicleOdoLastZ[playerid] = z;
                gVehicleOdoLastTick[playerid] = now;
            }
            if (now - gVehicleOdoLastSaveTick[playerid] >= 60 &&
                gVehicleOdoPendingMeters[playerid] >= 1.0)
            {
                FlushVehicleOdometer(playerid);
                gVehicleOdoLastSaveTick[playerid] = now;
            }
        }
        else
        {
            gVehicleOdoLastTick[playerid] = 0;
        }
        if (engine == 1 && now - gVehicleFuelTick[playerid] >= 60)
        {
            gVehicleFuelTick[playerid] = now;
            new bool:fuelSaved = false;
            new nextFuel = gOwnedVehicleFuel[playerid];
            new DBResult:fuelBeginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
            if (fuelBeginResult != DBResult:0)
            {
                db_free_result(fuelBeginResult);
                new fuelReadQuery[192], fuelText[16];
                format(fuelReadQuery, sizeof(fuelReadQuery), "SELECT fuel FROM vehicle_maintenance WHERE name='%s' LIMIT 1", gAccountName[playerid]);
                new DBResult:fuelReadResult = RunDatabaseQuery(fuelReadQuery);
                if (fuelReadResult != DBResult:0 && db_num_rows(fuelReadResult) == 1)
                {
                    db_get_field_assoc(fuelReadResult, "fuel", fuelText, sizeof(fuelText));
                    nextFuel = strval(fuelText);
                    db_free_result(fuelReadResult);
                    if (nextFuel < 0) nextFuel = 0;
                    if (nextFuel > 100) nextFuel = 100;
                    if (nextFuel > 0) nextFuel--;
                    new fuelUpdateQuery[192];
                    format(fuelUpdateQuery, sizeof(fuelUpdateQuery), "UPDATE vehicle_maintenance SET fuel=%d,updated_at=%d WHERE name='%s'", nextFuel, now, gAccountName[playerid]);
                    new DBResult:fuelUpdateResult = RunDatabaseQuery(fuelUpdateQuery);
                    if (fuelUpdateResult != DBResult:0)
                    {
                        db_free_result(fuelUpdateResult);
                        new DBResult:fuelCommitResult = RunDatabaseQuery("COMMIT");
                        if (fuelCommitResult != DBResult:0)
                        {
                            db_free_result(fuelCommitResult);
                            fuelSaved = true;
                        }
                        else RollbackDatabaseTransaction();
                    }
                    else RollbackDatabaseTransaction();
                }
                else
                {
                    if (fuelReadResult != DBResult:0) db_free_result(fuelReadResult);
                    RollbackDatabaseTransaction();
                }
            }
            if (fuelSaved)
            {
                gOwnedVehicleFuel[playerid] = nextFuel;
                if (gOwnedVehicleFuel[playerid] <= 0)
                {
                    SetVehicleParamsEx(gOwnedVehicle[playerid], 0, lights, alarm, doors, bonnet, boot, objective);
                    SendClientMessage(playerid, COLOR_RED, "Bensin habis. Mesin kendaraan otomatis mati.");
                }
            }
            else
            {
                SetVehicleParamsEx(gOwnedVehicle[playerid], 0, lights, alarm, doors, bonnet, boot, objective);
                SendClientMessage(playerid, COLOR_RED, "Gagal menyimpan konsumsi BBM. Mesin dimatikan untuk mencegah data bahan bakar tidak sinkron.");
            }
        }
    }
    else if (gAuthenticated[playerid] && gVehicleOdoLastTick[playerid] != 0)
    {
        gVehicleOdoLastTick[playerid] = 0;
    }
    if (gAuthenticated[playerid] && gOwnedVehicle[playerid] != INVALID_VEHICLE_ID &&
        gVehicleOdoPendingMeters[playerid] >= 1.0 &&
        gettime() - gVehicleOdoLastSaveTick[playerid] >= 60)
    {
        FlushVehicleOdometer(playerid);
        gVehicleOdoLastSaveTick[playerid] = gettime();
    }
    if (gAuthenticated[playerid] && gHUDVisible[playerid])
    {
        new keys, updown, leftright;
        GetPlayerKeys(playerid, keys, updown, leftright);
        gPlayerSprinting[playerid] = (GetPlayerState(playerid) == PLAYER_STATE_ONFOOT && (keys & KEY_SPRINT) != 0 && (updown != 0 || leftright != 0));
        RefreshPlayerHUD(playerid);
    }
    return 1;
}

stock GetStaffLevel(playerid)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS || !IsPlayerConnected(playerid) || !gAuthenticated[playerid]) return 0;
    if (IsPlayerAdmin(playerid)) return 4;
    if (gDatabase == DB:0) return 0;
    new query[192], levelText[8];
    format(query, sizeof(query), "SELECT level FROM staff_roles WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0) return 0;
    if (db_num_rows(result) != 1) { db_free_result(result); return 0; }
    db_get_field_assoc(result, "level", levelText, sizeof(levelText));
    new level = strval(levelText);
    db_free_result(result);
    return level;
}

stock IsAccountBanned(const accountName[])
{
    if (gDatabase == DB:0) return 0;
    new query[256], expiryText[24];
    format(query, sizeof(query), "SELECT expires_at FROM player_punishments WHERE target_name='%s' AND punishment_type='ban' AND active=1 ORDER BY punishment_id DESC LIMIT 1", accountName);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0) return -1;
    if (db_num_rows(result) == 0) { db_free_result(result); return 0; }
    db_get_field_assoc(result, "expires_at", expiryText, sizeof(expiryText));
    new expiry = strval(expiryText);
    db_free_result(result);
    if (expiry != 0 && expiry <= gettime())
    {
        format(query, sizeof(query), "UPDATE player_punishments SET active=0 WHERE target_name='%s' AND punishment_type='ban' AND active=1 AND expires_at>0 AND expires_at<=%d", accountName, gettime());
        new DBResult:expireResult = RunDatabaseQuery(query);
        if (expireResult != DBResult:0) db_free_result(expireResult);
        return 0;
    }
    return 1;
}

stock IsAccountMuted(const accountName[])
{
    if (gDatabase == DB:0) return 0;
    new query[256], expiryText[24];
    format(query, sizeof(query), "SELECT expires_at FROM player_punishments WHERE target_name='%s' AND punishment_type='mute' AND active=1 ORDER BY punishment_id DESC LIMIT 1", accountName);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0) return 0;
    if (db_num_rows(result) == 0) { db_free_result(result); return 0; }
    db_get_field_assoc(result, "expires_at", expiryText, sizeof(expiryText));
    new expiry = strval(expiryText);
    db_free_result(result);
    if (expiry != 0 && expiry <= gettime())
    {
        format(query, sizeof(query), "UPDATE player_punishments SET active=0 WHERE target_name='%s' AND punishment_type='mute' AND active=1 AND expires_at>0 AND expires_at<=%d", accountName, gettime());
        new DBResult:expireResult = RunDatabaseQuery(query);
        if (expireResult != DBResult:0) db_free_result(expireResult);
        return 0;
    }
    return 1;
}

stock RecordAdminAudit(const actor[], const target[], const action[], const reason[], duration)
{
    if (gDatabase == DB:0) return 0;
    new query[640];
    format(query, sizeof(query), "INSERT INTO admin_audit(actor_name,target_name,action,reason,duration_seconds,created_at) VALUES('%s','%s','%s','%s',%d,%d)",
        actor, target, action, reason, duration, gettime());
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0) return 0;
    db_free_result(result);
    return 1;
}

stock BeginAdminAction()
{
    if (gDatabase == DB:0) return 0;
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0) return 0;
    db_free_result(beginResult);
    return 1;
}

stock CommitAdminAction()
{
    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        return 0;
    }
    db_free_result(commitResult);
    return 1;
}

stock ParseModerationArguments(const commandText[], const prefix[], &targetid, &duration, reason[], reasonSize)
{
    new prefixLength = strlen(prefix);
    for (new i = 0; i < prefixLength; i++)
        if (tolower(commandText[i]) != tolower(prefix[i])) return 0;
    if (commandText[prefixLength] != ' ') return 0;
    new index = prefixLength + 1, start = index;
    while (commandText[index] >= '0' && commandText[index] <= '9') index++;
    if (index == start || index - start >= 12) return 0;
    new targetText[12];
    strmid(targetText, commandText, start, index, sizeof(targetText));
    while (commandText[index] == ' ') index++;
    start = index;
    while (commandText[index] >= '0' && commandText[index] <= '9') index++;
    if (index == start || index - start >= 12) return 0;
    new durationText[12];
    strmid(durationText, commandText, start, index, sizeof(durationText));
    while (commandText[index] == ' ') index++;
    if (commandText[index] == EOS) return 0;
    targetid = strval(targetText);
    duration = strval(durationText);
    new rawReason[128];
    strmid(rawReason, commandText, index, strlen(commandText), sizeof(rawReason));
    return EscapeReportText(rawReason, reason, reasonSize) && strlen(reason) >= 3 && strlen(reason) <= 120;
}

stock ProcessAdminCommands(playerid, const cmdtext[])
{
    new level = GetStaffLevel(playerid);
    if (strcmp(cmdtext, "/adminlevel", true) == 0)
    {
        new message[80];
        format(message, sizeof(message), "Level staff kamu: %d (0 pemain, 1 helper, 2 moderator, 3 admin, 4 owner/RCON).", level);
        SendClientMessage(playerid, COLOR_GREEN, message);
        return 1;
    }
    new targetid, duration, reason[128], query[512], targetName[MAX_PLAYER_NAME + 1];
    if (ParseTwoIntegerArguments(cmdtext, "/setadmin", targetid, duration))
    {
        if (!IsPlayerAdmin(playerid)) { SendClientMessage(playerid, COLOR_RED, "Hanya RCON yang dapat mengatur level staff."); return 1; }
        if (targetid < 0 || targetid >= MAX_PLAYERS || !IsPlayerConnected(targetid) || !gAuthenticated[targetid] || duration < 0 || duration > 3)
        { SendClientMessage(playerid, COLOR_RED, "Format: /setadmin [playerid] [level 0-3]. Target harus sudah login."); return 1; }
        if (targetid == playerid) { SendClientMessage(playerid, COLOR_RED, "Level RCON tidak dapat diubah melalui perintah ini."); return 1; }
        if (!BeginAdminAction()) { SendClientMessage(playerid, COLOR_RED, "Database sibuk; level staff tidak diubah."); return 1; }
        if (duration == 0) format(query, sizeof(query), "DELETE FROM staff_roles WHERE name='%s'", gAccountName[targetid]);
        else format(query, sizeof(query), "INSERT OR REPLACE INTO staff_roles(name,level,assigned_by) VALUES('%s',%d,'%s')", gAccountName[targetid], duration, gAccountName[playerid]);
        new DBResult:roleResult = RunDatabaseQuery(query);
        if (roleResult == DBResult:0)
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Perubahan level staff gagal disimpan.");
            return 1;
        }
        db_free_result(roleResult);
        format(reason, sizeof(reason), "level=%d", duration);
        if (!RecordAdminAudit(gAccountName[playerid], gAccountName[targetid], "setadmin", reason, 0))
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Audit gagal dicatat; perubahan level dibatalkan.");
            return 1;
        }
        if (!CommitAdminAction())
        {
            SendClientMessage(playerid, COLOR_RED, "Transaksi level staff gagal diselesaikan.");
            return 1;
        }
        GetPlayerName(targetid, targetName, sizeof(targetName));
        SendClientMessage(playerid, COLOR_GREEN, "Level staff berhasil diperbarui.");
        SendClientMessage(targetid, COLOR_GREEN, "Level staff akunmu telah diperbarui.");
        return 1;
    }
    if (strfind(cmdtext, "/setadmin", true) == 0)
    { SendClientMessage(playerid, COLOR_RED, "Format: /setadmin [playerid] [level 0-3]."); return 1; }
    if (ParseModerationArguments(cmdtext, "/mute", targetid, duration, reason, sizeof(reason)))
    {
        if (level < 2) { SendClientMessage(playerid, COLOR_RED, "Perintah ini memerlukan level moderator (2)."); return 1; }
        if (targetid < 0 || targetid >= MAX_PLAYERS || !IsPlayerConnected(targetid) || !gAuthenticated[targetid] || targetid == playerid || duration < 1 || duration > 10080)
        { SendClientMessage(playerid, COLOR_RED, "Format: /mute [playerid] [menit 1-10080] [alasan]."); return 1; }
        if (GetStaffLevel(targetid) >= level) { SendClientMessage(playerid, COLOR_RED, "Tidak dapat memberi hukuman kepada staff setingkat/lebih tinggi."); return 1; }
        if (!BeginAdminAction()) { SendClientMessage(playerid, COLOR_RED, "Database sibuk; mute tidak diterapkan."); return 1; }
        format(query, sizeof(query), "INSERT INTO player_punishments(target_name,punishment_type,reason,actor_name,created_at,expires_at) VALUES('%s','mute','%s','%s',%d,%d)",
            gAccountName[targetid], reason, gAccountName[playerid], gettime(), gettime() + duration * 60);
        new DBResult:muteResult = RunDatabaseQuery(query);
        if (muteResult == DBResult:0)
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Mute gagal disimpan.");
            return 1;
        }
        db_free_result(muteResult);
        if (!RecordAdminAudit(gAccountName[playerid], gAccountName[targetid], "mute", reason, duration * 60))
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Audit mute gagal; hukuman dibatalkan.");
            return 1;
        }
        if (!CommitAdminAction())
        {
            SendClientMessage(playerid, COLOR_RED, "Transaksi mute gagal diselesaikan.");
            return 1;
        }
        SendClientMessage(targetid, COLOR_RED, "Kamu dibisukan oleh staff untuk sementara waktu.");
        SendClientMessage(playerid, COLOR_GREEN, "Mute berhasil diterapkan.");
        return 1;
    }
    if (strfind(cmdtext, "/mute", true) == 0)
    { SendClientMessage(playerid, COLOR_RED, "Format: /mute [playerid] [menit] [alasan]."); return 1; }
    if (ParseTwoIntegerArguments(cmdtext, "/unmute", targetid, duration))
    {
        if (level < 2) { SendClientMessage(playerid, COLOR_RED, "Perintah ini memerlukan level moderator (2)."); return 1; }
        if (targetid < 0 || targetid >= MAX_PLAYERS || !IsPlayerConnected(targetid) || !gAuthenticated[targetid])
        { SendClientMessage(playerid, COLOR_RED, "Target tidak valid."); return 1; }
        if (!BeginAdminAction()) { SendClientMessage(playerid, COLOR_RED, "Database sibuk; unmute dibatalkan."); return 1; }
        format(query, sizeof(query), "UPDATE player_punishments SET active=0 WHERE target_name='%s' AND punishment_type='mute' AND active=1", gAccountName[targetid]);
        new DBResult:unmuteResult = RunDatabaseQuery(query);
        if (unmuteResult == DBResult:0)
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Unmute gagal.");
            return 1;
        }
        db_free_result(unmuteResult);
        if (!RecordAdminAudit(gAccountName[playerid], gAccountName[targetid], "unmute", "manual", 0))
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Audit unmute gagal; perubahan dibatalkan.");
            return 1;
        }
        if (!CommitAdminAction())
        {
            SendClientMessage(playerid, COLOR_RED, "Transaksi unmute gagal diselesaikan.");
            return 1;
        }
        SendClientMessage(targetid, COLOR_GREEN, "Mute akunmu telah dicabut.");
        SendClientMessage(playerid, COLOR_GREEN, "Mute berhasil dicabut.");
        return 1;
    }
    if (strfind(cmdtext, "/unmute", true) == 0)
    { SendClientMessage(playerid, COLOR_RED, "Format: /unmute [playerid] 0."); return 1; }
    if (ParseModerationArguments(cmdtext, "/ban", targetid, duration, reason, sizeof(reason)))
    {
        if (level < 3) { SendClientMessage(playerid, COLOR_RED, "Perintah ini memerlukan level admin (3)."); return 1; }
        if (targetid < 0 || targetid >= MAX_PLAYERS || !IsPlayerConnected(targetid) || !gAuthenticated[targetid] || targetid == playerid || duration < 1 || duration > 8760)
        { SendClientMessage(playerid, COLOR_RED, "Format: /ban [playerid] [jam 1-8760] [alasan]."); return 1; }
        if (GetStaffLevel(targetid) >= level) { SendClientMessage(playerid, COLOR_RED, "Tidak dapat memblokir staff setingkat/lebih tinggi."); return 1; }
        if (!BeginAdminAction()) { SendClientMessage(playerid, COLOR_RED, "Database sibuk; ban tidak diterapkan."); return 1; }
        format(query, sizeof(query), "INSERT INTO player_punishments(target_name,punishment_type,reason,actor_name,created_at,expires_at) VALUES('%s','ban','%s','%s',%d,%d)",
            gAccountName[targetid], reason, gAccountName[playerid], gettime(), gettime() + duration * 3600);
        new DBResult:banResult = RunDatabaseQuery(query);
        if (banResult == DBResult:0)
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Ban gagal disimpan.");
            return 1;
        }
        db_free_result(banResult);
        if (!RecordAdminAudit(gAccountName[playerid], gAccountName[targetid], "ban", reason, duration * 3600))
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Audit ban gagal; hukuman dibatalkan.");
            return 1;
        }
        if (!CommitAdminAction())
        {
            SendClientMessage(playerid, COLOR_RED, "Transaksi ban gagal diselesaikan.");
            return 1;
        }
        SendClientMessage(targetid, COLOR_RED, "Akunmu diblokir sementara oleh staff.");
        SendClientMessage(playerid, COLOR_GREEN, "Ban tersimpan. Pemain akan dikeluarkan.");
        Kick(targetid);
        return 1;
    }
    if (strfind(cmdtext, "/ban", true) == 0)
    { SendClientMessage(playerid, COLOR_RED, "Format: /ban [playerid] [jam] [alasan]."); return 1; }
    if (GetCommandArgument(cmdtext, "/unban", targetName, sizeof(targetName)))
    {
        if (level < 4) { SendClientMessage(playerid, COLOR_RED, "Unban memerlukan RCON/owner."); return 1; }
        if (!IsValidAccountName(targetName)) { SendClientMessage(playerid, COLOR_RED, "Format: /unban [nama akun]."); return 1; }
        if (!BeginAdminAction()) { SendClientMessage(playerid, COLOR_RED, "Database sibuk; unban dibatalkan."); return 1; }
        format(query, sizeof(query), "UPDATE player_punishments SET active=0 WHERE target_name='%s' AND punishment_type='ban' AND active=1", targetName);
        new DBResult:unbanResult = RunDatabaseQuery(query);
        if (unbanResult == DBResult:0)
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Unban gagal.");
            return 1;
        }
        db_free_result(unbanResult);
        if (!RecordAdminAudit(gAccountName[playerid], targetName, "unban", "manual", 0))
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Audit unban gagal; perubahan dibatalkan.");
            return 1;
        }
        if (!CommitAdminAction())
        {
            SendClientMessage(playerid, COLOR_RED, "Transaksi unban gagal diselesaikan.");
            return 1;
        }
        SendClientMessage(playerid, COLOR_GREEN, "Ban akun berhasil dicabut.");
        return 1;
    }
    if (strfind(cmdtext, "/unban", true) == 0)
    { SendClientMessage(playerid, COLOR_RED, "Format: /unban [nama akun]."); return 1; }
    if (ParseModerationArguments(cmdtext, "/kick", targetid, duration, reason, sizeof(reason)))
    {
        if (level < 2) { SendClientMessage(playerid, COLOR_RED, "Kick memerlukan level moderator (2)."); return 1; }
        if (targetid < 0 || targetid >= MAX_PLAYERS || !IsPlayerConnected(targetid) || !gAuthenticated[targetid] || targetid == playerid)
        { SendClientMessage(playerid, COLOR_RED, "Format: /kick [playerid] [angka 0] [alasan]."); return 1; }
        if (GetStaffLevel(targetid) >= level) { SendClientMessage(playerid, COLOR_RED, "Tidak dapat kick staff setingkat/lebih tinggi."); return 1; }
        if (!RecordAdminAudit(gAccountName[playerid], gAccountName[targetid], "kick", reason, 0))
        { SendClientMessage(playerid, COLOR_RED, "Audit kick gagal; pemain tidak dikeluarkan."); return 1; }
        SendClientMessage(targetid, COLOR_RED, "Kamu dikeluarkan dari server oleh staff.");
        Kick(targetid);
        SendClientMessage(playerid, COLOR_GREEN, "Pemain berhasil dikeluarkan.");
        return 1;
    }
    if (strfind(cmdtext, "/kick", true) == 0)
    { SendClientMessage(playerid, COLOR_RED, "Format: /kick [playerid] [0] [alasan]."); return 1; }
    if (strcmp(cmdtext, "/adminhistory", true) == 0)
    {
        if (level < 3) { SendClientMessage(playerid, COLOR_RED, "Riwayat admin memerlukan level 3."); return 1; }
        new DBResult:historyResult = RunDatabaseQuery("SELECT actor_name,target_name,action,reason FROM admin_audit ORDER BY audit_id DESC LIMIT 5");
        if (historyResult == DBResult:0) { SendClientMessage(playerid, COLOR_RED, "Audit tidak dapat dibaca."); return 1; }
        SendClientMessage(playerid, COLOR_GREEN, "===== 5 TINDAKAN ADMIN TERBARU =====");
        if (db_num_rows(historyResult) == 0) SendClientMessage(playerid, COLOR_GREY, "Belum ada tindakan admin.");
        else
        {
            new actor[25], target[25], action[16], auditReason[64], line[144];
            do {
                db_get_field_assoc(historyResult, "actor_name", actor, sizeof(actor));
                db_get_field_assoc(historyResult, "target_name", target, sizeof(target));
                db_get_field_assoc(historyResult, "action", action, sizeof(action));
                db_get_field_assoc(historyResult, "reason", auditReason, sizeof(auditReason));
                format(line, sizeof(line), "%s: %s %s (%s)", actor, action, target, auditReason);
                SendClientMessage(playerid, COLOR_WHITE, line);
            } while (db_next_row(historyResult));
        }
        db_free_result(historyResult);
        return 1;
    }
    return 0;
}

public OnPlayerText(playerid, text[])
{
    if (!gAuthenticated[playerid]) return 0;
    if (IsAccountMuted(gAccountName[playerid]))
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu sedang mute dan tidak dapat menggunakan chat publik.");
        return 0;
    }
    if (strlen(text) == 0) return 0;
    new message[144];
    format(message, sizeof(message), "%s berkata: %s", gAccountName[playerid], text);
    SendLocalRoleplayMessage(playerid, message, 20.0);
    return 0;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!gAuthenticated[playerid]) return 0;
    if (strcmp(cmdtext, "/spawn", true) == 0)
    {
        if (gSpawnTimer[playerid]) KillTimer(gSpawnTimer[playerid]);
        gSpawnTimer[playerid] = 0;
        gSpawnPending[playerid] = true;
        gAuthenticatedSpawned[playerid] = false;
        gSpawnAttempts[playerid] = 0;
        TogglePlayerSpectating(playerid, false);
        if (!ScheduleAuthenticatedSpawn(playerid, 250))
            SpawnAuthenticatedPlayer(playerid);
        SendClientMessage(playerid, COLOR_GREEN, "Permintaan spawn kota dikirim.");
        return 1;
    }
    if (ProcessAdminCommands(playerid, cmdtext)) return 1;

    if (strcmp(cmdtext, "/help", true) == 0)
    {
        SendClientMessage(playerid, COLOR_GREEN, "REPUBLIK ROLEPLAY | Perintah dasar:");
        SendClientMessage(playerid, COLOR_WHITE, "/stats - status akun | /balance - saldo");
        SendClientMessage(playerid, COLOR_WHITE, "/deposit [jumlah] | /withdraw [jumlah]");
        SendClientMessage(playerid, COLOR_WHITE, "/pay [playerid] [jumlah] - transfer uang dekat pemain");
        SendClientMessage(playerid, COLOR_WHITE, "/pm [playerid] [pesan] | /reply [pesan] - pesan pribadi");
        SendClientMessage(playerid, COLOR_WHITE, "/profile | /setage [18-80] | /setgender [male/female]");
        SendClientMessage(playerid, COLOR_WHITE, "/setorigin [1-6] - ubah asal karakter");
        SendClientMessage(playerid, COLOR_WHITE, "/inventory | /useitem [1-3] - inventaris & gunakan item");
        SendClientMessage(playerid, COLOR_WHITE, "/giveitem [playerid] [itemid] [jumlah] - berikan item ke pemain dekat");
        SendClientMessage(playerid, COLOR_WHITE, "/job - lihat pekerjaan | /job [1-3] - pilih pekerjaan");
        SendClientMessage(playerid, COLOR_WHITE, "/work - misi checkpoint, upah, dan XP pekerjaan");
        SendClientMessage(playerid, COLOR_WHITE, "/factions - daftar organisasi | /faction - status keanggotaan");
        SendClientMessage(playerid, COLOR_WHITE, "/setfaction [playerid] [factionid] [rank] - admin RCON");
        SendClientMessage(playerid, COLOR_WHITE, "/buyvehicle [model] - beli kendaraan ($150.000)");
        SendClientMessage(playerid, COLOR_WHITE, "/garage - lihat garasi | /takevehicle - keluarkan | /storevehicle - simpan kendaraan");
        SendClientMessage(playerid, COLOR_WHITE, "/myvehicle - keluarkan kendaraan di lokasi parkir terakhir | /park - simpan lokasi");
        SendClientMessage(playerid, COLOR_WHITE, "/lockvehicle | /unlockvehicle - kunci/buka kendaraan pribadi dalam jarak dekat");
        SendClientMessage(playerid, COLOR_WHITE, "/vehinfo - lihat kondisi kendaraan | /vehservice - riwayat servis kendaraan");
        SendClientMessage(playerid, COLOR_WHITE, "/repairvehicle - perbaiki kendaraan di Pay 'n' Spray Los Santos");
        SendClientMessage(playerid, COLOR_WHITE, "/engine - hidupkan/matikan mesin kendaraan pribadi saat mengemudi");
        SendClientMessage(playerid, COLOR_WHITE, "/sellvehicle - jual kendaraan dengan harga 50%");
        SendClientMessage(playerid, COLOR_WHITE, "/business - daftar bisnis | /buybiz [ID] - beli di lokasi bisnis");
        SendClientMessage(playerid, COLOR_WHITE, "/bizdeposit [jumlah] | /bizwithdraw [jumlah] - kelola kas bisnis");
        SendClientMessage(playerid, COLOR_WHITE, "/shop [ID bisnis] - lihat katalog | /buyitem [ID item] [jumlah] - belanja di toko");
        SendClientMessage(playerid, COLOR_WHITE, "/buyhouse - beli rumah di lokasi balai kota ($50.000)");
        SendClientMessage(playerid, COLOR_WHITE, "/myhouse - lihat status kepemilikan rumah");
        SendClientMessage(playerid, COLOR_WHITE, "/enterhouse | /exithouse - masuk/keluar rumah");
        SendClientMessage(playerid, COLOR_WHITE, "/me /do /try /b /low /shout - chat roleplay lokal");
        SendClientMessage(playerid, COLOR_WHITE, "/report [pesan] - kirim laporan ke admin");
        SendClientMessage(playerid, COLOR_WHITE, "/adminlevel - lihat level staff | /setadmin [id] [0-3] - RCON");
        SendClientMessage(playerid, COLOR_WHITE, "/mute [id] [menit] [alasan] | /unmute [id] 0");
        SendClientMessage(playerid, COLOR_WHITE, "/kick [id] [0] [alasan] | /ban [id] [jam] [alasan] | /unban [nama]");
        SendClientMessage(playerid, COLOR_WHITE, "/adminhistory - audit tindakan staff");
        return 1;
    }
    new privateMessage[128], privateTarget;
    if (ParsePrivateMessageArguments(cmdtext, "/pm", privateTarget, privateMessage, sizeof(privateMessage)))
    {
        SendPrivateMessage(playerid, privateTarget, privateMessage);
        return 1;
    }
    if (strcmp(cmdtext, "/pm", true) == 0 || strfind(cmdtext, "/pm ", true) == 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Format: /pm [playerid] [pesan]");
        return 1;
    }
    if (GetCommandArgument(cmdtext, "/reply", privateMessage, sizeof(privateMessage)))
    {
        privateTarget = gLastPrivateMessageFrom[playerid];
        if (privateTarget == INVALID_PLAYER_ID || !IsPlayerConnected(privateTarget) || !gAuthenticated[privateTarget])
        {
            SendClientMessage(playerid, COLOR_RED, "Tidak ada pesan pribadi yang bisa dibalas.");
            return 1;
        }
        SendPrivateMessage(playerid, privateTarget, privateMessage);
        return 1;
    }
    if (strcmp(cmdtext, "/reply", true) == 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Format: /reply [pesan]");
        return 1;
    }
    new reportText[128];
    if (GetCommandArgument(cmdtext, "/report", reportText, sizeof(reportText)))
    {
        SubmitPlayerReport(playerid, reportText);
        return 1;
    }
    if (strcmp(cmdtext, "/reports", true) == 0)
    {
        if (!IsPlayerAdmin(playerid))
        {
            SendClientMessage(playerid, COLOR_RED, "Perintah ini khusus admin RCON.");
            return 1;
        }
        ShowOpenPlayerReports(playerid);
        return 1;
    }
    new reportIdText[16];
    if (GetCommandArgument(cmdtext, "/reportclose", reportIdText, sizeof(reportIdText)))
    {
        if (!IsPlayerAdmin(playerid))
        {
            SendClientMessage(playerid, COLOR_RED, "Perintah ini khusus admin RCON.");
            return 1;
        }
        if (!IsPositiveInteger(reportIdText))
        {
            SendClientMessage(playerid, COLOR_RED, "Format: /reportclose [ID laporan]");
            return 1;
        }
        ClosePlayerReport(playerid, strval(reportIdText));
        return 1;
    }

    new roleplayText[128];
    if (GetCommandArgument(cmdtext, "/me", roleplayText, sizeof(roleplayText)))
    {
        new roleplayMessage[144];
        format(roleplayMessage, sizeof(roleplayMessage), "* %s %s", gAccountName[playerid], roleplayText);
        SendLocalRoleplayMessage(playerid, roleplayMessage, 20.0);
        return 1;
    }
    if (GetCommandArgument(cmdtext, "/do", roleplayText, sizeof(roleplayText)))
    {
        new roleplayMessage[144];
        format(roleplayMessage, sizeof(roleplayMessage), "* %s ((%s))", roleplayText, gAccountName[playerid]);
        SendLocalRoleplayMessage(playerid, roleplayMessage, 20.0);
        return 1;
    }
    if (GetCommandArgument(cmdtext, "/try", roleplayText, sizeof(roleplayText)))
    {
        new roleplayMessage[144];
        if (random(2) == 1)
            format(roleplayMessage, sizeof(roleplayMessage), "* %s mencoba %s dan berhasil.", gAccountName[playerid], roleplayText);
        else
            format(roleplayMessage, sizeof(roleplayMessage), "* %s mencoba %s tetapi gagal.", gAccountName[playerid], roleplayText);
        SendLocalRoleplayMessage(playerid, roleplayMessage, 20.0);
        return 1;
    }
    if (GetCommandArgument(cmdtext, "/b", roleplayText, sizeof(roleplayText)))
    {
        new roleplayMessage[144];
        format(roleplayMessage, sizeof(roleplayMessage), "(( %s: %s ))", gAccountName[playerid], roleplayText);
        SendLocalRoleplayMessage(playerid, roleplayMessage, 20.0);
        return 1;
    }
    if (GetCommandArgument(cmdtext, "/low", roleplayText, sizeof(roleplayText)))
    {
        new roleplayMessage[144];
        format(roleplayMessage, sizeof(roleplayMessage), "%s berbisik: %s", gAccountName[playerid], roleplayText);
        SendLocalRoleplayMessage(playerid, roleplayMessage, 5.0);
        return 1;
    }
    if (GetCommandArgument(cmdtext, "/shout", roleplayText, sizeof(roleplayText)))
    {
        new roleplayMessage[144];
        format(roleplayMessage, sizeof(roleplayMessage), "%s berteriak: %s", gAccountName[playerid], roleplayText);
        SendLocalRoleplayMessage(playerid, roleplayMessage, 60.0);
        return 1;
    }
    if (strcmp(cmdtext, "/profile", true) == 0)
    {
        ShowCharacterProfile(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/setgender male", true) == 0 || strcmp(cmdtext, "/setgender female", true) == 0)
    {
        new genderValue = (strcmp(cmdtext, "/setgender female", true) == 0) ? 2 : 1;
        if (!UpdateCharacterProfile(playerid, gCharacterAge[playerid], genderValue, gCharacterOrigin[playerid]))
        {
            SendClientMessage(playerid, COLOR_RED, "Profil gagal disimpan. Perubahan dibatalkan.");
            return 1;
        }
        SendClientMessage(playerid, COLOR_GREEN, "Jenis kelamin karakter berhasil diperbarui.");
        ShowCharacterProfile(playerid);
        return 1;
    }
    new profileValue;
    if (ParseMoneyCommand(cmdtext, "/setage", profileValue))
    {
        if (profileValue < 18 || profileValue > 80)
        {
            SendClientMessage(playerid, COLOR_RED, "Usia karakter harus antara 18 sampai 80 tahun.");
            return 1;
        }
        if (!UpdateCharacterProfile(playerid, profileValue, gCharacterGender[playerid], gCharacterOrigin[playerid]))
        {
            SendClientMessage(playerid, COLOR_RED, "Usia gagal disimpan. Perubahan dibatalkan.");
            return 1;
        }
        SendClientMessage(playerid, COLOR_GREEN, "Usia karakter berhasil diperbarui.");
        ShowCharacterProfile(playerid);
        return 1;
    }
    if (ParseMoneyCommand(cmdtext, "/setorigin", profileValue))
    {
        if (profileValue < 1 || profileValue > 6)
        {
            SendClientMessage(playerid, COLOR_RED, "Gunakan /setorigin 1 sampai 6. Ketik /help untuk daftar asal.");
            return 1;
        }
        if (!UpdateCharacterProfile(playerid, gCharacterAge[playerid], gCharacterGender[playerid], profileValue - 1))
        {
            SendClientMessage(playerid, COLOR_RED, "Asal karakter gagal disimpan. Perubahan dibatalkan.");
            return 1;
        }
        SendClientMessage(playerid, COLOR_GREEN, "Asal karakter berhasil diperbarui.");
        ShowCharacterProfile(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/job", true) == 0)
    {
        ShowPlayerJob(playerid);
        return 1;
    }
    new jobArgument[16];
    if (GetCommandArgument(cmdtext, "/job", jobArgument, sizeof(jobArgument)))
    {
        new jobId = strval(jobArgument);
        if (!IsPositiveInteger(jobArgument) || jobId < 1 || jobId > 3)
        {
            SendClientMessage(playerid, COLOR_RED, "Gunakan /job 1-3. 1 Kurir, 2 Petani, 3 Mekanik.");
            return 1;
        }
        SetPlayerJob(playerid, jobId);
        return 1;
    }
    if (strcmp(cmdtext, "/work", true) == 0)
    {
        PerformPlayerWork(playerid);
        return 1;
    }

    if (strcmp(cmdtext, "/factions", true) == 0)
    {
        ShowFactionList(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/faction", true) == 0)
    {
        ShowPlayerFaction(playerid);
        return 1;
    }
    new factionTarget, factionId, factionRank;
    if (ParseThreeIntegerArguments(cmdtext, "/setfaction", factionTarget, factionId, factionRank))
    {
        if (!IsPlayerAdmin(playerid))
        {
            SendClientMessage(playerid, COLOR_RED, "Perintah ini hanya untuk admin RCON.");
            return 1;
        }
        if (factionTarget < 0 || factionTarget >= MAX_PLAYERS || !IsPlayerConnected(factionTarget) || !gAuthenticated[factionTarget] ||
            factionId < 0 || factionId > 4 || (factionId == 0 && factionRank != 0) ||
            (factionId > 0 && (factionRank < 1 || factionRank > 10)))
        {
            SendClientMessage(playerid, COLOR_RED, "Format: /setfaction [playerid] [factionid 0-4] [rank 0-10]. ID 0 mengeluarkan anggota.");
            return 1;
        }
        SetPlayerFaction(playerid, factionTarget, factionId, factionRank);
        return 1;
    }
    if (strcmp(cmdtext, "/setfaction", true) == 0 || strfind(cmdtext, "/setfaction ", true) == 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Format: /setfaction [playerid] [factionid 0-4] [rank 0-10].");
        return 1;
    }
    new vehicleArgument[16];
    if (GetCommandArgument(cmdtext, "/buyvehicle", vehicleArgument, sizeof(vehicleArgument)))
    {
        new modelId = strval(vehicleArgument);
        if (!IsPositiveInteger(vehicleArgument) || !IsAllowedCarModel(modelId))
        {
            SendClientMessage(playerid, COLOR_RED, "Model tidak valid. Gunakan model mobil yang didukung (400-611, daftar terbatas).");
            return 1;
        }
        BuyPlayerVehicle(playerid, modelId);
        return 1;
    }
    if (strcmp(cmdtext, "/garage", true) == 0)
    {
        ShowVehicleGarage(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/takevehicle", true) == 0 || strcmp(cmdtext, "/myvehicle", true) == 0)
    {
        SpawnOwnedVehicle(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/lockvehicle", true) == 0)
    {
        SetOwnedVehicleLock(playerid, true);
        return 1;
    }
    if (strcmp(cmdtext, "/unlockvehicle", true) == 0)
    {
        SetOwnedVehicleLock(playerid, false);
        return 1;
    }
    if (strcmp(cmdtext, "/engine", true) == 0)
    {
        ToggleOwnedVehicleEngine(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/fuel", true) == 0)
    {
        if (gOwnedVehicle[playerid] == INVALID_VEHICLE_ID) SendClientMessage(playerid, COLOR_RED, "Keluarkan kendaraan pribadimu dahulu.");
        else
        {
            new fuelMessage[64];
            format(fuelMessage, sizeof(fuelMessage), "Bahan bakar kendaraan: %d/100 liter.", gOwnedVehicleFuel[playerid]);
            SendClientMessage(playerid, COLOR_GREEN, fuelMessage);
        }
        return 1;
    }
    new refuelArgument[16];
    if (GetCommandArgument(cmdtext, "/refuel", refuelArgument, sizeof(refuelArgument)))
    {
        if (!IsPositiveInteger(refuelArgument) || strval(refuelArgument) > 100)
            SendClientMessage(playerid, COLOR_RED, "Format: /refuel [liter 1-100].");
        else
            RefuelOwnedVehicle(playerid, strval(refuelArgument));
        return 1;
    }
    if (strcmp(cmdtext, "/refuel", true) == 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Format: /refuel [liter 1-100].");
        return 1;
    }
    if (strcmp(cmdtext, "/repairvehicle", true) == 0)
    {
        RepairOwnedVehicle(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/vehservice", true) == 0)
    {
        ShowVehicleServiceHistory(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/vehicletax", true) == 0)
    {
        ShowOwnedVehicleTax(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/payvehicletax", true) == 0)
    {
        PayOwnedVehicleTax(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/park", true) == 0)
    {
        SaveOwnedVehicleState(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/vehinfo", true) == 0)
    {
        ShowOwnedVehicleInfo(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/storevehicle", true) == 0 || strcmp(cmdtext, "/despawnvehicle", true) == 0)
    {
        DespawnOwnedVehicle(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/sellvehicle", true) == 0)
    {
        SellOwnedVehicle(playerid);
        return 1;
    }
    new shopIdText[16];
    if (GetCommandArgument(cmdtext, "/shop", shopIdText, sizeof(shopIdText)))
    {
        if (!IsPositiveInteger(shopIdText) || strval(shopIdText) > 3)
            SendClientMessage(playerid, COLOR_RED, "Format: /shop [ID bisnis 1-3].");
        else
            ShowBusinessShop(playerid, strval(shopIdText));
        return 1;
    }
    if (strcmp(cmdtext, "/shop", true) == 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Format: /shop [ID bisnis 1-3]. Lihat /business.");
        return 1;
    }
    new buyItemId, buyQuantity;
    if (ParseTwoIntegerArguments(cmdtext, "/buyitem", buyItemId, buyQuantity))
    {
        BuyBusinessItem(playerid, buyItemId, buyQuantity);
        return 1;
    }
    if (strcmp(cmdtext, "/buyitem", true) == 0 || strfind(cmdtext, "/buyitem ", true) == 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Format: /buyitem [ID item] [jumlah].");
        return 1;
    }
    if (strcmp(cmdtext, "/business", true) == 0)
    {
        ShowBusinessListings(playerid);
        return 1;
    }
    new businessArgument[16];
    if (GetCommandArgument(cmdtext, "/buybiz", businessArgument, sizeof(businessArgument)))
    {
        if (!IsPositiveInteger(businessArgument) || strval(businessArgument) > 3)
            SendClientMessage(playerid, COLOR_RED, "Format: /buybiz [ID 1-3]. Lihat /business.");
        else
            BuyPlayerBusiness(playerid, strval(businessArgument));
        return 1;
    }
    if (strcmp(cmdtext, "/buybiz", true) == 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Format: /buybiz [ID 1-3]. Lihat /business.");
        return 1;
    }
    new businessAmount;
    if (ParseMoneyCommand(cmdtext, "/bizdeposit", businessAmount))
    {
        TransferBusinessFunds(playerid, businessAmount, true);
        return 1;
    }
    if (ParseMoneyCommand(cmdtext, "/bizwithdraw", businessAmount))
    {
        TransferBusinessFunds(playerid, businessAmount, false);
        return 1;
    }
    if (strcmp(cmdtext, "/bizdeposit", true) == 0 || strcmp(cmdtext, "/bizwithdraw", true) == 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Format: /bizdeposit [jumlah] atau /bizwithdraw [jumlah].");
        return 1;
    }
    if (strcmp(cmdtext, "/buyhouse", true) == 0)
    {
        BuyPlayerHouse(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/myhouse", true) == 0)
    {
        ShowPlayerHouse(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/enterhouse", true) == 0)
    {
        EnterPlayerHouse(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/exithouse", true) == 0)
    {
        ExitPlayerHouse(playerid);
        return 1;
    }
    if (strcmp(cmdtext, "/inventory", true) == 0)
    {
        ShowPlayerInventory(playerid);
        return 1;
    }
    new itemArgument[16];
    if (GetCommandArgument(cmdtext, "/useitem", itemArgument, sizeof(itemArgument)))
    {
        new itemId = strval(itemArgument);
        if (!IsPositiveInteger(itemArgument) || itemId < 1 || itemId > 3)
        {
            SendClientMessage(playerid, COLOR_RED, "Gunakan /useitem [1-3]. 1 Roti, 2 Air Mineral, 3 Medkit.");
            return 1;
        }
        UsePlayerInventoryItem(playerid, itemId);
        return 1;
    }
    new transferTarget, transferItem, transferAmount;
    if (ParseThreeIntegerArguments(cmdtext, "/giveitem", transferTarget, transferItem, transferAmount))
    {
        if (transferTarget < 0 || transferTarget >= MAX_PLAYERS ||
            transferItem < 1 || transferItem > 3 || transferAmount < 1 || transferAmount > 100)
        {
            SendClientMessage(playerid, COLOR_RED, "Format: /giveitem [playerid] [itemid 1-3] [jumlah 1-100].");
            return 1;
        }
        TransferInventoryItem(playerid, transferTarget, transferItem, transferAmount);
        return 1;
    }
    if (strcmp(cmdtext, "/giveitem", true) == 0 || strfind(cmdtext, "/giveitem ", true) == 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Format: /giveitem [playerid] [itemid 1-3] [jumlah 1-100].");
        return 1;
    }
    if (strcmp(cmdtext, "/stats", true) == 0)
    {
        new message[96];
        format(message, sizeof(message), "Nama: %s | Cash: $%d | Bank: $%d", gAccountName[playerid], GetPlayerMoney(playerid), gPlayerBank[playerid]);
        SendClientMessage(playerid, COLOR_GREY, message);
        return 1;
    }
    if (strcmp(cmdtext, "/balance", true) == 0)
    {
        new message[96];
        format(message, sizeof(message), "Cash: $%d | Bank: $%d", GetPlayerMoney(playerid), gPlayerBank[playerid]);
        SendClientMessage(playerid, COLOR_GREEN, message);
        return 1;
    }
    new targetPlayer, payAmount;
    if (ParsePayArguments(cmdtext, targetPlayer, payAmount))
    {
        TransferPlayerCash(playerid, targetPlayer, payAmount);
        return 1;
    }
    if (strcmp(cmdtext, "/pay", true) == 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Format: /pay [playerid] [jumlah]");
        return 1;
    }
    new amount;
    if (ParseMoneyCommand(cmdtext, "/deposit", amount))
    {
        ProcessPlayerBankTransaction(playerid, amount, true);
        return 1;
    }
    if (ParseMoneyCommand(cmdtext, "/withdraw", amount))
    {
        ProcessPlayerBankTransaction(playerid, amount, false);
        return 1;
    }
    return 0;
}



public UpdatePlayerHUDs()
{
    for (new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if (!IsPlayerConnected(playerid) || !gAuthenticated[playerid] || !gHUDVisible[playerid]) continue;

        // Needs tick in half-second steps: hunger -1 every 60s, thirst -1 every 45s.
        gHungerTicks[playerid]++;
        gThirstTicks[playerid]++;
        if (gHungerTicks[playerid] >= 120)
        {
            gHungerTicks[playerid] = 0;
            if (gPlayerHunger[playerid] > 0) gPlayerHunger[playerid]--;
        }
        if (gThirstTicks[playerid] >= 90)
        {
            gThirstTicks[playerid] = 0;
            if (gPlayerThirst[playerid] > 0) gPlayerThirst[playerid]--;
        }

        // Only drain or regenerate stamina while alive and on foot.
        // Entering a vehicle, dying, or spectating must not alter stamina.
        new Float:playerHealth;
        GetPlayerHealth(playerid, playerHealth);
        if (GetPlayerState(playerid) == PLAYER_STATE_ONFOOT && playerHealth > 0.0)
        {
            if (gPlayerSprinting[playerid])
            {
                if (gPlayerStamina[playerid] > 0) gPlayerStamina[playerid] -= 2;
                if (gPlayerStamina[playerid] < 0) gPlayerStamina[playerid] = 0;
            }
            else if (gPlayerStamina[playerid] < 100)
            {
                gPlayerStamina[playerid] += 1;
                if (gPlayerStamina[playerid] > 100) gPlayerStamina[playerid] = 100;
            }
        }
        else
        {
            gPlayerSprinting[playerid] = false;
        }
        RefreshPlayerHUD(playerid);
    }
    return 1;
}

stock CreatePlayerHUD(playerid)
{
    if (gHUDVisible[playerid]) return 1;

    new const Float:rowY[4] = {365.0, 383.0, 401.0, 419.0};
    new labelText[4][10] = {"Lapar", "Haus", "Darah", "Stamina"};
    new initialMoneyText[] = "CASH: $0~n~BANK: $0";
    new blankText[] = " ";
    new const barColor[4] = {0xF5A623FF, 0x20CFE3FF, 0xF02D3AFF, 0x39E75FFF};

    gHUDMoney[playerid] = CreatePlayerTextDraw(playerid, 18.0, 12.0, initialMoneyText);
    PlayerTextDrawFont(playerid, gHUDMoney[playerid], 1);
    PlayerTextDrawLetterSize(playerid, gHUDMoney[playerid], 0.22, 1.0);
    PlayerTextDrawColor(playerid, gHUDMoney[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid, gHUDMoney[playerid], 1);
    PlayerTextDrawUseBox(playerid, gHUDMoney[playerid], 1);
    PlayerTextDrawBoxColor(playerid, gHUDMoney[playerid], 0x101B2BDD);
    PlayerTextDrawTextSize(playerid, gHUDMoney[playerid], 150.0, 0.0);
    PlayerTextDrawShow(playerid, gHUDMoney[playerid]);

    for (new i = 0; i < 4; i++)
    {
        gHUDLabel[playerid][i] = CreatePlayerTextDraw(playerid, 520.0, rowY[i] - 2.0, labelText[i]);
        PlayerTextDrawFont(playerid, gHUDLabel[playerid][i], 1);
        PlayerTextDrawLetterSize(playerid, gHUDLabel[playerid][i], 0.18, 0.9);
        PlayerTextDrawColor(playerid, gHUDLabel[playerid][i], 0xFFFFFFFF);
        PlayerTextDrawSetOutline(playerid, gHUDLabel[playerid][i], 1);
        PlayerTextDrawShow(playerid, gHUDLabel[playerid][i]);

        gHUDBack[playerid][i] = CreatePlayerTextDraw(playerid, 568.0, rowY[i], blankText);
        PlayerTextDrawFont(playerid, gHUDBack[playerid][i], 1);
        PlayerTextDrawLetterSize(playerid, gHUDBack[playerid][i], 0.0, 0.8);
        PlayerTextDrawUseBox(playerid, gHUDBack[playerid][i], 1);
        PlayerTextDrawBoxColor(playerid, gHUDBack[playerid][i], 0x171717DD);
        PlayerTextDrawTextSize(playerid, gHUDBack[playerid][i], 628.0, rowY[i] + 7.0);
        PlayerTextDrawShow(playerid, gHUDBack[playerid][i]);

        gHUDFill[playerid][i] = CreatePlayerTextDraw(playerid, 568.0, rowY[i], blankText);
        PlayerTextDrawFont(playerid, gHUDFill[playerid][i], 1);
        PlayerTextDrawLetterSize(playerid, gHUDFill[playerid][i], 0.0, 0.8);
        PlayerTextDrawUseBox(playerid, gHUDFill[playerid][i], 1);
        PlayerTextDrawBoxColor(playerid, gHUDFill[playerid][i], barColor[i]);
        PlayerTextDrawTextSize(playerid, gHUDFill[playerid][i], 628.0, rowY[i] + 7.0);
        PlayerTextDrawShow(playerid, gHUDFill[playerid][i]);
        gHUDLastValue[playerid][i] = -1;
    }
    gHUDLastCash[playerid] = -1;
    gHUDLastBank[playerid] = -1;
    gHUDVisible[playerid] = true;
    return 1;
}

stock RefreshPlayerHUD(playerid)
{
    if (!gHUDVisible[playerid]) return 0;

    new Float:health;
    GetPlayerHealth(playerid, health);
    new const Float:rowY[4] = {365.0, 383.0, 401.0, 419.0};
    new values[4];
    values[0] = gPlayerHunger[playerid];
    values[1] = gPlayerThirst[playerid];
    values[2] = floatround(health);
    values[3] = gPlayerStamina[playerid];

    for (new i = 0; i < 4; i++)
    {
        if (values[i] < 0) values[i] = 0;
        if (values[i] > 100) values[i] = 100;
        if (values[i] != gHUDLastValue[playerid][i])
        {
            new Float:barWidth = 60.0 * float(values[i]) / 100.0;
            PlayerTextDrawTextSize(playerid, gHUDFill[playerid][i], 568.0 + barWidth, rowY[i] + 7.0);
            PlayerTextDrawShow(playerid, gHUDFill[playerid][i]);
            gHUDLastValue[playerid][i] = values[i];
        }
    }

    new cash = GetPlayerMoney(playerid);
    if (cash != gHUDLastCash[playerid] || gPlayerBank[playerid] != gHUDLastBank[playerid])
    {
        new moneyText[64];
        format(moneyText, sizeof(moneyText), "CASH: $%d~n~BANK: $%d", cash, gPlayerBank[playerid]);
        PlayerTextDrawSetString(playerid, gHUDMoney[playerid], moneyText);
        gHUDLastCash[playerid] = cash;
        gHUDLastBank[playerid] = gPlayerBank[playerid];
    }
    return 1;
}

stock DestroyPlayerHUD(playerid)
{
    if (!gHUDVisible[playerid]) return 1;
    PlayerTextDrawDestroy(playerid, gHUDMoney[playerid]);
    for (new i = 0; i < 4; i++)
    {
        PlayerTextDrawDestroy(playerid, gHUDLabel[playerid][i]);
        PlayerTextDrawDestroy(playerid, gHUDBack[playerid][i]);
        PlayerTextDrawDestroy(playerid, gHUDFill[playerid][i]);
    }
    gHUDVisible[playerid] = false;
    return 1;
}

public AutoSaveAccounts()
{
    if (gDatabase == DB:0) return 0;

    for (new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if (IsPlayerConnected(playerid) && gAuthenticated[playerid])
        {
            SavePlayerAccount(playerid);
        }
    }
    return 1;
}

stock SavePlayerAccount(playerid)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;

    // Store the live server-side money value, clamped to a valid range.
    gPlayerCash[playerid] = GetPlayerMoney(playerid);
    if (gPlayerCash[playerid] < 0) gPlayerCash[playerid] = 0;
    if (gPlayerCash[playerid] > 2000000000) gPlayerCash[playerid] = 2000000000;

    // Keep cash and bank in one SQLite transaction so a partial write
    // cannot leave the two balances out of sync after a server interruption.
    new DBResult:transactionResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (transactionResult == DBResult:0)
    {
        printf("[REPUBLIK] ERROR: gagal memulai transaksi akun %s.", gAccountName[playerid]);
        return 0;
    }
    db_free_result(transactionResult);

    // Verify the account row still exists while the write lock is held.
    // The pinned SA-MP SQLite API has no affected-row native, so this
    // SELECT is the supported invariant check before either balance is updated.
    new accountCheckQuery[160];
    format(accountCheckQuery, sizeof(accountCheckQuery),
        "SELECT name FROM accounts WHERE name='%s' LIMIT 1",
        gAccountName[playerid]);
    new DBResult:accountCheckResult = db_query(gDatabase, accountCheckQuery);
    if (accountCheckResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        printf("[REPUBLIK] ERROR: gagal memverifikasi akun %s sebelum menyimpan.", gAccountName[playerid]);
        return 0;
    }
    if (db_num_rows(accountCheckResult) != 1)
    {
        db_free_result(accountCheckResult);
        RollbackDatabaseTransaction();
        printf("[REPUBLIK] ERROR: baris akun %s tidak ditemukan; transaksi dibatalkan.", gAccountName[playerid]);
        return 0;
    }
    db_free_result(accountCheckResult);

    // Repair a missing bank row inside the same transaction before saving.
    // This keeps legacy/partially migrated accounts from silently losing bank saves.
    new ensureBankQuery[160];
    format(ensureBankQuery, sizeof(ensureBankQuery),
        "INSERT OR IGNORE INTO bank_accounts (name, balance) VALUES ('%s', 0)",
        gAccountName[playerid]);
    new DBResult:ensureBankResult = db_query(gDatabase, ensureBankQuery);
    if (ensureBankResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        printf("[REPUBLIK] ERROR: gagal memastikan rekening bank akun %s.", gAccountName[playerid]);
        return 0;
    }
    db_free_result(ensureBankResult);

    // Repair a missing needs row before updating it, within the same transaction.
    new ensureNeedsQuery[192];
    format(ensureNeedsQuery, sizeof(ensureNeedsQuery),
        "INSERT OR IGNORE INTO player_needs (name, hunger, thirst, stamina) VALUES ('%s', 100, 100, 100)",
        gAccountName[playerid]);
    new DBResult:ensureNeedsResult = db_query(gDatabase, ensureNeedsQuery);
    if (ensureNeedsResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        printf("[REPUBLIK] ERROR: gagal memastikan data kebutuhan akun %s.", gAccountName[playerid]);
        return 0;
    }
    db_free_result(ensureNeedsResult);

    new query[160];
    format(query, sizeof(query), "UPDATE accounts SET cash=%d WHERE name='%s'",
        gPlayerCash[playerid], gAccountName[playerid]);
    new DBResult:saveResult = db_query(gDatabase, query);
    if (saveResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        printf("[REPUBLIK] ERROR: gagal menyimpan akun %s.", gAccountName[playerid]);
        return 0;
    }
    db_free_result(saveResult);

    new bankQuery[160];
    format(bankQuery, sizeof(bankQuery), "UPDATE bank_accounts SET balance=%d WHERE name='%s'",
        gPlayerBank[playerid], gAccountName[playerid]);
    new DBResult:bankSaveResult = db_query(gDatabase, bankQuery);
    if (bankSaveResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        printf("[REPUBLIK] ERROR: gagal menyimpan bank akun %s.", gAccountName[playerid]);
        return 0;
    }
    db_free_result(bankSaveResult);

    new needsSaveQuery[224];
    format(needsSaveQuery, sizeof(needsSaveQuery), "UPDATE player_needs SET hunger=%d, thirst=%d, stamina=%d WHERE name='%s'",
        gPlayerHunger[playerid], gPlayerThirst[playerid], gPlayerStamina[playerid], gAccountName[playerid]);
    new DBResult:needsSaveResult = db_query(gDatabase, needsSaveQuery);
    if (needsSaveResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        printf("[REPUBLIK] ERROR: gagal menyimpan kebutuhan akun %s.", gAccountName[playerid]);
        return 0;
    }
    db_free_result(needsSaveResult);

    // Save the last live, non-dead position in the same transaction as account data.
    new playerState = GetPlayerState(playerid);
    if (playerState != PLAYER_STATE_NONE && playerState != PLAYER_STATE_WASTED && playerState != PLAYER_STATE_SPECTATING)
    {
        new Float:spawnX, Float:spawnY, Float:spawnZ, Float:spawnAngle;
        GetPlayerPos(playerid, spawnX, spawnY, spawnZ);
        GetPlayerFacingAngle(playerid, spawnAngle);
        new spawnInterior = GetPlayerInterior(playerid);
        new spawnWorld = GetPlayerVirtualWorld(playerid);
        if (spawnX >= -20000.0 && spawnX <= 20000.0 && spawnY >= -20000.0 && spawnY <= 20000.0 && spawnZ >= -1000.0 && spawnZ <= 10000.0 && spawnAngle >= 0.0 && spawnAngle <= 360.0 && spawnInterior >= 0 && spawnInterior <= 255 && spawnWorld >= 0)
        {
            new spawnSaveQuery[384];
            format(spawnSaveQuery, sizeof(spawnSaveQuery), "INSERT OR REPLACE INTO player_spawn (name, x, y, z, angle, interior, world) VALUES ('%s', %.4f, %.4f, %.4f, %.4f, %d, %d)", gAccountName[playerid], spawnX, spawnY, spawnZ, spawnAngle, spawnInterior, spawnWorld);
            new DBResult:spawnSaveResult = db_query(gDatabase, spawnSaveQuery);
            if (spawnSaveResult == DBResult:0)
            {
                RollbackDatabaseTransaction();
                printf("[REPUBLIK] ERROR: gagal menyimpan posisi spawn akun %s.", gAccountName[playerid]);
                return 0;
            }
            db_free_result(spawnSaveResult);
        }
    }

    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        printf("[REPUBLIK] ERROR: gagal commit transaksi akun %s.", gAccountName[playerid]);
        return 0;
    }
    db_free_result(commitResult);
    return 1;
}

stock DBResult:RunDatabaseQuery(const query[])
{
    // Pawn's SQLite API expects a mutable query buffer. Copy const literals
    // into a local buffer to avoid compiler warning 239 at every call site.
    new queryBuffer[512];
    format(queryBuffer, sizeof(queryBuffer), "%s", query);
    return db_query(gDatabase, queryBuffer);
}

stock RollbackDatabaseTransaction()
{
    new DBResult:rollbackResult = RunDatabaseQuery("ROLLBACK");
    if (rollbackResult != DBResult:0) db_free_result(rollbackResult);
    return 1;
}

stock SetPlayerCash(playerid, amount)
{
    ResetPlayerMoney(playerid);
    if (amount > 0) GivePlayerMoney(playerid, amount);
    RefreshPlayerHUD(playerid);
    return 1;
}

stock ParsePrivateMessageArguments(const commandText[], const prefix[], &targetid, message[], messageSize)
{
    new prefixLength = strlen(prefix);
    for (new i = 0; i < prefixLength; i++)
        if (tolower(commandText[i]) != tolower(prefix[i])) return 0;
    if (commandText[prefixLength] != ' ') return 0;
    new index = prefixLength + 1, start = index;
    while (commandText[index] >= '0' && commandText[index] <= '9') index++;
    if (index == start || index - start >= 10 || commandText[index] != ' ') return 0;
    new targetText[12];
    strmid(targetText, commandText, start, index, sizeof(targetText));
    targetid = strval(targetText);
    while (commandText[index] == ' ') index++;
    if (commandText[index] == EOS) return 0;
    strmid(message, commandText, index, strlen(commandText), messageSize);
    if (strlen(message) < 1 || strlen(message) > 120) return 0;
    for (new j = 0; message[j] != EOS; j++)
        if (message[j] < 32 || message[j] == '~') return 0;
    return 1;
}

stock SendPrivateMessage(senderid, targetid, const message[])
{
    if (targetid < 0 || targetid >= MAX_PLAYERS || targetid == senderid ||
        !IsPlayerConnected(targetid) || !gAuthenticated[targetid] ||
        strlen(message) < 1 || strlen(message) > 120)
    {
        SendClientMessage(senderid, COLOR_RED, "Pemain tujuan tidak valid atau sedang offline.");
        return 0;
    }
    for (new i = 0; message[i] != EOS; i++)
    {
        if (message[i] < 32 || message[i] == '~')
        {
            SendClientMessage(senderid, COLOR_RED, "Pesan mengandung karakter yang tidak diizinkan.");
            return 0;
        }
    }
    if (gLastPrivateMessageAt[senderid] != 0 &&
        GetTickCount() - gLastPrivateMessageAt[senderid] < 1500)
    {
        SendClientMessage(senderid, COLOR_RED, "Tunggu sebentar sebelum mengirim pesan pribadi lagi.");
        return 0;
    }
    new senderName[MAX_PLAYER_NAME + 1], targetName[MAX_PLAYER_NAME + 1];
    new senderLine[160], targetLine[160];
    GetPlayerName(senderid, senderName, sizeof(senderName));
    GetPlayerName(targetid, targetName, sizeof(targetName));
    format(targetLine, sizeof(targetLine), "[PM dari %s] %s", senderName, message);
    format(senderLine, sizeof(senderLine), "[PM ke %s] %s", targetName, message);
    SendClientMessage(targetid, COLOR_WHITE, targetLine);
    SendClientMessage(senderid, COLOR_GREEN, senderLine);
    gLastPrivateMessageFrom[targetid] = senderid;
    gLastPrivateMessageAt[senderid] = GetTickCount();
    return 1;
}

stock ParseTwoIntegerArguments(const commandText[], const prefix[], &first, &second)
{
    new prefixLength = strlen(prefix);
    for (new i = 0; i < prefixLength; i++)
        if (tolower(commandText[i]) != tolower(prefix[i])) return 0;
    if (commandText[prefixLength] != ' ') return 0;
    new values[2], count = 0, index = prefixLength + 1;
    while (commandText[index] != EOS)
    {
        while (commandText[index] == ' ') index++;
        if (commandText[index] == EOS) break;
        if (count >= 2 || commandText[index] < '0' || commandText[index] > '9') return 0;
        while (commandText[index] >= '0' && commandText[index] <= '9')
        {
            new digit = commandText[index] - '0';
            if (values[count] > 200000000 || (values[count] == 200000000 && digit > 0)) return 0;
            values[count] = values[count] * 10 + digit;
            index++;
        }
        if (commandText[index] != EOS && commandText[index] != ' ') return 0;
        count++;
    }
    if (count != 2) return 0;
    first = values[0];
    second = values[1];
    return 1;
}

stock ParseThreeIntegerArguments(const commandText[], const prefix[], &first, &second, &third)
{
    new prefixLength = strlen(prefix);
    for (new i = 0; i < prefixLength; i++)
        if (tolower(commandText[i]) != tolower(prefix[i])) return 0;
    if (commandText[prefixLength] != ' ') return 0;
    new values[3], count = 0, index = prefixLength + 1;
    while (commandText[index] != EOS)
    {
        while (commandText[index] == ' ') index++;
        if (commandText[index] == EOS) break;
        if (count >= 3 || commandText[index] < '0' || commandText[index] > '9') return 0;
        while (commandText[index] >= '0' && commandText[index] <= '9')
        {
            new digit = commandText[index] - '0';
            if (values[count] > 200000000 || (values[count] == 200000000 && digit > 0)) return 0;
            values[count] = values[count] * 10 + digit;
            index++;
        }
        if (commandText[index] != EOS && commandText[index] != ' ') return 0;
        count++;
    }
    if (count != 3) return 0;
    first = values[0];
    second = values[1];
    third = values[2];
    return 1;
}

stock TransferInventoryItem(playerid, targetid, itemId, amount)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid] ||
        targetid < 0 || targetid >= MAX_PLAYERS || targetid == playerid ||
        !IsPlayerConnected(targetid) || !gAuthenticated[targetid] ||
        !IsValidAccountName(gAccountName[playerid]) || !IsValidAccountName(gAccountName[targetid]) ||
        itemId < 1 || itemId > 3 || amount < 1 || amount > 100)
    {
        SendClientMessage(playerid, COLOR_RED, "Pemain tujuan atau data item tidak valid.");
        return 0;
    }
    if (GetPlayerInterior(playerid) != GetPlayerInterior(targetid) ||
        GetPlayerVirtualWorld(playerid) != GetPlayerVirtualWorld(targetid))
    {
        SendClientMessage(playerid, COLOR_RED, "Kalian harus berada di interior dan dunia yang sama.");
        return 0;
    }
    new Float:targetX, Float:targetY, Float:targetZ;
    GetPlayerPos(targetid, targetX, targetY, targetZ);
    if (!IsPlayerInRangeOfPoint(playerid, 3.0, targetX, targetY, targetZ))
    {
        SendClientMessage(playerid, COLOR_RED, "Pemain tujuan harus berada maksimal 3 meter.");
        return 0;
    }
    if (gLastItemTransferAt[playerid] != 0 &&
        GetTickCount() - gLastItemTransferAt[playerid] < 3000)
    {
        SendClientMessage(playerid, COLOR_RED, "Tunggu 3 detik sebelum transfer item berikutnya.");
        return 0;
    }

    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database sedang sibuk. Transfer dibatalkan.");
        return 0;
    }
    db_free_result(beginResult);
    new query[320], value[16], senderQuantity, targetQuantity = 0;
    format(query, sizeof(query), "SELECT quantity FROM player_inventory WHERE name='%s' AND item_id=%d LIMIT 1", gAccountName[playerid], itemId);
    new DBResult:senderResult = RunDatabaseQuery(query);
    if (senderResult == DBResult:0 || db_num_rows(senderResult) != 1)
    {
        if (senderResult != DBResult:0) db_free_result(senderResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Kamu tidak memiliki item tersebut.");
        return 0;
    }
    db_get_field_assoc(senderResult, "quantity", value, sizeof(value));
    senderQuantity = strval(value);
    db_free_result(senderResult);
    if (senderQuantity < amount)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Jumlah item milikmu tidak mencukupi.");
        return 0;
    }

    format(query, sizeof(query), "SELECT quantity FROM player_inventory WHERE name='%s' AND item_id=%d LIMIT 1", gAccountName[targetid], itemId);
    new DBResult:targetResult = RunDatabaseQuery(query);
    if (targetResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Inventaris penerima gagal dibaca.");
        return 0;
    }
    new bool:targetHasRow = (db_num_rows(targetResult) == 1);
    if (targetHasRow)
    {
        db_get_field_assoc(targetResult, "quantity", value, sizeof(value));
        targetQuantity = strval(value);
    }
    db_free_result(targetResult);
    if (targetQuantity < 0 || targetQuantity > 100 - amount)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Kapasitas tumpukan item penerima maksimal 100.");
        return 0;
    }

    format(query, sizeof(query), "UPDATE player_inventory SET quantity=quantity-%d WHERE name='%s' AND item_id=%d AND quantity >= %d", amount, gAccountName[playerid], itemId, amount);
    new DBResult:debitResult = RunDatabaseQuery(query);
    if (debitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Item gagal dikurangi. Transfer dibatalkan.");
        return 0;
    }
    db_free_result(debitResult);
    if (targetHasRow)
        format(query, sizeof(query), "UPDATE player_inventory SET quantity=quantity+%d WHERE name='%s' AND item_id=%d AND quantity <= %d", amount, gAccountName[targetid], itemId, 100 - amount);
    else
        format(query, sizeof(query), "INSERT INTO player_inventory (name, item_id, quantity) VALUES ('%s', %d, %d)", gAccountName[targetid], itemId, amount);
    new DBResult:creditResult = RunDatabaseQuery(query);
    if (creditResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Item gagal diberikan. Transfer dibatalkan.");
        return 0;
    }
    db_free_result(creditResult);
    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Transaksi item gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    gLastItemTransferAt[playerid] = GetTickCount();
    new itemName[24], message[128];
    switch (itemId)
    {
        case 1: format(itemName, sizeof(itemName), "Roti");
        case 2: format(itemName, sizeof(itemName), "Air Mineral");
        case 3: format(itemName, sizeof(itemName), "Medkit");
    }
    format(message, sizeof(message), "Kamu memberikan %d %s kepada %s.", amount, itemName, gAccountName[targetid]);
    SendClientMessage(playerid, COLOR_GREEN, message);
    format(message, sizeof(message), "%s memberikan %d %s kepadamu.", gAccountName[playerid], amount, itemName);
    SendClientMessage(targetid, COLOR_GREEN, message);
    return 1;
}

stock ParseMoneyCommand(const commandText[], const prefix[], &amount)
{
    new prefixLength = strlen(prefix);
    for (new i = 0; i < prefixLength; i++)
    {
        if (tolower(commandText[i]) != tolower(prefix[i])) return 0;
    }
    if (commandText[prefixLength] != ' ') return 0;
    new index = prefixLength + 1;
    if (commandText[index] == EOS) return 0;
    amount = 0;
    for (; commandText[index] != EOS; index++)
    {
        if (commandText[index] < '0' || commandText[index] > '9') return 0;
        new digit = commandText[index] - '0';
        if (amount > 200000000 || (amount == 200000000 && digit > 0)) return 0;
        amount = amount * 10 + digit;
    }
    return 1;
}

stock IsLoginRateLimited(playerid)
{
    new query[512];
    format(query, sizeof(query),
        "SELECT CASE WHEN locked_until IS NOT NULL AND locked_until > CURRENT_TIMESTAMP THEN 1 ELSE 0 END AS is_locked FROM login_attempts WHERE name='%s' AND ip='%s' LIMIT 1",
        gAccountName[playerid], gPlayerIP[playerid]);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0) return -1;
    new bool:isLocked = false;
    if (db_num_rows(result) > 0)
    {
        new lockedText[8];
        db_get_field_assoc(result, "is_locked", lockedText, sizeof(lockedText));
        isLocked = (strval(lockedText) == 1);
    }
    db_free_result(result);
    return isLocked ? 1 : 0;
}

stock RecordFailedLogin(playerid)
{
    new query[512];
    format(query, sizeof(query),
        "SELECT CASE WHEN datetime(window_started, '+5 minutes') <= CURRENT_TIMESTAMP THEN 0 ELSE attempts END AS active_attempts FROM login_attempts WHERE name='%s' AND ip='%s' LIMIT 1",
        gAccountName[playerid], gPlayerIP[playerid]);
    new DBResult:readResult = RunDatabaseQuery(query);
    if (readResult == DBResult:0) return 0;

    new attempts = 0;
    if (db_num_rows(readResult) > 0)
    {
        new attemptsText[8];
        db_get_field_assoc(readResult, "active_attempts", attemptsText, sizeof(attemptsText));
        attempts = strval(attemptsText);
    }
    db_free_result(readResult);
    attempts++;

    if (attempts >= 5)
    {
        format(query, sizeof(query),
            "INSERT OR REPLACE INTO login_attempts (name, ip, attempts, window_started, locked_until) VALUES ('%s','%s',0,CURRENT_TIMESTAMP,datetime('now','+60 seconds'))",
            gAccountName[playerid], gPlayerIP[playerid]);
    }
    else if (attempts == 1)
    {
        format(query, sizeof(query),
            "INSERT OR REPLACE INTO login_attempts (name, ip, attempts, window_started, locked_until) VALUES ('%s','%s',1,CURRENT_TIMESTAMP,NULL)",
            gAccountName[playerid], gPlayerIP[playerid]);
    }
    else
    {
        format(query, sizeof(query),
            "INSERT OR REPLACE INTO login_attempts (name, ip, attempts, window_started, locked_until) VALUES ('%s','%s',%d,(SELECT window_started FROM login_attempts WHERE name='%s' AND ip='%s'),NULL)",
            gAccountName[playerid], gPlayerIP[playerid], attempts, gAccountName[playerid], gPlayerIP[playerid]);
    }
    new DBResult:writeResult = RunDatabaseQuery(query);
    if (writeResult == DBResult:0) return 0;
    db_free_result(writeResult);
    return 1;
}

stock ClearLoginAttempts(playerid)
{
    new query[512];
    format(query, sizeof(query),
        "DELETE FROM login_attempts WHERE name='%s' AND ip='%s'",
        gAccountName[playerid], gPlayerIP[playerid]);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0) return 0;
    db_free_result(result);
    return 1;
}

stock EnsureMoneyTransactionsSchema()
{
    if (gDatabase == DB:0) return 0;
    new DBResult:inspectResult = RunDatabaseQuery("SELECT sql FROM sqlite_master WHERE type='table' AND name='money_transactions' LIMIT 1");
    if (inspectResult == DBResult:0 || db_num_rows(inspectResult) != 1)
    {
        if (inspectResult != DBResult:0) db_free_result(inspectResult);
        print("[REPUBLIK] ERROR: definisi tabel money_transactions tidak dapat dibaca.");
        return 0;
    }
    new schemaSql[1024];
    db_get_field_assoc(inspectResult, "sql", schemaSql, sizeof(schemaSql));
    db_free_result(inspectResult);
    new bool:hasVehicleRepair = (strfind(schemaSql, "'vehicle_repair'", true) != -1);
    new bool:hasVehicleTax = (strfind(schemaSql, "'vehicle_tax'", true) != -1);
    if (hasVehicleRepair && hasVehicleTax) return 1;

    // Older databases were created before vehicle repair/tax audit events existed.
    // Rebuild this one ledger table inside a transaction and preserve every old row.
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: database sibuk saat migrasi money_transactions.");
        return 0;
    }
    db_free_result(beginResult);

    new createQuery[] = "CREATE TABLE money_transactions_migration (transaction_id INTEGER PRIMARY KEY AUTOINCREMENT, sender_name TEXT NOT NULL COLLATE NOCASE, receiver_name TEXT NOT NULL COLLATE NOCASE, amount INTEGER NOT NULL CHECK(amount > 0 AND amount <= 2000000000), transaction_type TEXT NOT NULL CHECK(transaction_type IN ('player_transfer','job_payout','vehicle_purchase','vehicle_sale','house_purchase','bank_deposit','bank_withdraw','vehicle_repair','vehicle_tax')), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)";
    new DBResult:createResult = RunDatabaseQuery(createQuery);
    if (createResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        print("[REPUBLIK] ERROR: tabel migrasi money_transactions gagal dibuat.");
        return 0;
    }
    db_free_result(createResult);

    new copyQuery[] = "INSERT INTO money_transactions_migration(transaction_id,sender_name,receiver_name,amount,transaction_type,created_at) SELECT transaction_id,sender_name,receiver_name,amount,transaction_type,created_at FROM money_transactions ORDER BY transaction_id";
    new DBResult:copyResult = RunDatabaseQuery(copyQuery);
    if (copyResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        print("[REPUBLIK] ERROR: data ledger lama gagal disalin; migrasi dibatalkan.");
        return 0;
    }
    db_free_result(copyResult);

    new DBResult:dropResult = RunDatabaseQuery("DROP TABLE money_transactions");
    if (dropResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        print("[REPUBLIK] ERROR: tabel ledger lama gagal diganti.");
        return 0;
    }
    db_free_result(dropResult);

    new DBResult:renameResult = RunDatabaseQuery("ALTER TABLE money_transactions_migration RENAME TO money_transactions");
    if (renameResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        print("[REPUBLIK] ERROR: tabel ledger hasil migrasi gagal diaktifkan.");
        return 0;
    }
    db_free_result(renameResult);

    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        print("[REPUBLIK] ERROR: transaksi migrasi money_transactions gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    print("[REPUBLIK] Ledger transaksi uang berhasil dimigrasikan secara aman.");
    return 1;
}

stock LogFactionTableSchema()
{
    if (gDatabase == DB:0) return 0;

    new DBResult:versionResult = RunDatabaseQuery("SELECT sqlite_version() AS sqlite_version");
    if (versionResult != DBResult:0)
    {
        new sqliteVersion[32];
        db_get_field_assoc(versionResult, "sqlite_version", sqliteVersion, sizeof(sqliteVersion));
        printf("[REPUBLIK][DB_SCHEMA] sqlite_version=%s", sqliteVersion);
        db_free_result(versionResult);
    }

    new DBResult:explainResult = RunDatabaseQuery(
        "EXPLAIN INSERT OR IGNORE INTO factions(faction_id,faction_name,faction_type) VALUES(1,'San Andreas Police Department','law')"
    );
    if (explainResult == DBResult:0)
        print("[REPUBLIK][DB_SCHEMA] single-row faction seed EXPLAIN failed; SQL parser rejected this insert statement.");
    else
    {
        print("[REPUBLIK][DB_SCHEMA] single-row faction seed EXPLAIN passed (no rows were written).");
        db_free_result(explainResult);
    }

    new DBResult:sqlResult = RunDatabaseQuery(
        "SELECT sql FROM sqlite_master WHERE type='table' AND name='factions' LIMIT 1"
    );
    if (sqlResult != DBResult:0)
    {
        new tableSql[512];
        db_get_field(sqlResult, 0, tableSql, sizeof(tableSql));
        printf("[REPUBLIK][DB_SCHEMA] factions CREATE SQL: %s", tableSql);
        db_free_result(sqlResult);
    }

    new DBResult:columnsResult = RunDatabaseQuery("PRAGMA table_info(factions)");
    if (columnsResult == DBResult:0)
    {
        print("[REPUBLIK][DB_SCHEMA] PRAGMA table_info(factions) gagal dibaca.");
        return 0;
    }

    new columnName[64], columnType[32], notNullValue[8], defaultValue[32], primaryKey[8];
    if (db_num_rows(columnsResult) == 0)
        print("[REPUBLIK][DB_SCHEMA] Tabel factions tidak memiliki kolom yang terbaca.");
    else
    {
        do
        {
            db_get_field_assoc(columnsResult, "name", columnName, sizeof(columnName));
            db_get_field_assoc(columnsResult, "type", columnType, sizeof(columnType));
            db_get_field_assoc(columnsResult, "notnull", notNullValue, sizeof(notNullValue));
            db_get_field_assoc(columnsResult, "dflt_value", defaultValue, sizeof(defaultValue));
            db_get_field_assoc(columnsResult, "pk", primaryKey, sizeof(primaryKey));
            printf("[REPUBLIK][DB_SCHEMA] factions.%s type=%s notnull=%s default=%s pk=%s",
                columnName, columnType, notNullValue, defaultValue, primaryKey);
        }
        while (db_next_row(columnsResult));
    }
    db_free_result(columnsResult);

    new DBResult:indexResult = RunDatabaseQuery("PRAGMA index_list(factions)");
    if (indexResult != DBResult:0)
    {
        new indexName[96], uniqueValue[8], originValue[16];
        if (db_num_rows(indexResult) > 0)
        {
            do
            {
                db_get_field_assoc(indexResult, "name", indexName, sizeof(indexName));
                db_get_field_assoc(indexResult, "unique", uniqueValue, sizeof(uniqueValue));
                db_get_field_assoc(indexResult, "origin", originValue, sizeof(originValue));
                printf("[REPUBLIK][DB_SCHEMA] factions index=%s unique=%s origin=%s",
                    indexName, uniqueValue, originValue);
            }
            while (db_next_row(indexResult));
        }
        db_free_result(indexResult);
    }

    new DBResult:triggerResult = RunDatabaseQuery(
        "SELECT name, sql FROM sqlite_master WHERE type='trigger' AND tbl_name='factions'"
    );
    if (triggerResult != DBResult:0)
    {
        if (db_num_rows(triggerResult) > 0)
        {
            new triggerName[96], triggerSql[512];
            do
            {
                db_get_field_assoc(triggerResult, "name", triggerName, sizeof(triggerName));
                db_get_field_assoc(triggerResult, "sql", triggerSql, sizeof(triggerSql));
                printf("[REPUBLIK][DB_SCHEMA] factions trigger=%s sql=%s", triggerName, triggerSql);
            }
            while (db_next_row(triggerResult));
        }
        db_free_result(triggerResult);
    }

    new DBResult:rowsResult = RunDatabaseQuery(
        "SELECT faction_id, faction_name, faction_type FROM factions ORDER BY faction_id"
    );
    if (rowsResult != DBResult:0)
    {
        new idValue[16], nameValue[64], typeValue[24];
        if (db_num_rows(rowsResult) == 0)
            print("[REPUBLIK][DB_SCHEMA] factions rows=0");
        else
        {
            do
            {
                db_get_field_assoc(rowsResult, "faction_id", idValue, sizeof(idValue));
                db_get_field_assoc(rowsResult, "faction_name", nameValue, sizeof(nameValue));
                db_get_field_assoc(rowsResult, "faction_type", typeValue, sizeof(typeValue));
                printf("[REPUBLIK][DB_SCHEMA] faction row id=%s name=%s type=%s",
                    idValue, nameValue, typeValue);
            }
            while (db_next_row(rowsResult));
        }
        db_free_result(rowsResult);
    }
    return 1;
}


stock EnsurePasswordSchemeColumn()
{
    if (gDatabase == DB:0) return 0;

    // Support the older main-branch accounts table without dropping or rebuilding it.
    // That table stores SHA256_PassHash(password, account_name) in accounts.password.
    // Copy it to salt/passhash only when the new columns are absent or still blank.
    new DBResult:columnsResult = RunDatabaseQuery("PRAGMA table_info(accounts)");
    if (columnsResult == DBResult:0)
    {
        print("[REPUBLIK] ERROR: kolom accounts tidak dapat diperiksa untuk migrasi password.");
        return 0;
    }

    new bool:hasName = false;
    new bool:hasSalt = false;
    new bool:hasPasshash = false;
    new bool:hasLegacyPassword = false;
    new bool:hasPasswordScheme = false;
    new columnName[64];
    if (db_num_rows(columnsResult) > 0)
    {
        do
        {
            db_get_field_assoc(columnsResult, "name", columnName, sizeof(columnName));
            if (strcmp(columnName, "name", true) == 0) hasName = true;
            else if (strcmp(columnName, "salt", true) == 0) hasSalt = true;
            else if (strcmp(columnName, "passhash", true) == 0) hasPasshash = true;
            else if (strcmp(columnName, "password", true) == 0) hasLegacyPassword = true;
            else if (strcmp(columnName, "password_scheme", true) == 0) hasPasswordScheme = true;
        }
        while (db_next_row(columnsResult));
    }
    db_free_result(columnsResult);

    if (!hasName)
    {
        print("[REPUBLIK] ERROR: accounts.name tidak ditemukan; skema akun tidak dikenali.");
        return 0;
    }

    gLegacyPasswordColumn = hasLegacyPassword;

    if (!hasSalt)
    {
        if (!hasLegacyPassword)
        {
            print("[REPUBLIK] ERROR: accounts.salt tidak ada dan tidak ada kolom password lama untuk pemulihan.");
            return 0;
        }
        new DBResult:addSaltResult = RunDatabaseQuery(
            "ALTER TABLE accounts ADD COLUMN salt TEXT NOT NULL DEFAULT ''"
        );
        if (addSaltResult == DBResult:0)
        {
            print("[REPUBLIK] ERROR: penambahan accounts.salt gagal.");
            return 0;
        }
        db_free_result(addSaltResult);
        hasSalt = true;
    }

    if (!hasPasshash)
    {
        if (!hasLegacyPassword)
        {
            print("[REPUBLIK] ERROR: accounts.passhash tidak ada dan tidak ada kolom password lama untuk pemulihan.");
            return 0;
        }
        new DBResult:addHashResult = RunDatabaseQuery(
            "ALTER TABLE accounts ADD COLUMN passhash TEXT NOT NULL DEFAULT ''"
        );
        if (addHashResult == DBResult:0)
        {
            print("[REPUBLIK] ERROR: penambahan accounts.passhash gagal.");
            return 0;
        }
        db_free_result(addHashResult);
        hasPasshash = true;
    }

    if (!hasPasswordScheme)
    {
        new DBResult:alterResult = RunDatabaseQuery(
            "ALTER TABLE accounts ADD COLUMN password_scheme TEXT NOT NULL DEFAULT 'legacy_sha256_v1'"
        );
        if (alterResult == DBResult:0)
        {
            print("[REPUBLIK] ERROR: penambahan accounts.password_scheme gagal; migrasi dibatalkan.");
            return 0;
        }
        db_free_result(alterResult);
    }

    if (hasLegacyPassword)
    {
        new DBResult:copyLegacyHashes = RunDatabaseQuery(
            "UPDATE accounts SET salt=CASE WHEN salt IS NULL OR salt='' THEN name ELSE salt END, passhash=CASE WHEN passhash IS NULL OR passhash='' THEN password ELSE passhash END WHERE salt IS NULL OR salt='' OR passhash IS NULL OR passhash=''"
        );
        if (copyLegacyHashes == DBResult:0)
        {
            print("[REPUBLIK] ERROR: hash akun lama tidak dapat disalin ke format autentikasi baru.");
            return 0;
        }
        db_free_result(copyLegacyHashes);
        print("[REPUBLIK] Kompatibilitas akun lama aktif: password lama dipertahankan dan hash disalin tanpa mengubah password.");
    }

    new DBResult:invalidAccounts = RunDatabaseQuery(
        "SELECT COUNT(*) FROM accounts WHERE salt IS NULL OR salt='' OR passhash IS NULL OR passhash=''"
    );
    if (invalidAccounts == DBResult:0)
    {
        print("[REPUBLIK] ERROR: validasi hash akun gagal.");
        return 0;
    }
    new invalidCount = db_get_field_int(invalidAccounts, 0);
    db_free_result(invalidAccounts);
    if (invalidCount > 0)
    {
        printf("[REPUBLIK] ERROR: %d akun masih tidak memiliki salt/passhash yang valid; login dikunci demi keamanan.", invalidCount);
        return 0;
    }

    print("[REPUBLIK] Skema autentikasi akun siap; hash lama tidak dihapus.");
    return 1;
}

stock ShowPasswordDialog(playerid, dialogid, const title[], const message[], const button1[], const button2[])
{
    new titleBuffer[64], messageBuffer[256], button1Buffer[16], button2Buffer[16];
    format(titleBuffer, sizeof(titleBuffer), "%s", title);
    format(messageBuffer, sizeof(messageBuffer), "%s", message);
    format(button1Buffer, sizeof(button1Buffer), "%s", button1);
    format(button2Buffer, sizeof(button2Buffer), "%s", button2);
    ShowPlayerDialog(playerid, dialogid, DIALOG_STYLE_PASSWORD,
        titleBuffer, messageBuffer, button1Buffer, button2Buffer);
    return 1;
}

stock ShowLoginDialog(playerid)
{
    ShowPasswordDialog(playerid, DIALOG_LOGIN,
        "REPUBLIK ROLEPLAY | LOGIN",
        "Masukkan password akun kamu untuk masuk ke server.",
        "Masuk", "Keluar");
    return 1;
}

stock AuthenticatePlayer(playerid)
{
    if (!LoadPlayerSpawn(playerid))
    {
        SendClientMessage(playerid, COLOR_RED, "Data posisi spawn gagal dibaca dari database. Koneksi ditutup untuk mencegah sesi tidak konsisten.");
        Kick(playerid);
        return 0;
    }
    if (!LoadCharacterProfile(playerid))
    {
        SendClientMessage(playerid, COLOR_RED, "Data profil karakter gagal dimuat. Koneksi ditutup untuk mencegah sesi tidak konsisten.");
        Kick(playerid);
        return 0;
    }
    if (!LoadPlayerJob(playerid))
    {
        SendClientMessage(playerid, COLOR_RED, "Data pekerjaan gagal dimuat. Silakan coba masuk kembali.");
        Kick(playerid);
        return 0;
    }
    if (!LoadPlayerFaction(playerid))
    {
        SendClientMessage(playerid, COLOR_RED, "Data faksi gagal dimuat. Silakan coba masuk kembali.");
        Kick(playerid);
        return 0;
    }
    gAuthenticated[playerid] = true;
    gSpawnPending[playerid] = true;
    gAuthenticatedSpawned[playerid] = false;
    gSpawnAttempts[playerid] = 0;
    TogglePlayerSpectating(playerid, false);
    SendClientMessage(playerid, COLOR_GREEN, "Berhasil masuk ke REPUBLIK ROLEPLAY!");
    SendClientMessage(playerid, COLOR_GREY, "Menyiapkan karakter dan lokasi spawn kota...");
    printf("[REPUBLIK][LOGIN] Akun %s terautentikasi; menunggu transisi spectate sebelum spawn.", gAccountName[playerid]);
    if (!ScheduleAuthenticatedSpawn(playerid, 1200))
        SpawnAuthenticatedPlayer(playerid);
    return 1;
}

stock ScheduleAuthenticatedSpawn(playerid, delay)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS || !IsPlayerConnected(playerid) ||
        !gAuthenticated[playerid] || !gSpawnPending[playerid]) return 0;
    if (gSpawnTimer[playerid]) KillTimer(gSpawnTimer[playerid]);
    new spawnCallback[32];
    format(spawnCallback, sizeof(spawnCallback), "SpawnAuthenticatedPlayer");
    gSpawnTimer[playerid] = SetTimerEx(spawnCallback, delay, false, "i", playerid);
    return (gSpawnTimer[playerid] != 0);
}

public SpawnAuthenticatedPlayer(playerid)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS) return 0;
    gSpawnTimer[playerid] = 0;
    if (!IsPlayerConnected(playerid) || !gAuthenticated[playerid] || !gSpawnPending[playerid]) return 0;
    if (gAuthenticatedSpawned[playerid])
    {
        gSpawnPending[playerid] = false;
        return 1;
    }
    if (gSpawnAttempts[playerid] >= 5)
    {
        gSpawnPending[playerid] = false;
        printf("[REPUBLIK][SPAWN][ERROR] Spawn akun %s belum terkonfirmasi setelah 5 percobaan.", gAccountName[playerid]);
        SendClientMessage(playerid, COLOR_RED, "Spawn kota belum terkonfirmasi. Ketik /spawn untuk mencoba kembali atau hubungi admin.");
        return 0;
    }

    gSpawnAttempts[playerid]++;
    if (GetPlayerState(playerid) == PLAYER_STATE_SPECTATING)
        TogglePlayerSpectating(playerid, false);

    new Float:spawnX = 1481.0;
    new Float:spawnY = -1771.0;
    new Float:spawnZ = 18.8;
    new Float:spawnAngle = 90.0;
    if (gHasSavedSpawn[playerid])
    {
        spawnX = gSavedSpawnX[playerid];
        spawnY = gSavedSpawnY[playerid];
        spawnZ = gSavedSpawnZ[playerid];
        spawnAngle = gSavedSpawnAngle[playerid];
    }
    SetSpawnInfo(playerid, 0, 60, spawnX, spawnY, spawnZ, spawnAngle, 0, 0, 0, 0, 0, 0);
    new spawnResult = SpawnPlayer(playerid);
    printf("[REPUBLIK][SPAWN] player=%s attempt=%d result=%d state=%d saved=%d",
        gAccountName[playerid], gSpawnAttempts[playerid], spawnResult,
        GetPlayerState(playerid), gHasSavedSpawn[playerid]);

    // OnPlayerSpawn clears the pending flag. If the client/server transition
    // is delayed or SpawnPlayer is rejected, retry without duplicating a live spawn.
    if (!gAuthenticatedSpawned[playerid] && !ScheduleAuthenticatedSpawn(playerid, 1500))
    {
        gSpawnPending[playerid] = false;
        SendClientMessage(playerid, COLOR_RED, "Timer spawn gagal dibuat. Ketik /spawn untuk mencoba kembali.");
        return 0;
    }
    return spawnResult;
}

stock LoadPlayerSpawn(playerid)
{
    if (gDatabase == DB:0) return 0;
    new query[192];
    format(query, sizeof(query), "SELECT x, y, z, angle, interior, world FROM player_spawn WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0)
    {
        printf("[REPUBLIK] ERROR: gagal memuat posisi spawn akun %s; memakai spawn default.", gAccountName[playerid]);
        return 0;
    }
    if (db_num_rows(result) == 0)
    {
        db_free_result(result);
        gHasSavedSpawn[playerid] = false;
        return 1;
    }

    new value[32];
    db_get_field_assoc(result, "x", value, sizeof(value));
    gSavedSpawnX[playerid] = floatstr(value);
    db_get_field_assoc(result, "y", value, sizeof(value));
    gSavedSpawnY[playerid] = floatstr(value);
    db_get_field_assoc(result, "z", value, sizeof(value));
    gSavedSpawnZ[playerid] = floatstr(value);
    db_get_field_assoc(result, "angle", value, sizeof(value));
    gSavedSpawnAngle[playerid] = floatstr(value);
    db_get_field_assoc(result, "interior", value, sizeof(value));
    gSavedSpawnInterior[playerid] = strval(value);
    db_get_field_assoc(result, "world", value, sizeof(value));
    gSavedSpawnWorld[playerid] = strval(value);
    db_free_result(result);

    if (gSavedSpawnX[playerid] < -20000.0 || gSavedSpawnX[playerid] > 20000.0 ||
        gSavedSpawnY[playerid] < -20000.0 || gSavedSpawnY[playerid] > 20000.0 ||
        gSavedSpawnZ[playerid] < -1000.0 || gSavedSpawnZ[playerid] > 10000.0 ||
        gSavedSpawnAngle[playerid] < 0.0 || gSavedSpawnAngle[playerid] > 360.0 ||
        gSavedSpawnInterior[playerid] < 0 || gSavedSpawnInterior[playerid] > 255 || gSavedSpawnWorld[playerid] < 0)
    {
        printf("[REPUBLIK] WARNING: posisi spawn akun %s tidak valid; memakai spawn default.", gAccountName[playerid]);
        // A malformed saved location is recoverable: keep the safe default spawn.
        // Database read failures above remain fatal and return 0.
        gHasSavedSpawn[playerid] = false;
        return 1;
    }
    gHasSavedSpawn[playerid] = true;
    return 1;
}

stock GetCommandArgument(const commandText[], const prefix[], output[], outputSize)
{
    new prefixLength = strlen(prefix);
    for (new i = 0; i < prefixLength; i++)
        if (tolower(commandText[i]) != tolower(prefix[i])) return 0;
    if (commandText[prefixLength] != ' ' || outputSize <= 1) return 0;
    strmid(output, commandText, prefixLength + 1, strlen(commandText), outputSize);
    return (strlen(output) > 0);
}

stock EscapeReportText(const input[], output[], outputSize)
{
    if (outputSize < 2) return 0;
    new writeIndex = 0;
    for (new i = 0; input[i] != EOS; i++)
    {
        if (input[i] < 32 || input[i] == '~') return 0;
        if (input[i] == '\'')
        {
            if (writeIndex + 2 >= outputSize) return 0;
            output[writeIndex++] = '\'';
            output[writeIndex++] = '\'';
        }
        else
        {
            if (writeIndex + 1 >= outputSize) return 0;
            output[writeIndex++] = input[i];
        }
    }
    output[writeIndex] = EOS;
    return (writeIndex > 0);
}

stock SubmitPlayerReport(playerid, const reportText[])
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;
    new reportLength = strlen(reportText);
    if (reportLength < 3 || reportLength > 120)
    {
        SendClientMessage(playerid, COLOR_RED, "Laporan harus berisi 3 sampai 120 karakter.");
        return 0;
    }
    if (gLastReportAt[playerid] != 0 && GetTickCount() - gLastReportAt[playerid] < 60000)
    {
        SendClientMessage(playerid, COLOR_RED, "Tunggu 60 detik sebelum mengirim laporan berikutnya.");
        return 0;
    }
    new escapedText[241], query[512];
    if (!EscapeReportText(reportText, escapedText, sizeof(escapedText)))
    {
        SendClientMessage(playerid, COLOR_RED, "Laporan berisi karakter yang tidak diizinkan.");
        return 0;
    }
    format(query, sizeof(query), "INSERT INTO player_reports (player_name, message) VALUES ('%s','%s')", gAccountName[playerid], escapedText);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Laporan gagal disimpan. Coba lagi nanti.");
        return 0;
    }
    db_free_result(result);
    gLastReportAt[playerid] = GetTickCount();
    SendClientMessage(playerid, COLOR_GREEN, "Laporan berhasil dikirim. Admin akan memeriksanya.");
    return 1;
}

stock ShowOpenPlayerReports(playerid)
{
    if (gDatabase == DB:0 || !IsPlayerAdmin(playerid)) return 0;
    new DBResult:result = RunDatabaseQuery("SELECT report_id, player_name, message FROM player_reports WHERE status='open' ORDER BY report_id DESC LIMIT 5");
    if (result == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Daftar laporan gagal dibaca dari database.");
        return 0;
    }
    SendClientMessage(playerid, COLOR_GREEN, "===== LAPORAN PEMAIN TERBUKA (5 TERBARU) =====");
    if (db_num_rows(result) == 0)
        SendClientMessage(playerid, COLOR_GREY, "Tidak ada laporan terbuka.");
    else
    {
        new idText[12], nameText[MAX_PLAYER_NAME + 1], messageText[97], line[144];
        do
        {
            db_get_field_assoc(result, "report_id", idText, sizeof(idText));
            db_get_field_assoc(result, "player_name", nameText, sizeof(nameText));
            db_get_field_assoc(result, "message", messageText, sizeof(messageText));
            format(line, sizeof(line), "#%s %s: %s", idText, nameText, messageText);
            SendClientMessage(playerid, COLOR_WHITE, line);
        }
        while (db_next_row(result));
    }
    db_free_result(result);
    SendClientMessage(playerid, COLOR_GREY, "Tutup laporan dengan /reportclose [ID].");
    return 1;
}

stock ClosePlayerReport(playerid, reportId)
{
    if (gDatabase == DB:0 || !IsPlayerAdmin(playerid) || reportId < 1) return 0;
    new query[256];
    format(query, sizeof(query), "SELECT report_id FROM player_reports WHERE report_id=%d AND status='open' LIMIT 1", reportId);
    new DBResult:checkResult = RunDatabaseQuery(query);
    if (checkResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Pemeriksaan laporan gagal.");
        return 0;
    }
    if (db_num_rows(checkResult) == 0)
    {
        db_free_result(checkResult);
        SendClientMessage(playerid, COLOR_RED, "Laporan tidak ditemukan atau sudah ditutup.");
        return 0;
    }
    db_free_result(checkResult);
    format(query, sizeof(query), "UPDATE player_reports SET status='closed', closed_by='%s' WHERE report_id=%d AND status='open'", gAccountName[playerid], reportId);
    new DBResult:updateResult = RunDatabaseQuery(query);
    if (updateResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Laporan gagal ditutup.");
        return 0;
    }
    db_free_result(updateResult);
    SendClientMessage(playerid, COLOR_GREEN, "Laporan berhasil ditutup.");
    return 1;
}

stock SendLocalRoleplayMessage(playerid, const message[], Float:range)
{
    if (!IsPlayerConnected(playerid) || !gAuthenticated[playerid]) return 0;
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    new playerInterior = GetPlayerInterior(playerid);
    new playerWorld = GetPlayerVirtualWorld(playerid);
    for (new targetid = 0; targetid < MAX_PLAYERS; targetid++)
    {
        if (!IsPlayerConnected(targetid) || !gAuthenticated[targetid]) continue;
        if (GetPlayerInterior(targetid) != playerInterior || GetPlayerVirtualWorld(targetid) != playerWorld) continue;
        if (IsPlayerInRangeOfPoint(targetid, range, x, y, z))
            SendClientMessage(targetid, COLOR_WHITE, message);
    }
    return 1;
}

stock LoadCharacterProfile(playerid)
{
    if (gDatabase == DB:0) return 0;
    new query[192];
    format(query, sizeof(query), "INSERT OR IGNORE INTO character_profiles (name, age, gender, origin) VALUES ('%s', 18, 0, 0)", gAccountName[playerid]);
    new DBResult:insertResult = db_query(gDatabase, query);
    if (insertResult == DBResult:0) return 0;
    db_free_result(insertResult);
    format(query, sizeof(query), "SELECT age, gender, origin FROM character_profiles WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0 || db_num_rows(result) != 1)
    {
        if (result != DBResult:0) db_free_result(result);
        printf("[REPUBLIK] ERROR: gagal memuat profil karakter %s.", gAccountName[playerid]);
        return 0;
    }
    new value[16];
    db_get_field_assoc(result, "age", value, sizeof(value));
    gCharacterAge[playerid] = strval(value);
    db_get_field_assoc(result, "gender", value, sizeof(value));
    gCharacterGender[playerid] = strval(value);
    db_get_field_assoc(result, "origin", value, sizeof(value));
    gCharacterOrigin[playerid] = strval(value);
    db_free_result(result);
    if (gCharacterAge[playerid] < 18 || gCharacterAge[playerid] > 80 || gCharacterGender[playerid] < 0 || gCharacterGender[playerid] > 2 || gCharacterOrigin[playerid] < 0 || gCharacterOrigin[playerid] > 5)
    {
        printf("[REPUBLIK] WARNING: data profil %s tidak valid; memakai nilai default.", gAccountName[playerid]);
        gCharacterAge[playerid] = 18;
        gCharacterGender[playerid] = 0;
        gCharacterOrigin[playerid] = 0;
        return UpdateCharacterProfile(playerid, 18, 0, 0);
    }
    return 1;
}

stock UpdateCharacterProfile(playerid, age, gender, origin)
{
    if (gDatabase == DB:0 || age < 18 || age > 80 || gender < 0 || gender > 2 || origin < 0 || origin > 5) return 0;
    new query[256];
    format(query, sizeof(query), "UPDATE character_profiles SET age=%d, gender=%d, origin=%d WHERE name='%s'", age, gender, origin, gAccountName[playerid]);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0) return 0;
    db_free_result(result);
    gCharacterAge[playerid] = age;
    gCharacterGender[playerid] = gender;
    gCharacterOrigin[playerid] = origin;
    return 1;
}

stock ShowCharacterProfile(playerid)
{
    new genderText[16], originText[24], message[144];
    switch (gCharacterGender[playerid])
    {
        case 1: format(genderText, sizeof(genderText), "Laki-laki");
        case 2: format(genderText, sizeof(genderText), "Perempuan");
        default: format(genderText, sizeof(genderText), "Belum diatur");
    }
    switch (gCharacterOrigin[playerid])
    {
        case 1: format(originText, sizeof(originText), "Bandung");
        case 2: format(originText, sizeof(originText), "Surabaya");
        case 3: format(originText, sizeof(originText), "Medan");
        case 4: format(originText, sizeof(originText), "Yogyakarta");
        case 5: format(originText, sizeof(originText), "Makassar");
        default: format(originText, sizeof(originText), "Jakarta");
    }
    SendClientMessage(playerid, COLOR_GREEN, "===== PROFIL KARAKTER REPUBLIK ROLEPLAY =====");
    format(message, sizeof(message), "Nama: %s | Usia: %d tahun", gAccountName[playerid], gCharacterAge[playerid]);
    SendClientMessage(playerid, COLOR_WHITE, message);
    format(message, sizeof(message), "Jenis kelamin: %s | Asal: %s", genderText, originText);
    SendClientMessage(playerid, COLOR_WHITE, message);
    SendClientMessage(playerid, COLOR_GREY, "Asal: 1 Jakarta, 2 Bandung, 3 Surabaya, 4 Medan, 5 Yogyakarta, 6 Makassar.");
    return 1;
}

stock IsPositiveInteger(const value[])
{
    if (value[0] == EOS) return 0;
    for (new i = 0; value[i] != EOS; i++)
        if (value[i] < '0' || value[i] > '9') return 0;
    return (strval(value) > 0);
}

stock ShowPlayerInventory(playerid)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;
    new query[192];
    format(query, sizeof(query), "SELECT item_id, quantity FROM player_inventory WHERE name='%s' AND quantity > 0 ORDER BY item_id", gAccountName[playerid]);
    new DBResult:result = db_query(gDatabase, query);
    if (result == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Inventaris gagal dimuat dari database.");
        return 0;
    }
    SendClientMessage(playerid, COLOR_GREEN, "===== INVENTARIS REPUBLIK ROLEPLAY =====");
    if (db_num_rows(result) == 0)
        SendClientMessage(playerid, COLOR_GREY, "Inventaris kosong. Item awal diberikan saat registrasi akun baru.");
    else
    {
        new itemText[12], quantityText[12], line[96], itemName[24];
        do
        {
            db_get_field_assoc(result, "item_id", itemText, sizeof(itemText));
            db_get_field_assoc(result, "quantity", quantityText, sizeof(quantityText));
            switch (strval(itemText))
            {
                case 1: format(itemName, sizeof(itemName), "Roti");
                case 2: format(itemName, sizeof(itemName), "Air Mineral");
                case 3: format(itemName, sizeof(itemName), "Medkit");
                default: format(itemName, sizeof(itemName), "Item tidak dikenal");
            }
            format(line, sizeof(line), "ID %s - %s: %s buah", itemText, itemName, quantityText);
            SendClientMessage(playerid, COLOR_WHITE, line);
        }
        while (db_next_row(result));
    }
    db_free_result(result);
    SendClientMessage(playerid, COLOR_GREY, "Gunakan /useitem [ID]. 1 Roti, 2 Air Mineral, 3 Medkit.");
    return 1;
}

stock UsePlayerInventoryItem(playerid, itemId)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid] || itemId < 1 || itemId > 3) return 0;
    new DBResult:transactionResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (transactionResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database sibuk. Coba gunakan item kembali.");
        return 0;
    }
    db_free_result(transactionResult);

    new query[256];
    format(query, sizeof(query), "SELECT quantity FROM player_inventory WHERE name='%s' AND item_id=%d LIMIT 1", gAccountName[playerid], itemId);
    new DBResult:readResult = db_query(gDatabase, query);
    if (readResult == DBResult:0 || db_num_rows(readResult) != 1)
    {
        if (readResult != DBResult:0) db_free_result(readResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Kamu tidak memiliki item tersebut.");
        return 0;
    }
    new quantityText[12];
    db_get_field_assoc(readResult, "quantity", quantityText, sizeof(quantityText));
    new quantity = strval(quantityText);
    db_free_result(readResult);
    if (quantity <= 0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Jumlah item tidak mencukupi.");
        return 0;
    }

    new newHunger = gPlayerHunger[playerid];
    new newThirst = gPlayerThirst[playerid];
    if (itemId == 1)
    {
        newHunger += 25;
        if (newHunger > 100) newHunger = 100;
    }
    else if (itemId == 2)
    {
        newThirst += 25;
        if (newThirst > 100) newThirst = 100;
    }

    format(query, sizeof(query), "UPDATE player_inventory SET quantity=quantity-1 WHERE name='%s' AND item_id=%d AND quantity > 0", gAccountName[playerid], itemId);
    new DBResult:updateResult = db_query(gDatabase, query);
    if (updateResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Item gagal digunakan; inventaris tidak berubah.");
        return 0;
    }
    db_free_result(updateResult);

    // Persist consumable effects in the same transaction as item consumption.
    if (itemId == 1 || itemId == 2)
    {
        format(query, sizeof(query), "UPDATE player_needs SET hunger=%d, thirst=%d WHERE name='%s'", newHunger, newThirst, gAccountName[playerid]);
        new DBResult:needsResult = db_query(gDatabase, query);
        if (needsResult == DBResult:0)
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Efek item gagal disimpan; item tidak jadi dikonsumsi.");
            return 0;
        }
        db_free_result(needsResult);
    }

    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Transaksi item gagal disimpan.");
        return 0;
    }
    db_free_result(commitResult);

    gPlayerHunger[playerid] = newHunger;
    gPlayerThirst[playerid] = newThirst;
    if (itemId == 1) SendClientMessage(playerid, COLOR_GREEN, "Kamu memakan roti. Rasa lapar berkurang.");
    else if (itemId == 2) SendClientMessage(playerid, COLOR_GREEN, "Kamu meminum air mineral. Rasa haus berkurang.");
    else
    {
        new Float:health;
        GetPlayerHealth(playerid, health);
        health += 25.0;
        if (health > 100.0) health = 100.0;
        SetPlayerHealth(playerid, health);
        SendClientMessage(playerid, COLOR_GREEN, "Medkit digunakan. Kesehatan bertambah.");
    }
    RefreshPlayerHUD(playerid);
    return 1;
}

stock LoadPlayerJob(playerid)
{
    if (gDatabase == DB:0) return 0;
    new query[192];
    format(query, sizeof(query), "INSERT OR IGNORE INTO player_jobs (name, job_id, last_work_at) VALUES ('%s', 0, NULL)", gAccountName[playerid]);
    new DBResult:insertResult = RunDatabaseQuery(query);
    if (insertResult == DBResult:0) return 0;
    db_free_result(insertResult);
    format(query, sizeof(query), "INSERT OR IGNORE INTO player_job_progress(name) VALUES('%s')", gAccountName[playerid]);
    new DBResult:progressInsertResult = RunDatabaseQuery(query);
    if (progressInsertResult == DBResult:0) return 0;
    db_free_result(progressInsertResult);
    format(query, sizeof(query), "SELECT job_id FROM player_jobs WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:readResult = RunDatabaseQuery(query);
    if (readResult == DBResult:0 || db_num_rows(readResult) != 1)
    {
        if (readResult != DBResult:0) db_free_result(readResult);
        return 0;
    }
    new value[16];
    db_get_field_assoc(readResult, "job_id", value, sizeof(value));
    gPlayerJob[playerid] = strval(value);
    db_free_result(readResult);
    if (gPlayerJob[playerid] < 0 || gPlayerJob[playerid] > 3) return 0;
    return 1;
}

stock LoadPlayerFaction(playerid)
{
    if (gDatabase == DB:0 || !IsValidAccountName(gAccountName[playerid])) return 0;
    gPlayerFaction[playerid] = 0;
    gPlayerFactionRank[playerid] = 0;
    // Legacy faction layouts are isolated from the core account/login flow.
    if (!gFactionsAvailable) return 1;
    new query[192];
    format(query, sizeof(query), "SELECT faction_id, faction_rank FROM faction_members WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0) return 0;
    if (db_num_rows(result) == 1)
    {
        new value[16];
        db_get_field_assoc(result, "faction_id", value, sizeof(value));
        gPlayerFaction[playerid] = strval(value);
        db_get_field_assoc(result, "faction_rank", value, sizeof(value));
        gPlayerFactionRank[playerid] = strval(value);
    }
    db_free_result(result);
    if (gPlayerFaction[playerid] < 0 || gPlayerFaction[playerid] > 4 ||
        gPlayerFactionRank[playerid] < 0 || gPlayerFactionRank[playerid] > 10) return 0;
    return 1;
}

stock ShowFactionList(playerid)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;
    if (!gFactionsAvailable)
    {
        SendClientMessage(playerid, COLOR_RED, "Sistem organisasi sedang diperbaiki. Login dan fitur akun tetap normal.");
        return 0;
    }
    new DBResult:result = RunDatabaseQuery("SELECT faction_id, faction_name, faction_type FROM factions ORDER BY faction_id");
    if (result == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Daftar organisasi gagal dibaca.");
        return 0;
    }
    SendClientMessage(playerid, COLOR_GREEN, "===== ORGANISASI REPUBLIK ROLEPLAY =====");
    new idText[8], name[64], type[24], line[112];
    if (db_num_rows(result) == 0) SendClientMessage(playerid, COLOR_GREY, "Belum ada organisasi terdaftar.");
    else
    {
        do
        {
            db_get_field_assoc(result, "faction_id", idText, sizeof(idText));
            db_get_field_assoc(result, "faction_name", name, sizeof(name));
            db_get_field_assoc(result, "faction_type", type, sizeof(type));
            format(line, sizeof(line), "ID %s | %s (%s)", idText, name, type);
            SendClientMessage(playerid, COLOR_WHITE, line);
        }
        while (db_next_row(result));
    }
    db_free_result(result);
    SendClientMessage(playerid, COLOR_GREY, "Penerimaan anggota dan pangkat dikelola oleh admin.");
    return 1;
}

stock ShowPlayerFaction(playerid)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;
    if (!gFactionsAvailable)
    {
        SendClientMessage(playerid, COLOR_RED, "Sistem organisasi sedang diperbaiki. Login dan fitur akun tetap normal.");
        return 0;
    }
    if (gPlayerFaction[playerid] == 0)
    {
        SendClientMessage(playerid, COLOR_GREY, "Kamu belum tergabung dalam organisasi.");
        return 1;
    }
    new query[160], name[64], message[112];
    format(query, sizeof(query), "SELECT faction_name FROM factions WHERE faction_id=%d LIMIT 1", gPlayerFaction[playerid]);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0 || db_num_rows(result) != 1)
    {
        if (result != DBResult:0) db_free_result(result);
        SendClientMessage(playerid, COLOR_RED, "Data organisasi tidak tersedia.");
        return 0;
    }
    db_get_field_assoc(result, "faction_name", name, sizeof(name));
    db_free_result(result);
    format(message, sizeof(message), "Organisasi: %s | ID: %d | Pangkat: %d/10", name, gPlayerFaction[playerid], gPlayerFactionRank[playerid]);
    SendClientMessage(playerid, COLOR_GREEN, message);
    return 1;
}

stock SetPlayerFaction(adminid, targetid, factionId, factionRank)
{
    if (!gFactionsAvailable)
    {
        SendClientMessage(adminid, COLOR_RED, "Sistem organisasi sedang diperbaiki; perubahan fraksi dinonaktifkan sementara.");
        return 0;
    }
    if (gDatabase == DB:0 || !IsPlayerAdmin(adminid) || !IsPlayerConnected(targetid) ||
        !gAuthenticated[targetid] || !IsValidAccountName(gAccountName[targetid]) ||
        factionId < 0 || factionId > 4 || (factionId == 0 && factionRank != 0) ||
        (factionId > 0 && (factionRank < 1 || factionRank > 10))) return 0;
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0) return 0;
    db_free_result(beginResult);
    new oldFaction = gPlayerFaction[targetid], oldRank = gPlayerFactionRank[targetid];
    new query[512], DBResult:writeResult;
    if (factionId == 0)
        format(query, sizeof(query), "DELETE FROM faction_members WHERE name='%s'", gAccountName[targetid]);
    else
        format(query, sizeof(query), "INSERT INTO faction_members(name,faction_id,faction_rank) VALUES('%s',%d,%d) ON CONFLICT(name) DO UPDATE SET faction_id=excluded.faction_id,faction_rank=excluded.faction_rank", gAccountName[targetid], factionId, factionRank);
    writeResult = RunDatabaseQuery(query);
    if (writeResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(adminid, COLOR_RED, "Perubahan anggota gagal disimpan.");
        return 0;
    }
    db_free_result(writeResult);
    format(query, sizeof(query), "INSERT INTO faction_audit(actor_name,target_name,old_faction_id,new_faction_id,old_rank,new_rank) VALUES('%s','%s',%d,%d,%d,%d)", gAccountName[adminid], gAccountName[targetid], oldFaction, factionId, oldRank, factionRank);
    writeResult = RunDatabaseQuery(query);
    if (writeResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(adminid, COLOR_RED, "Audit organisasi gagal ditulis. Perubahan dibatalkan.");
        return 0;
    }
    db_free_result(writeResult);
    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(adminid, COLOR_RED, "Transaksi organisasi gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    gPlayerFaction[targetid] = factionId;
    gPlayerFactionRank[targetid] = factionRank;
    if (factionId == 0)
        SendClientMessage(targetid, COLOR_GREY, "Kamu telah dikeluarkan dari organisasi.");
    else
    {
        new message[96];
        format(message, sizeof(message), "Keanggotaan organisasi diperbarui: ID %d, pangkat %d.", factionId, factionRank);
        SendClientMessage(targetid, COLOR_GREEN, message);
    }
    SendClientMessage(adminid, COLOR_GREEN, "Keanggotaan dan audit organisasi berhasil diperbarui.");
    return 1;
}

stock ShowPlayerJob(playerid)
{
    new jobName[24], message[128];
    switch (gPlayerJob[playerid])
    {
        case 1: format(jobName, sizeof(jobName), "Kurir");
        case 2: format(jobName, sizeof(jobName), "Petani");
        case 3: format(jobName, sizeof(jobName), "Mekanik");
        default: format(jobName, sizeof(jobName), "Belum bekerja");
    }
    format(message, sizeof(message), "Pekerjaan saat ini: %s", jobName);
    SendClientMessage(playerid, COLOR_GREEN, message);
    new progressQuery[192], value[24];
    format(progressQuery, sizeof(progressQuery), "SELECT level, xp, completed_jobs, total_earned FROM player_job_progress WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:progressResult = RunDatabaseQuery(progressQuery);
    if (progressResult != DBResult:0 && db_num_rows(progressResult) == 1)
    {
        new level, xp, completed, earned;
        db_get_field_assoc(progressResult, "level", value, sizeof(value)); level = strval(value);
        db_get_field_assoc(progressResult, "xp", value, sizeof(value)); xp = strval(value);
        db_get_field_assoc(progressResult, "completed_jobs", value, sizeof(value)); completed = strval(value);
        db_get_field_assoc(progressResult, "total_earned", value, sizeof(value)); earned = strval(value);
        format(message, sizeof(message), "Level %d | XP %d/%d | Misi %d | Total upah $%d", level, xp, level * 100, completed, earned);
        SendClientMessage(playerid, COLOR_GREEN, message);
    }
    if (progressResult != DBResult:0) db_free_result(progressResult);
    SendClientMessage(playerid, COLOR_GREY, "Upah dasar: Kurir $250, Petani $300, Mekanik $350. Bonus level +2%% per level (maks. level 20).");
    SendClientMessage(playerid, COLOR_GREY, "Pilih satu kali dengan /job [1-3], lalu ikuti checkpoint setelah /work.");
    return 1;
}

stock SetPlayerJob(playerid, jobId)
{
    if (gDatabase == DB:0 || jobId < 1 || jobId > 3) return 0;
    if (gPlayerJob[playerid] != 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Pekerjaan sudah dipilih dan tidak dapat diganti.");
        return 0;
    }
    new query[192];
    format(query, sizeof(query), "UPDATE player_jobs SET job_id=%d WHERE name='%s' AND job_id=0", jobId, gAccountName[playerid]);
    new DBResult:updateResult = RunDatabaseQuery(query);
    if (updateResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Pekerjaan gagal disimpan ke database.");
        return 0;
    }
    db_free_result(updateResult);
    format(query, sizeof(query), "SELECT job_id FROM player_jobs WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:verifyResult = RunDatabaseQuery(query);
    if (verifyResult == DBResult:0 || db_num_rows(verifyResult) != 1)
    {
        if (verifyResult != DBResult:0) db_free_result(verifyResult);
        SendClientMessage(playerid, COLOR_RED, "Verifikasi pekerjaan gagal. Hubungi admin.");
        return 0;
    }
    new value[16];
    db_get_field_assoc(verifyResult, "job_id", value, sizeof(value));
    new storedJob = strval(value);
    db_free_result(verifyResult);
    if (storedJob != jobId)
    {
        SendClientMessage(playerid, COLOR_RED, "Pekerjaan sudah pernah dipilih atau data berubah.");
        return 0;
    }
    gPlayerJob[playerid] = storedJob;
    SendClientMessage(playerid, COLOR_GREEN, "Pekerjaan berhasil dipilih dan tersimpan permanen.");
    ShowPlayerJob(playerid);
    return 1;
}

stock CancelPlayerWorkMission(playerid)
{
    if (gWorkMissionActive[playerid])
    {
        DisablePlayerCheckpoint(playerid);
        gWorkMissionActive[playerid] = false;
        gWorkMissionStartedAt[playerid] = 0;
        gWorkMissionX[playerid] = 0.0;
        gWorkMissionY[playerid] = 0.0;
        gWorkMissionZ[playerid] = 0.0;
    }
    return 1;
}

stock PerformPlayerWork(playerid)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;
    if (gPlayerJob[playerid] < 1 || gPlayerJob[playerid] > 3)
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu belum memiliki pekerjaan. Pilih dahulu dengan /job [1-3].");
        return 0;
    }
    if (gWorkMissionActive[playerid])
    {
        SendClientMessage(playerid, COLOR_RED, "Selesaikan tugas yang sedang berjalan terlebih dahulu.");
        return 0;
    }

    switch (gPlayerJob[playerid])
    {
        case 1:
        {
            gWorkMissionX[playerid] = 1960.0;
            gWorkMissionY[playerid] = -2180.0;
            gWorkMissionZ[playerid] = 13.5;
        }
        case 2:
        {
            gWorkMissionX[playerid] = 2220.0;
            gWorkMissionY[playerid] = -1720.0;
            gWorkMissionZ[playerid] = 13.5;
        }
        case 3:
        {
            gWorkMissionX[playerid] = 1481.0;
            gWorkMissionY[playerid] = -1771.0;
            gWorkMissionZ[playerid] = 18.8;
        }
    }
    gWorkMissionActive[playerid] = true;
    gWorkMissionStartedAt[playerid] = GetTickCount();
    SetPlayerCheckpoint(playerid, gWorkMissionX[playerid], gWorkMissionY[playerid], gWorkMissionZ[playerid], 4.0);
    SendClientMessage(playerid, COLOR_GREEN, "Misi pekerjaan dimulai. Ikuti checkpoint untuk menyelesaikan tugas.");
    return 1;
}

stock CompletePlayerWork(playerid)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;
    if (gPlayerJob[playerid] < 1 || gPlayerJob[playerid] > 3)
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu belum memiliki pekerjaan. Pilih dahulu dengan /job [1-3].");
        return 0;
    }
    new baseReward = 250;
    if (gPlayerJob[playerid] == 2) baseReward = 300;
    else if (gPlayerJob[playerid] == 3) baseReward = 350;

    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database sedang sibuk. Coba lagi.");
        return 0;
    }
    db_free_result(beginResult);

    new query[320];
    format(query, sizeof(query), "SELECT job_id, CASE WHEN last_work_at IS NOT NULL AND datetime(last_work_at, '+60 seconds') > CURRENT_TIMESTAMP THEN 1 ELSE 0 END AS on_cooldown FROM player_jobs WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:jobResult = RunDatabaseQuery(query);
    if (jobResult == DBResult:0 || db_num_rows(jobResult) != 1)
    {
        if (jobResult != DBResult:0) db_free_result(jobResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Data pekerjaan tidak ditemukan. Transaksi dibatalkan.");
        return 0;
    }
    new value[16];
    db_get_field_assoc(jobResult, "job_id", value, sizeof(value));
    new storedJob = strval(value);
    db_get_field_assoc(jobResult, "on_cooldown", value, sizeof(value));
    new onCooldown = strval(value);
    db_free_result(jobResult);
    if (storedJob != gPlayerJob[playerid] || storedJob < 1 || storedJob > 3)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Data pekerjaan tidak cocok. Silakan login ulang.");
        return 0;
    }
    if (onCooldown)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Kamu harus menunggu 60 detik sebelum mengambil tugas berikutnya.");
        return 0;
    }

    format(query, sizeof(query), "SELECT level, xp, completed_jobs, total_earned FROM player_job_progress WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:progressReadResult = RunDatabaseQuery(query);
    if (progressReadResult == DBResult:0 || db_num_rows(progressReadResult) != 1)
    {
        if (progressReadResult != DBResult:0) db_free_result(progressReadResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Progres pekerjaan tidak ditemukan. Pembayaran dibatalkan.");
        return 0;
    }
    new level, xp, completed, totalEarned;
    db_get_field_assoc(progressReadResult, "level", value, sizeof(value)); level = strval(value);
    db_get_field_assoc(progressReadResult, "xp", value, sizeof(value)); xp = strval(value);
    db_get_field_assoc(progressReadResult, "completed_jobs", value, sizeof(value)); completed = strval(value);
    db_get_field_assoc(progressReadResult, "total_earned", value, sizeof(value)); totalEarned = strval(value);
    db_free_result(progressReadResult);
    if (level < 1 || level > 20 || xp < 0 || completed < 0 || totalEarned < 0 || totalEarned > 2000000000 - baseReward)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Data progres pekerjaan tidak valid. Pembayaran dibatalkan.");
        return 0;
    }
    new reward = baseReward + (baseReward * (level - 1) * 2 / 100);
    new newXP = xp + 25, newLevel = level;
    while (newLevel < 20 && newXP >= newLevel * 100)
    {
        newXP -= newLevel * 100;
        newLevel++;
    }
    if (newLevel >= 20 && newXP > 1999) newXP = 1999;
    if (reward > 2000000000 - totalEarned) reward = 2000000000 - totalEarned;

    format(query, sizeof(query), "SELECT cash FROM accounts WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:cashResult = RunDatabaseQuery(query);
    if (cashResult == DBResult:0 || db_num_rows(cashResult) != 1)
    {
        if (cashResult != DBResult:0) db_free_result(cashResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo akun gagal dibaca. Upah tidak diberikan.");
        return 0;
    }
    db_get_field_assoc(cashResult, "cash", value, sizeof(value));
    new currentCash = strval(value);
    db_free_result(cashResult);
    if (currentCash < 0 || currentCash > 2000000000 - reward)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo mencapai batas maksimum; upah tidak dapat ditambahkan.");
        return 0;
    }

    format(query, sizeof(query), "UPDATE accounts SET cash=%d WHERE name='%s' AND cash=%d", currentCash + reward, gAccountName[playerid], currentCash);
    new DBResult:cashUpdateResult = RunDatabaseQuery(query);
    if (cashUpdateResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Upah gagal disimpan. Tidak ada uang yang ditambahkan.");
        return 0;
    }
    db_free_result(cashUpdateResult);
    format(query, sizeof(query), "UPDATE player_jobs SET last_work_at=CURRENT_TIMESTAMP WHERE name='%s' AND job_id=%d", gAccountName[playerid], storedJob);
    new DBResult:timeUpdateResult = RunDatabaseQuery(query);
    if (timeUpdateResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Cooldown gagal disimpan. Upah dibatalkan.");
        return 0;
    }
    db_free_result(timeUpdateResult);
    format(query, sizeof(query), "UPDATE player_job_progress SET xp=%d, level=%d, completed_jobs=completed_jobs+1, total_earned=total_earned+%d WHERE name='%s' AND level=%d AND xp=%d AND completed_jobs=%d", newXP, newLevel, reward, gAccountName[playerid], level, xp, completed);
    new DBResult:progressUpdateResult = RunDatabaseQuery(query);
    if (progressUpdateResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Penyimpanan XP gagal. Upah dibatalkan.");
        return 0;
    }
    db_free_result(progressUpdateResult);
    if (!RecordMoneyTransaction("SYSTEM", gAccountName[playerid], reward, "job_payout"))
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Catatan audit upah gagal. Pembayaran dibatalkan.");
        return 0;
    }
    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Transaksi upah gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    SetPlayerCash(playerid, currentCash + reward);
    new message[96];
    format(message, sizeof(message), "Misi selesai! Upah $%d | XP +25 | Level %d%s. Berikutnya 60 detik.", reward, newLevel, (newLevel > level) ? " (NAIK LEVEL)" : "");
    SendClientMessage(playerid, COLOR_GREEN, message);
    return 1;
}

stock IsAllowedCarModel(modelId)
{
    switch (modelId)
    {
        case 400, 401, 404, 405, 410, 411, 412, 415, 418, 419, 420, 421, 422, 426, 429, 434, 436, 439, 445, 451, 458, 466, 467, 474, 475, 477, 478, 479, 480:
        {
            return 1;
        }
    }
    return 0;
}

stock BuyPlayerVehicle(playerid, modelId)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database sibuk. Coba kembali.");
        return 0;
    }
    db_free_result(beginResult);
    new query[320];
    format(query, sizeof(query), "SELECT model_id FROM owned_vehicles WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:ownedResult = RunDatabaseQuery(query);
    if (ownedResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Data kendaraan gagal diperiksa.");
        return 0;
    }
    if (db_num_rows(ownedResult) > 0)
    {
        db_free_result(ownedResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Kamu sudah memiliki kendaraan. Jual dahulu sebelum membeli lagi.");
        return 0;
    }
    db_free_result(ownedResult);
    format(query, sizeof(query), "SELECT cash FROM accounts WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:cashResult = RunDatabaseQuery(query);
    if (cashResult == DBResult:0 || db_num_rows(cashResult) != 1)
    {
        if (cashResult != DBResult:0) db_free_result(cashResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo gagal dibaca.");
        return 0;
    }
    new value[24];
    db_get_field_assoc(cashResult, "cash", value, sizeof(value));
    new cash = strval(value);
    db_free_result(cashResult);
    if (cash < 150000)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Uang tidak cukup. Harga kendaraan $150.000.");
        return 0;
    }
    format(query, sizeof(query), "UPDATE accounts SET cash=%d WHERE name='%s' AND cash=%d", cash - 150000, gAccountName[playerid], cash);
    new DBResult:debitResult = RunDatabaseQuery(query);
    if (debitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Pembayaran gagal. Pembelian dibatalkan.");
        return 0;
    }
    db_free_result(debitResult);
    format(query, sizeof(query), "INSERT INTO owned_vehicles (name, model_id, purchase_price) VALUES ('%s', %d, 150000)", gAccountName[playerid], modelId);
    new DBResult:insertResult = RunDatabaseQuery(query);
    if (insertResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Penyimpanan kendaraan gagal. Pembayaran dibatalkan.");
        return 0;
    }
    db_free_result(insertResult);
    format(query, sizeof(query), "INSERT INTO vehicle_tax(name,paid_until,updated_at) VALUES('%s',%d,%d)", gAccountName[playerid], gettime() + 2592000, gettime());
    new DBResult:taxInsertResult = RunDatabaseQuery(query);
    if (taxInsertResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Masa pajak awal gagal dibuat. Pembelian dibatalkan.");
        return 0;
    }
    db_free_result(taxInsertResult);
    if (!RecordMoneyTransaction(gAccountName[playerid], "SYSTEM", 150000, "vehicle_purchase"))
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Catatan audit pembelian kendaraan gagal. Transaksi dibatalkan.");
        return 0;
    }
    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Transaksi pembelian gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    SetPlayerCash(playerid, cash - 150000);
    SendClientMessage(playerid, COLOR_GREEN, "Kendaraan berhasil dibeli dan kepemilikan tersimpan permanen.");
    SpawnOwnedVehicle(playerid);
    return 1;
}

stock SaveOwnedVehicleState(playerid, bool:notify = true)
{
    if (!gAuthenticated[playerid] || gDatabase == DB:0 || gOwnedVehicle[playerid] == INVALID_VEHICLE_ID) return 0;
    if (GetPlayerState(playerid) != PLAYER_STATE_DRIVER || GetPlayerVehicleID(playerid) != gOwnedVehicle[playerid])
    {
        if (notify) SendClientMessage(playerid, COLOR_RED, "Kamu harus menjadi pengemudi kendaraan milikmu untuk memarkirkannya.");
        return 0;
    }

    new Float:x, Float:y, Float:z, Float:angle, Float:vehicleHealth;
    GetVehiclePos(gOwnedVehicle[playerid], x, y, z);
    GetVehicleZAngle(gOwnedVehicle[playerid], angle);
    GetVehicleHealth(gOwnedVehicle[playerid], vehicleHealth);
    new panels, doors, lights, tires;
    GetVehicleDamageStatus(gOwnedVehicle[playerid], panels, doors, lights, tires);
    new pendingMeters = floatround(gVehicleOdoPendingMeters[playerid]);
    if (pendingMeters < 0) pendingMeters = 0;

    // One transaction protects position, fuel/health, damage, and unflushed mileage
    // from partial saves. Runtime pending mileage is cleared only after COMMIT.
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0)
    {
        if (notify) SendClientMessage(playerid, COLOR_RED, "Database sibuk; kondisi kendaraan belum disimpan.");
        return 0;
    }
    db_free_result(beginResult);

    new query[512], odometerText[24];
    format(query, sizeof(query), "SELECT total_meters FROM vehicle_odometer WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:odometerResult = RunDatabaseQuery(query);
    if (odometerResult == DBResult:0 || db_num_rows(odometerResult) != 1)
    {
        if (odometerResult != DBResult:0) db_free_result(odometerResult);
        RollbackDatabaseTransaction();
        if (notify) SendClientMessage(playerid, COLOR_RED, "Data odometer gagal dibaca; kondisi kendaraan belum disimpan.");
        return 0;
    }
    db_get_field_assoc(odometerResult, "total_meters", odometerText, sizeof(odometerText));
    new currentMeters = strval(odometerText);
    db_free_result(odometerResult);
    if (pendingMeters > 0)
    {
        if (currentMeters < 0 || currentMeters > 2000000000 - pendingMeters)
        {
            RollbackDatabaseTransaction();
            if (notify) SendClientMessage(playerid, COLOR_RED, "Batas odometer tercapai; kondisi kendaraan belum disimpan.");
            return 0;
        }
        format(query, sizeof(query), "UPDATE vehicle_odometer SET total_meters=total_meters+%d,updated_at=%d WHERE name='%s' AND total_meters=%d", pendingMeters, gettime(), gAccountName[playerid], currentMeters);
        new DBResult:odometerSaveResult = RunDatabaseQuery(query);
        if (odometerSaveResult == DBResult:0)
        {
            RollbackDatabaseTransaction();
            if (notify) SendClientMessage(playerid, COLOR_RED, "Odometer kendaraan gagal disimpan.");
            return 0;
        }
        db_free_result(odometerSaveResult);
    }

    format(query, sizeof(query), "INSERT OR REPLACE INTO vehicle_state (name,x,y,z,angle,interior,world) VALUES ('%s',%f,%f,%f,%f,%d,%d)", gAccountName[playerid], x, y, z, angle, GetPlayerInterior(playerid), GetPlayerVirtualWorld(playerid));
    new DBResult:stateSaveResult = RunDatabaseQuery(query);
    if (stateSaveResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        if (notify) SendClientMessage(playerid, COLOR_RED, "Lokasi parkir gagal disimpan.");
        return 0;
    }
    db_free_result(stateSaveResult);

    format(query, sizeof(query), "INSERT OR IGNORE INTO vehicle_maintenance(name,fuel,health,updated_at) VALUES('%s',%d,%.1f,%d)", gAccountName[playerid], gOwnedVehicleFuel[playerid], vehicleHealth, gettime());
    new DBResult:maintenanceSeedResult = RunDatabaseQuery(query);
    if (maintenanceSeedResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        if (notify) SendClientMessage(playerid, COLOR_RED, "Data kondisi kendaraan gagal disiapkan.");
        return 0;
    }
    db_free_result(maintenanceSeedResult);
    format(query, sizeof(query), "UPDATE vehicle_maintenance SET fuel=%d,health=%.1f,updated_at=%d WHERE name='%s'", gOwnedVehicleFuel[playerid], vehicleHealth, gettime(), gAccountName[playerid]);
    new DBResult:maintenanceSaveResult = RunDatabaseQuery(query);
    if (maintenanceSaveResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        if (notify) SendClientMessage(playerid, COLOR_RED, "Kondisi kendaraan gagal disimpan.");
        return 0;
    }
    db_free_result(maintenanceSaveResult);

    format(query, sizeof(query), "INSERT OR IGNORE INTO vehicle_damage(name,panels,doors,lights,tires,updated_at) VALUES('%s',%d,%d,%d,%d,%d)", gAccountName[playerid], panels, doors, lights, tires, gettime());
    new DBResult:damageSeedResult = RunDatabaseQuery(query);
    if (damageSeedResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        if (notify) SendClientMessage(playerid, COLOR_RED, "Data kerusakan kendaraan gagal disiapkan.");
        return 0;
    }
    db_free_result(damageSeedResult);
    format(query, sizeof(query), "UPDATE vehicle_damage SET panels=%d,doors=%d,lights=%d,tires=%d,updated_at=%d WHERE name='%s'", panels, doors, lights, tires, gettime(), gAccountName[playerid]);
    new DBResult:damageSaveResult = RunDatabaseQuery(query);
    if (damageSaveResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        if (notify) SendClientMessage(playerid, COLOR_RED, "Data kerusakan kendaraan gagal disimpan.");
        return 0;
    }
    db_free_result(damageSaveResult);

    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        if (notify) SendClientMessage(playerid, COLOR_RED, "Transaksi penyimpanan kendaraan gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    if (pendingMeters > 0)
    {
        gVehicleOdoPendingMeters[playerid] -= float(pendingMeters);
        if (gVehicleOdoPendingMeters[playerid] < 0.0) gVehicleOdoPendingMeters[playerid] = 0.0;
        gVehicleOdoLastSaveTick[playerid] = gettime();
    }
    if (notify) SendClientMessage(playerid, COLOR_GREEN, "Lokasi dan seluruh kondisi kendaraan berhasil disimpan.");
    return 1;
}

stock SetOwnedVehicleLock(playerid, bool:locked)
{
    if (!gAuthenticated[playerid] || gOwnedVehicle[playerid] == INVALID_VEHICLE_ID)
    {
        SendClientMessage(playerid, COLOR_RED, "Kendaraan pribadimu belum dikeluarkan.");
        return 0;
    }

    new vehicleid = gOwnedVehicle[playerid];
    if (GetPlayerVirtualWorld(playerid) != GetVehicleVirtualWorld(vehicleid))
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu harus berada di dunia kendaraanmu.");
        return 0;
    }

    if (GetPlayerVehicleID(playerid) != vehicleid)
    {
        new Float:x, Float:y, Float:z;
        GetVehiclePos(vehicleid, x, y, z);
        if (!IsPlayerInRangeOfPoint(playerid, 5.0, x, y, z))
        {
            SendClientMessage(playerid, COLOR_RED, "Kamu harus berada maksimal 5 meter dari kendaraanmu.");
            return 0;
        }
    }

    // Vehicle parameters are per-player in SA-MP. Apply the lock to every
    // connected client so another player cannot enter while the owner is away.
    for (new targetid = 0; targetid < MAX_PLAYERS; targetid++)
    {
        if (!IsPlayerConnected(targetid)) continue;
        SetVehicleParamsForPlayer(vehicleid, targetid, 0, locked ? 1 : 0);
    }
    gOwnedVehicleLocked[playerid] = locked;

    if (locked)
        SendClientMessage(playerid, COLOR_GREEN, "Kendaraan pribadimu berhasil dikunci.");
    else
        SendClientMessage(playerid, COLOR_GREEN, "Kendaraan pribadimu berhasil dibuka.");
    return 1;
}

stock RepairOwnedVehicle(playerid)
{
    if (!gAuthenticated[playerid] || gDatabase == DB:0 || gOwnedVehicle[playerid] == INVALID_VEHICLE_ID)
    {
        SendClientMessage(playerid, COLOR_RED, "Keluarkan kendaraan pribadimu terlebih dahulu.");
        return 0;
    }
    if (GetPlayerState(playerid) != PLAYER_STATE_DRIVER || GetPlayerVehicleID(playerid) != gOwnedVehicle[playerid])
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu harus menjadi pengemudi kendaraanmu.");
        return 0;
    }
    if (GetPlayerVirtualWorld(playerid) != 0 || !IsPlayerInRangeOfPoint(playerid, 12.0, 1025.0, -1025.0, 32.0))
    {
        SendClientMessage(playerid, COLOR_RED, "Perbaikan hanya tersedia di Pay 'n' Spray Los Santos.");
        return 0;
    }
    new Float:health;
    GetVehicleHealth(gOwnedVehicle[playerid], health);
    new panels, doors, lights, tires;
    GetVehicleDamageStatus(gOwnedVehicle[playerid], panels, doors, lights, tires);
    if (health >= 999.0 && panels == 0 && doors == 0 && lights == 0 && tires == 0)
    {
        SendClientMessage(playerid, COLOR_GREEN, "Mesin dan bodi kendaraanmu tidak membutuhkan perbaikan.");
        return 0;
    }
    new missingHealth = floatround(1000.0 - health, floatround_ceil);
    if (missingHealth < 0) missingHealth = 0;
    new damageSurcharge = 0;
    if (panels != 0) damageSurcharge += 200;
    if (doors != 0) damageSurcharge += 200;
    if (lights != 0) damageSurcharge += 100;
    if (tires != 0) damageSurcharge += 500;
    new cost = missingHealth * 5 + damageSurcharge;
    if (cost < 100) cost = 100;
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0) return 0;
    db_free_result(beginResult);
    new query[256], cashText[24];
    format(query, sizeof(query), "SELECT cash FROM accounts WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:cashResult = RunDatabaseQuery(query);
    if (cashResult == DBResult:0 || db_num_rows(cashResult) != 1)
    {
        if (cashResult != DBResult:0) db_free_result(cashResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo gagal dibaca.");
        return 0;
    }
    db_get_field_assoc(cashResult, "cash", cashText, sizeof(cashText));
    new cash = strval(cashText);
    db_free_result(cashResult);
    if (cash < cost)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Uang tidak cukup untuk memperbaiki kendaraan.");
        return 0;
    }
    format(query, sizeof(query), "UPDATE accounts SET cash=%d WHERE name='%s' AND cash=%d", cash - cost, gAccountName[playerid], cash);
    new DBResult:debitResult = RunDatabaseQuery(query);
    if (debitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Pembayaran bengkel gagal.");
        return 0;
    }
    db_free_result(debitResult);
    format(query, sizeof(query), "UPDATE vehicle_maintenance SET health=1000,updated_at=%d WHERE name='%s'", gettime(), gAccountName[playerid]);
    new DBResult:repairResult = RunDatabaseQuery(query);
    if (repairResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Pembaruan kondisi gagal. Pembayaran dibatalkan.");
        return 0;
    }
    db_free_result(repairResult);
    format(query, sizeof(query), "UPDATE vehicle_damage SET panels=0,doors=0,lights=0,tires=0,updated_at=%d WHERE name='%s'", gettime(), gAccountName[playerid]);
    new DBResult:bodyRepairResult = RunDatabaseQuery(query);
    if (bodyRepairResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Perbaikan bodi gagal. Pembayaran dibatalkan.");
        return 0;
    }
    db_free_result(bodyRepairResult);
    new healthBefore = floatround(health);
    format(query, sizeof(query), "INSERT INTO vehicle_service_history (name,service_type,cost,health_before,health_after) VALUES ('%s','repair',%d,%d,1000)", gAccountName[playerid], cost, healthBefore);
    new DBResult:historyInsertResult = RunDatabaseQuery(query);
    if (historyInsertResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Riwayat servis gagal disimpan. Pembayaran dibatalkan.");
        return 0;
    }
    db_free_result(historyInsertResult);
    format(query, sizeof(query), "UPDATE vehicle_service_schedule SET last_service_meters=COALESCE((SELECT total_meters FROM vehicle_odometer WHERE name='%s'),0),updated_at=%d WHERE name='%s'", gAccountName[playerid], gettime(), gAccountName[playerid]);
    new DBResult:scheduleUpdateResult = RunDatabaseQuery(query);
    if (scheduleUpdateResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Jadwal servis gagal diperbarui. Pembayaran dibatalkan.");
        return 0;
    }
    db_free_result(scheduleUpdateResult);
    if (!RecordMoneyTransaction(gAccountName[playerid], "SYSTEM", cost, "vehicle_repair"))
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Catatan audit bengkel gagal. Pembayaran dibatalkan.");
        return 0;
    }
    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Transaksi perbaikan gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    SetPlayerCash(playerid, cash - cost);
    SetVehicleHealth(gOwnedVehicle[playerid], 1000.0);
    UpdateVehicleDamageStatus(gOwnedVehicle[playerid], 0, 0, 0, 0);
    SendClientMessage(playerid, COLOR_GREEN, "Mesin dan bodi kendaraan berhasil diperbaiki. Pembayaran tercatat.");
    return 1;
}

stock ShowVehicleServiceHistory(playerid)
{
    if (!gAuthenticated[playerid] || gDatabase == DB:0) return 0;
    new query[256];
    format(query, sizeof(query), "SELECT service_type,cost,health_before,health_after,created_at FROM vehicle_service_history WHERE name='%s' ORDER BY service_id DESC LIMIT 5", gAccountName[playerid]);
    new DBResult:historyResult = RunDatabaseQuery(query);
    if (historyResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Riwayat servis tidak dapat dibaca.");
        return 0;
    }
    new rows = db_num_rows(historyResult);
    if (rows == 0)
    {
        db_free_result(historyResult);
        SendClientMessage(playerid, COLOR_GREY, "Belum ada riwayat servis kendaraan.");
        return 1;
    }
    SendClientMessage(playerid, COLOR_GREEN, "RIWAYAT SERVIS KENDARAAN | 5 catatan terbaru:");
    new serviceType[24], costText[24], beforeText[24], afterText[24], dateText[32];
    new serviceName[24], line[144], dateLine[64];
    for (new row = 0; row < rows; row++)
    {
        db_get_field_assoc(historyResult, "service_type", serviceType, sizeof(serviceType));
        db_get_field_assoc(historyResult, "cost", costText, sizeof(costText));
        db_get_field_assoc(historyResult, "health_before", beforeText, sizeof(beforeText));
        db_get_field_assoc(historyResult, "health_after", afterText, sizeof(afterText));
        db_get_field_assoc(historyResult, "created_at", dateText, sizeof(dateText));
        if (strcmp(serviceType, "repair", true) == 0) format(serviceName, sizeof(serviceName), "Perbaikan");
        else format(serviceName, sizeof(serviceName), "Servis");
        format(line, sizeof(line), "%d. %s | Biaya: $%s | Mesin: %s -> %s", row + 1, serviceName, costText, beforeText, afterText);
        format(dateLine, sizeof(dateLine), "   Waktu: %s", dateText);
        SendClientMessage(playerid, COLOR_WHITE, line);
        SendClientMessage(playerid, COLOR_GREY, dateLine);
        if (row + 1 < rows) db_next_row(historyResult);
    }
    db_free_result(historyResult);
    return 1;
}

stock IsOwnedVehicleTaxCurrent(playerid)
{
    if (!gAuthenticated[playerid] || gDatabase == DB:0) return 0;
    new query[192], paidText[24];
    format(query, sizeof(query), "SELECT paid_until FROM vehicle_tax WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0 || db_num_rows(result) != 1)
    {
        if (result != DBResult:0) db_free_result(result);
        return 0;
    }
    db_get_field_assoc(result, "paid_until", paidText, sizeof(paidText));
    new paidUntil = strval(paidText);
    db_free_result(result);
    return paidUntil > gettime();
}

stock ShowOwnedVehicleTax(playerid)
{
    if (!gAuthenticated[playerid] || gDatabase == DB:0) return 0;
    new query[192], paidText[24];
    format(query, sizeof(query), "SELECT paid_until FROM vehicle_tax WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0 || db_num_rows(result) != 1)
    {
        if (result != DBResult:0) db_free_result(result);
        SendClientMessage(playerid, COLOR_RED, "Data pajak kendaraan tidak ditemukan. Hubungi admin.");
        return 0;
    }
    db_get_field_assoc(result, "paid_until", paidText, sizeof(paidText));
    new paidUntil = strval(paidText);
    db_free_result(result);
    new message[128];
    if (paidUntil <= gettime())
        format(message, sizeof(message), "Pajak kendaraan: KEDALUWARSA. Biaya perpanjangan 30 hari: $5000. (/payvehicletax)");
    else
        format(message, sizeof(message), "Pajak kendaraan aktif %d hari lagi. Perpanjangan 30 hari: $5000.", (paidUntil - gettime()) / 86400);
    SendClientMessage(playerid, COLOR_WHITE, message);
    return 1;
}

stock PayOwnedVehicleTax(playerid)
{
    if (!gAuthenticated[playerid] || gDatabase == DB:0) return 0;
    new query[256], paidText[24], cashText[24];
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0) return 0;
    db_free_result(beginResult);
    format(query, sizeof(query), "SELECT paid_until FROM vehicle_tax WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:taxResult = RunDatabaseQuery(query);
    if (taxResult == DBResult:0 || db_num_rows(taxResult) != 1)
    {
        if (taxResult != DBResult:0) db_free_result(taxResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Data pajak kendaraan tidak ditemukan.");
        return 0;
    }
    db_get_field_assoc(taxResult, "paid_until", paidText, sizeof(paidText));
    new paidUntil = strval(paidText);
    db_free_result(taxResult);
    format(query, sizeof(query), "SELECT cash FROM accounts WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:cashResult = RunDatabaseQuery(query);
    if (cashResult == DBResult:0 || db_num_rows(cashResult) != 1)
    {
        if (cashResult != DBResult:0) db_free_result(cashResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo gagal dibaca.");
        return 0;
    }
    db_get_field_assoc(cashResult, "cash", cashText, sizeof(cashText));
    new cash = strval(cashText);
    db_free_result(cashResult);
    if (cash < 5000)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Uang tidak cukup. Pajak 30 hari seharga $5000.");
        return 0;
    }
    format(query, sizeof(query), "UPDATE accounts SET cash=%d WHERE name='%s' AND cash=%d", cash - 5000, gAccountName[playerid], cash);
    new DBResult:debitResult = RunDatabaseQuery(query);
    if (debitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Pembayaran pajak gagal.");
        return 0;
    }
    db_free_result(debitResult);
    new baseTime = (paidUntil > gettime()) ? paidUntil : gettime();
    format(query, sizeof(query), "UPDATE vehicle_tax SET paid_until=%d,updated_at=%d WHERE name='%s'", baseTime + 2592000, gettime(), gAccountName[playerid]);
    new DBResult:updateResult = RunDatabaseQuery(query);
    if (updateResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Perpanjangan pajak gagal. Pembayaran dibatalkan.");
        return 0;
    }
    db_free_result(updateResult);
    if (!RecordMoneyTransaction(gAccountName[playerid], "SYSTEM", 5000, "vehicle_tax"))
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Catatan audit pajak gagal. Pembayaran dibatalkan.");
        return 0;
    }
    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Transaksi pajak gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    SetPlayerCash(playerid, cash - 5000);
    SendClientMessage(playerid, COLOR_GREEN, "Pajak kendaraan berhasil diperpanjang selama 30 hari.");
    return 1;
}

stock RefuelOwnedVehicle(playerid, litres)
{
    if (!gAuthenticated[playerid] || gDatabase == DB:0 || gOwnedVehicle[playerid] == INVALID_VEHICLE_ID)
    {
        SendClientMessage(playerid, COLOR_RED, "Keluarkan kendaraan pribadimu terlebih dahulu.");
        return 0;
    }
    if (litres < 1 || litres > 100 || gOwnedVehicleFuel[playerid] + litres > 100)
    {
        SendClientMessage(playerid, COLOR_RED, "Jumlah BBM tidak valid atau melebihi kapasitas tangki 100 liter.");
        return 0;
    }
    if (GetPlayerState(playerid) != PLAYER_STATE_DRIVER || GetPlayerVehicleID(playerid) != gOwnedVehicle[playerid])
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu harus menjadi pengemudi kendaraanmu.");
        return 0;
    }
    if (GetPlayerVirtualWorld(playerid) != 0 || !IsPlayerInRangeOfPoint(playerid, 12.0, 1940.0, -1772.0, 13.0))
    {
        SendClientMessage(playerid, COLOR_RED, "Pengisian BBM hanya tersedia di SPBU Idlewood.");
        return 0;
    }
    new cost = litres * 100;
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0) return 0;
    db_free_result(beginResult);
    new query[256], cashText[24];
    format(query, sizeof(query), "SELECT cash FROM accounts WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:cashResult = RunDatabaseQuery(query);
    if (cashResult == DBResult:0 || db_num_rows(cashResult) != 1)
    {
        if (cashResult != DBResult:0) db_free_result(cashResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo gagal dibaca; pengisian dibatalkan.");
        return 0;
    }
    db_get_field_assoc(cashResult, "cash", cashText, sizeof(cashText));
    new cash = strval(cashText);
    db_free_result(cashResult);
    if (cash < cost)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Uang tidak cukup untuk membeli BBM.");
        return 0;
    }
    format(query, sizeof(query), "UPDATE accounts SET cash=%d WHERE name='%s' AND cash=%d", cash - cost, gAccountName[playerid], cash);
    new DBResult:debitResult = RunDatabaseQuery(query);
    if (debitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Pembayaran BBM gagal.");
        return 0;
    }
    db_free_result(debitResult);
    format(query, sizeof(query), "UPDATE vehicle_maintenance SET fuel=fuel+%d,updated_at=%d WHERE name='%s' AND fuel+%d<=100", litres, gettime(), gAccountName[playerid], litres);
    new DBResult:fuelResult = RunDatabaseQuery(query);
    if (fuelResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Pembaruan tangki gagal; pembayaran dibatalkan.");
        return 0;
    }
    db_free_result(fuelResult);
    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Transaksi BBM gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    gOwnedVehicleFuel[playerid] += litres;
    gVehicleFuelTick[playerid] = gettime();
    SetPlayerCash(playerid, cash - cost);
    new message[96];
    format(message, sizeof(message), "Berhasil mengisi %d liter. Biaya: $%d. Tangki: %d/100.", litres, cost, gOwnedVehicleFuel[playerid]);
    SendClientMessage(playerid, COLOR_GREEN, message);
    return 1;
}

stock ToggleOwnedVehicleEngine(playerid)
{
    if (!gAuthenticated[playerid] || gOwnedVehicle[playerid] == INVALID_VEHICLE_ID)
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu belum memiliki kendaraan pribadi yang dikeluarkan.");
        return 0;
    }
    if (GetPlayerState(playerid) != PLAYER_STATE_DRIVER ||
        GetPlayerVehicleID(playerid) != gOwnedVehicle[playerid])
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu harus menjadi pengemudi kendaraan pribadimu.");
        return 0;
    }

    new engine, lights, alarm, doors, bonnet, boot, objective;
    GetVehicleParamsEx(gOwnedVehicle[playerid], engine, lights, alarm, doors, bonnet, boot, objective);
    if (engine != 1 && !IsOwnedVehicleTaxCurrent(playerid))
    {
        SendClientMessage(playerid, COLOR_RED, "Pajak kendaraan kedaluwarsa. Gunakan /payvehicletax untuk memperpanjang.");
        return 0;
    }
    if (engine != 1 && gOwnedVehicleFuel[playerid] <= 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Bensin habis. Isi BBM di SPBU terlebih dahulu.");
        return 0;
    }
    engine = (engine == 1) ? 0 : 1;
    SetVehicleParamsEx(gOwnedVehicle[playerid], engine, lights, alarm, doors, bonnet, boot, objective);
    if (engine == 1)
        SendClientMessage(playerid, COLOR_GREEN, "Mesin kendaraan berhasil dinyalakan.");
    else
        SendClientMessage(playerid, COLOR_GREEN, "Mesin kendaraan berhasil dimatikan.");
    return 1;
}

stock EnsureVehicleOdometerRecord(playerid)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;
    new query[192];
    format(query, sizeof(query), "INSERT OR IGNORE INTO vehicle_odometer(name,total_meters,updated_at) VALUES('%s',0,%d)", gAccountName[playerid], gettime());
    new DBResult:seedResult = RunDatabaseQuery(query);
    if (seedResult == DBResult:0) return 0;
    db_free_result(seedResult);
    format(query, sizeof(query), "INSERT OR IGNORE INTO vehicle_service_schedule(name,last_service_meters,updated_at) VALUES('%s',0,%d)", gAccountName[playerid], gettime());
    new DBResult:scheduleSeedResult = RunDatabaseQuery(query);
    if (scheduleSeedResult == DBResult:0) return 0;
    db_free_result(scheduleSeedResult);
    return 1;
}

stock FlushVehicleOdometer(playerid)
{
    if (!gAuthenticated[playerid] || gDatabase == DB:0 || gOwnedVehicle[playerid] == INVALID_VEHICLE_ID) return 0;
    new meters = floatround(gVehicleOdoPendingMeters[playerid]);
    if (meters <= 0) return 1;
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0) return 0;
    db_free_result(beginResult);

    new query[256], totalText[24];
    format(query, sizeof(query), "SELECT total_meters FROM vehicle_odometer WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:readResult = RunDatabaseQuery(query);
    if (readResult == DBResult:0 || db_num_rows(readResult) != 1)
    {
        if (readResult != DBResult:0) db_free_result(readResult);
        RollbackDatabaseTransaction();
        return 0;
    }
    db_get_field_assoc(readResult, "total_meters", totalText, sizeof(totalText));
    new totalMeters = strval(totalText);
    db_free_result(readResult);
    if (totalMeters < 0 || totalMeters > 2000000000 - meters)
    {
        RollbackDatabaseTransaction();
        return 0;
    }

    format(query, sizeof(query), "UPDATE vehicle_odometer SET total_meters=total_meters+%d,updated_at=%d WHERE name='%s' AND total_meters=%d", meters, gettime(), gAccountName[playerid], totalMeters);
    new DBResult:saveResult = RunDatabaseQuery(query);
    if (saveResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        return 0;
    }
    db_free_result(saveResult);
    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        return 0;
    }
    db_free_result(commitResult);
    gVehicleOdoPendingMeters[playerid] -= float(meters);
    if (gVehicleOdoPendingMeters[playerid] < 0.0) gVehicleOdoPendingMeters[playerid] = 0.0;
    gVehicleOdoLastSaveTick[playerid] = gettime();
    return 1;
}

stock ShowVehicleGarage(playerid)
{
    if (!gAuthenticated[playerid] || gDatabase == DB:0) return 0;
    new query[256], modelText[24], priceText[24];
    format(query, sizeof(query), "SELECT model_id,purchase_price FROM owned_vehicles WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database garasi tidak dapat dibaca.");
        return 0;
    }
    if (db_num_rows(result) != 1)
    {
        db_free_result(result);
        SendClientMessage(playerid, COLOR_GREY, "Garasi kosong. Beli kendaraan melalui /buyvehicle [model].");
        return 0;
    }
    db_get_field_assoc(result, "model_id", modelText, sizeof(modelText));
    db_get_field_assoc(result, "purchase_price", priceText, sizeof(priceText));
    new modelId = strval(modelText), purchasePrice = strval(priceText);
    db_free_result(result);
    if (!EnsureVehicleOdometerRecord(playerid))
    {
        SendClientMessage(playerid, COLOR_RED, "Data odometer kendaraan gagal disiapkan.");
        return 0;
    }
    FlushVehicleOdometer(playerid);
    new odoText[24];
    format(query, sizeof(query), "SELECT total_meters FROM vehicle_odometer WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:odoResult = RunDatabaseQuery(query);
    if (odoResult == DBResult:0 || db_num_rows(odoResult) != 1)
    {
        if (odoResult != DBResult:0) db_free_result(odoResult);
        SendClientMessage(playerid, COLOR_RED, "Data jarak tempuh kendaraan gagal dibaca.");
        return 0;
    }
    db_get_field_assoc(odoResult, "total_meters", odoText, sizeof(odoText));
    new odometerMeters = strval(odoText);
    db_free_result(odoResult);
    new lastServiceText[24];
    format(query, sizeof(query), "SELECT last_service_meters FROM vehicle_service_schedule WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:scheduleResult = RunDatabaseQuery(query);
    if (scheduleResult == DBResult:0 || db_num_rows(scheduleResult) != 1)
    {
        if (scheduleResult != DBResult:0) db_free_result(scheduleResult);
        SendClientMessage(playerid, COLOR_RED, "Jadwal servis kendaraan gagal dibaca.");
        return 0;
    }
    db_get_field_assoc(scheduleResult, "last_service_meters", lastServiceText, sizeof(lastServiceText));
    new lastServiceMeters = strval(lastServiceText);
    db_free_result(scheduleResult);
    new metersSinceService = odometerMeters - lastServiceMeters;
    if (metersSinceService < 0) metersSinceService = 0;

    new fuelText[24], healthText[24], paidText[24];
    format(query, sizeof(query), "SELECT fuel,health FROM vehicle_maintenance WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:maintenanceResult = RunDatabaseQuery(query);
    if (maintenanceResult == DBResult:0 || db_num_rows(maintenanceResult) != 1)
    {
        if (maintenanceResult != DBResult:0) db_free_result(maintenanceResult);
        SendClientMessage(playerid, COLOR_RED, "Data kondisi kendaraan tidak dapat dibaca.");
        return 0;
    }
    db_get_field_assoc(maintenanceResult, "fuel", fuelText, sizeof(fuelText));
    db_get_field_assoc(maintenanceResult, "health", healthText, sizeof(healthText));
    new fuel = strval(fuelText);
    new Float:health = floatstr(healthText);
    db_free_result(maintenanceResult);

    format(query, sizeof(query), "SELECT paid_until FROM vehicle_tax WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:taxResult = RunDatabaseQuery(query);
    if (taxResult == DBResult:0 || db_num_rows(taxResult) != 1)
    {
        if (taxResult != DBResult:0) db_free_result(taxResult);
        SendClientMessage(playerid, COLOR_RED, "Data pajak kendaraan tidak dapat dibaca.");
        return 0;
    }
    db_get_field_assoc(taxResult, "paid_until", paidText, sizeof(paidText));
    new paidUntil = strval(paidText);
    db_free_result(taxResult);

    new panels, doors, lights, tires;
    format(query, sizeof(query), "SELECT panels,doors,lights,tires FROM vehicle_damage WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:damageResult = RunDatabaseQuery(query);
    if (damageResult == DBResult:0 || db_num_rows(damageResult) != 1)
    {
        if (damageResult != DBResult:0) db_free_result(damageResult);
        SendClientMessage(playerid, COLOR_RED, "Data kerusakan kendaraan tidak dapat dibaca.");
        return 0;
    }
    new field[24];
    db_get_field_assoc(damageResult, "panels", field, sizeof(field)); panels = strval(field);
    db_get_field_assoc(damageResult, "doors", field, sizeof(field)); doors = strval(field);
    db_get_field_assoc(damageResult, "lights", field, sizeof(field)); lights = strval(field);
    db_get_field_assoc(damageResult, "tires", field, sizeof(field)); tires = strval(field);
    db_free_result(damageResult);

    new line[144];
    format(line, sizeof(line), "GARASI | Model: %d | Harga beli: $%d", modelId, purchasePrice);
    SendClientMessage(playerid, COLOR_GREEN, line);
    format(line, sizeof(line), "Status: %s | BBM: %d/100 liter", (gOwnedVehicle[playerid] == INVALID_VEHICLE_ID) ? ("Tersimpan") : ("Dikeluarkan"), fuel);
    SendClientMessage(playerid, COLOR_WHITE, line);
    format(line, sizeof(line), "Kondisi mesin: %.1f/1000 | Pajak: %s", health, (paidUntil > gettime()) ? ("Aktif") : ("Kedaluwarsa"));
    SendClientMessage(playerid, COLOR_WHITE, line);
    format(line, sizeof(line), "Kerusakan - Panel:%d Pintu:%d Lampu:%d Ban:%d", panels, doors, lights, tires);
    SendClientMessage(playerid, COLOR_WHITE, line);
    format(line, sizeof(line), "Odometer: %d.%d km", odometerMeters / 1000, (odometerMeters % 1000) / 100);
    SendClientMessage(playerid, COLOR_WHITE, line);
    if (metersSinceService >= 5000000)
    {
        format(line, sizeof(line), "Servis berkala TERLAMBAT: %d km melewati interval 5.000 km.", metersSinceService / 1000 - 5000);
        SendClientMessage(playerid, COLOR_RED, line);
    }
    else
    {
        new serviceRemaining = 5000000 - metersSinceService;
        format(line, sizeof(line), "Servis berkala berikutnya dalam %d.%d km.", serviceRemaining / 1000, (serviceRemaining % 1000) / 100);
        SendClientMessage(playerid, COLOR_WHITE, line);
    }
    if (paidUntil > gettime())
    {
        format(line, sizeof(line), "Masa pajak tersisa: %d hari.", (paidUntil - gettime()) / 86400);
        SendClientMessage(playerid, COLOR_WHITE, line);
    }
    else SendClientMessage(playerid, COLOR_RED, "Pajak kedaluwarsa. Perpanjang dengan /payvehicletax.");
    SendClientMessage(playerid, COLOR_WHITE, "Perintah: /takevehicle untuk mengeluarkan | /storevehicle untuk menyimpan");
    return 1;
}

stock SpawnOwnedVehicle(playerid)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;
    if (gOwnedVehicle[playerid] != INVALID_VEHICLE_ID)
    {
        SendClientMessage(playerid, COLOR_GREY, "Kendaraanmu sudah berada di dunia. Gunakan /myvehicle untuk melihatnya.");
        return 0;
    }
    new query[192];
    format(query, sizeof(query), "SELECT model_id FROM owned_vehicles WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database kendaraan gagal dibaca.");
        return 0;
    }
    if (db_num_rows(result) != 1)
    {
        db_free_result(result);
        SendClientMessage(playerid, COLOR_RED, "Kamu belum memiliki kendaraan. Gunakan /buyvehicle [model].");
        return 0;
    }
    new value[16];
    db_get_field_assoc(result, "model_id", value, sizeof(value));
    new modelId = strval(value);
    db_free_result(result);
    if (!IsAllowedCarModel(modelId))
    {
        SendClientMessage(playerid, COLOR_RED, "Model kendaraan tersimpan tidak valid. Hubungi admin.");
        return 0;
    }
    new Float:x, Float:y, Float:z, Float:angle;
    new bool:hasSavedState = false;
    new interior = GetPlayerInterior(playerid);
    new world = GetPlayerVirtualWorld(playerid);
    new stateQuery[192];
    format(stateQuery, sizeof(stateQuery), "SELECT x, y, z, angle, interior, world FROM vehicle_state WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:stateResult = RunDatabaseQuery(stateQuery);
    if (stateResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Data parkir kendaraan gagal dibaca.");
        return 0;
    }
    if (db_num_rows(stateResult) == 1)
    {
        new stateValue[32];
        db_get_field_assoc(stateResult, "x", stateValue, sizeof(stateValue)); x = floatstr(stateValue);
        db_get_field_assoc(stateResult, "y", stateValue, sizeof(stateValue)); y = floatstr(stateValue);
        db_get_field_assoc(stateResult, "z", stateValue, sizeof(stateValue)); z = floatstr(stateValue);
        db_get_field_assoc(stateResult, "angle", stateValue, sizeof(stateValue)); angle = floatstr(stateValue);
        db_get_field_assoc(stateResult, "interior", stateValue, sizeof(stateValue)); interior = strval(stateValue);
        db_get_field_assoc(stateResult, "world", stateValue, sizeof(stateValue)); world = strval(stateValue);
        hasSavedState = true;
    }
    else
    {
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, angle);
        x += 4.0;
    }
    db_free_result(stateResult);
    if (!hasSavedState) z += 0.3;
    new damageSeed[256];
    format(damageSeed, sizeof(damageSeed), "INSERT OR IGNORE INTO vehicle_damage(name,panels,doors,lights,tires,updated_at) VALUES('%s',0,0,0,0,%d)", gAccountName[playerid], gettime());
    new DBResult:damageSeedResult = RunDatabaseQuery(damageSeed);
    if (damageSeedResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Data kerusakan kendaraan gagal disiapkan.");
        return 0;
    }
    db_free_result(damageSeedResult);
    new legacyTaxSeed[256];
    format(legacyTaxSeed, sizeof(legacyTaxSeed), "INSERT OR IGNORE INTO vehicle_tax(name,paid_until,updated_at) VALUES('%s',%d,%d)", gAccountName[playerid], gettime() + 2592000, gettime());
    new DBResult:legacyTaxResult = RunDatabaseQuery(legacyTaxSeed);
    if (legacyTaxResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Data pajak kendaraan gagal disiapkan.");
        return 0;
    }
    db_free_result(legacyTaxResult);
    if (!EnsureVehicleOdometerRecord(playerid))
    {
        SendClientMessage(playerid, COLOR_RED, "Data odometer kendaraan gagal disiapkan.");
        return 0;
    }
    new maintenanceSeed[256];
    format(maintenanceSeed, sizeof(maintenanceSeed), "INSERT OR IGNORE INTO vehicle_maintenance(name,fuel,health,updated_at) VALUES('%s',100,1000,%d)", gAccountName[playerid], gettime());
    new DBResult:maintenanceSeedResult = RunDatabaseQuery(maintenanceSeed);
    if (maintenanceSeedResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Data kondisi kendaraan gagal disiapkan.");
        return 0;
    }
    db_free_result(maintenanceSeedResult);
    new maintenanceQuery[192], fuelText[16], healthText[24];
    format(maintenanceQuery, sizeof(maintenanceQuery), "SELECT fuel,health FROM vehicle_maintenance WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:maintenanceResult = RunDatabaseQuery(maintenanceQuery);
    if (maintenanceResult == DBResult:0 || db_num_rows(maintenanceResult) != 1)
    {
        if (maintenanceResult != DBResult:0) db_free_result(maintenanceResult);
        SendClientMessage(playerid, COLOR_RED, "Data kondisi kendaraan gagal dibaca.");
        return 0;
    }
    db_get_field_assoc(maintenanceResult, "fuel", fuelText, sizeof(fuelText));
    db_get_field_assoc(maintenanceResult, "health", healthText, sizeof(healthText));
    gOwnedVehicleFuel[playerid] = strval(fuelText);
    new Float:savedHealth = floatstr(healthText);
    db_free_result(maintenanceResult);
    new damageQuery[192], panelsText[24], doorsText[24], lightsText[24], tiresText[24];
    format(damageQuery, sizeof(damageQuery), "SELECT panels,doors,lights,tires FROM vehicle_damage WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:damageResult = RunDatabaseQuery(damageQuery);
    if (damageResult == DBResult:0 || db_num_rows(damageResult) != 1)
    {
        if (damageResult != DBResult:0) db_free_result(damageResult);
        SendClientMessage(playerid, COLOR_RED, "Data kerusakan kendaraan gagal dibaca.");
        return 0;
    }
    db_get_field_assoc(damageResult, "panels", panelsText, sizeof(panelsText));
    db_get_field_assoc(damageResult, "doors", doorsText, sizeof(doorsText));
    db_get_field_assoc(damageResult, "lights", lightsText, sizeof(lightsText));
    db_get_field_assoc(damageResult, "tires", tiresText, sizeof(tiresText));
    new savedPanels = strval(panelsText), savedDoors = strval(doorsText);
    new savedLights = strval(lightsText), savedTires = strval(tiresText);
    db_free_result(damageResult);
    gVehicleFuelTick[playerid] = gettime();
    gOwnedVehicle[playerid] = CreateVehicle(modelId, x, y, z, angle, random(126), random(126), 600);
    if (gOwnedVehicle[playerid] == INVALID_VEHICLE_ID)
    {
        SendClientMessage(playerid, COLOR_RED, "Slot kendaraan server penuh atau kendaraan gagal dibuat.");
        return 0;
    }
    LinkVehicleToInterior(gOwnedVehicle[playerid], interior);
    SetVehicleVirtualWorld(gOwnedVehicle[playerid], world);
    SetVehicleHealth(gOwnedVehicle[playerid], savedHealth);
    UpdateVehicleDamageStatus(gOwnedVehicle[playerid], savedPanels, savedDoors, savedLights, savedTires);
    gVehicleOdoPendingMeters[playerid] = 0.0;
    gVehicleOdoLastTick[playerid] = 0;
    gVehicleOdoLastSaveTick[playerid] = gettime();
    SendClientMessage(playerid, COLOR_GREEN, "Kendaraanmu berhasil dikeluarkan di lokasi parkir terakhir.");
    return 1;
}

stock ShowOwnedVehicleInfo(playerid)
{
    if (!gAuthenticated[playerid] || gOwnedVehicle[playerid] == INVALID_VEHICLE_ID)
    {
        SendClientMessage(playerid, COLOR_RED, "Kendaraan pribadimu belum dikeluarkan.");
        return 0;
    }
    new vehicleid = gOwnedVehicle[playerid];
    if (GetPlayerVirtualWorld(playerid) != GetVehicleVirtualWorld(vehicleid))
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu harus berada di dunia kendaraanmu.");
        return 0;
    }
    new Float:x, Float:y, Float:z, Float:health;
    GetVehiclePos(vehicleid, x, y, z);
    if (GetPlayerVehicleID(playerid) != vehicleid && !IsPlayerInRangeOfPoint(playerid, 5.0, x, y, z))
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu harus berada maksimal 5 meter dari kendaraanmu.");
        return 0;
    }
    GetVehicleHealth(vehicleid, health);
    new engine, lights, alarm, doors, bonnet, boot, objective;
    GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
    new info[144];
    format(info, sizeof(info), "Kendaraan | Model: %d | Health: %f", GetVehicleModel(vehicleid), health);
    SendClientMessage(playerid, COLOR_WHITE, info);
    format(info, sizeof(info), "Mesin: %s | Kunci: %s | Posisi: %.1f, %.1f, %.1f",
        (engine == 1) ? ("Hidup") : ("Mati"),
        gOwnedVehicleLocked[playerid] ? ("Terkunci") : ("Terbuka"),
        x, y, z);
    SendClientMessage(playerid, COLOR_WHITE, info);
    new fuelInfo[64];
    format(fuelInfo, sizeof(fuelInfo), "Bahan bakar: %d/100 liter.", gOwnedVehicleFuel[playerid]);
    SendClientMessage(playerid, COLOR_WHITE, fuelInfo);
    if (!EnsureVehicleOdometerRecord(playerid))
    {
        SendClientMessage(playerid, COLOR_RED, "Data odometer kendaraan gagal dibaca.");
        return 0;
    }
    FlushVehicleOdometer(playerid);
    new odoQuery[192], odoText[24];
    format(odoQuery, sizeof(odoQuery), "SELECT total_meters FROM vehicle_odometer WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:odoResult = RunDatabaseQuery(odoQuery);
    if (odoResult == DBResult:0 || db_num_rows(odoResult) != 1)
    {
        if (odoResult != DBResult:0) db_free_result(odoResult);
        SendClientMessage(playerid, COLOR_RED, "Data jarak tempuh kendaraan gagal dibaca.");
        return 0;
    }
    db_get_field_assoc(odoResult, "total_meters", odoText, sizeof(odoText));
    new odometerMeters = strval(odoText);
    db_free_result(odoResult);
    format(fuelInfo, sizeof(fuelInfo), "Odometer: %d.%d km.", odometerMeters / 1000, (odometerMeters % 1000) / 100);
    SendClientMessage(playerid, COLOR_WHITE, fuelInfo);
    new scheduleQuery[192], lastServiceText[24];
    format(scheduleQuery, sizeof(scheduleQuery), "SELECT last_service_meters FROM vehicle_service_schedule WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:scheduleResult = RunDatabaseQuery(scheduleQuery);
    if (scheduleResult == DBResult:0 || db_num_rows(scheduleResult) != 1)
    {
        if (scheduleResult != DBResult:0) db_free_result(scheduleResult);
        SendClientMessage(playerid, COLOR_RED, "Jadwal servis kendaraan gagal dibaca.");
        return 0;
    }
    db_get_field_assoc(scheduleResult, "last_service_meters", lastServiceText, sizeof(lastServiceText));
    new metersSinceService = odometerMeters - strval(lastServiceText);
    db_free_result(scheduleResult);
    if (metersSinceService < 0) metersSinceService = 0;
    if (metersSinceService >= 5000000)
        SendClientMessage(playerid, COLOR_RED, "Peringatan: servis berkala kendaraan sudah jatuh tempo (interval 5.000 km).");
    else
    {
        new remaining = 5000000 - metersSinceService;
        format(fuelInfo, sizeof(fuelInfo), "Servis berkala dalam %d.%d km.", remaining / 1000, (remaining % 1000) / 100);
        SendClientMessage(playerid, COLOR_WHITE, fuelInfo);
    }
    return 1;
}

stock DespawnOwnedVehicle(playerid)
{
    if (!gAuthenticated[playerid] || gOwnedVehicle[playerid] == INVALID_VEHICLE_ID)
    {
        SendClientMessage(playerid, COLOR_RED, "Kendaraan pribadimu belum dikeluarkan.");
        return 0;
    }
    if (GetPlayerState(playerid) != PLAYER_STATE_DRIVER ||
        GetPlayerVehicleID(playerid) != gOwnedVehicle[playerid])
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu harus menjadi pengemudi kendaraan pribadimu untuk menyimpannya.");
        return 0;
    }
    if (!SaveOwnedVehicleState(playerid, false))
    {
        SendClientMessage(playerid, COLOR_RED, "Lokasi kendaraan gagal disimpan; kendaraan tetap berada di dunia.");
        return 0;
    }
    DestroyVehicle(gOwnedVehicle[playerid]);
    gOwnedVehicle[playerid] = INVALID_VEHICLE_ID;
    gOwnedVehicleLocked[playerid] = false;
    SendClientMessage(playerid, COLOR_GREEN, "Kendaraan disimpan dan dikeluarkan dari dunia. Gunakan /myvehicle untuk mengeluarkannya lagi.");
    return 1;
}

stock SellOwnedVehicle(playerid)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database sibuk. Coba kembali.");
        return 0;
    }
    db_free_result(beginResult);
    new query[256], value[24];
    format(query, sizeof(query), "SELECT purchase_price FROM owned_vehicles WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:vehicleResult = RunDatabaseQuery(query);
    if (vehicleResult == DBResult:0 || db_num_rows(vehicleResult) != 1)
    {
        if (vehicleResult != DBResult:0) db_free_result(vehicleResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Kamu tidak memiliki kendaraan.");
        return 0;
    }
    db_get_field_assoc(vehicleResult, "purchase_price", value, sizeof(value));
    new refund = strval(value) / 2;
    db_free_result(vehicleResult);

    format(query, sizeof(query), "SELECT cash FROM accounts WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:cashResult = RunDatabaseQuery(query);
    if (cashResult == DBResult:0 || db_num_rows(cashResult) != 1)
    {
        if (cashResult != DBResult:0) db_free_result(cashResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo gagal dibaca. Kendaraan tidak dijual.");
        return 0;
    }
    db_get_field_assoc(cashResult, "cash", value, sizeof(value));
    new cash = strval(value);
    db_free_result(cashResult);
    if (cash < 0 || cash > 2000000000 - refund)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo akan melewati batas maksimum. Kendaraan tidak dijual.");
        return 0;
    }

    format(query, sizeof(query), "UPDATE accounts SET cash=%d WHERE name='%s' AND cash=%d", cash + refund, gAccountName[playerid], cash);
    new DBResult:creditResult = RunDatabaseQuery(query);
    if (creditResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Pengembalian dana gagal. Kendaraan tidak dijual.");
        return 0;
    }
    db_free_result(creditResult);
    format(query, sizeof(query), "DELETE FROM owned_vehicles WHERE name='%s'", gAccountName[playerid]);
    new DBResult:deleteResult = RunDatabaseQuery(query);
    if (deleteResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Penghapusan kepemilikan gagal. Transaksi dibatalkan.");
        return 0;
    }
    db_free_result(deleteResult);
    format(query, sizeof(query), "DELETE FROM vehicle_state WHERE name='%s'", gAccountName[playerid]);
    new DBResult:stateDeleteResult = RunDatabaseQuery(query);
    if (stateDeleteResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Data parkir gagal dibersihkan. Penjualan dibatalkan.");
        return 0;
    }
    db_free_result(stateDeleteResult);
    format(query, sizeof(query), "DELETE FROM vehicle_maintenance WHERE name='%s'", gAccountName[playerid]);
    new DBResult:maintenanceDeleteResult = RunDatabaseQuery(query);
    if (maintenanceDeleteResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Data kondisi kendaraan gagal dibersihkan. Penjualan dibatalkan.");
        return 0;
    }
    db_free_result(maintenanceDeleteResult);
    format(query, sizeof(query), "DELETE FROM vehicle_tax WHERE name='%s'", gAccountName[playerid]);
    new DBResult:taxDeleteResult = RunDatabaseQuery(query);
    if (taxDeleteResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Data pajak kendaraan gagal dibersihkan. Penjualan dibatalkan.");
        return 0;
    }
    db_free_result(taxDeleteResult);
    format(query, sizeof(query), "DELETE FROM vehicle_damage WHERE name='%s'", gAccountName[playerid]);
    new DBResult:damageDeleteResult = RunDatabaseQuery(query);
    if (damageDeleteResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Data kerusakan kendaraan gagal dibersihkan. Penjualan dibatalkan.");
        return 0;
    }
    db_free_result(damageDeleteResult);
    format(query, sizeof(query), "DELETE FROM vehicle_service_history WHERE name='%s'", gAccountName[playerid]);
    new DBResult:serviceHistoryDeleteResult = RunDatabaseQuery(query);
    if (serviceHistoryDeleteResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Riwayat servis kendaraan gagal dibersihkan. Penjualan dibatalkan.");
        return 0;
    }
    db_free_result(serviceHistoryDeleteResult);
    format(query, sizeof(query), "DELETE FROM vehicle_odometer WHERE name='%s'", gAccountName[playerid]);
    new DBResult:odometerDeleteResult = RunDatabaseQuery(query);
    if (odometerDeleteResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Data odometer kendaraan gagal dibersihkan. Penjualan dibatalkan.");
        return 0;
    }
    db_free_result(odometerDeleteResult);
    format(query, sizeof(query), "DELETE FROM vehicle_service_schedule WHERE name='%s'", gAccountName[playerid]);
    new DBResult:scheduleDeleteResult = RunDatabaseQuery(query);
    if (scheduleDeleteResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Jadwal servis kendaraan gagal dibersihkan. Penjualan dibatalkan.");
        return 0;
    }
    db_free_result(scheduleDeleteResult);
    if (!RecordMoneyTransaction("SYSTEM", gAccountName[playerid], refund, "vehicle_sale"))
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Catatan audit penjualan kendaraan gagal. Transaksi dibatalkan.");
        return 0;
    }
    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Transaksi penjualan gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    if (gOwnedVehicle[playerid] != INVALID_VEHICLE_ID)
    {
        DestroyVehicle(gOwnedVehicle[playerid]);
        gOwnedVehicle[playerid] = INVALID_VEHICLE_ID;
    }
    gOwnedVehicleLocked[playerid] = false;
    gVehicleOdoPendingMeters[playerid] = 0.0;
    gVehicleOdoLastTick[playerid] = 0;
    SetPlayerCash(playerid, cash + refund);
    SendClientMessage(playerid, COLOR_GREEN, "Kendaraan berhasil dijual dengan pengembalian 50% harga beli.");
    return 1;
}

stock GetBusinessItemPrice(itemId)
{
    switch (itemId)
    {
        case 1: return 50;
        case 2: return 30;
        case 3: return 250;
    }
    return 0;
}

stock GetBusinessItemName(itemId, itemName[], size)
{
    switch (itemId)
    {
        case 1: format(itemName, size, "Roti");
        case 2: format(itemName, size, "Air Mineral");
        case 3: format(itemName, size, "Medkit");
        default: format(itemName, size, "Tidak dikenal");
    }
    return 1;
}

stock ShowBusinessShop(playerid, businessId)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid] || businessId < 1 || businessId > 3) return 0;
    new query[192];
    format(query, sizeof(query), "SELECT business_name FROM businesses WHERE business_id=%d LIMIT 1", businessId);
    new DBResult:businessResult = RunDatabaseQuery(query);
    if (businessResult == DBResult:0 || db_num_rows(businessResult) != 1)
    {
        if (businessResult != DBResult:0) db_free_result(businessResult);
        SendClientMessage(playerid, COLOR_RED, "Toko tidak ditemukan.");
        return 0;
    }
    new businessName[48];
    db_get_field_assoc(businessResult, "business_name", businessName, sizeof(businessName));
    db_free_result(businessResult);
    format(query, sizeof(query), "SELECT item_id, quantity FROM business_stock WHERE business_id=%d ORDER BY item_id", businessId);
    new DBResult:stockResult = RunDatabaseQuery(query);
    if (stockResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Stok toko gagal dimuat.");
        return 0;
    }
    new line[112], itemText[12], quantityText[16], itemName[24];
    format(line, sizeof(line), "===== TOKO: %s (ID %d) =====", businessName, businessId);
    SendClientMessage(playerid, COLOR_GREEN, line);
    do
    {
        db_get_field_assoc(stockResult, "item_id", itemText, sizeof(itemText));
        db_get_field_assoc(stockResult, "quantity", quantityText, sizeof(quantityText));
        new itemId = strval(itemText);
        GetBusinessItemName(itemId, itemName, sizeof(itemName));
        format(line, sizeof(line), "ID %d %s | $%d | Stok: %s", itemId, itemName, GetBusinessItemPrice(itemId), quantityText);
        SendClientMessage(playerid, COLOR_WHITE, line);
    }
    while (db_next_row(stockResult));
    db_free_result(stockResult);
    SendClientMessage(playerid, COLOR_GREY, "Dekati lokasi bisnis, lalu /buyitem [ID item] [jumlah].");
    return 1;
}

stock BuyBusinessItem(playerid, itemId, quantity)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid] || itemId < 1 || itemId > 3 || quantity < 1 || quantity > 100) return 0;
    new businessId = 0;
    if (IsPlayerInRangeOfPoint(playerid, 5.0, 1833.0, -1842.0, 13.0)) businessId = 1;
    else if (IsPlayerInRangeOfPoint(playerid, 5.0, 1940.0, -1772.0, 13.0)) businessId = 2;
    else if (IsPlayerInRangeOfPoint(playerid, 5.0, 1199.0, -918.0, 43.0)) businessId = 3;
    if (businessId == 0 || GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0)
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu harus berada maksimal 5 meter dari salah satu toko di dunia utama.");
        return 0;
    }
    new price = GetBusinessItemPrice(itemId);
    new total = price * quantity;
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database sibuk. Coba kembali.");
        return 0;
    }
    db_free_result(beginResult);
    new query[320], value[24];
    format(query, sizeof(query), "SELECT cash FROM accounts WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:cashResult = RunDatabaseQuery(query);
    if (cashResult == DBResult:0 || db_num_rows(cashResult) != 1)
    {
        if (cashResult != DBResult:0) db_free_result(cashResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo akun gagal dibaca.");
        return 0;
    }
    db_get_field_assoc(cashResult, "cash", value, sizeof(value));
    new cash = strval(value);
    db_free_result(cashResult);
    if (cash < total)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Uang tunai tidak cukup.");
        return 0;
    }
    format(query, sizeof(query), "SELECT quantity FROM player_inventory WHERE name='%s' AND item_id=%d LIMIT 1", gAccountName[playerid], itemId);
    new DBResult:inventoryResult = RunDatabaseQuery(query);
    new currentQuantity = 0;
    if (inventoryResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Inventaris gagal diperiksa.");
        return 0;
    }
    if (db_num_rows(inventoryResult) > 0)
    {
        db_get_field_assoc(inventoryResult, "quantity", value, sizeof(value));
        currentQuantity = strval(value);
    }
    db_free_result(inventoryResult);
    if (currentQuantity > 100 - quantity)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Kapasitas item maksimal 100. Kosongkan inventaris dahulu.");
        return 0;
    }
    format(query, sizeof(query), "SELECT quantity FROM business_stock WHERE business_id=%d AND item_id=%d LIMIT 1", businessId, itemId);
    new DBResult:stockResult = RunDatabaseQuery(query);
    if (stockResult == DBResult:0 || db_num_rows(stockResult) != 1)
    {
        if (stockResult != DBResult:0) db_free_result(stockResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Data stok toko tidak tersedia.");
        return 0;
    }
    db_get_field_assoc(stockResult, "quantity", value, sizeof(value));
    new stockQuantity = strval(value);
    db_free_result(stockResult);
    if (stockQuantity < quantity)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Stok barang tidak mencukupi.");
        return 0;
    }
    format(query, sizeof(query), "UPDATE accounts SET cash=%d WHERE name='%s' AND cash=%d", cash - total, gAccountName[playerid], cash);
    new DBResult:cashUpdate = RunDatabaseQuery(query);
    if (cashUpdate == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Pembayaran gagal.");
        return 0;
    }
    db_free_result(cashUpdate);
    format(query, sizeof(query), "INSERT INTO player_inventory(name,item_id,quantity) VALUES('%s',%d,%d) ON CONFLICT(name,item_id) DO UPDATE SET quantity=quantity+excluded.quantity", gAccountName[playerid], itemId, quantity);
    new DBResult:inventoryUpdate = RunDatabaseQuery(query);
    if (inventoryUpdate == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Penambahan inventaris gagal.");
        return 0;
    }
    db_free_result(inventoryUpdate);
    format(query, sizeof(query), "UPDATE business_stock SET quantity=quantity-%d WHERE business_id=%d AND item_id=%d AND quantity >= %d", quantity, businessId, itemId, quantity);
    new DBResult:stockUpdate = RunDatabaseQuery(query);
    if (stockUpdate == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Pengurangan stok gagal.");
        return 0;
    }
    db_free_result(stockUpdate);
    format(query, sizeof(query), "UPDATE businesses SET balance=balance+%d WHERE business_id=%d AND balance <= 2000000000-%d", total, businessId, total);
    new DBResult:revenueUpdate = RunDatabaseQuery(query);
    if (revenueUpdate == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Kas bisnis mencapai batas; transaksi dibatalkan.");
        return 0;
    }
    db_free_result(revenueUpdate);
    format(query, sizeof(query), "INSERT INTO business_sales(business_id,buyer_name,item_id,quantity,total_amount) VALUES(%d,'%s',%d,%d,%d)", businessId, gAccountName[playerid], itemId, quantity, total);
    new DBResult:auditResult = RunDatabaseQuery(query);
    if (auditResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Audit pembelian gagal; transaksi dibatalkan.");
        return 0;
    }
    db_free_result(auditResult);
    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Transaksi gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    SetPlayerCash(playerid, cash - total);
    new itemName[24], message[112];
    GetBusinessItemName(itemId, itemName, sizeof(itemName));
    format(message, sizeof(message), "Membeli %d %s seharga $%d. Stok toko berkurang.", quantity, itemName, total);
    SendClientMessage(playerid, COLOR_GREEN, message);
    return 1;
}

stock ShowBusinessListings(playerid)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;
    new DBResult:result = RunDatabaseQuery("SELECT business_id, business_name, owner_name, purchase_price, balance FROM businesses ORDER BY business_id");
    if (result == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Daftar bisnis gagal dimuat.");
        return 0;
    }
    SendClientMessage(playerid, COLOR_GREEN, "===== DAFTAR BISNIS REPUBLIK =====");
    if (db_num_rows(result) == 0) SendClientMessage(playerid, COLOR_GREY, "Belum ada lokasi bisnis yang terdaftar.");
    else
    {
        new idText[8], name[48], owner[MAX_PLAYER_NAME + 1], priceText[24], balanceText[24], line[144];
        do
        {
            db_get_field_assoc(result, "business_id", idText, sizeof(idText));
            db_get_field_assoc(result, "business_name", name, sizeof(name));
            db_get_field_assoc(result, "owner_name", owner, sizeof(owner));
            db_get_field_assoc(result, "purchase_price", priceText, sizeof(priceText));
            db_get_field_assoc(result, "balance", balanceText, sizeof(balanceText));
            if (owner[0] == EOS)
                format(line, sizeof(line), "ID %s %s | Dijual $%s", idText, name, priceText);
            else
                format(line, sizeof(line), "ID %s %s | Pemilik %s | Kas $%s", idText, name, owner, balanceText);
            SendClientMessage(playerid, COLOR_WHITE, line);
        }
        while (db_next_row(result));
    }
    db_free_result(result);
    SendClientMessage(playerid, COLOR_GREY, "Dekati lokasi dan gunakan /buybiz [ID]. Satu akun hanya boleh memiliki satu bisnis.");
    return 1;
}

stock BuyPlayerBusiness(playerid, businessId)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid] || businessId < 1 || businessId > 3) return 0;
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database sibuk. Coba kembali.");
        return 0;
    }
    db_free_result(beginResult);
    new query[320];
    format(query, sizeof(query), "SELECT business_name, owner_name, purchase_price, x, y, z FROM businesses WHERE business_id=%d LIMIT 1", businessId);
    new DBResult:businessResult = RunDatabaseQuery(query);
    if (businessResult == DBResult:0 || db_num_rows(businessResult) != 1)
    {
        if (businessResult != DBResult:0) db_free_result(businessResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Data bisnis tidak ditemukan.");
        return 0;
    }
    new businessName[48], owner[MAX_PLAYER_NAME + 1], value[24];
    new Float:businessX, Float:businessY, Float:businessZ;
    db_get_field_assoc(businessResult, "business_name", businessName, sizeof(businessName));
    db_get_field_assoc(businessResult, "owner_name", owner, sizeof(owner));
    db_get_field_assoc(businessResult, "purchase_price", value, sizeof(value));
    new price = strval(value);
    db_get_field_assoc(businessResult, "x", value, sizeof(value));
    businessX = floatstr(value);
    db_get_field_assoc(businessResult, "y", value, sizeof(value));
    businessY = floatstr(value);
    db_get_field_assoc(businessResult, "z", value, sizeof(value));
    businessZ = floatstr(value);
    db_free_result(businessResult);
    if (!IsPlayerInRangeOfPoint(playerid, 5.0, businessX, businessY, businessZ) ||
        GetPlayerInterior(playerid) != 0 || GetPlayerVirtualWorld(playerid) != 0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Kamu harus berada maksimal 5 meter dari lokasi bisnis di dunia utama.");
        return 0;
    }
    if (owner[0] != EOS)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Bisnis ini sudah memiliki pemilik.");
        return 0;
    }
    format(query, sizeof(query), "SELECT business_id FROM businesses WHERE owner_name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:ownedResult = RunDatabaseQuery(query);
    if (ownedResult == DBResult:0 || db_num_rows(ownedResult) > 0)
    {
        if (ownedResult != DBResult:0) db_free_result(ownedResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Satu akun hanya boleh memiliki satu bisnis.");
        return 0;
    }
    db_free_result(ownedResult);
    format(query, sizeof(query), "SELECT cash FROM accounts WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:cashResult = RunDatabaseQuery(query);
    if (cashResult == DBResult:0 || db_num_rows(cashResult) != 1)
    {
        if (cashResult != DBResult:0) db_free_result(cashResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo akun gagal dibaca.");
        return 0;
    }
    db_get_field_assoc(cashResult, "cash", value, sizeof(value));
    new cash = strval(value);
    db_free_result(cashResult);
    if (cash < price)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Uang tunai tidak cukup untuk membeli bisnis.");
        return 0;
    }
    format(query, sizeof(query), "UPDATE accounts SET cash=%d WHERE name='%s' AND cash=%d", cash - price, gAccountName[playerid], cash);
    new DBResult:debitResult = RunDatabaseQuery(query);
    if (debitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Pembayaran bisnis gagal.");
        return 0;
    }
    db_free_result(debitResult);
    format(query, sizeof(query), "UPDATE businesses SET owner_name='%s' WHERE business_id=%d AND owner_name IS NULL", gAccountName[playerid], businessId);
    new DBResult:ownerUpdateResult = RunDatabaseQuery(query);
    if (ownerUpdateResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Penyimpanan pemilik bisnis gagal.");
        return 0;
    }
    db_free_result(ownerUpdateResult);
    format(query, sizeof(query), "INSERT INTO business_transactions (business_id, actor_name, transaction_type, amount) VALUES (%d, '%s', 'purchase', %d)", businessId, gAccountName[playerid], price);
    new DBResult:auditResult = RunDatabaseQuery(query);
    if (auditResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Audit pembelian gagal. Transaksi dibatalkan.");
        return 0;
    }
    db_free_result(auditResult);
    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Pembelian bisnis gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    SetPlayerCash(playerid, cash - price);
    new message[112];
    format(message, sizeof(message), "Berhasil membeli %s seharga $%d.", businessName, price);
    SendClientMessage(playerid, COLOR_GREEN, message);
    return 1;
}

stock TransferBusinessFunds(playerid, amount, bool:deposit)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid] || amount <= 0 || amount > 2000000000) return 0;
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database sibuk. Coba kembali.");
        return 0;
    }
    db_free_result(beginResult);
    new query[256];
    format(query, sizeof(query), "SELECT business_id, balance FROM businesses WHERE owner_name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:businessResult = RunDatabaseQuery(query);
    if (businessResult == DBResult:0 || db_num_rows(businessResult) != 1)
    {
        if (businessResult != DBResult:0) db_free_result(businessResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Kamu belum memiliki bisnis.");
        return 0;
    }
    new value[24], idText[8];
    db_get_field_assoc(businessResult, "business_id", idText, sizeof(idText));
    new businessId = strval(idText);
    db_get_field_assoc(businessResult, "balance", value, sizeof(value));
    new businessBalance = strval(value);
    db_free_result(businessResult);
    format(query, sizeof(query), "SELECT cash FROM accounts WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:cashResult = RunDatabaseQuery(query);
    if (cashResult == DBResult:0 || db_num_rows(cashResult) != 1)
    {
        if (cashResult != DBResult:0) db_free_result(cashResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo akun gagal dibaca.");
        return 0;
    }
    db_get_field_assoc(cashResult, "cash", value, sizeof(value));
    new cash = strval(value);
    db_free_result(cashResult);
    new updatedCash = cash, updatedBalance = businessBalance;
    if (deposit)
    {
        if (cash < amount || businessBalance > 2000000000 - amount)
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Saldo tunai tidak cukup atau kas bisnis mencapai batas.");
            return 0;
        }
        updatedCash = cash - amount;
        updatedBalance = businessBalance + amount;
    }
    else
    {
        if (businessBalance < amount || cash > 2000000000 - amount)
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Kas bisnis tidak cukup atau saldo tunai mencapai batas.");
            return 0;
        }
        updatedCash = cash + amount;
        updatedBalance = businessBalance - amount;
    }
    format(query, sizeof(query), "UPDATE accounts SET cash=%d WHERE name='%s' AND cash=%d", updatedCash, gAccountName[playerid], cash);
    new DBResult:cashUpdateResult = RunDatabaseQuery(query);
    if (cashUpdateResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Perubahan saldo tunai gagal.");
        return 0;
    }
    db_free_result(cashUpdateResult);
    format(query, sizeof(query), "UPDATE businesses SET balance=%d WHERE business_id=%d AND owner_name='%s' AND balance=%d", updatedBalance, businessId, gAccountName[playerid], businessBalance);
    new DBResult:balanceUpdateResult = RunDatabaseQuery(query);
    if (balanceUpdateResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Perubahan kas bisnis gagal.");
        return 0;
    }
    db_free_result(balanceUpdateResult);
    format(query, sizeof(query), "INSERT INTO business_transactions (business_id, actor_name, transaction_type, amount) VALUES (%d, '%s', '%s', %d)", businessId, gAccountName[playerid], deposit ? "deposit" : "withdraw", amount);
    new DBResult:auditResult = RunDatabaseQuery(query);
    if (auditResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Audit kas bisnis gagal. Transaksi dibatalkan.");
        return 0;
    }
    db_free_result(auditResult);
    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Transaksi kas bisnis gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    SetPlayerCash(playerid, updatedCash);
    new message[112];
    if (deposit) format(message, sizeof(message), "$%d berhasil disimpan ke kas bisnis.", amount);
    else format(message, sizeof(message), "$%d berhasil diambil dari kas bisnis.", amount);
    SendClientMessage(playerid, COLOR_GREEN, message);
    return 1;
}

stock BuyPlayerHouse(playerid)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;
    if (gInsideHouse[playerid]) return 0;
    if (!IsPlayerInRangeOfPoint(playerid, 5.0, 1481.0, -1771.0, 18.8))
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu harus berada di depan rumah yang dijual di area balai kota.");
        return 0;
    }
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database sibuk. Coba kembali.");
        return 0;
    }
    db_free_result(beginResult);
    new query[320];
    new DBResult:ownerResult = RunDatabaseQuery("SELECT owner_name FROM houses WHERE house_id=1 LIMIT 1");
    if (ownerResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Data rumah gagal diperiksa.");
        return 0;
    }
    if (db_num_rows(ownerResult) > 0)
    {
        new ownerName[MAX_PLAYER_NAME + 1];
        db_get_field_assoc(ownerResult, "owner_name", ownerName, sizeof(ownerName));
        db_free_result(ownerResult);
        RollbackDatabaseTransaction();
        new message[96];
        format(message, sizeof(message), "Rumah ini sudah dimiliki oleh %s.", ownerName);
        SendClientMessage(playerid, COLOR_RED, message);
        return 0;
    }
    db_free_result(ownerResult);

    format(query, sizeof(query), "SELECT cash FROM accounts WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:cashResult = RunDatabaseQuery(query);
    if (cashResult == DBResult:0 || db_num_rows(cashResult) != 1)
    {
        if (cashResult != DBResult:0) db_free_result(cashResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo gagal dibaca. Pembelian dibatalkan.");
        return 0;
    }
    new value[24];
    db_get_field_assoc(cashResult, "cash", value, sizeof(value));
    new cash = strval(value);
    db_free_result(cashResult);
    if (cash < 50000)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Uang tidak cukup. Harga rumah $50.000.");
        return 0;
    }
    format(query, sizeof(query), "UPDATE accounts SET cash=%d WHERE name='%s' AND cash=%d", cash - 50000, gAccountName[playerid], cash);
    new DBResult:debitResult = RunDatabaseQuery(query);
    if (debitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Pembayaran gagal. Rumah tidak dibeli.");
        return 0;
    }
    db_free_result(debitResult);
    format(query, sizeof(query), "INSERT INTO houses (house_id, owner_name, purchase_price) VALUES (1, '%s', 50000)", gAccountName[playerid]);
    new DBResult:insertResult = RunDatabaseQuery(query);
    if (insertResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Penyimpanan kepemilikan gagal. Pembayaran dibatalkan.");
        return 0;
    }
    db_free_result(insertResult);
    if (!RecordMoneyTransaction(gAccountName[playerid], "SYSTEM", 50000, "house_purchase"))
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Catatan audit pembelian rumah gagal. Transaksi dibatalkan.");
        return 0;
    }
    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Transaksi pembelian rumah gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    SetPlayerCash(playerid, cash - 50000);
    SendClientMessage(playerid, COLOR_GREEN, "Rumah berhasil dibeli dan kepemilikan tersimpan permanen.");
    return 1;
}

stock ShowPlayerHouse(playerid)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;
    new query[192];
    format(query, sizeof(query), "SELECT owner_name, purchase_price, purchased_at FROM houses WHERE owner_name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Data rumah gagal dibaca.");
        return 0;
    }
    if (db_num_rows(result) != 1)
    {
        db_free_result(result);
        SendClientMessage(playerid, COLOR_GREY, "Kamu belum memiliki rumah. Lokasi pembelian: balai kota, harga $50.000.");
        return 0;
    }
    new value[32], message[128];
    db_get_field_assoc(result, "purchase_price", value, sizeof(value));
    new price = strval(value);
    db_get_field_assoc(result, "purchased_at", value, sizeof(value));
    format(message, sizeof(message), "Rumah milikmu | Harga beli: $%d | Dibeli: %s", price, value);
    db_free_result(result);
    SendClientMessage(playerid, COLOR_GREEN, message);
    return 1;
}

stock EnterPlayerHouse(playerid)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid]) return 0;
    if (gInsideHouse[playerid])
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu sudah berada di dalam rumah.");
        return 0;
    }
    if (!IsPlayerInRangeOfPoint(playerid, 5.0, 1481.0, -1771.0, 18.8))
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu harus berada di depan pintu rumah.");
        return 0;
    }
    new query[192];
    format(query, sizeof(query), "SELECT house_id FROM houses WHERE owner_name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database rumah gagal dibaca.");
        return 0;
    }
    new bool:ownsHouse = (db_num_rows(result) == 1);
    db_free_result(result);
    if (!ownsHouse)
    {
        SendClientMessage(playerid, COLOR_RED, "Hanya pemilik rumah yang dapat masuk. Fitur kunjungan akan ditambahkan kemudian.");
        return 0;
    }
    GetPlayerPos(playerid, gHouseExitX[playerid], gHouseExitY[playerid], gHouseExitZ[playerid]);
    GetPlayerFacingAngle(playerid, gHouseExitAngle[playerid]);
    gHouseExitInterior[playerid] = GetPlayerInterior(playerid);
    gHouseExitWorld[playerid] = GetPlayerVirtualWorld(playerid);
    SetPlayerInterior(playerid, 1);
    SetPlayerVirtualWorld(playerid, playerid + 100);
    SetPlayerPos(playerid, 223.2, 1287.0, 1082.1);
    SetPlayerFacingAngle(playerid, 0.0);
    gInsideHouse[playerid] = true;
    SendClientMessage(playerid, COLOR_GREEN, "Kamu memasuki rumah. Gunakan /exithouse untuk keluar.");
    return 1;
}

stock ExitPlayerHouse(playerid)
{
    if (!gInsideHouse[playerid])
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu tidak sedang berada di dalam rumah.");
        return 0;
    }
    SetPlayerInterior(playerid, gHouseExitInterior[playerid]);
    SetPlayerVirtualWorld(playerid, gHouseExitWorld[playerid]);
    SetPlayerPos(playerid, gHouseExitX[playerid], gHouseExitY[playerid], gHouseExitZ[playerid]);
    SetPlayerFacingAngle(playerid, gHouseExitAngle[playerid]);
    gInsideHouse[playerid] = false;
    SendClientMessage(playerid, COLOR_GREEN, "Kamu keluar dari rumah.");
    return 1;
}

stock ParsePayArguments(const commandText[], &targetPlayer, &amount)
{
    if (strfind(commandText, "/pay ", true) != 0) return 0;
    new length = strlen(commandText), index = 5, start = index;
    while (index < length && commandText[index] != ' ') index++;
    if (index == start || index >= length) return 0;
    new targetText[12];
    strmid(targetText, commandText, start, index, sizeof(targetText));
    for (new i = 0; targetText[i] != EOS; i++)
        if (targetText[i] < '0' || targetText[i] > '9') return 0;
    targetPlayer = strval(targetText);
    while (index < length && commandText[index] == ' ') index++;
    if (index >= length) return 0;
    new amountText[16];
    strmid(amountText, commandText, index, length, sizeof(amountText));
    for (new j = 0; amountText[j] != EOS; j++)
        if (amountText[j] < '0' || amountText[j] > '9') return 0;
    amount = strval(amountText);
    return (amount > 0 && amount <= 2000000000);
}

stock TransferPlayerCash(playerid, targetPlayer, amount)
{
    if (!gAuthenticated[playerid] || targetPlayer < 0 || targetPlayer >= MAX_PLAYERS
        || !IsPlayerConnected(targetPlayer) || !gAuthenticated[targetPlayer])
    {
        SendClientMessage(playerid, COLOR_RED, "Pemain tujuan tidak valid atau belum login.");
        return 0;
    }
    if (targetPlayer == playerid)
    {
        SendClientMessage(playerid, COLOR_RED, "Kamu tidak dapat mengirim uang ke diri sendiri.");
        return 0;
    }
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    if (GetPlayerInterior(playerid) != GetPlayerInterior(targetPlayer)
        || GetPlayerVirtualWorld(playerid) != GetPlayerVirtualWorld(targetPlayer)
        || !IsPlayerInRangeOfPoint(targetPlayer, 5.0, x, y, z))
    {
        SendClientMessage(playerid, COLOR_RED, "Pemain tujuan harus berada dalam jarak 5 meter dan dunia yang sama.");
        return 0;
    }
    if (gDatabase == DB:0) return 0;
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Database sibuk. Coba kembali.");
        return 0;
    }
    db_free_result(beginResult);

    new query[320], value[24];
    format(query, sizeof(query), "SELECT cash FROM accounts WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:senderResult = RunDatabaseQuery(query);
    if (senderResult == DBResult:0 || db_num_rows(senderResult) != 1)
    {
        if (senderResult != DBResult:0) db_free_result(senderResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo pengirim gagal dibaca.");
        return 0;
    }
    db_get_field_assoc(senderResult, "cash", value, sizeof(value));
    new senderCash = strval(value);
    db_free_result(senderResult);

    format(query, sizeof(query), "SELECT cash FROM accounts WHERE name='%s' LIMIT 1", gAccountName[targetPlayer]);
    new DBResult:receiverResult = RunDatabaseQuery(query);
    if (receiverResult == DBResult:0 || db_num_rows(receiverResult) != 1)
    {
        if (receiverResult != DBResult:0) db_free_result(receiverResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo penerima gagal dibaca.");
        return 0;
    }
    db_get_field_assoc(receiverResult, "cash", value, sizeof(value));
    new receiverCash = strval(value);
    db_free_result(receiverResult);

    if (amount > senderCash || receiverCash < 0 || receiverCash > 2000000000 - amount)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Saldo tidak cukup atau saldo penerima mencapai batas maksimum.");
        return 0;
    }
    format(query, sizeof(query), "UPDATE accounts SET cash=%d WHERE name='%s' AND cash=%d", senderCash - amount, gAccountName[playerid], senderCash);
    new DBResult:debitResult = RunDatabaseQuery(query);
    if (debitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Pengurangan saldo gagal. Transfer dibatalkan.");
        return 0;
    }
    db_free_result(debitResult);
    format(query, sizeof(query), "UPDATE accounts SET cash=%d WHERE name='%s' AND cash=%d", receiverCash + amount, gAccountName[targetPlayer], receiverCash);
    new DBResult:creditResult = RunDatabaseQuery(query);
    if (creditResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Penambahan saldo gagal. Transfer dibatalkan.");
        return 0;
    }
    db_free_result(creditResult);

    // Keep an immutable audit record in the same transaction as both balance changes.
    format(query, sizeof(query), "INSERT INTO money_transactions (sender_name, receiver_name, amount, transaction_type) VALUES ('%s','%s',%d,'player_transfer')",
        gAccountName[playerid], gAccountName[targetPlayer], amount);
    new DBResult:auditResult = RunDatabaseQuery(query);
    if (auditResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Pencatatan transaksi gagal. Transfer dibatalkan.");
        return 0;
    }
    db_free_result(auditResult);

    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Transaksi transfer gagal diselesaikan.");
        return 0;
    }
    db_free_result(commitResult);
    SetPlayerCash(playerid, senderCash - amount);
    SetPlayerCash(targetPlayer, receiverCash + amount);
    new message[112];
    format(message, sizeof(message), "Kamu menerima transfer $%d dari %s.", amount, gAccountName[playerid]);
    SendClientMessage(targetPlayer, COLOR_GREEN, message);
    format(message, sizeof(message), "Transfer $%d berhasil dikirim kepada %s.", amount, gAccountName[targetPlayer]);
    SendClientMessage(playerid, COLOR_GREEN, message);
    return 1;
}

stock ProcessPlayerBankTransaction(playerid, amount, bool:deposit)
{
    if (gDatabase == DB:0 || !gAuthenticated[playerid] || amount <= 0 || amount > 2000000000) return 0;

    new cash = GetPlayerMoney(playerid);
    new bank = gPlayerBank[playerid];
    if (deposit)
    {
        if (amount > cash || amount > (2000000000 - bank))
        {
            SendClientMessage(playerid, COLOR_RED, "Jumlah tidak valid atau saldo tidak mencukupi.");
            return 0;
        }
    }
    else if (amount > bank || amount > (2000000000 - cash))
    {
        SendClientMessage(playerid, COLOR_RED, "Jumlah tidak valid atau saldo bank tidak mencukupi.");
        return 0;
    }

    new newCash = deposit ? cash - amount : cash + amount;
    new newBank = deposit ? bank + amount : bank - amount;
    new DBResult:beginResult = RunDatabaseQuery("BEGIN IMMEDIATE");
    if (beginResult == DBResult:0)
    {
        SendClientMessage(playerid, COLOR_RED, "Bank sedang sibuk. Coba kembali.");
        return 0;
    }
    db_free_result(beginResult);

    new verifyAccountQuery[160];
    format(verifyAccountQuery, sizeof(verifyAccountQuery),
        "SELECT name FROM accounts WHERE name='%s' LIMIT 1", gAccountName[playerid]);
    new DBResult:verifyAccountResult = RunDatabaseQuery(verifyAccountQuery);
    if (verifyAccountResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Gagal memverifikasi akun. Transaksi dibatalkan.");
        return 0;
    }
    if (db_num_rows(verifyAccountResult) != 1)
    {
        db_free_result(verifyAccountResult);
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Data akun tidak ditemukan. Transaksi dibatalkan.");
        return 0;
    }
    db_free_result(verifyAccountResult);

    new ensureBankQuery[192];
    format(ensureBankQuery, sizeof(ensureBankQuery),
        "INSERT OR IGNORE INTO bank_accounts (name, balance) VALUES ('%s', 0)", gAccountName[playerid]);
    new DBResult:ensureBankResult = RunDatabaseQuery(ensureBankQuery);
    if (ensureBankResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Rekening bank gagal diverifikasi. Transaksi dibatalkan.");
        return 0;
    }
    db_free_result(ensureBankResult);

    new accountQuery[192];
    format(accountQuery, sizeof(accountQuery), "UPDATE accounts SET cash=%d WHERE name='%s'", newCash, gAccountName[playerid]);
    new DBResult:accountResult = RunDatabaseQuery(accountQuery);
    if (accountResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Gagal memperbarui saldo tunai. Transaksi dibatalkan.");
        return 0;
    }
    db_free_result(accountResult);

    new bankQuery[192];
    format(bankQuery, sizeof(bankQuery), "UPDATE bank_accounts SET balance=%d WHERE name='%s'", newBank, gAccountName[playerid]);
    new DBResult:bankResult = RunDatabaseQuery(bankQuery);
    if (bankResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Gagal memperbarui saldo bank. Transaksi dibatalkan.");
        return 0;
    }
    db_free_result(bankResult);

    if (deposit)
    {
        if (!RecordMoneyTransaction(gAccountName[playerid], "SYSTEM", amount, "bank_deposit"))
        {
            RollbackDatabaseTransaction();
            SendClientMessage(playerid, COLOR_RED, "Audit deposit gagal. Transaksi dibatalkan.");
            return 0;
        }
    }
    else if (!RecordMoneyTransaction("SYSTEM", gAccountName[playerid], amount, "bank_withdraw"))
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Audit penarikan gagal. Transaksi dibatalkan.");
        return 0;
    }

    new DBResult:commitResult = RunDatabaseQuery("COMMIT");
    if (commitResult == DBResult:0)
    {
        RollbackDatabaseTransaction();
        SendClientMessage(playerid, COLOR_RED, "Gagal menyelesaikan transaksi bank.");
        return 0;
    }
    db_free_result(commitResult);

    SetPlayerCash(playerid, newCash);
    gPlayerCash[playerid] = newCash;
    gPlayerBank[playerid] = newBank;
    RefreshPlayerHUD(playerid);
    if (deposit)
    {
        SendClientMessage(playerid, COLOR_GREEN, "Deposit berhasil.");
    }
    else
    {
        SendClientMessage(playerid, COLOR_GREEN, "Penarikan berhasil.");
    }
    return 1;
}

stock RecordMoneyTransaction(const senderName[], const receiverName[], amount, const transactionType[])
{
    if (gDatabase == DB:0 || amount <= 0 || amount > 2000000000) return 0;
    new query[512];
    format(query, sizeof(query),
        "INSERT INTO money_transactions (sender_name, receiver_name, amount, transaction_type) VALUES ('%s','%s',%d,'%s')",
        senderName, receiverName, amount, transactionType);
    new DBResult:result = RunDatabaseQuery(query);
    if (result == DBResult:0) return 0;
    db_free_result(result);
    return 1;
}

stock IsValidAccountName(const name[])
{
    if (strlen(name) < 3 || strlen(name) > MAX_PLAYER_NAME) return 0;
    for (new i = 0; name[i] != EOS; i++)
    {
        if ((name[i] >= 'a' && name[i] <= 'z') ||
            (name[i] >= 'A' && name[i] <= 'Z') ||
            (name[i] >= '0' && name[i] <= '9') ||
            name[i] == '_') continue;
        return 0;
    }
    return 1;
}
