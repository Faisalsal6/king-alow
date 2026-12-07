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

    def test_on_foot_use_requires_nearby_vehicle_and_same_virtual_world(self):
        start = self.source.index("stock SetOwnedVehicleLock")
        end = self.source.index("stock SpawnOwnedVehicle", start)
        function = self.source[start:end]
        self.assertIn("GetPlayerVirtualWorld(playerid) != GetVehicleVirtualWorld(vehicleid)", function)
        self.assertIn("IsPlayerInRangeOfPoint(playerid, 5.0, x, y, z)", function)

    def test_engine_command_is_registered_and_documented(self):
        self.assertIn('strcmp(cmdtext, "/engine", true)', self.source)
        self.assertIn('/engine - hidupkan/matikan mesin kendaraan pribadi', self.source)

    def test_engine_toggle_requires_authenticated_owner_driving_own_vehicle(self):
        start = self.source.index("stock ToggleOwnedVehicleEngine")
        end = self.source.index("stock SpawnOwnedVehicle", start)
        function = self.source[start:end]
        self.assertIn("gAuthenticated[playerid]", function)
        self.assertIn("gOwnedVehicle[playerid] == INVALID_VEHICLE_ID", function)
        self.assertIn("GetPlayerState(playerid) != PLAYER_STATE_DRIVER", function)
        self.assertIn("GetPlayerVehicleID(playerid) != gOwnedVehicle[playerid]", function)
        self.assertIn("GetVehicleParamsEx", function)
        self.assertIn("SetVehicleParamsEx", function)

    def test_new_connections_inherit_existing_vehicle_locks(self):
        connect_start = self.source.index("public OnPlayerConnect")
        connect_end = self.source.index("public OnPlayerDisconnect", connect_start)
        connect = self.source[connect_start:connect_end]
        self.assertIn("gOwnedVehicleLocked[playerid] = false;", connect)
        self.assertIn("if (gOwnedVehicleLocked[ownerid]", connect)
        self.assertIn("gOwnedVehicle[ownerid] != INVALID_VEHICLE_ID", connect)
        self.assertIn("SetVehicleParamsForPlayer(gOwnedVehicle[ownerid], playerid, 0, 1);", connect)

    def test_lock_state_is_cleared_when_vehicle_owner_disconnects_or_sells(self):
        disconnect_start = self.source.index("public OnPlayerDisconnect")
        disconnect_end = self.source.index("public OnDialogResponse", disconnect_start)
        self.assertIn("gOwnedVehicleLocked[playerid] = false;", self.source[disconnect_start:disconnect_end])
        sell_start = self.source.index("stock SellOwnedVehicle")
        sell_end = self.source.index("stock BuyPlayerHouse", sell_start)
        self.assertIn("gOwnedVehicleLocked[playerid] = false;", self.source[sell_start:sell_end])

    def test_door_state_is_applied_to_every_connected_player(self):
        start = self.source.index("stock SetOwnedVehicleLock")
        end = self.source.index("stock SpawnOwnedVehicle", start)
        function = self.source[start:end]
        self.assertIn("for (new targetid = 0; targetid < MAX_PLAYERS; targetid++)", function)
        self.assertIn("if (!IsPlayerConnected(targetid)) continue;", function)
        self.assertIn("SetVehicleParamsForPlayer(vehicleid, targetid, 0, locked ? 1 : 0);", function)


if __name__ == "__main__":
    unittest.main()
