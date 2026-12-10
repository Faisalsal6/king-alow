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

    def test_draft_one_pc_layout_coordinates_are_preserved(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn("new Float:left = gHUDLayout[playerid] ? 400.0 : 15.0;", hud)
        self.assertIn("new Float:right = gHUDLayout[playerid] ? 632.0 : 179.0;", hud)
        self.assertIn("new Float:center = gHUDLayout[playerid] ? 516.0 : 97.0;", hud)
        self.assertIn("new Float:headerY = 18.0;", hud)
        self.assertIn("new Float:bodyY = 42.0;", hud)
        self.assertIn("new Float:serverY = gHUDLayout[playerid] ? 150.0 : 151.0;", hud)
        self.assertIn("new Float:needsY = gHUDLayout[playerid] ? 264.0 : 224.0;", hud)
        self.assertIn('"REPUBLIK ROLEPLAY  //  HUD WARGA"', hud)

    def test_android_profile_and_server_cards_use_compact_right_column(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn("new Float:left = gHUDLayout[playerid] ? 400.0 : 15.0;", hud)
        self.assertIn("new Float:bodyBottom = gHUDLayout[playerid] ? 137.0 : 129.0;", hud)
        self.assertIn("new Float:serverBottom = gHUDLayout[playerid] ? 220.0 : 213.0;", hud)
        self.assertIn("gNeedsPanelBG[playerid] = PlayerText:CreateHUDBox", hud)

    def test_android_vital_rows_are_vertical_and_avoid_bottom_touch_zone(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn("new Float:needRowY = 284.0 + (float(row) * 14.0);", hud)
        self.assertIn("CreateHUDText(playerid, 197.0, needRowY", hud)
        self.assertIn("CreateHUDText(playerid, 440.0, needRowY", hud)
        self.assertIn("CreateHUDBox(playerid, 270.0, needRowY + 6.0, 390.0, needRowY + 11.0", hud)
        self.assertIn("gNeedsPanelBG[playerid]", hud)

    def test_pc_vital_status_remains_four_horizontal_draft_one_cards(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn("new Float:needLeft = 15.0 + (float(row) * 42.0);", hud)
        self.assertIn("needsY + 33.0", hud)
        self.assertIn("needsY + 29.0", hud)

    def test_vital_bars_are_clamped_and_fill_from_left(self):
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn("new Float:barRight = 270.0 + (1.18 * float(needValue[row]));", update)
        self.assertIn("if (barRight < 272.0) barRight = 272.0;", update)
        self.assertIn("if (barRight > 390.0) barRight = 390.0;", update)
        self.assertIn("new Float:fillRight = left + 2.0 + (0.30 * float(needValue[row]));", update)

    def test_pc_hud_uses_smaller_visual_sizes_without_moving_anchors(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn("headerY + (gHUDLayout[playerid] ? 22.0 : 16.0)", hud)
        self.assertIn('headerY + 2.0, "REPUBLIK ROLEPLAY", gHUDLayout[playerid] ? 0.20 : 0.16', hud)
        self.assertIn("left + 8.0, y, labels[row], gHUDLayout[playerid] ? 0.13 : 0.11", hud)
        self.assertIn('right - 8.0, y, "-", gHUDLayout[playerid] ? 0.13 : 0.11', hud)
        self.assertIn("footerY + (gHUDLayout[playerid] ? 14.0 : 10.0)", hud)
        self.assertIn('serverY + 3.0, "STATUS KOTA", gHUDLayout[playerid] ? 0.16 : 0.14', hud)
        self.assertIn("needCenter, needsY + 3.0, needLabels[row], 0.11, 0.48", hud)
        self.assertIn('needCenter, needsY + 18.0, "100%", 0.11, 0.48', hud)
        self.assertIn("new Float:needsY = gHUDLayout[playerid] ? 264.0 : 224.0;", hud)

    def test_server_card_displays_online_count_and_live_player_ping(self):
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn("gConnectedPlayerCount, MAX_PLAYERS", update)
        self.assertIn("GetPlayerPing(playerid)", update)
        self.assertIn("PlayerTextDrawSetString(playerid, gServerMessageHUD[playerid][1], serverLine);", update)
        self.assertIn("PlayerTextDrawSetString(playerid, gServerMessageHUD[playerid][2], pingLine);", update)

    def test_quick_help_is_hidden_for_android_layout(self):
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn("if (!gHUDLayout[playerid]) PlayerTextDrawShow(playerid, gQuickHelpHUD[playerid]);", update)

    def test_toast_is_adapted_and_notification_text_is_sanitized(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        send = self.section("stock RP_SendClientMessage(playerid", "stock RP_SendClientMessageToAll")
        self.assertIn("new Float:toastY = gHUDLayout[playerid] ? 135.0 : 270.0;", hud)
        self.assertIn("new Float:toastRight = gHUDLayout[playerid] ? 370.0 : 179.0;", hud)
        self.assertIn("StripSAMPColorTags(message, cleanMessage", send)
        self.assertIn("gToastColor[playerid] = color;", send)

    def test_layout_recreation_destroys_and_rebuilds_all_dynamic_panels(self):
        layout = self.section("stock ApplyPlayerHUDLayout(playerid)", "stock HideCorePlayerHUD(playerid)")
        hide = self.section("stock HideCorePlayerHUD(playerid)", "stock UpdatePlayerHUD(playerid)")
        self.assertIn("PlayerTextDrawDestroy(playerid, gNeedsPanelBG[playerid]);", layout)
        self.assertIn("CreatePlayerHUD(playerid);", layout)
        self.assertIn("PlayerTextDrawHide(playerid, gNeedsPanelBG[playerid]);", hide)
        self.assertNotIn("PlayerTextDrawSetPos(", self.source)

    def test_hud_layout_defaults_to_pc_on_connect(self):
        connect = self.section("public OnPlayerConnect(playerid)", "public OnPlayerKeyStateChange")
        self.assertIn("gHUDLayout[playerid] = 0;", connect)

    def test_pc_hud_is_compact_in_upper_left_and_status_bars_stay_inside_cards(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn("new Float:bodyBottom = gHUDLayout[playerid] ? 137.0 : 129.0;", hud)
        self.assertIn("new Float:footerY = gHUDLayout[playerid] ? 140.0 : 132.0;", hud)
        self.assertIn("new Float:serverBottom = gHUDLayout[playerid] ? 220.0 : 213.0;", hud)
        self.assertIn("new Float:needsLeft = gHUDLayout[playerid] ? 185.0 : 15.0;", hud)
        self.assertIn("new Float:needsRight = gHUDLayout[playerid] ? 450.0 : 177.0;", hud)
        self.assertIn("fillRight, 255.0", update)


    def test_visible_hud_labels_use_indonesian_and_no_fake_fps_value(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn('"IDENTITAS WARGA"', hud)
        self.assertIn('"PEKERJAAN", "UANG"', hud)
        self.assertIn('"STATUS"};', hud)
        self.assertIn('"Online");', update)
        self.assertNotIn('"FPS"};', hud)
        self.assertNotIn('"N/A"); // SA-MP tidak menyediakan native FPS client-side.', update)

    def test_hud_toast_and_quick_help_are_localized(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn('"STATUS KOTA"', hud)
        self.assertIn('"NOTIFIKASI KOTA"', hud)
        self.assertIn('"MENU /menu   |   PROFIL /stats"', hud)


if __name__ == "__main__":
    unittest.main(verbosity=2)
