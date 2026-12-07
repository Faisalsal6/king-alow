#!/usr/bin/env python3
"""Regression checks for account salt generation and legacy login compatibility."""
import sqlite3
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "gamemodes" / "republik.pwn"


class AccountSaltRegressionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")
        start = cls.source.index('if (dialogid == DIALOG_REGISTER)')
        end = cls.source.index('if (dialogid == DIALOG_LOGIN)', start)
        cls.registration = cls.source[start:end]
        login_start = cls.source.index('if (dialogid == DIALOG_LOGIN)')
        login_end = cls.source.index('stock ShowLoginDialog', login_start)
        cls.login = cls.source[login_start:login_end]

    def test_new_registration_salt_comes_from_sqlite_randomblob(self):
        self.assertIn("randomblob(32)", self.registration)
        self.assertIn('lower(hex(randomblob(32)))', self.registration)
        self.assertIn('strlen(gAccountSalt[playerid]) != 64', self.registration)
        self.assertNotIn("GetTickCount()", self.registration)
        self.assertNotIn("random(0x7FFFFFFF)", self.registration)

    def test_registration_fails_closed_if_salt_generation_fails(self):
        salt_query = self.registration.index("db_query(gDatabase, saltQuery)")
        failure_guard = self.registration.index("if (saltResult == DBResult:0 || db_num_rows(saltResult) == 0)")
        password_hash = self.registration.index("SHA256_PassHash(inputtext, gAccountSalt[playerid]")
        self.assertLess(salt_query, failure_guard)
        self.assertLess(failure_guard, password_hash)
        self.assertIn("Kick(playerid);", self.registration[failure_guard:password_hash])

    def test_legacy_password_verification_path_is_preserved(self):
        self.assertIn("SHA256_PassHash(inputtext, gAccountSalt[playerid], enteredHash", self.login)
        self.assertIn('strcmp(enteredHash, gAccountHash[playerid], false) == 0', self.login)

    def test_sqlite_randomblob_returns_64_hex_characters_and_varies(self):
        connection = sqlite3.connect(":memory:")
        try:
            first = connection.execute(
                "SELECT lower(hex(randomblob(32)))"
            ).fetchone()[0]
            second = connection.execute(
                "SELECT lower(hex(randomblob(32)))"
            ).fetchone()[0]
            self.assertEqual(len(first), 64)
            self.assertEqual(len(second), 64)
            self.assertNotEqual(first, second)
            self.assertRegex(first, r"^[0-9a-f]{64}$")
        finally:
            connection.close()


if __name__ == "__main__":
    unittest.main(verbosity=2)
