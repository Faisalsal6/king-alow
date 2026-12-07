import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "gamemodes" / "republik.pwn"


class PersonalVehicleLockTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")

    def test_commands_are_registered_and_documented(self):
        self.assertIn('strcmp(cmdtext, "/lockvehicle", true)', self.source)
        self.assertIn('strcmp(cmdtext, "/unlockvehicle", true)', self.source)
        self.assertIn('/lockvehicle | /unlockvehicle', self.source)

    def test_lock_is_bound_to_authenticated_owners_vehicle(self):
        start = self.source.index("stock SetOwnedVehicleLock")
        end = self.source.index("stock SpawnOwnedVehicle", start)
        function = self.source[start:end]
        self.assertIn("gAuthenticated[playerid]", function)
        self.assertIn("gOwnedVehicle[playerid] == INVALID_VEHICLE_ID", function)
        self.assertIn("IsValidVehicle(gOwnedVehicle[playerid])", function)

    def test_on_foot_use_requires_nearby_vehicle_and_same_virtual_world(self):
        start = self.source.index("stock SetOwnedVehicleLock")
        end = self.source.index("stock SpawnOwnedVehicle", start)
        function = self.source[start:end]
        self.assertIn("GetPlayerVirtualWorld(playerid) != GetVehicleVirtualWorld(vehicleid)", function)
        self.assertIn("IsPlayerInRangeOfPoint(playerid, 5.0, x, y, z)", function)

    def test_door_state_is_applied_to_every_connected_player(self):
        start = self.source.index("stock SetOwnedVehicleLock")
        end = self.source.index("stock SpawnOwnedVehicle", start)
        function = self.source[start:end]
        self.assertIn("for (new targetid = 0; targetid < MAX_PLAYERS; targetid++)", function)
        self.assertIn("if (!IsPlayerConnected(targetid)) continue;", function)
        self.assertIn("SetVehicleParamsForPlayer(vehicleid, targetid, 0, locked ? 1 : 0);", function)


if __name__ == "__main__":
    unittest.main()
