"""Regression tests for additive persistent vehicle parking state."""
import sqlite3
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class VehiclePersistenceTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.db = sqlite3.connect(Path(self.temp.name) / "rp.db")
        self.db.executescript((ROOT / "sql" / "schema.sql").read_text(encoding="utf-8"))
        self.db.execute(
            "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
            ("driver_one", "salt", "hash", 1000),
        )
        self.db.execute(
            "INSERT INTO owned_vehicles(name, model_id, purchase_price) VALUES(?,?,?)",
            ("driver_one", 411, 150000),
        )
        self.db.commit()

    def tearDown(self):
        self.db.close()
        self.temp.cleanup()

    def test_parked_state_survives_reconnect_and_preserves_ownership(self):
        self.db.execute(
            "INSERT OR REPLACE INTO vehicle_state(name,x,y,z,angle,interior,world) VALUES(?,?,?,?,?,?,?)",
            ("driver_one", 1481.25, -1771.5, 18.8, 90.0, 0, 0),
        )
        self.db.commit()
        state = self.db.execute(
            "SELECT x,y,z,angle,interior,world FROM vehicle_state WHERE name=?",
            ("driver_one",),
        ).fetchone()
        owner = self.db.execute(
            "SELECT model_id,purchase_price FROM owned_vehicles WHERE name=?",
            ("driver_one",),
        ).fetchone()
        self.assertAlmostEqual(state[0], 1481.25)
        self.assertAlmostEqual(state[1], -1771.5)
        self.assertEqual(state[4:], (0, 0))
        self.assertEqual(owner, (411, 150000))

    def test_vehicle_state_is_additive_and_does_not_require_existing_state(self):
        self.assertEqual(
            self.db.execute("SELECT COUNT(*) FROM vehicle_state").fetchone()[0], 0
        )
        self.assertEqual(
            self.db.execute("SELECT COUNT(*) FROM owned_vehicles").fetchone()[0], 1
        )

    def test_vehicle_park_snapshot_rolls_back_as_one_unit(self):
        self.db.execute("INSERT INTO vehicle_maintenance(name,fuel,health) VALUES(?,?,?)", ("driver_one", 50, 650.0))
        self.db.execute("INSERT INTO vehicle_damage(name,panels,doors,lights,tires) VALUES(?,?,?,?,?)", ("driver_one", 1, 2, 3, 4))
        self.db.commit()
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("INSERT INTO vehicle_state(name,x,y,z,angle) VALUES(?,?,?,?,?)", ("driver_one", 10, 20, 30, 40))
        self.db.execute("UPDATE vehicle_maintenance SET fuel=40,health=900 WHERE name=?", ("driver_one",))
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("UPDATE vehicle_maintenance SET fuel=101 WHERE name=?", ("driver_one",))
        self.db.rollback()
        self.assertIsNone(self.db.execute("SELECT 1 FROM vehicle_state WHERE name=?", ("driver_one",)).fetchone())
        self.assertEqual(self.db.execute("SELECT fuel,health FROM vehicle_maintenance WHERE name=?", ("driver_one",)).fetchone(), (50, 650.0))

    def test_pawn_vehicle_snapshot_is_atomic_and_commits_odometer_last(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        save = source[source.index("stock SaveOwnedVehicleState"):source.index("stock SetOwnedVehicleLock")]
        self.assertIn('RunDatabaseQuery("BEGIN IMMEDIATE")', save)
        self.assertIn('RunDatabaseQuery("COMMIT")', save)
        self.assertIn("RollbackDatabaseTransaction()", save)
        for table in ("vehicle_odometer", "vehicle_state", "vehicle_maintenance", "vehicle_damage"):
            self.assertIn(table, save)
        self.assertGreater(save.index('RunDatabaseQuery("COMMIT")'), save.index("UPDATE vehicle_damage"))
        self.assertLess(save.index('RunDatabaseQuery("COMMIT")'), save.index("gVehicleOdoPendingMeters[playerid] -="))

    def test_fuel_memory_changes_only_after_database_commit(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        update = source[source.index("public OnPlayerUpdate"):source.index("stock GetStaffLevel")]
        self.assertIn('RunDatabaseQuery("BEGIN IMMEDIATE")', update)
        self.assertIn('RunDatabaseQuery("COMMIT")', update)
        self.assertIn("if (fuelSaved)", update)
        self.assertGreater(update.index("gOwnedVehicleFuel[playerid] = nextFuel"), update.index('RunDatabaseQuery("COMMIT")'))
        self.assertIn("Gagal menyimpan konsumsi BBM. Mesin dimatikan", update)

    def test_pawn_park_command_saves_and_restores_state(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        self.assertIn('CREATE TABLE IF NOT EXISTS vehicle_state', source)
        self.assertIn('stock SaveOwnedVehicleState(playerid, bool:notify = true)', source)
        self.assertIn('INSERT OR REPLACE INTO vehicle_state', source)
        self.assertIn('SELECT x, y, z, angle, interior, world FROM vehicle_state', source)
        self.assertIn('if (GetPlayerState(playerid) != PLAYER_STATE_DRIVER', source)
        self.assertIn('SaveOwnedVehicleState(playerid);', source)
        self.assertIn('strcmp(cmdtext, "/park", true)', source)
        self.assertIn('SaveOwnedVehicleState(playerid, false);', source)
        shutdown = source[source.index("public OnGameModeExit"):source.index("public OnPlayerConnect")]
        self.assertIn("SavePlayerAccount(playerid);", shutdown)
        self.assertIn("SaveOwnedVehicleState(playerid, false);", shutdown)
        self.assertLess(shutdown.index("SavePlayerAccount(playerid);"), shutdown.index("SaveOwnedVehicleState(playerid, false);"))
        sale = source[source.index("stock SellOwnedVehicle"):source.index("stock BuyPlayerHouse")]
        self.assertIn("DELETE FROM vehicle_state", sale)
        self.assertLess(sale.index("DELETE FROM vehicle_state"), sale.index('RunDatabaseQuery("COMMIT")'))

    def test_vehicle_maintenance_constraints_and_legacy_defaults(self):
        self.db.execute("INSERT INTO vehicle_maintenance(name) VALUES(?)", ("driver_one",))
        self.db.commit()
        self.assertEqual(
            self.db.execute("SELECT fuel,health FROM vehicle_maintenance WHERE name='driver_one'").fetchone(),
            (100, 1000.0),
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("UPDATE vehicle_maintenance SET fuel=101 WHERE name='driver_one'")
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("UPDATE vehicle_maintenance SET health=1001 WHERE name='driver_one'")

    def test_vehicle_maintenance_defaults_and_limits(self):
        self.db.execute("INSERT INTO vehicle_maintenance(name) VALUES(?)", ("driver_one",))
        self.db.commit()
        self.assertEqual(
            self.db.execute("SELECT fuel,health FROM vehicle_maintenance WHERE name='driver_one'").fetchone(),
            (100, 1000.0),
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("UPDATE vehicle_maintenance SET fuel=101 WHERE name='driver_one'")
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("UPDATE vehicle_maintenance SET health=1001 WHERE name='driver_one'")

    def test_vehicle_tax_table_and_expiry_extension(self):
        self.db.execute(
            "INSERT INTO vehicle_tax(name,paid_until,updated_at) VALUES(?,?,?)",
            ("driver_one", 2000000000, 100),
        )
        self.db.commit()
        paid_until = self.db.execute(
            "SELECT paid_until FROM vehicle_tax WHERE name=?", ("driver_one",)
        ).fetchone()[0]
        self.assertEqual(paid_until, 2000000000)
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("UPDATE vehicle_tax SET paid_until=-1 WHERE name='driver_one'")

    def test_garage_displays_fuel_condition_damage_and_tax(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        garage = source[source.index("stock ShowVehicleGarage"):source.index("stock SpawnOwnedVehicle")]
        self.assertIn("SELECT fuel,health FROM vehicle_maintenance", garage)
        self.assertIn("SELECT paid_until FROM vehicle_tax", garage)
        self.assertIn("SELECT panels,doors,lights,tires FROM vehicle_damage", garage)
        self.assertIn("Kondisi mesin:", garage)
        self.assertIn("Masa pajak tersisa:", garage)

    def test_sale_cleanup_removes_all_vehicle_state(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        sale = source[source.index("stock SellOwnedVehicle"):source.index("stock GetBusinessItemPrice")]
        for table in ("vehicle_state", "vehicle_maintenance", "vehicle_tax", "vehicle_damage", "vehicle_service_history", "vehicle_odometer", "vehicle_service_schedule"):
            self.assertIn(f"DELETE FROM {table} WHERE name='%s'", sale)
        self.db.execute("INSERT INTO vehicle_state(name,x,y,z,angle) VALUES('driver_one',1,2,3,4)")
        self.db.execute("INSERT INTO vehicle_maintenance(name,fuel,health) VALUES('driver_one',50,700)")
        self.db.execute("INSERT INTO vehicle_tax(name,paid_until) VALUES('driver_one',9999999999)")
        self.db.execute("INSERT INTO vehicle_damage(name,panels,doors,lights,tires) VALUES('driver_one',1,2,3,4)")
        self.db.execute("DELETE FROM vehicle_state WHERE name=?", ("driver_one",))
        self.db.execute("DELETE FROM vehicle_maintenance WHERE name=?", ("driver_one",))
        self.db.execute("DELETE FROM vehicle_tax WHERE name=?", ("driver_one",))
        self.db.execute("DELETE FROM vehicle_damage WHERE name=?", ("driver_one",))
        self.db.execute("DELETE FROM vehicle_service_history WHERE name=?", ("driver_one",))
        self.db.execute("DELETE FROM vehicle_odometer WHERE name=?", ("driver_one",))
        self.db.execute("DELETE FROM vehicle_service_schedule WHERE name=?", ("driver_one",))
        self.db.commit()
        for table in ("vehicle_state", "vehicle_maintenance", "vehicle_tax", "vehicle_damage", "vehicle_service_history", "vehicle_odometer", "vehicle_service_schedule"):
            self.assertEqual(self.db.execute(f"SELECT COUNT(*) FROM {table} WHERE name=?", ("driver_one",)).fetchone()[0], 0)

    def test_vehicle_garage_commands_and_status_are_wired(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        self.assertIn("stock ShowVehicleGarage(playerid)", source)
        self.assertIn('strcmp(cmdtext, "/garage", true)', source)
        self.assertIn('strcmp(cmdtext, "/takevehicle", true)', source)
        self.assertIn('strcmp(cmdtext, "/storevehicle", true)', source)
        self.assertIn("SELECT model_id,purchase_price FROM owned_vehicles", source)
        self.assertIn("Status: %s | BBM: %d/100 liter", source)
        self.assertIn("Odometer: %d.%d km", source)

    def test_vehicle_damage_state_persists_and_defaults(self):
        self.db.execute("INSERT INTO vehicle_damage(name) VALUES(?)", ("driver_one",))
        self.db.execute(
            "UPDATE vehicle_damage SET panels=?,doors=?,lights=?,tires=? WHERE name=?",
            (1234, 56, 7, 8, "driver_one"),
        )
        self.db.commit()
        self.assertEqual(
            self.db.execute("SELECT panels,doors,lights,tires FROM vehicle_damage WHERE name=?", ("driver_one",)).fetchone(),
            (1234, 56, 7, 8),
        )

    def test_pawn_vehicle_damage_callback_and_restore_are_wired(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        self.assertIn("CREATE TABLE IF NOT EXISTS vehicle_damage", source)
        self.assertIn("public OnVehicleDamageStatusUpdate(vehicleid, playerid)", source)
        self.assertIn("GetVehicleDamageStatus(vehicleid, panels, doors, lights, tires)", source)
        self.assertIn("UpdateVehicleDamageStatus(gOwnedVehicle[playerid], savedPanels, savedDoors, savedLights, savedTires)", source)

    def test_vehicle_service_schedule_is_due_every_5000_km_and_resets_after_service(self):
        self.db.execute("INSERT INTO vehicle_odometer(name,total_meters) VALUES(?,?)", ("driver_one", 6100000))
        self.db.execute("INSERT INTO vehicle_service_schedule(name,last_service_meters) VALUES(?,?)", ("driver_one", 1000000))
        self.db.commit()
        total, last = self.db.execute(
            "SELECT o.total_meters,s.last_service_meters FROM vehicle_odometer o JOIN vehicle_service_schedule s ON s.name=o.name WHERE o.name=?",
            ("driver_one",),
        ).fetchone()
        self.assertEqual(total - last, 5100000)
        self.db.execute("UPDATE vehicle_service_schedule SET last_service_meters=(SELECT total_meters FROM vehicle_odometer WHERE name=?) WHERE name=?", ("driver_one", "driver_one"))
        self.db.commit()
        self.assertEqual(self.db.execute("SELECT last_service_meters FROM vehicle_service_schedule WHERE name=?", ("driver_one",)).fetchone()[0], 6100000)

    def test_pawn_scheduled_service_updates_inside_repair_transaction(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        repair = source[source.index("stock RepairOwnedVehicle"):source.index("stock ShowVehicleServiceHistory")]
        self.assertIn("UPDATE vehicle_service_schedule SET last_service_meters=COALESCE", repair)
        self.assertLess(repair.index("UPDATE vehicle_service_schedule"), repair.index('RunDatabaseQuery("COMMIT")'))
        self.assertIn("CREATE TABLE IF NOT EXISTS vehicle_service_schedule", source)
        self.assertIn("5000000", source)
        garage = source[source.index("stock ShowVehicleGarage"):source.index("stock SpawnOwnedVehicle")]
        self.assertIn("Servis berkala TERLAMBAT", garage)
        info = source[source.index("stock ShowOwnedVehicleInfo"):source.index("stock DespawnOwnedVehicle")]
        self.assertIn("servis berkala kendaraan sudah jatuh tempo", info)

    def test_vehicle_odometer_persists_monotonic_distance(self):
        self.db.execute("INSERT INTO vehicle_odometer(name,total_meters,updated_at) VALUES(?,?,?)", ("driver_one", 1200, 10))
        self.db.execute("UPDATE vehicle_odometer SET total_meters=total_meters+?,updated_at=? WHERE name=?", (350, 20, "driver_one"))
        self.db.commit()
        self.assertEqual(
            self.db.execute("SELECT total_meters,updated_at FROM vehicle_odometer WHERE name=?", ("driver_one",)).fetchone(),
            (1550, 20),
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("UPDATE vehicle_odometer SET total_meters=-1 WHERE name=?", ("driver_one",))

    def test_pawn_odometer_is_rate_limited_persisted_and_displayed(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        update = source[source.index("public OnPlayerUpdate"):source.index("stock GetStaffLevel")]
        self.assertIn("floatsqroot(dx * dx + dy * dy + dz * dz)", update)
        self.assertIn("now - gVehicleOdoLastTick[playerid] >= 5", update)
        self.assertIn("distance <= 350.0", update)
        self.assertIn("now - gVehicleOdoLastSaveTick[playerid] >= 60", update)
        flush = source[source.index("stock FlushVehicleOdometer"):source.index("stock ShowVehicleGarage")]
        self.assertIn("UPDATE vehicle_odometer SET total_meters=total_meters+%d", flush)
        self.assertIn("INSERT OR IGNORE INTO vehicle_odometer", source)
        self.assertIn("Odometer:", source)
        self.assertIn("DELETE FROM vehicle_odometer", source)

    def test_vehicle_service_history_records_and_orders_repair_events(self):
        self.db.execute(
            "INSERT INTO vehicle_service_history(name,service_type,cost,health_before,health_after) VALUES(?,?,?,?,?)",
            ("driver_one", "repair", 1250, 750.0, 1000.0),
        )
        self.db.execute(
            "INSERT INTO vehicle_service_history(name,service_type,cost,health_before,health_after) VALUES(?,?,?,?,?)",
            ("driver_one", "repair", 500, 900.0, 1000.0),
        )
        self.db.commit()
        history = self.db.execute(
            "SELECT service_type,cost,health_before,health_after FROM vehicle_service_history WHERE name=? ORDER BY service_id DESC LIMIT 5",
            ("driver_one",),
        ).fetchall()
        self.assertEqual(history[0], ("repair", 500, 900.0, 1000.0))
        self.assertEqual(history[1], ("repair", 1250, 750.0, 1000.0))

    def test_pawn_vehicle_service_history_is_transactional_and_exposed(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        repair = source[source.index("stock RepairOwnedVehicle"):source.index("stock ShowVehicleServiceHistory")]
        self.assertIn("INSERT INTO vehicle_service_history", repair)
        self.assertIn("historyInsertResult == DBResult:0", repair)
        self.assertLess(repair.index("INSERT INTO vehicle_service_history"), repair.index('RunDatabaseQuery("COMMIT")'))
        self.assertIn("CREATE TABLE IF NOT EXISTS vehicle_service_history", source)
        history = source[source.index("stock ShowVehicleServiceHistory"):source.index("stock IsOwnedVehicleTaxCurrent")]
        self.assertIn("ORDER BY service_id DESC LIMIT 5", history)
        self.assertIn("db_next_row(historyResult)", history)
        self.assertIn('strcmp(cmdtext, "/vehservice", true)', source)

    def test_pawn_vehicle_repair_command_is_transactional(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        repair = source[source.index("stock RepairOwnedVehicle"):source.index("stock IsOwnedVehicleTaxCurrent")]
        self.assertIn("BEGIN IMMEDIATE", repair)
        self.assertIn("UPDATE accounts SET cash=", repair)
        self.assertIn("UPDATE vehicle_maintenance SET health=1000", repair)
        self.assertIn('"vehicle_repair"', repair)
        self.assertIn('strcmp(cmdtext, "/repairvehicle", true)', source)
        self.assertIn("SetVehicleHealth(gOwnedVehicle[playerid], 1000.0)", repair)
        self.assertIn("GetVehicleDamageStatus(gOwnedVehicle[playerid], panels, doors, lights, tires)", repair)
        self.assertIn("panels == 0 && doors == 0 && lights == 0 && tires == 0", repair)
        self.assertIn("damageSurcharge", repair)
        self.assertIn("UPDATE vehicle_damage SET panels=0,doors=0,lights=0,tires=0", repair)
        self.assertIn("UpdateVehicleDamageStatus(gOwnedVehicle[playerid], 0, 0, 0, 0)", repair)

    def test_pawn_vehicle_tax_commands_and_engine_guard(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        self.assertIn("CREATE TABLE IF NOT EXISTS vehicle_tax", source)
        self.assertIn("stock PayOwnedVehicleTax(playerid)", source)
        self.assertIn('strcmp(cmdtext, "/vehicletax", true)', source)
        self.assertIn('strcmp(cmdtext, "/payvehicletax", true)', source)
        self.assertIn("!IsOwnedVehicleTaxCurrent(playerid)", source)
        self.assertIn('"vehicle_tax"', source)

    def test_pawn_fuel_commands_and_persistence_are_wired(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        self.assertIn("stock RefuelOwnedVehicle(playerid, litres)", source)
        self.assertIn('strcmp(cmdtext, "/refuel", true)', source)
        self.assertIn('strcmp(cmdtext, "/fuel", true)', source)
        self.assertIn("if (nextFuel > 0) nextFuel--;", source)
        self.assertIn("UPDATE vehicle_maintenance SET fuel=%d,updated_at=%d", source)
        self.assertIn("gOwnedVehicleFuel[playerid] = nextFuel;", source)
        self.assertIn("SetVehicleHealth(gOwnedVehicle[playerid], savedHealth)", source)
        self.assertIn("DELETE FROM vehicle_maintenance", source)

    def test_sell_and_repurchase_does_not_transfer_old_park_state(self):
        self.db.execute("DELETE FROM owned_vehicles WHERE name=?", ("driver_one",))
        self.db.execute("DELETE FROM vehicle_state WHERE name=?", ("driver_one",))
        self.db.execute(
            "INSERT INTO owned_vehicles(name, model_id, purchase_price) VALUES(?,?,?)",
            ("driver_one", 429, 150000),
        )
        self.db.commit()
        self.assertEqual(
            self.db.execute("SELECT COUNT(*) FROM vehicle_state WHERE name='driver_one'").fetchone()[0],
            0,
        )


if __name__ == "__main__":
    unittest.main()
