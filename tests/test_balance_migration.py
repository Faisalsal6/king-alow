#!/usr/bin/env python3
"""Safety tests for the offline legacy SQLite balance migration."""
import importlib.util
import sqlite3
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location(
    "migrate_balance_constraints", ROOT / "tools" / "migrate_balance_constraints.py"
)
MIGRATION = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MIGRATION)


class BalanceMigrationTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.database = Path(self.temp.name) / "republik.db"
        with sqlite3.connect(self.database) as db:
            db.executescript("""
                CREATE TABLE accounts (
                    name TEXT PRIMARY KEY COLLATE NOCASE,
                    salt TEXT NOT NULL,
                    passhash TEXT NOT NULL,
                    cash INTEGER NOT NULL DEFAULT 500,
                    created_at TEXT DEFAULT CURRENT_TIMESTAMP
                );
                CREATE TABLE bank_accounts (
                    name TEXT PRIMARY KEY COLLATE NOCASE,
                    balance INTEGER NOT NULL DEFAULT 0
                );
                INSERT INTO accounts(name, salt, passhash, cash)
                    VALUES('Legacy_User', 'salt-value', 'hash-value', 12345);
                INSERT INTO bank_accounts(name, balance)
                    VALUES('Legacy_User', 67890);
            """)

    def tearDown(self):
        self.temp.cleanup()

    def test_migration_preserves_rows_and_creates_backup(self):
        message = MIGRATION.migrate(self.database)
        self.assertIn("Migrasi berhasil", message)
        self.assertTrue(Path(str(self.database) + ".pre-balance-migration.bak").is_file())
        with sqlite3.connect(self.database) as db:
            self.assertEqual(
                db.execute("SELECT name, salt, passhash, cash FROM accounts").fetchone(),
                ("Legacy_User", "salt-value", "hash-value", 12345),
            )
            self.assertEqual(
                db.execute("SELECT name, balance FROM bank_accounts").fetchone(),
                ("Legacy_User", 67890),
            )
            with self.assertRaises(sqlite3.IntegrityError):
                db.execute(
                    "INSERT INTO accounts(name, salt, passhash, cash) VALUES('bad','s','h',-1)"
                )
            with self.assertRaises(sqlite3.IntegrityError):
                db.execute(
                    "INSERT INTO bank_accounts(name, balance) VALUES('bad',2000000001)"
                )

    def test_migration_is_idempotent_after_success(self):
        MIGRATION.migrate(self.database)
        message = MIGRATION.migrate(self.database)
        self.assertIn("Tidak ada perubahan", message)

    def test_invalid_legacy_balance_aborts_without_changing_original(self):
        with sqlite3.connect(self.database) as db:
            db.execute("UPDATE accounts SET cash = -5 WHERE name = 'Legacy_User'")
        with self.assertRaisesRegex(RuntimeError, "Saldo cash tidak valid"):
            MIGRATION.migrate(self.database)
        with sqlite3.connect(self.database) as db:
            self.assertEqual(
                db.execute("SELECT cash FROM accounts WHERE name='Legacy_User'").fetchone()[0],
                -5,
            )
        self.assertFalse(Path(str(self.database) + ".pre-balance-migration.bak").exists())

    def test_invalid_legacy_bank_balance_aborts_without_changing_original(self):
        with sqlite3.connect(self.database) as db:
            db.execute("UPDATE bank_accounts SET balance = 2000000001 WHERE name = 'Legacy_User'")
        with self.assertRaisesRegex(RuntimeError, "Saldo bank tidak valid"):
            MIGRATION.migrate(self.database)
        with sqlite3.connect(self.database) as db:
            self.assertEqual(
                db.execute("SELECT balance FROM bank_accounts WHERE name='Legacy_User'").fetchone()[0],
                2000000001,
            )
        self.assertFalse(Path(str(self.database) + ".pre-balance-migration.bak").exists())

    def test_existing_backup_blocks_migration_without_overwriting_it(self):
        backup = Path(str(self.database) + ".pre-balance-migration.bak")
        backup.write_bytes(b"do-not-overwrite")
        with self.assertRaisesRegex(RuntimeError, "File cadangan sudah ada"):
            MIGRATION.migrate(self.database)
        self.assertEqual(backup.read_bytes(), b"do-not-overwrite")
        with sqlite3.connect(self.database) as db:
            self.assertEqual(
                db.execute("SELECT cash FROM accounts WHERE name='Legacy_User'").fetchone()[0],
                12345,
            )

    def test_unknown_extra_column_is_rejected(self):
        with sqlite3.connect(self.database) as db:
            db.execute("ALTER TABLE accounts ADD COLUMN custom_data TEXT")
        with self.assertRaisesRegex(RuntimeError, "Kolom accounts tidak sesuai"):
            MIGRATION.migrate(self.database)
        with sqlite3.connect(self.database) as db:
            self.assertIn(
                "custom_data",
                {row[1] for row in db.execute("PRAGMA table_info(accounts)")},
            )


if __name__ == "__main__":
    unittest.main(verbosity=2)
