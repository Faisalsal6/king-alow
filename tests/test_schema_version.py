#!/usr/bin/env python3
"""Regression checks for additive SQLite schema versioning."""
import sqlite3
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "gamemodes" / "republik.pwn"


class SchemaVersionRegressionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")
        start = cls.source.index("// Schema version 1 marks the current additive SQLite baseline.")
        end = cls.source.index("// Refuse to start with a corrupted SQLite file.", start)
        cls.versioning = cls.source[start:end]

    def test_gamemode_reads_and_sets_sqlite_user_version(self):
        self.assertIn('PRAGMA user_version', self.versioning)
        self.assertIn('PRAGMA user_version = 1', self.versioning)
        self.assertIn('db_get_field_int(schemaVersionResult, 0)', self.versioning)

    def test_unknown_newer_schema_fails_closed(self):
        self.assertIn('if (currentSchemaVersion > 1)', self.versioning)
        self.assertIn('gDatabase = DB:0;', self.versioning)
        self.assertIn('return 0;', self.versioning)

    def test_existing_database_is_marked_without_losing_account_data(self):
        connection = sqlite3.connect(':memory:')
        try:
            connection.execute(
                "CREATE TABLE accounts (name TEXT PRIMARY KEY, cash INTEGER NOT NULL)"
            )
            connection.execute("INSERT INTO accounts VALUES ('Legacy_Player', 12345)")
            self.assertEqual(connection.execute("PRAGMA user_version").fetchone()[0], 0)
            connection.execute("PRAGMA user_version = 1")
            self.assertEqual(connection.execute("PRAGMA user_version").fetchone()[0], 1)
            self.assertEqual(
                connection.execute(
                    "SELECT name, cash FROM accounts WHERE name='Legacy_Player'"
                ).fetchone(),
                ('Legacy_Player', 12345),
            )
        finally:
            connection.close()

    def test_schema_compatibility_is_checked_before_any_create_table(self):
        self.assertLess(
            self.source.index('PRAGMA user_version'),
            self.source.index('CREATE TABLE IF NOT EXISTS accounts'),
        )
        self.assertLess(
            self.source.index('if (currentSchemaVersion > 1)'),
            self.source.index('CREATE TABLE IF NOT EXISTS accounts'),
        )

    def test_new_schema_version_is_written_only_after_all_baseline_tables_exist(self):
        self.assertLess(
            self.source.index('CREATE TABLE IF NOT EXISTS login_attempts'),
            self.source.index('PRAGMA user_version = 1'),
        )

    def test_schema_version_is_checked_before_database_integrity_gate_finishes(self):
        self.assertLess(
            self.source.index('if (currentSchemaVersion > 1)'),
            self.source.index('PRAGMA integrity_check'),
        )


if __name__ == '__main__':
    unittest.main(verbosity=2)
