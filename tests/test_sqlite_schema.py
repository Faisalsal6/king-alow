#!/usr/bin/env python3
"""SQLite schema, transaction, and deployment-config regression tests.

These tests exercise the checked-in SQL schema with Python's SQLite engine.
They do not replace tests against the SA-MP runtime or Pawn SQLite natives.
"""
import sqlite3
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = ROOT / "sql" / "schema.sql"
SOURCE = ROOT / "gamemodes" / "republik.pwn"
AUDIT = ROOT / "SECURITY_AUDIT.md"


class RepublikDatabaseTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.db = sqlite3.connect(Path(self.temp.name) / "republik-test.db")
        self.db.execute("PRAGMA foreign_keys = ON")
        self.db.executescript(SCHEMA.read_text(encoding="utf-8"))

    def tearDown(self):
        self.db.close()
        self.temp.cleanup()

    def test_schema_creates_required_tables_and_columns(self):
        tables = {
            row[0] for row in self.db.execute(
                "SELECT name FROM sqlite_master WHERE type='table'"
            )
        }
        self.assertTrue({"accounts", "bank_accounts"}.issubset(tables))
        account_columns = {
            row[1] for row in self.db.execute("PRAGMA table_info(accounts)")
        }
        bank_columns = {
            row[1] for row in self.db.execute("PRAGMA table_info(bank_accounts)")
        }
        self.assertTrue({"name", "salt", "passhash", "cash"}.issubset(account_columns))
        self.assertTrue({"name", "balance"}.issubset(bank_columns))

    def test_cash_constraints_reject_invalid_values(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
                ("negative_cash", "salt", "hash", -1),
            )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
                ("overflow_cash", "salt", "hash", 2_000_000_001),
            )

    def test_account_names_are_case_insensitive_unique(self):
        self.db.execute(
            "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
            ("Test_User", "salt", "hash", 500),
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
                ("test_user", "salt2", "hash2", 500),
            )

    def test_bank_balance_constraints_reject_invalid_values(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO bank_accounts(name, balance) VALUES(?,?)",
                ("negative", -1),
            )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO bank_accounts(name, balance) VALUES(?,?)",
                ("overflow", 2_000_000_001),
            )

    def test_cash_and_bank_updates_rollback_together(self):
        self.db.execute(
            "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
            ("atomic_user", "salt", "hash", 500),
        )
        self.db.execute(
            "INSERT INTO bank_accounts(name, balance) VALUES(?,?)",
            ("atomic_user", 100),
        )
        self.db.commit()

        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute(
            "UPDATE accounts SET cash=? WHERE name=?", (400, "atomic_user")
        )
        self.db.execute(
            "UPDATE bank_accounts SET balance=? WHERE name=?", (200, "atomic_user")
        )
        self.db.rollback()

        cash = self.db.execute(
            "SELECT cash FROM accounts WHERE name=?", ("atomic_user",)
        ).fetchone()[0]
        bank = self.db.execute(
            "SELECT balance FROM bank_accounts WHERE name=?", ("atomic_user",)
        ).fetchone()[0]
        self.assertEqual((cash, bank), (500, 100))

    def test_autosave_timer_failure_aborts_gamemode_startup(self):
        source = SOURCE.read_text(encoding="utf-8")
        timer_call = 'gAutoSaveTimer = SetTimer(autoSaveCallback, 300000, true);'
        self.assertIn(timer_call, source)
        timer_position = source.index(timer_call)
        failure_guard = source.index('if (gAutoSaveTimer == 0)', timer_position)
        database_close = source.index('db_close(gDatabase);', failure_guard)
        database_reset = source.index('gDatabase = DB:0;', database_close)
        startup_abort = source.index('return 0;', database_reset)
        success_log = source.index('[REPUBLIK] Auto-save akun aktif setiap 5 menit.', timer_position)
        self.assertLess(timer_position, failure_guard)
        self.assertLess(failure_guard, database_close)
        self.assertLess(database_close, database_reset)
        self.assertLess(database_reset, startup_abort)
        self.assertLess(startup_abort, success_log)

    def test_pawn_source_keeps_transaction_guards(self):
        source = SOURCE.read_text(encoding="utf-8")
        self.assertIn('RunDatabaseQuery("BEGIN IMMEDIATE")', source)
        self.assertIn('RunDatabaseQuery("COMMIT")', source)
        self.assertIn('RunDatabaseQuery("ROLLBACK")', source)
        self.assertIn("SavePlayerAccount(playerid)", source)
        self.assertIn("PRAGMA integrity_check", source)
        self.assertIn("SELECT name FROM accounts WHERE name='%s' LIMIT 1", source)
        self.assertIn("db_num_rows(accountCheckResult) != 1", source)
        self.assertIn("RollbackDatabaseTransaction();", source)

    def test_security_audit_matches_account_save_invariant(self):
        audit = AUDIT.read_text(encoding="utf-8")
        self.assertIn("Account-row invariant during saves", audit)
        self.assertIn("Password salt entropy and password KDF", audit)
        self.assertNotIn("does not verify that the UPDATE accounts", audit)

    def test_clean_server_configs_match_and_do_not_load_external_plugins(self):
        config = [
            line for line in (ROOT / "server.cfg").read_text(encoding="utf-8").splitlines()
            if not line.strip().startswith("echo ")
        ]
        example = [
            line for line in (ROOT / "server.cfg.example").read_text(encoding="utf-8").splitlines()
            if not line.strip().startswith("echo ")
        ]
        self.assertEqual(config, example)

        directives = {}
        for raw_line in config:
            line = raw_line.strip()
            if not line:
                continue
            key, _, value = line.partition(" ")
            directives[key.lower()] = value.strip()

        self.assertEqual(directives.get("gamemode0"), "republik 1")
        self.assertEqual(directives.get("filterscripts"), "")
        self.assertEqual(directives.get("plugins"), "")
        self.assertEqual(directives.get("rcon"), "0")
        self.assertNotIn(directives.get("rcon_password", "").lower(), {"", "0", "changeme"})
        self.assertNotIn("mysql_static", directives.get("plugins", "").lower())


if __name__ == "__main__":
    unittest.main(verbosity=2)
