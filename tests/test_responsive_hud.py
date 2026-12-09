import re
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

    def constants(self):
        return {
            name: float(value)
            for name, value in re.findall(
                r"^#define\s+(HUD_[A-Z0-9_]+)\s+([0-9]+(?:\.[0-9]+)?)\s*$",
                self.source,
                re.MULTILINE,
            )
        }

    def test_layout_constants_define_separated_zones(self):
        c = self.constants()
        self.assertEqual(c["HUD_LEFT_PANEL_RIGHT"], 292.0)
        self.assertEqual(c["HUD_VITAL_LEFT_X"], 395.0)
        self.assertEqual(c["HUD_VITAL_RIGHT_X"], 635.0)
        self.assertLess(c["HUD_TOAST_RIGHT_X"], c["HUD_VITAL_LEFT_X"])

    def test_profile_and_economy_share_the_upper_left_zone(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn('CreatePlayerTextDraw(playerid, 18.0, 15.0, "PROFIL WARGA")', hud)
        self.assertIn('CreatePlayerTextDraw(playerid, 25.0, 40.0, "LEVEL 1  |  WARGA BARU")', hud)
        self.assertIn("new Float:moneyY = gHUDLayout[playerid] ?", hud)
        self.assertIn("HUD_LEFT_PANEL_RIGHT", hud)

    def test_server_branding_is_centered_at_top(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn('CreatePlayerTextDraw(playerid, HUD_LOGO_CENTER_X, 14.0, "REPUBLIK ROLEPLAY")', hud)
        self.assertIn("PlayerTextDrawAlignment(playerid, gLogoHUD[playerid], 2);", hud)
        self.assertIn("PlayerTextDrawAlignment(playerid, gLogoSubHUD[playerid], 2);", hud)
        self.assertIn("PlayerTextDrawAlignment(playerid, gServerInfoHUD[playerid], 2);", hud)

    def test_vital_panel_is_at_lower_right_for_both_presets(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        c = self.constants()
        self.assertIn("HUD_ANDROID_VITAL_TOP : HUD_PC_VITAL_TOP", hud)
        self.assertIn("HUD_ANDROID_VITAL_BOTTOM : HUD_PC_VITAL_BOTTOM", hud)
        self.assertEqual(c["HUD_ANDROID_VITAL_TOP"], 296.0)
        self.assertEqual(c["HUD_PC_VITAL_TOP"], 315.0)
        self.assertEqual(c["HUD_ANDROID_VITAL_BOTTOM"], 339.0)
        self.assertEqual(c["HUD_PC_VITAL_BOTTOM"], 425.0)
        self.assertLess(c["HUD_PC_VITAL_BOTTOM"], 448.0)
        self.assertLess(c["HUD_ANDROID_VITAL_BOTTOM"], 360.0)

    def test_vital_labels_and_bars_use_the_same_vertical_grid(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        formula = "(gHUDLayout[playerid] ? HUD_ANDROID_VITAL_ROW_Y : HUD_PC_VITAL_ROW_Y) + (row * (gHUDLayout[playerid] ? HUD_ANDROID_VITAL_ROW_STEP : HUD_PC_VITAL_ROW_STEP))"
        self.assertIn("new Float:needY = " + formula + ";", hud)
        self.assertIn("new Float:needY = " + formula + ";", update)
        self.assertIn("needY + 11.0", hud)
        self.assertIn("needY + 11.0", update)

    def test_vital_bar_fill_is_clamped_inside_its_background(self):
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn("HUD_VITAL_BAR_LEFT_X + (0.90 * float(needValue[row]))", update)
        self.assertIn("if (barRight > (HUD_VITAL_BAR_RIGHT_X - 2.0))", update)
        self.assertIn("if (barRight < (HUD_VITAL_BAR_LEFT_X + 2.0))", update)

    def test_city_feed_is_separate_from_vital_panel(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn('CreatePlayerTextDraw(playerid, 18.0, 142.0, "NOTIFIKASI KOTA")', hud)
        self.assertIn("HUD_TOAST_RIGHT_X, 254.0", hud)

    def test_live_player_count_and_ping_are_preserved(self):
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn("gConnectedPlayerCount, MAX_PLAYERS, GetPlayerPing(playerid)", update)
        self.assertIn("PlayerTextDrawSetString(playerid, gServerInfoHUD[playerid], serverInfoText);", update)

    def test_toast_content_and_color_survive_layout_recreation(self):
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        send = self.section("stock RP_SendClientMessage(playerid", "stock RP_SendClientMessageToAll")
        connect = self.section("public OnPlayerConnect(playerid)", "public OnPlayerKeyStateChange")
        self.assertIn("PlayerTextDrawSetString(playerid, gToastHUD[playerid], gToastBuffer[playerid]);", update)
        self.assertIn("PlayerTextDrawColor(playerid, gToastHUD[playerid], gToastColor[playerid]);", update)
        self.assertIn("gToastColor[playerid] = color;", send)
        self.assertIn("gToastColor[playerid] = COLOR_WHITE;", connect)

    def test_pc_quick_help_is_hidden_on_android(self):
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn("if (!gHUDLayout[playerid]) PlayerTextDrawShow(playerid, gQuickHelpHUD[playerid]);", update)

    def test_layout_recreation_removes_old_elements_and_updates_once(self):
        layout = self.section("stock ApplyPlayerHUDLayout(playerid)", "stock HideCorePlayerHUD(playerid)")
        self.assertIn("PlayerTextDrawDestroy(playerid, gPlayerHUD[playerid]);", layout)
        self.assertIn("PlayerTextDrawDestroy(playerid, gNeedsHUD[playerid]);", layout)
        self.assertIn("PlayerTextDrawDestroy(playerid, gToastHUD[playerid]);", layout)
        self.assertIn("CreatePlayerHUD(playerid);", layout)
        self.assertIn("if (gHUDVisible[playerid] && gLoggedIn[playerid]) UpdatePlayerHUD(playerid);", layout)

    def test_android_and_pc_commands_apply_the_layout_once_each(self):
        command = self.section('if (!strcmp(cmdtext, "/hud", true)', 'if (!strcmp(cmdtext, "/notifikasi", true)')
        self.assertEqual(command.count("ApplyPlayerHUDLayout(playerid);"), 2)
        android = command.split('if (!strcmp(cmdtext[5], "android", true)')[1].split('else if (!strcmp(cmdtext[5], "pc", true)')[0]\n        pc = command.split('else if (!strcmp(cmdtext[5], "pc", true)')[1].split('else if (!strcmp(cmdtext[5], "on", true)')[0]\n        self.assertNotIn("UpdatePlayerHUD(playerid);", android)\n        self.assertNotIn("UpdatePlayerHUD(playerid);", pc)

    def test_account_preference_is_still_loaded(self):
        load = self.section("stock LoadAccount(playerid)", "stock SaveAssets(playerid)")
        self.assertIn("SELECT layout FROM rp_hud_settings", load)
        self.assertIn("ApplyPlayerHUDLayout(playerid);", load)

    def test_unsupported_position_native_is_not_used(self):
        self.assertNotIn("PlayerTextDrawSetPos(", self.source)


if __name__ == "__main__":
    unittest.main(verbosity=2)
