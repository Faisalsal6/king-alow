#!/usr/bin/env python3
"""Regression checks for authentication data-load failure handling."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "gamemodes" / "republik.pwn"


class AuthenticationLoadRegressionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        source = SOURCE.read_text(encoding="utf-8")
        start = source.index("stock AuthenticatePlayer(playerid)")
        end = source.index("stock LoadPlayerSpawn(playerid)", start)
        cls.auth = source[start:end]

    def test_profile_must_load_before_player_is_authenticated(self):
        self.assertIn("if (!LoadCharacterProfile(playerid))", self.auth)
        self.assertLess(
            self.auth.index("if (!LoadCharacterProfile(playerid))"),
            self.auth.index("gAuthenticated[playerid] = true;"),
        )

    def test_profile_load_failure_kicks_and_returns(self):
        start = self.auth.index("if (!LoadCharacterProfile(playerid))")
        end = self.auth.index("if (!LoadPlayerJob(playerid))", start)
        failure_path = self.auth[start:end]
        self.assertIn("Kick(playerid);", failure_path)
        self.assertIn("return 0;", failure_path)

    def test_job_must_also_load_before_authentication(self):
        self.assertIn("if (!LoadPlayerJob(playerid))", self.auth)
        self.assertLess(
            self.auth.index("if (!LoadPlayerJob(playerid))"),
            self.auth.index("gAuthenticated[playerid] = true;"),
        )


if __name__ == "__main__":
    unittest.main(verbosity=2)
