import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "gamemodes" / "republik.pwn"


class HUDPreferencePersistenceTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")

    def section(self, start, end):
        a = self.source.index(start)
        b = self.source.index(end, a)
        return self.source[a:b]

    def test_hud_preferences_table_is_created_with_safe_default(self):
        startup = self.section("public OnGameModeInit()", "public OnGameModeExit()")
        self.assertIn(
            "CREATE TABLE IF NOT EXISTS rp_hud_settings "
            "(name TEXT PRIMARY KEY,layout INTEGER NOT NULL DEFAULT 0 CHECK(layout IN (0,1)))",
            startup,
        )

    def test_account_load_restores_saved_layout_before_rebuilding_hud(self):
        load = self.section("stock LoadAccount(playerid)", "stock SaveAssets(playerid)")
        query_at = load.index("SELECT layout FROM rp_hud_settings")
        apply_at = load.index("ApplyPlayerHUDLayout(playerid);")
        self.assertLess(query_at, apply_at)
        self.assertIn("gHUDLayout[playerid] = 0;", load)
        self.assertIn("gHUDLayout[playerid] = savedLayout;", load)
        self.assertIn("savedLayout < 0 || savedLayout > 1", load)

    def test_android_and_pc_commands_persist_the_selected_layout(self):
        command = self.section(
            'if (!strcmp(cmdtext, "/hud", true)',
            'if (!strcmp(cmdtext, "/notifikasi", true)',
        )
        self.assertIn(
            "INSERT OR REPLACE INTO rp_hud_settings (name,layout) VALUES ('%s',1)",
            command,
        )
        self.assertIn(
            "INSERT OR REPLACE INTO rp_hud_settings (name,layout) VALUES ('%s',0)",
            command,
        )
        self.assertIn("db_query(gDatabase, hudQuery)", command)
        self.assertIn("ApplyPlayerHUDLayout(playerid);", command)

    def test_connect_default_is_overridden_by_account_preference_on_login(self):
        connect = self.section(
            "public OnPlayerConnect(playerid)",
            "public OnPlayerKeyStateChange",
        )
        load = self.section("stock LoadAccount(playerid)", "stock SaveAssets(playerid)")
        self.assertIn("gHUDLayout[playerid] = 0;", connect)
        self.assertIn("SELECT layout FROM rp_hud_settings", load)
        self.assertIn("ApplyPlayerHUDLayout(playerid);", load)


if __name__ == "__main__":
    unittest.main(verbosity=2)
