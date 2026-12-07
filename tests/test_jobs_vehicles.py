#!/usr/bin/env python3
"""Regression coverage for persistent jobs and vehicle ownership.

SQLite tests verify constraints and transaction rollback. Source assertions verify
that Pawn command paths use the expected persistence and transaction guards.
"""
import sqlite3
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "gamemodes" / "republik.pwn"
SCHEMA = ROOT / "sql" / "schema.sql"


class JobsAndVehiclesTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.db = sqlite3.connect(Path(self.temp.name) / "rp.db")
        self.db.executescript(SCHEMA.read_text(encoding="utf-8"))
        self.db.execute(
            "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
            ("driver_one", "salt", "hash", 500000),
        )
        self.db.commit()

    def tearDown(self):
        self.db.close()
        self.temp.cleanup()

    def test_jobs_and_owned_vehicle_tables_have_expected_constraints(self):
        self.db.execute("INSERT INTO player_jobs(name, job_id) VALUES(?,?)", ("driver_one", 2))
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("INSERT INTO player_jobs(name, job_id) VALUES(?,?)", ("bad_job", 4))
        self.db.execute(
            "INSERT INTO owned_vehicles(name, model_id, purchase_price) VALUES(?,?,?)",
            ("driver_one", 411, 150000),
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO owned_vehicles(name, model_id, purchase_price) VALUES(?,?,?)",
                ("driver_one", 415, 150000),
            )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO owned_vehicles(name, model_id, purchase_price) VALUES(?,?,?)",
                ("bad_model", 399, 150000),
            )

    def test_vehicle_purchase_debit_and_ownership_insert_rollback_together(self):
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("UPDATE accounts SET cash=cash-150000 WHERE name=?", ("driver_one",))
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO owned_vehicles(name, model_id, purchase_price) VALUES(?,?,?)",
                ("driver_one", 399, 150000),
            )
        self.db.rollback()
        cash = self.db.execute(
            "SELECT cash FROM accounts WHERE name=?", ("driver_one",)
        ).fetchone()[0]
        self.assertEqual(cash, 500000)
        self.assertIsNone(
            self.db.execute(
                "SELECT 1 FROM owned_vehicles WHERE name=?", ("driver_one",)
            ).fetchone()
        )

    def test_work_payout_and_cooldown_can_be_committed_as_one_transaction(self):
        self.db.execute("INSERT INTO player_jobs(name, job_id) VALUES(?,?)", ("driver_one", 1))
        self.db.commit()
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("UPDATE accounts SET cash=cash+250 WHERE name=?", ("driver_one",))
        self.db.execute(
            "UPDATE player_jobs SET last_work_at=CURRENT_TIMESTAMP WHERE name=?",
            ("driver_one",),
        )
        self.db.commit()
        self.assertEqual(
            self.db.execute("SELECT cash FROM accounts WHERE name=?", ("driver_one",)).fetchone()[0],
            500250,
        )
        self.assertIsNotNone(
            self.db.execute(
                "SELECT last_work_at FROM player_jobs WHERE name=?", ("driver_one",)
            ).fetchone()[0]
        )

    def test_pawn_source_wires_persistent_job_and_vehicle_commands(self):
        source = SOURCE.read_text(encoding="utf-8")
        self.assertIn("CREATE TABLE IF NOT EXISTS player_jobs", source)
        self.assertIn("CREATE TABLE IF NOT EXISTS owned_vehicles", source)
        self.assertIn('GetCommandArgument(cmdtext, "/job"', source)
        self.assertIn('strcmp(cmdtext, "/work"', source)
        self.assertIn('GetCommandArgument(cmdtext, "/buyvehicle"', source)
        self.assertIn('strcmp(cmdtext, "/myvehicle"', source)
        self.assertIn('strcmp(cmdtext, "/sellvehicle"', source)
        work = source[source.index("stock PerformPlayerWork"):source.index("stock IsAllowedCarModel")]
        self.assertIn('RunDatabaseQuery("BEGIN IMMEDIATE")', work)
        self.assertIn('RunDatabaseQuery("COMMIT")', work)
        buy = source[source.index("stock BuyPlayerVehicle"):source.index("stock SpawnOwnedVehicle")]
        sell = source[source.index("stock SellOwnedVehicle"):source.index("stock IsValidAccountName")]
        self.assertIn('RunDatabaseQuery("BEGIN IMMEDIATE")', buy)
        self.assertIn('RunDatabaseQuery("COMMIT")', buy)
        self.assertIn('RunDatabaseQuery("BEGIN IMMEDIATE")', sell)
        self.assertIn('RunDatabaseQuery("COMMIT")', sell)


if __name__ == "__main__":
    unittest.main()
