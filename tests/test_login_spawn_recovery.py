#!/usr/bin/env python3
"""Regression checks for legacy account migration and client-safe spawning."""
import sqlite3
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "gamemodes" / "republik.pwn"


class LoginSpawnRecoveryTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")
        start = cls.source.index("stock EnsurePasswordSchemeColumn()")
        end = cls.source.index("stock ShowPasswordDialog", start)
        cls.migration = cls.source[start:end]
        start = cls.source.index("if (dialogid == DIALOG_REGISTER)")
        end = cls.source.index("if (dialogid == DIALOG_LOGIN)", start)
        cls.registration = cls.source[start:end]
        start = cls.source.index("stock AuthenticatePlayer(playerid)")
        end = cls.source.index("stock LoadPlayerSpawn(playerid)", start)
        cls.authentication = cls.source[start:end]
        start = cls.source.index("public SpawnAuthenticatedPlayer(playerid)")
        end = cls.source.index("stock LoadPlayerSpawn(playerid)", start)
        cls.spawn_retry = cls.source[start:end]
        start = cls.source.index("public OnPlayerSpawn(playerid)")
        end = cls.source.index("public OnPlayerEnterCheckpoint", start)
        cls.spawn_callback = cls.source[start:end]

    def test_old_password_column_is_detected_and_copied_without_dropping_it(self):
        self.assertIn('PRAGMA table_info(accounts)', self.migration)
        self.assertIn('strcmp(columnName, "password", true)', self.migration)
        self.assertIn('ALTER TABLE accounts ADD COLUMN salt TEXT NOT NULL DEFAULT', self.migration)
        self.assertIn('ALTER TABLE accounts ADD COLUMN passhash TEXT NOT NULL DEFAULT', self.migration)
        self.assertIn('passhash=CASE WHEN passhash IS NULL OR passhash=\'\' THEN password ELSE passhash END', self.migration)
        self.assertIn('gLegacyPasswordColumn = hasLegacyPassword;', self.migration)
        self.assertIn('SELECT COUNT(*) FROM accounts WHERE salt IS NULL', self.migration)

    def test_legacy_sha256_hash_remains_valid_after_additive_migration(self):
        # The legacy gamemode salted SHA256_PassHash with the account nickname.
        connection = sqlite3.connect(":memory:")
        connection.execute(
            "CREATE TABLE accounts (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE, "
            "password TEXT NOT NULL, cash INTEGER NOT NULL DEFAULT 500)"
        )
        connection.execute(
            "INSERT INTO accounts(name, password, cash) VALUES(?,?,?)",
            ("Legacy_User", "legacy_sha256_hash", 12345),
        )
        connection.execute("ALTER TABLE accounts ADD COLUMN salt TEXT NOT NULL DEFAULT ''")
        connection.execute("ALTER TABLE accounts ADD COLUMN passhash TEXT NOT NULL DEFAULT ''")
        connection.execute(
            "ALTER TABLE accounts ADD COLUMN password_scheme TEXT NOT NULL "
            "DEFAULT 'legacy_sha256_v1'"
        )
        connection.execute(
            "UPDATE accounts SET salt=CASE WHEN salt IS NULL OR salt='' THEN name ELSE salt END, "
            "passhash=CASE WHEN passhash IS NULL OR passhash='' THEN password ELSE passhash END "
            "WHERE salt IS NULL OR salt='' OR passhash IS NULL OR passhash=''"
        )
        row = connection.execute(
            "SELECT name, password, salt, passhash, cash, password_scheme FROM accounts"
        ).fetchone()
        self.assertEqual(
            row,
            ("Legacy_User", "legacy_sha256_hash", "Legacy_User",
             "legacy_sha256_hash", 12345, "legacy_sha256_v1"),
        )
        # New registrations still satisfy the legacy NOT NULL password column.
        connection.execute(
            "INSERT INTO accounts(name, salt, passhash, password, cash) VALUES(?,?,?,?,?)",
            ("New_User", "random_salt", "new_hash", "new_hash", 500),
        )
        self.assertEqual(
            connection.execute(
                "SELECT salt, passhash, password FROM accounts WHERE name='New_User'"
            ).fetchone(),
            ("random_salt", "new_hash", "new_hash"),
        )
        connection.close()

    def test_new_registrations_populate_required_legacy_password_column_when_present(self):
        self.assertIn("if (gLegacyPasswordColumn)", self.registration)
        self.assertIn("passhash, password, cash", self.registration)
        self.assertIn("gAccountHash[playerid], gAccountHash[playerid]", self.registration)
        self.assertIn("INSERT INTO accounts (name, salt, passhash, cash)", self.registration)

    def test_authenticated_spawn_is_delayed_until_after_spectator_transition(self):
        self.assertIn("TogglePlayerSpectating(playerid, false);", self.authentication)
        self.assertIn("ScheduleAuthenticatedSpawn(playerid, 1200)", self.authentication)
        self.assertIn("SetSpawnInfo(playerid, 0, 60", self.spawn_retry)
        self.assertIn("SpawnPlayer(playerid)", self.spawn_retry)
        self.assertIn("ScheduleAuthenticatedSpawn(playerid, 1500)", self.spawn_retry)
        self.assertIn("gSpawnAttempts[playerid] >= 5", self.spawn_retry)

    def test_spawn_callback_clears_pending_timer_only_after_real_spawn(self):
        self.assertIn("gAuthenticatedSpawned[playerid] = true;", self.spawn_callback)
        self.assertIn("gSpawnPending[playerid] = false;", self.spawn_callback)
        self.assertIn("KillTimer(gSpawnTimer[playerid]);", self.spawn_callback)

    def test_spawn_timer_is_cleaned_up_on_disconnect(self):
        disconnect_start = self.source.index("public OnPlayerDisconnect(playerid, reason)")
        disconnect_end = self.source.index("public OnDialogResponse", disconnect_start)
        disconnect = self.source[disconnect_start:disconnect_end]
        self.assertIn("if (gSpawnTimer[playerid]) KillTimer(gSpawnTimer[playerid]);", disconnect)

    def test_manual_spawn_recovery_command_is_available_after_login(self):
        command_start = self.source.index("public OnPlayerCommandText(playerid, cmdtext[])")
        command_end = self.source.index("stock ", command_start)
        commands = self.source[command_start:command_end]
        self.assertIn('strcmp(cmdtext, "/spawn", true) == 0', commands)
        self.assertIn("ScheduleAuthenticatedSpawn(playerid, 250)", commands)


if __name__ == "__main__":
    unittest.main(verbosity=2)
