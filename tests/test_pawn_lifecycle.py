#!/usr/bin/env python3
"""Static Pawn lifecycle regression checks.

These assertions catch accidental removal/reordering of important session
guards. They complement (but do not replace) a live SA-MP runtime test.
"""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "gamemodes" / "republik.pwn"


class PawnLifecycleRegressionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")

    def section(self, start, end):
        return self.source[self.source.index(start):self.source.index(end)]

    def test_connect_resets_slot_state_before_database_or_dialog_work(self):
        connect = self.section("public OnPlayerConnect", "public OnPlayerDisconnect")
        required = (
            "gAuthenticated[playerid] = false;",
            "gLoginAttempts[playerid] = 0;",
            "gPlayerSprinting[playerid] = false;",
            "gHUDVisible[playerid] = false;",
            "gHungerTicks[playerid] = 0;",
            "gThirstTicks[playerid] = 0;",
        )
        for statement in required:
            with self.subTest(statement=statement):
                self.assertIn(statement, connect)
        self.assertLess(connect.index("gAuthenticated[playerid] = false;"),
                        connect.index("ShowPasswordDialog") if "ShowPasswordDialog" in connect else len(connect))

    def test_disconnect_saves_before_destroying_hud_and_revoking_auth(self):
        disconnect = self.section("public OnPlayerDisconnect", "public OnDialogResponse")
        auth_guard = disconnect.index("if (gAuthenticated[playerid])")
        save = disconnect.index("SavePlayerAccount(playerid);")
        vehicle_state_save = disconnect.index("SaveOwnedVehicleState(playerid, false);")
        destroy_vehicle = disconnect.index("DestroyVehicle(gOwnedVehicle[playerid]);")
        destroy = disconnect.index("DestroyPlayerHUD(playerid);")
        revoke = disconnect.index("gAuthenticated[playerid] = false;")
        self.assertLess(auth_guard, save)
        self.assertLess(save, vehicle_state_save)
        self.assertLess(vehicle_state_save, destroy_vehicle)
        self.assertLess(destroy_vehicle, destroy)
        self.assertLess(destroy, revoke)

    def test_spawn_is_auth_gated_before_money_or_hud_mutation(self):
        spawn = self.section("public OnPlayerSpawn", "public OnPlayerUpdate")
        gate = spawn.index("if (!gAuthenticated[playerid])")
        spectate = spawn.index("TogglePlayerSpectating(playerid, true);", gate)
        abort = spawn.index("return 1;", spectate)
        reset_money = spawn.index("ResetPlayerMoney(playerid);")
        create_hud = spawn.index("CreatePlayerHUD(playerid);")
        self.assertLess(gate, spectate)
        self.assertLess(spectate, abort)
        self.assertLess(abort, reset_money)
        self.assertLess(reset_money, create_hud)

    def test_hud_creation_checks_idempotence_and_disconnect_destroys_all_textdraws(self):
        create = self.section("stock CreatePlayerHUD", "stock RefreshPlayerHUD")
        destroy = self.section("stock DestroyPlayerHUD", "public AutoSaveAccounts")
        self.assertIn("if (gHUDVisible[playerid]) return 1;", create)
        self.assertIn("PlayerTextDrawDestroy(playerid, gHUDMoney[playerid]);", destroy)
        for array_name in ("gHUDLabel", "gHUDBack", "gHUDFill"):
            self.assertIn(f"PlayerTextDrawDestroy(playerid, {array_name}[playerid][i]);", destroy)

    def test_database_helpers_never_receive_player_controlled_sql_fragments(self):
        validator = self.source[self.source.index("stock IsValidAccountName"):]
        connect = self.section("public OnPlayerConnect", "public OnPlayerDisconnect")
        self.assertIn("if (!IsValidAccountName(gAccountName[playerid]))", connect)
        self.assertLess(connect.index("if (!IsValidAccountName(gAccountName[playerid]))"),
                        connect.index('format(query, sizeof(query), "SELECT salt, passhash, cash'))
        self.assertIn("name[i] == '_'", validator)
        self.assertIn("return 0;", validator)

    def test_account_save_commits_only_after_all_three_data_groups(self):
        save = self.section("stock SavePlayerAccount", "stock DBResult:RunDatabaseQuery")
        cash_update = save.index("UPDATE accounts SET cash=%d")
        bank_update = save.index("UPDATE bank_accounts SET balance=%d")
        needs_update = save.index("UPDATE player_needs SET hunger=%d")
        commit = save.index('RunDatabaseQuery("COMMIT")')
        self.assertLess(cash_update, bank_update)
        self.assertLess(bank_update, needs_update)
        self.assertLess(needs_update, commit)
        self.assertGreaterEqual(save.count("RollbackDatabaseTransaction();"), 5)


if __name__ == "__main__":
    unittest.main(verbosity=2)
