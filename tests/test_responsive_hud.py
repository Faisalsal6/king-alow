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

    def test_android_identity_panel_is_compact_and_clear_of_radar_corner(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn('CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 100.0 : 15.0), 18.0', hud)
        self.assertIn('PlayerTextDrawTextSize(playerid, gPlayerHUD[playerid], (gHUDLayout[playerid] ? 285.0 : 260.0)', hud)
        self.assertIn('PlayerTextDrawTextSize(playerid, gIdentityHUD[playerid], (gHUDLayout[playerid] ? 285.0 : 260.0)', hud)
        self.assertIn('(gHUDLayout[playerid] ? 57.0 : 66.0)', hud)
        self.assertIn('(gHUDLayout[playerid] ? 81.0 : 108.0)', hud)

    def test_android_vital_panel_is_right_side_above_action_zone(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn('gNeedsHUD[playerid] = CreatePlayerTextDraw(playerid, 400.0, (gHUDLayout[playerid] ? 264.0 : 324.0)', hud)
        self.assertIn('new Float:needY = gHUDLayout[playerid] ? (284.0 + (row * 14.0)) : (341.0 + (row * 20.0));', hud)
        self.assertIn('gNeedBarBGHUD[playerid][row] = CreatePlayerTextDraw(playerid, 485.0, needY + 6.0, " ")', hud)
        self.assertIn('gNeedPercentHUD[playerid][row] = CreatePlayerTextDraw(playerid, 625.0, needY, "100%")', hud)
        self.assertIn('gNeedRowHUD[playerid][0] = CreatePlayerTextDraw(playerid, 400.0, (gHUDLayout[playerid] ? 284.0 : 341.0)', hud)

    def test_pc_vital_panel_remains_lower_right_and_clear_of_radar(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn('gNeedsHUD[playerid] = CreatePlayerTextDraw(playerid, 400.0, (gHUDLayout[playerid] ? 264.0 : 324.0)', hud)
        self.assertIn('PlayerTextDrawTextSize(playerid, gNeedsHUD[playerid], 635.0, (gHUDLayout[playerid] ? 339.0 : 425.0));', hud)
        self.assertIn('gNeedRowHUD[playerid][3] = CreatePlayerTextDraw(playerid, 400.0, (gHUDLayout[playerid] ? 326.0 : 401.0)', hud)

    def test_vital_bars_fill_from_left_and_stay_inside_panel(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn('CreatePlayerTextDraw(playerid, 485.0, needY + 6.0, " ")', hud)
        self.assertIn('PlayerTextDrawTextSize(playerid, gNeedBarBGHUD[playerid][row], 580.0, needY + 11.0);', hud)
        self.assertIn('new Float:barRight = 485.0 + ((gHUDLayout[playerid] ? 0.90 : 0.95) * float(needValue[row]));', update)
        self.assertIn('if (barRight < 487.0) barRight = 487.0;', update)
        self.assertIn('(gHUDLayout[playerid] ? (295.0 + (row * 14.0)) : (355.0 + (row * 20.0)))', update)

    def test_live_server_info_shows_online_count_and_player_ping(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        layout = self.section("stock ApplyPlayerHUDLayout(playerid)", "stock HideCorePlayerHUD(playerid)")
        self.assertIn("gConnectedPlayerCount, MAX_PLAYERS, GetPlayerPing(playerid)", update)
        self.assertIn("PlayerTextDrawSetString(playerid, gServerInfoHUD[playerid], serverInfoText);", update)
        self.assertIn("PlayerTextDrawDestroy(playerid, gServerInfoHUD[playerid]);", layout)
        self.assertIn("PlayerTextDrawShow(playerid, gServerInfoHUD[playerid]);", update)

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

    def test_toast_is_separated_from_identity_and_vital_columns(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        self.assertIn('CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 100.0 : 15.0), (gHUDLayout[playerid] ? 135.0 : 150.0)', hud)
        self.assertIn("PlayerTextDrawTextSize(playerid, gToastHUD[playerid], (gHUDLayout[playerid] ? 370.0 : 285.0)", hud)
        self.assertIn("gNeedsHUD[playerid] = CreatePlayerTextDraw(playerid, 400.0", hud)

    def test_android_vital_panel_reserves_bottom_right_touch_controls(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock ApplyPlayerHUDLayout(playerid)")
        update = self.section("stock UpdatePlayerHUD(playerid)", "stock SyncMoney(playerid)")
        self.assertIn("gNeedPercentHUD[playerid][row] = CreatePlayerTextDraw(playerid, 625.0, needY", hud)
        self.assertIn("gNeedRowHUD[playerid][0] = CreatePlayerTextDraw(playerid, 400.0", hud)
        self.assertIn("if (!gHUDLayout[playerid]) PlayerTextDrawShow(playerid, gQuickHelpHUD[playerid]);", update)
        self.assertNotIn("PlayerTextDrawSetPos(", self.source)

    def test_player_textdraw_recreation_does_not_call_unsupported_position_native(self):
        layout = self.section("stock ApplyPlayerHUDLayout(playerid)", "stock HideCorePlayerHUD(playerid)")
        self.assertIn("PlayerTextDrawDestroy(playerid, gPlayerHUD[playerid]);", layout)
        self.assertIn("CreatePlayerHUD(playerid);", layout)
        self.assertNotIn("PlayerTextDrawSetPos(", self.source)


if __name__ == "__main__":
    unittest.main(verbosity=2)
