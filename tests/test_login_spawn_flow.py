import unittest
from pathlib import Path


SOURCE = Path(__file__).resolve().parents[1] / "gamemodes" / "republik.pwn"


class LoginSpawnRecoveryTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")

    def section(self, start_marker, end_marker):
        start = self.source.index(start_marker)
        end = self.source.index(end_marker, start)
        return self.source[start:end]

    def test_spawn_paths_are_queued_not_spawned_inside_dialog_handler(self):
        airport = self.section("stock SpawnAtAirport(playerid)", "stock ShowSpawnSelection(playerid)")
        last = self.section("stock SpawnAtLastLocation(playerid)", "stock ShowSpawnSelection(playerid)")
        citizen = self.section("stock SpawnCitizen(playerid)", "stock CompleteJailSentence(playerid, officerid)")
        self.assertIn("BeginCharacterSpawn", airport)
        self.assertIn("BeginCharacterSpawn", last)
        self.assertIn("BeginCharacterSpawn", citizen)
        self.assertNotIn("SpawnPlayer(playerid)", airport)
        self.assertNotIn("SpawnPlayer(playerid)", last)
        self.assertNotIn("SpawnPlayer(playerid)", citizen)

    def test_spawn_queue_exits_spectator_and_arms_timer(self):
        begin = self.section("stock BeginCharacterSpawn(", "public DelayedCharacterSpawn(playerid)")
        self.assertIn("gSpawnPending[playerid] = true", begin)
        self.assertIn("TogglePlayerSpectating(playerid, false)", begin)
        self.assertIn("ArmCharacterSpawnTimer(playerid, 900)", begin)
        self.assertIn("gSpawnAttempts[playerid] = 0", begin)

    def test_delayed_spawn_uses_retry_limit_and_restores_location(self):
        spawn = self.section("public DelayedCharacterSpawn(playerid)", "stock SpawnAtAirport(playerid)")
        self.assertIn("gSpawnAttempts[playerid] >= 5", spawn)
        self.assertIn("SetSpawnInfo(playerid", spawn)
        self.assertIn("SpawnPlayer(playerid)", spawn)
        self.assertIn("ArmCharacterSpawnTimer(playerid, 1500)", spawn)
        self.assertIn("SetPlayerInterior(playerid, gPendingSpawnInterior[playerid])", spawn)
        self.assertIn("SetPlayerVirtualWorld(playerid, gPendingSpawnWorld[playerid])", spawn)
        self.assertIn("SetPlayerPos(playerid, gPendingSpawnX[playerid]", spawn)

    def test_spawn_callback_confirms_the_pending_spawn(self):
        spawn = self.section("public OnPlayerSpawn(playerid)", "public OnDialogResponse")
        self.assertIn("gSpawnConfirmed[playerid] = true", spawn)
        self.assertIn("gSpawnPending[playerid] = false", spawn)

    def test_spawn_logs_capture_callback_and_player_states(self):
        spawn = self.section("public DelayedCharacterSpawn(playerid)", "stock SpawnAtAirport(playerid)")
        callback = self.section("public OnPlayerSpawn(playerid)", "public OnDialogResponse")
        self.assertIn("state_before=%d state_after=%d", spawn)
        self.assertIn("[RP-SPAWN][CALLBACK]", callback)

    def test_global_login_watchdog_retries_for_connected_unauthenticated_players(self):
        init = self.section("public OnGameModeInit()", "public OnGameModeExit()")
        exit_section = self.section("public OnGameModeExit()", "public OnPlayerConnect(playerid)")
        watchdog = self.section("public AccountDialogWatchdog()", "stock SpawnCitizen(playerid)")
        self.assertIn('SetTimer("AccountDialogWatchdog", 2000, true)', init)
        self.assertIn("gAccountDialogWatchdogTimer", exit_section)
        self.assertIn("!IsPlayerConnected(playerid) || gLoggedIn[playerid] || gAccountDialogShown[playerid]", watchdog)
        self.assertIn("ShowAccountDialog(playerid)", watchdog)
        self.assertIn("[RP-LOGIN-WATCHDOG]", watchdog)

    def test_timer_state_is_reset_on_connect_and_disconnect(self):
        connect = self.section("public OnPlayerConnect(playerid)", "public OnPlayerKeyStateChange")
        disconnect = self.section("public OnPlayerDisconnect(playerid, reason)", "public OnPlayerSpawn(playerid)")
        self.assertIn("gSpawnTimer[playerid] = 0", connect)
        self.assertIn("gSpawnPending[playerid] = false", connect)
        self.assertIn("if (gSpawnTimer[playerid]) KillTimer(gSpawnTimer[playerid])", disconnect)
        self.assertIn("gSpawnPending[playerid] = false", disconnect)


    def test_auth_dialog_cancel_paths_clear_secrets_and_require_reauthentication(self):
        dialogs = self.section("public OnDialogResponse(playerid", "stock SendNearbyRPMessage")
        self.assertIn("if (!response)", dialogs)
        self.assertIn("if (dialogid == DIALOG_REGISTER_CONFIRM)", dialogs)
        self.assertIn("gPendingPassword[playerid][0] = '\\0';", dialogs)
        self.assertIn("ShowPlayerDialog(playerid, DIALOG_REGISTER", dialogs)
        self.assertIn("dialogid == DIALOG_REGISTER || dialogid == DIALOG_LOGIN) Kick(playerid)", dialogs)

    def test_login_attempts_are_persisted_and_locked_across_reconnects(self):
        login = self.section("if (dialogid == DIALOG_LOGIN)", "stock SendNearbyRPMessage")
        self.assertIn("GetLoginSecurityState(name, persistentAttempts)", login)
        self.assertIn("if (lockState == 1)", login)
        self.assertIn("RecordLoginFailure(name, gLoginAttempts[playerid])", login)
        self.assertIn("if (gLoginAttempts[playerid] >= 5)", login)
        self.assertIn("Kick(playerid);", login)
        self.assertIn("ClearLoginFailures(name)", login)

    def test_login_security_table_is_created_during_database_startup(self):
        self.assertIn("CREATE TABLE IF NOT EXISTS rp_login_security", self.source)
        self.assertIn("lockout_until TEXT NOT NULL DEFAULT ''", self.source)
        self.assertIn("datetime('now','localtime','+15 minutes')", self.source)

    def test_new_connection_resets_authentication_state(self):
        connect = self.section("public OnPlayerConnect(playerid)", "public OnPlayerKeyStateChange")
        self.assertIn("gLoginAttempts[playerid] = 0;", connect)
        self.assertIn("gPendingPassword[playerid][0] = '\\0';", connect)
        self.assertIn("gAccountDialogShown[playerid] = false;", connect)


if __name__ == "__main__":
    unittest.main(verbosity=2)
