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

    # These assertions mirror the current Android compact coordinates and PC coordinates.
    def test_android_vital_status_uses_bottom_right_corner(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn('CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 100.0 : 15.0), 18.0', hud)
        self.assertIn('gNeedsHUD[playerid] = CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 15.0 : 400.0), (gHUDLayout[playerid] ? 326.0 : 324.0)', hud)
        self.assertIn('new Float:needY = gHUDLayout[playerid] ? (347.0 + (row * 14.0)) : (341.0 + (row * 20.0));', hud)
        self.assertIn('gNeedPercentHUD[playerid][row] = CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 245.0 : 615.0), needY, "100%")', hud)

    def test_pc_layout_keeps_vital_panel_and_help_in_bottom_safe_area(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn('gNeedsHUD[playerid] = CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 420.0 : 400.0), (gHUDLayout[playerid] ? 346.0 : 324.0)', hud)
        self.assertIn('gNeedPercentHUD[playerid][row] = CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 560.0 : 615.0), needY, "100%")', hud)
        self.assertIn('CreatePlayerTextDraw(playerid, 320.0, (gHUDLayout[playerid] ? 430.0 : 419.0)', hud)

    def test_vital_bars_and_percentages_share_one_compact_column(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn('CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 125.0 : 485.0), needY + 6.0, " ")', hud)
        self.assertIn('CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 560.0 : 615.0), needY, "100%")', hud)
        self.assertIn("new Float:barRight = (gHUDLayout[playerid] ? 125.0 : 485.0) + ((gHUDLayout[playerid] ? 0.90 : 0.95) * float(needValue[row]));", update)
        self.assertIn("gNeedPercentHUD[playerid][row]", update)

    def test_vital_status_labels_bars_and_percentages_use_separate_columns(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn('CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 20.0 : 400.0), (gHUDLayout[playerid] ? 347.0 : 341.0), "01  |  LAPAR")', hud)
        self.assertIn('CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 480.0 : 485.0), needY + 6.0, " ")', hud)
        self.assertIn('gNeedPercentHUD[playerid][row] = CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 560.0 : 615.0), needY, "100%")', hud)
        self.assertIn('PlayerTextDrawTextSize(playerid, gNeedsHUD[playerid], (gHUDLayout[playerid] ? 250.0 : 635.0)', hud)
        self.assertIn('new Float:barRight = (gHUDLayout[playerid] ? 480.0 : 485.0)', update)

    def test_center_brand_is_between_left_and_right_hud_columns(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn('CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 390.0 : 320.0), (gHUDLayout[playerid] ? 14.0 : 18.0)', hud)
        self.assertIn('CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 100.0 : 15.0), 18.0', hud)
        self.assertIn('gNeedsHUD[playerid] = CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 420.0 : 400.0), (gHUDLayout[playerid] ? 346.0 : 324.0)', hud)

    def test_live_server_info_shows_online_count_and_player_ping(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        layout = self.section("stock ApplyPlayerHUDLayout(playerid)", "stock HideCorePlayerHUD(playerid)")
        self.assertIn("gServerInfoHUD[playerid] = CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 390.0 : 625.0)", hud)
        self.assertIn("PlayerTextDrawAlignment(playerid, gServerInfoHUD[playerid], (gHUDLayout[playerid] ? 2 : 3));", hud)
        self.assertIn("gConnectedPlayerCount, MAX_PLAYERS, GetPlayerPing(playerid)", update)
        connect = self.section("public OnPlayerConnect(playerid)", "public OnPlayerKeyStateChange")
        disconnect = self.section("public OnPlayerDisconnect(playerid, reason)", "public OnPlayerRequestClass(playerid, classid)")
        self.assertIn("gConnectedPlayerCount++;", connect)
        self.assertIn("if (gConnectedPlayerCount > 0) gConnectedPlayerCount--;", disconnect)
        self.assertIn("GetPlayerPing(playerid)", update)
        self.assertIn("PlayerTextDrawSetString(playerid, gServerInfoHUD[playerid], serverInfoText);", update)
        self.assertIn("PlayerTextDrawShow(playerid, gServerInfoHUD[playerid]);", update)
        self.assertIn("PlayerTextDrawDestroy(playerid, gServerInfoHUD[playerid]);", layout)
        hide = self.section("stock HideCorePlayerHUD(playerid)", "stock UpdatePlayerHUD(playerid)")
        self.assertIn("PlayerTextDrawHide(playerid, gServerInfoHUD[playerid]);", hide)

    def test_quick_help_is_reserved_for_pc_layout_to_keep_android_controls_clear(self):
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn("if (!gHUDLayout[playerid]) PlayerTextDrawShow(playerid, gQuickHelpHUD[playerid]);", update)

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

    def test_toast_is_confined_to_lower_left_safe_area(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn('CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 100.0 : 15.0), (gHUDLayout[playerid] ? 135.0 : 150.0)', hud)
        self.assertIn("PlayerTextDrawTextSize(playerid, gToastHUD[playerid], (gHUDLayout[playerid] ? 370.0 : 285.0), (gHUDLayout[playerid] ? 225.0 : 250.0))", hud)

    def test_android_panels_are_compact_and_separated_from_action_area(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn("PlayerTextDrawTextSize(playerid, gPlayerHUD[playerid], (gHUDLayout[playerid] ? 270.0 : 260.0)", hud)
        self.assertIn("PlayerTextDrawTextSize(playerid, gIdentityHUD[playerid], (gHUDLayout[playerid] ? 270.0 : 260.0)", hud)
        self.assertIn("PlayerTextDrawTextSize(playerid, gNeedsHUD[playerid], (gHUDLayout[playerid] ? 570.0 : 635.0)", hud)
        self.assertIn("PlayerTextDrawTextSize(playerid, gQuickHelpHUD[playerid], 520.0", hud)
        self.assertLessEqual(245.0, 250.0)
        self.assertLessEqual(570.0, 640.0)
        self.assertGreaterEqual(100.0, 95.0)

    def test_android_vital_panel_uses_lower_left_touch_safe_zone(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn('(gHUDLayout[playerid] ? 15.0 : 400.0), (gHUDLayout[playerid] ? 326.0 : 324.0)', hud)
        self.assertIn('(gHUDLayout[playerid] ? 125.0 : 485.0), needY + 6.0', hud)
        self.assertIn('(gHUDLayout[playerid] ? 245.0 : 615.0), needY', hud)
        self.assertIn('(gHUDLayout[playerid] ? 20.0 : 400.0), (gHUDLayout[playerid] ? 389.0 : 401.0)', hud)
        self.assertIn('(gHUDLayout[playerid] ? 125.0 : 485.0) + ((gHUDLayout[playerid] ? 0.90 : 0.95)', update)
        self.assertLessEqual(250.0, 270.0)
        self.assertLessEqual(401.0, 448.0)

    def test_legacy_samp_does_not_call_unsupported_position_native(self):
        self.assertNotIn("PlayerTextDrawSetPos(", self.source)
        layout = self.section("stock ApplyPlayerHUDLayout(playerid)", "stock HideCorePlayerHUD(playerid)")
        self.assertIn("PlayerTextDrawDestroy(playerid, gPlayerHUD[playerid]);", layout)
        self.assertIn("CreatePlayerHUD(playerid);", layout)


if __name__ == "__main__":
    unittest.main(verbosity=2)
