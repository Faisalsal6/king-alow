"""SQLite regression coverage for the first persistent house property."""
import sqlite3
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class HousePersistenceTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.db = sqlite3.connect(Path(self.temp.name) / "rp.db")
        self.db.executescript((ROOT / "sql" / "schema.sql").read_text(encoding="utf-8"))
        self.db.execute(
            "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
            ("house_owner", "salt", "hash", 100000),
        )
        self.db.commit()

    def tearDown(self):
        self.db.close()
        self.temp.cleanup()

    def test_only_one_house_listing_can_be_owned(self):
        self.db.execute(
            "INSERT INTO houses(house_id, owner_name, purchase_price) VALUES(1,?,?)",
            ("house_owner", 50000),
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO houses(house_id, owner_name, purchase_price) VALUES(1,?,?)",
                ("second_owner", 50000),
            )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO houses(house_id, owner_name, purchase_price) VALUES(2,?,?)",
                ("other_owner", 50000),
            )

    def test_house_purchase_debit_and_ownership_are_atomic(self):
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute(
            "UPDATE accounts SET cash=cash-50000 WHERE name=? AND cash>=50000",
            ("house_owner",),
        )
        self.db.execute(
            "INSERT INTO houses(house_id, owner_name, purchase_price) VALUES(1,?,?)",
            ("house_owner", 50000),
        )
        self.db.commit()
        self.assertEqual(
            self.db.execute("SELECT cash FROM accounts WHERE name=?", ("house_owner",)).fetchone()[0],
            50000,
        )
        self.assertEqual(
            self.db.execute("SELECT owner_name FROM houses WHERE house_id=1").fetchone()[0],
            "house_owner",
        )

    def test_failed_house_insert_rolls_back_balance_debit(self):
        self.db.execute(
            "INSERT INTO houses(house_id, owner_name, purchase_price) VALUES(1,?,?)",
            ("existing_owner", 50000),
        )
        self.db.commit()
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute(
            "UPDATE accounts SET cash=cash-50000 WHERE name=? AND cash>=50000",
            ("house_owner",),
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO houses(house_id, owner_name, purchase_price) VALUES(1,?,?)",
                ("house_owner", 50000),
            )
        self.db.rollback()
        self.assertEqual(
            self.db.execute("SELECT cash FROM accounts WHERE name=?", ("house_owner",)).fetchone()[0],
            100000,
        )

    def test_pawn_house_commands_are_wired_to_database(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        for expected in (
            "CREATE TABLE IF NOT EXISTS houses",
            'strcmp(cmdtext, "/buyhouse"',
            'strcmp(cmdtext, "/myhouse"',
            'strcmp(cmdtext, "/enterhouse"',
            'strcmp(cmdtext, "/exithouse"',
            "stock BuyPlayerHouse",
            "stock EnterPlayerHouse",
            "stock ExitPlayerHouse",
            'RunDatabaseQuery("BEGIN IMMEDIATE")',
            'RunDatabaseQuery("COMMIT")',
        ):
            self.assertIn(expected, source)


if __name__ == "__main__":
    unittest.main()
