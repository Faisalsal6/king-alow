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
        self.assertIn("gHUDLayout[playerid] ? 52.0 : 324.0", self.source)
        self.assertIn("CreatePlayerTextDraw(playerid, 426.0, (gHUDLayout[playerid] ? 52.0 : 324.0)", self.source)
        self.assertIn("CreatePlayerTextDraw(playerid, 434.0, (gHUDLayout[playerid] ? 121.0 : 396.0)", self.source)
        self.assertIn("CreatePlayerTextDraw(playerid, 15.0, (gHUDLayout[playerid] ? 145.0 : 175.0)", self.source)

    def test_pc_layout_preserves_widescreen_positions(self):
        layout = self.section("stock ApplyPlayerHUDLayout(playerid)", "stock HideCorePlayerHUD(playerid)")
        self.assertIn("CreatePlayerTextDraw(playerid, 426.0, (gHUDLayout[playerid] ? 52.0 : 324.0)", self.source)
        self.assertIn("CreatePlayerTextDraw(playerid, 434.0, (gHUDLayout[playerid] ? 121.0 : 396.0)", self.source)
        self.assertIn("CreatePlayerTextDraw(playerid, 320.0, 419.0", self.source)

    def test_android_hides_quick_help_and_pc_shows_it(self):
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn("if (gHUDLayout[playerid] == 0) PlayerTextDrawShow(playerid, gQuickHelpHUD[playerid]);", update)
        self.assertIn("else PlayerTextDrawHide(playerid, gQuickHelpHUD[playerid]);", update)

    def test_hud_layout_defaults_to_pc_on_connect(self):
        connect = self.section("public OnPlayerConnect(playerid)", "public OnPlayerKeyStateChange")
        self.assertIn("gHUDLayout[playerid] = 0;", connect)

    def test_toast_content_and_color_survive_layout_recreation(self):
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        send = self.section("stock RP_SendClientMessage(playerid", "stock RP_SendClientMessageToAll")
        connect = self.section("public OnPlayerConnect(playerid)", "public OnPlayerKeyStateChange")
        self.assertIn("PlayerTextDrawSetString(playerid, gToastHUD[playerid], gToastBuffer[playerid]);", update)
        self.assertIn("PlayerTextDrawColor(playerid, gToastHUD[playerid], gToastColor[playerid]);", update)
        self.assertIn("gToastColor[playerid] = color;", send)
        self.assertIn("gToastColor[playerid] = COLOR_WHITE;", connect)

    def test_toast_panel_has_a_real_multiline_safe_area(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock HideCorePlayerHUD(playerid)")
        self.assertIn("PlayerTextDrawTextSize(playerid, gToastHUD[playerid], 310.0, (gHUDLayout[playerid] ? 220.0 : 250.0))", hud)
        self.assertIn("PlayerTextDrawTextSize(playerid, gPlayerHUD[playerid], 226.0, (gHUDLayout[playerid] ? 108.0 : 126.0))", hud)

    def test_legacy_samp_does_not_call_unsupported_position_native(self):
        self.assertNotIn("PlayerTextDrawSetPos(", self.source)
        layout = self.section("stock ApplyPlayerHUDLayout(playerid)", "stock HideCorePlayerHUD(playerid)")
        self.assertIn("PlayerTextDrawDestroy(playerid, gPlayerHUD[playerid]);", layout)
        self.assertIn("CreatePlayerHUD(playerid);", layout)


if __name__ == "__main__":
    unittest.main(verbosity=2)
