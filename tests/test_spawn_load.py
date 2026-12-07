#!/usr/bin/env python3
"""Regression checks for saved-spawn loading and safe fallback behavior."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "gamemodes" / "republik.pwn"


class SpawnLoadRegressionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        source = SOURCE.read_text(encoding="utf-8")
        auth_start = source.index("stock AuthenticatePlayer(playerid)")
        auth_end = source.index("stock LoadPlayerSpawn(playerid)", auth_start)
        cls.auth = source[auth_start:auth_end]
        spawn_start = source.index("stock LoadPlayerSpawn(playerid)")
        spawn_end = source.index("stock GetCommandArgument", spawn_start)
        cls.spawn = source[spawn_start:spawn_end]

    def test_spawn_database_read_must_succeed_before_authentication(self):
        self.assertIn("if (!LoadPlayerSpawn(playerid))", self.auth)
        self.assertLess(
            self.auth.index("if (!LoadPlayerSpawn(playerid))"),
            self.auth.index("gAuthenticated[playerid] = true;"),
        )

    def test_spawn_read_failure_kicks_and_returns(self):
        start = self.auth.index("if (!LoadPlayerSpawn(playerid))")
        end = self.auth.index("if (!LoadCharacterProfile(playerid))", start)
        failure_path = self.auth[start:end]
        self.assertIn("Kick(playerid);", failure_path)
        self.assertIn("return 0;", failure_path)

    def test_database_query_failure_is_not_treated_as_a_valid_spawn(self):
        query_failure = self.spawn.index("if (result == DBResult:0)")
        self.assertIn("return 0;", self.spawn[query_failure:query_failure + 500])

    def test_invalid_saved_coordinates_fall_back_to_default_without_blocking_login(self):
        invalid_position = self.spawn.index("if (gSavedSpawnX[playerid] <")
        fallback = self.spawn[invalid_position:]
        self.assertIn("gHasSavedSpawn[playerid] = false;", fallback)
        self.assertIn("return 1;", fallback)
        self.assertIn("gHasSavedSpawn[playerid] = true;", fallback)


if __name__ == "__main__":
    unittest.main(verbosity=2)
