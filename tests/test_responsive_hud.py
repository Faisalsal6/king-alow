import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "gamemodes" / "republik.pwn"


class ResponsiveHUDTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")

    def section(self, start, end):
        a = self.source.index(start)
        b = self.source.index(end, a)
        return self.source[a:b]

    def test_android_and_pc_layout_command_options_exist(self):
        command = self.section('if (!strcmp(cmdtext, "/hud", true)', 'if (!strcmp(cmdtext, "/notifikasi", true)')
        self.assertIn('!strcmp(cmdtext[5], "android", true)', command)
        self.assertIn('!strcmp(cmdtext[5], "pc", true)', command)
        self.assertIn("ApplyPlayerHUDLayout(playerid)", command)

    def test_android_layout_moves_status_panel_to_top_safe_area(self):
        layout = self.section("stock ApplyPlayerHUDLayout(playerid)", "stock HideCorePlayerHUD(playerid)")
        self.assertIn("gHUDLayout[playerid] == 0", layout)
        self.assertIn("gNeedsHUD[playerid], 426.0, 52.0", layout)
        self.assertIn("gNeedRowHUD[playerid][3], 434.0, 121.0", layout)
        self.assertIn("gToastHUD[playerid], 15.0, 145.0", layout)

    def test_pc_layout_preserves_widescreen_positions(self):
        layout = self.section("stock ApplyPlayerHUDLayout(playerid)", "stock HideCorePlayerHUD(playerid)")
        self.assertIn("gNeedsHUD[playerid], 426.0, 324.0", layout)
        self.assertIn("gNeedRowHUD[playerid][3], 434.0, 396.0", layout)
        self.assertIn("gQuickHelpHUD[playerid], 320.0, 419.0", layout)

    def test_android_hides_quick_help_and_pc_shows_it(self):
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn("if (gHUDLayout[playerid] == 0) PlayerTextDrawShow(playerid, gQuickHelpHUD[playerid]);", update)
        self.assertIn("else PlayerTextDrawHide(playerid, gQuickHelpHUD[playerid]);", update)

    def test_hud_layout_defaults_to_pc_on_connect(self):
        connect = self.section("public OnPlayerConnect(playerid)", "public OnPlayerKeyStateChange")
        self.assertIn("gHUDLayout[playerid] = 0;", connect)


if __name__ == "__main__":
    unittest.main(verbosity=2)
