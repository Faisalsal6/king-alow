import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "gamemodes" / "republik_v2.pwn").read_text(encoding="utf-8")
PAWN = (ROOT / "pawn.json").read_text(encoding="utf-8")


class RepublikV2FoundationTests(unittest.TestCase):
    def test_build_targets_v2_source(self):
        self.assertIn('"entry": "gamemodes/republik_v2.pwn"', PAWN)

    def test_reuses_existing_database_and_account_schema(self):
        self.assertIn('db_open("republic.db")', SOURCE)
        self.assertIn("CREATE TABLE IF NOT EXISTS accounts", SOURCE)
        self.assertIn("SHA256_PassHash", SOURCE)

    def test_preserves_existing_character_table(self):
        self.assertIn("FROM rp_characters WHERE account=", SOURCE)
        self.assertIn("INSERT INTO rp_characters", SOURCE)
        self.assertNotIn("DROP TABLE", SOURCE)
        self.assertNotIn("DELETE FROM accounts", SOURCE)

    def test_spawn_state_table_is_initialized(self):
        self.assertIn("CREATE TABLE IF NOT EXISTS rp_spawn_state", SOURCE)
        self.assertIn("INSERT OR REPLACE INTO rp_spawn_state", SOURCE)

    def test_saved_location_is_restored_with_coordinate_validation(self):
        self.assertIn('SELECT x,y,z,a,interior,world FROM rp_spawn_state', SOURCE)
        self.assertIn('db_get_field_assoc_float(result, "x")', SOURCE)
        self.assertIn('savedX >= -3000.0 && savedX <= 3000.0', SOURCE)
        self.assertIn('SetPlayerVirtualWorld(playerid, savedWorld);', SOURCE)

    def test_schema_initialization_frees_sqlite_results(self):
        self.assertIn("stock bool:ExecuteDDL", SOURCE)
        self.assertIn('if (!ExecuteDDL("CREATE TABLE IF NOT EXISTS accounts', SOURCE)

    def test_economy_uses_existing_account_balances(self):
        self.assertIn('SELECT cash,bank FROM accounts', SOURCE)
        self.assertIn('UPDATE accounts SET cash=%d,bank=%d', SOURCE)
        self.assertIn('ParsePositiveAmount', SOURCE)
        self.assertIn('!strcmp(cmdtext, "/deposit ", true, 9)', SOURCE)
        self.assertIn('!strcmp(cmdtext, "/withdraw ", true, 10)', SOURCE)
        self.assertIn('stock ParsePositiveAmount', SOURCE)
        self.assertIn('"/withdraw"', SOURCE)
        self.assertIn('Saldo bank tidak mencukupi.', SOURCE)

    def test_authentication_gates_spawn_and_commands(self):
        self.assertIn("if (!gAuthenticated[playerid] || !gHasCharacter[playerid])", SOURCE)
        self.assertIn("if (!gAuthenticated[playerid] || !gHasCharacter[playerid])", SOURCE)
        self.assertIn("DIALOG_REGISTER", SOURCE)
        self.assertIn("DIALOG_LOGIN", SOURCE)
        self.assertIn("DIALOG_SPAWN", SOURCE)

    def test_disconnect_cleans_dialog_timer_and_saves_character(self):
        self.assertIn("SaveCharacter(playerid);", SOURCE)
        self.assertIn("KillTimer(gDialogTimer[playerid]);", SOURCE)


if __name__ == "__main__":
    unittest.main()
