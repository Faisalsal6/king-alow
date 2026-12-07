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
        start = cls.source.index("new schemaVersionQuery[] = \"PRAGMA user_version\"")
        end = cls.source.index("new autoSaveCallback[32]", start)
        cls.versioning = cls.source[start:end]

    def test_gamemode_reads_and_sets_sqlite_user_version(self):
        self.assertIn('PRAGMA user_version', self.versioning)
        self.assertIn('PRAGMA user_version = 2', self.versioning)
        self.assertIn('db_get_field_int(schemaVersionResult, 0)', self.versioning)

    def test_unknown_newer_schema_fails_closed(self):
        self.assertIn('if (currentSchemaVersion > 2)', self.versioning)
        self.assertIn('gDatabase = DB:0;', self.versioning)
        self.assertIn('return 0;', self.versioning)

    def test_existing_database_gets_legacy_password_scheme_without_changing_hashes(self):
        connection = sqlite3.connect(':memory:')
        try:
            connection.execute(
                "CREATE TABLE accounts (name TEXT PRIMARY KEY, salt TEXT NOT NULL, "
                "passhash TEXT NOT NULL, cash INTEGER NOT NULL)"
            )
            connection.execute(
                "INSERT INTO accounts VALUES (?,?,?,?)",
                ('Legacy_Player', 'legacy-salt', 'legacy-hash', 12345),
            )
            before = connection.execute(
                "SELECT name, salt, passhash, cash FROM accounts WHERE name='Legacy_Player'"
            ).fetchone()

            columns = {row[1] for row in connection.execute("PRAGMA table_info(accounts)")}
            if "password_scheme" not in columns:
                connection.execute(
                    "ALTER TABLE accounts ADD COLUMN password_scheme TEXT NOT NULL "
                    "DEFAULT 'legacy_sha256_v1'"
                )
            self.assertEqual(
                connection.execute(
                    "SELECT name, salt, passhash, cash, password_scheme "
                    "FROM accounts WHERE name='Legacy_Player'"
                ).fetchone(),
                (*before, 'legacy_sha256_v1'),
            )

            # A second startup must detect the column and make no schema change.
            columns = {row[1] for row in connection.execute("PRAGMA table_info(accounts)")}
            self.assertIn("password_scheme", columns)
            column_count = len(columns)
            if "password_scheme" not in columns:
                connection.execute(
                    "ALTER TABLE accounts ADD COLUMN password_scheme TEXT NOT NULL "
                    "DEFAULT 'legacy_sha256_v1'"
                )
            self.assertEqual(
                len({row[1] for row in connection.execute("PRAGMA table_info(accounts)")}),
                column_count,
            )
            connection.execute("PRAGMA user_version = 2")
            self.assertEqual(connection.execute("PRAGMA user_version").fetchone()[0], 2)
        finally:
            connection.close()

    def test_password_scheme_migration_is_wired_after_account_table_creation(self):
        create_at = self.source.index('CREATE TABLE IF NOT EXISTS accounts')
        migration_at = self.source.index('if (!EnsurePasswordSchemeColumn())')
        helper_at = self.source.index('stock EnsurePasswordSchemeColumn()')
        self.assertLess(create_at, migration_at)
        self.assertLess(migration_at, helper_at)
        self.assertIn('PRAGMA table_info(accounts)', self.source)
        self.assertIn("ALTER TABLE accounts ADD COLUMN password_scheme TEXT NOT NULL DEFAULT 'legacy_sha256_v1'", self.source)

    def test_schema_version_two_is_not_written_before_password_scheme_migration(self):
        migration_at = self.source.index('if (!EnsurePasswordSchemeColumn())')
        version_at = self.source.index('PRAGMA user_version = 2')
        self.assertLess(migration_at, version_at)
        self.assertIn('if (currentSchemaVersion < 2)', self.versioning)

    def test_schema_compatibility_is_checked_before_any_create_table(self):
        self.assertLess(
            self.source.index('PRAGMA user_version'),
            self.source.index('CREATE TABLE IF NOT EXISTS accounts'),
        )
        self.assertLess(
            self.source.index('if (currentSchemaVersion > 2)'),
            self.source.index('CREATE TABLE IF NOT EXISTS accounts'),
        )

    def test_new_schema_version_is_written_only_after_all_baseline_tables_exist(self):
        self.assertLess(
            self.source.index('CREATE TABLE IF NOT EXISTS login_attempts'),
            self.source.index('PRAGMA user_version = 2'),
        )

    def test_schema_version_is_checked_before_database_integrity_gate_finishes(self):
        self.assertLess(
            self.source.index('if (currentSchemaVersion > 2)'),
            self.source.index('PRAGMA integrity_check'),
        )


if __name__ == '__main__':
    unittest.main(verbosity=2)
