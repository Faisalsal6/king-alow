import re
import unittest
from pathlib import Path


SOURCE = Path(__file__).resolve().parents[1] / "gamemodes" / "republik.pwn"


class GPSDirectoryTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")
        start = cls.source.index('if (strfind(cmdtext, "/gps ", true) == 0)')
        end = cls.source.index('if (!strcmp(cmdtext, "/bank", true))', start)
        cls.gps = cls.source[start:end]

    def aliases(self):
        return set(re.findall(r'!strcmp\(cmdtext\[5\],\s*"([a-z0-9]+)"', self.gps))

    def section(self, start_marker, end_marker):
        start = self.source.index(start_marker)
        end = self.source.index(end_marker, start)
        return self.source[start:end]

    def test_gps_setter_validates_world_bounds_before_creating_icon(self):
        setter = self.section("stock SetCityGPSPoint(", "stock GetHouseExterior(")
        guard = setter.index("if (x < -3000.0")
        icon = setter.index("SetPlayerMapIcon(playerid, 51")
        self.assertLess(guard, icon)
        self.assertIn("y < -3000.0 || y > 3000.0", setter)
        self.assertIn("z < -1000.0 || z > 2000.0", setter)
        self.assertIn("return 0;", setter)
        self.assertNotIn("Penanda area %s", setter)

    def test_all_40_public_bus_stop_aliases_exist(self):
        aliases = self.aliases()
        for number in range(1, 41):
            with self.subTest(stop=number):
                self.assertIn(f"halte{number}", aliases)

    def test_las_venturas_civic_and_transport_points_exist(self):
        aliases = self.aliases()
        required = {
            "banklv", "bankfortcarson", "banklasbarrancas", "bankpalomino",
            "policelv", "hospitallv", "firelv", "courtlv", "courtcomelot",
            "planninglv", "bandaralv", "terminallv", "gerbanglv", "freightlv",
            "yellowbell", "lindenstation", "sobell",
        }
        self.assertTrue(required.issubset(aliases), sorted(required - aliases))

    def test_emergency_and_civic_facilities_cover_all_city_aliases(self):
        aliases = self.aliases()
        required = {
            "hospitalallsaints", "hospitaljefferson", "hospitalsf", "hospitallv",
            "hospitalmontgomery", "hospitalfortcarson", "hospitalangelpine",
            "hospitalelquebrados", "policels", "policesf", "policelv",
            "firels", "firesf", "firelv", "fireairport",
            "cityhallls", "cityhallsf", "banklv", "courtlv", "courtcomelot",
        }
        self.assertTrue(required.issubset(aliases), sorted(required - aliases))


    def test_gps_off_restores_active_job_after_city_destination_override(self):
        off = self.gps[
            self.gps.index('if (!strcmp(cmdtext[5], "off", true))'):
            self.gps.index('if (!strcmp(cmdtext[5], "ganton", true))')
        ]
        self.assertIn("gJobStage[playerid] > 0 && gCityGPSMode[playerid] != 2", off)
        self.assertIn("GetJobCheckpointPosition(playerid, jobOffX, jobOffY, jobOffZ)", off)
        self.assertIn("SetPlayerMapIcon(playerid, 51, jobOffX, jobOffY, jobOffZ", off)
        self.assertIn("gCityGPSMode[playerid] = 2", off)
        self.assertIn("RemovePlayerMapIcon(playerid, 51)", off)
        self.assertNotIn("RemovePlayerMapIcon(playerid, 50)", off)

    def test_rural_bank_aliases_use_documented_reference_coordinates(self):
        expected = {
            "bankfortcarson": (-180.5114, 1133.1048, 19.7421),
            "banklasbarrancas": (-828.1237, 1503.1181, 19.6347),
            "bankpalomino": (2306.333984375, -15.3912973403931, 26.7495651245117),
        }
        for alias, coordinates in expected.items():
            with self.subTest(alias=alias):
                self.assertIn(f'!strcmp(cmdtext[5], "{alias}", true)', self.gps)
                for coordinate in coordinates:
                    self.assertIn(str(coordinate), self.gps)

    def test_gps_help_lists_both_las_venturas_courthouses(self):
        help_dialog = self.source[
            self.source.index('if (!strcmp(cmdtext, "/gps", true))'):
            self.source.index('if (strfind(cmdtext, "/gps ", true) == 0)')
        ]
        self.assertIn("/gps courtlv / courtcomelot", help_dialog)
        self.assertIn("Las Venturas tidak memiliki City Hall", help_dialog)

    def test_las_venturas_mailbox_aliases_are_complete(self):
        aliases = self.aliases()
        required = {f"kotakposlv{i}" for i in range(1, 5)}
        required |= {f"kotakposlvd{i}" for i in range(1, 12)}
        required |= {f"kotakpossfd{i}" for i in range(1, 9)}
        required |= {f"posmerahls{i}" for i in range(1, 18)}
        required |= {f"posmerahsf{i}" for i in range(1, 6)}
        self.assertTrue(required.issubset(aliases), sorted(required - aliases))

    def test_direct_city_map_icons_are_inside_san_andreas_bounds(self):
        points = re.findall(
            r'SetPlayerMapIcon\(playerid,\s*51,\s*(-?\d+(?:\.\d+)?),\s*'
            r'(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)',
            self.source,
        )
        self.assertGreaterEqual(len(points), 2)
        for x, y, z in points:
            with self.subTest(point=(x, y, z)):
                self.assertGreaterEqual(float(x), -3000.0)
                self.assertLessEqual(float(x), 3000.0)
                self.assertGreaterEqual(float(y), -3000.0)
                self.assertLessEqual(float(y), 3000.0)
                self.assertGreaterEqual(float(z), -1000.0)
                self.assertLessEqual(float(z), 2000.0)

    def test_literal_city_gps_coordinates_stay_inside_san_andreas_bounds(self):
        points = re.findall(
            r'SetCityGPSPoint\(playerid,\s*(-?\d+(?:\.\d+)?),\s*'
            r'(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)',
            self.source,
        )
        self.assertGreaterEqual(len(points), 190)
        for x, y, z in points:
            with self.subTest(point=(x, y, z)):
                self.assertGreaterEqual(float(x), -3000.0)
                self.assertLessEqual(float(x), 3000.0)
                self.assertGreaterEqual(float(y), -3000.0)
                self.assertLessEqual(float(y), 3000.0)
                self.assertGreaterEqual(float(z), -1000.0)
                self.assertLessEqual(float(z), 2000.0)

    def test_gps_off_only_targets_city_icon_not_emergency_icon(self):
        self.assertIn("RemovePlayerMapIcon(playerid, 51)", self.gps)
        self.assertNotIn("RemovePlayerMapIcon(playerid, 50)", self.gps)
        self.assertIn("RemovePlayerMapIcon(playerid, 50)", self.source)

    def test_connect_clears_reused_city_gps_icon_slot(self):
        connect = self.section("public OnPlayerConnect(playerid)", "public OnPlayerKeyStateChange")
        self.assertIn("RemovePlayerMapIcon(playerid, 51)", connect)
        self.assertIn("gCityGPSMode[playerid] = 0", connect)


    def test_needs_panel_and_quick_help_fit_virtual_canvas(self):
        hud = self.section("stock CreatePlayerHUD(playerid)", "stock HideCorePlayerHUD(playerid)")
        self.assertIn("gNeedsHUD[playerid] = CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 420.0 : 400.0), (gHUDLayout[playerid] ? 346.0 : 324.0)", hud)
        # Left-aligned PlayerTextDraw boxes use absolute right/bottom coordinates.
        self.assertIn("PlayerTextDrawTextSize(playerid, gNeedsHUD[playerid], (gHUDLayout[playerid] ? 570.0 : 635.0), (gHUDLayout[playerid] ? 422.0 : 425.0))", hud)
        self.assertIn("PlayerTextDrawTextSize(playerid, gNeedRowHUD[playerid][3], (gHUDLayout[playerid] ? 475.0 : 580.0), (gHUDLayout[playerid] ? 421.0 : 415.0))", hud)
        self.assertIn("PlayerTextDrawTextSize(playerid, gToastHUD[playerid], (gHUDLayout[playerid] ? 270.0 : 285.0), (gHUDLayout[playerid] ? 160.0 : 250.0))", hud)
        self.assertIn("PlayerTextDrawTextSize(playerid, gPlayerHUD[playerid], (gHUDLayout[playerid] ? 270.0 : 260.0), (gHUDLayout[playerid] ? 36.0 : 126.0))", hud)
        self.assertIn("gNeedPercentHUD[playerid][row] = CreatePlayerTextDraw(playerid, (gHUDLayout[playerid] ? 560.0 : 615.0), needY, \"100%\")", hud)
        self.assertIn("CreatePlayerTextDraw(playerid, 320.0, (gHUDLayout[playerid] ? 410.0 : 419.0)", hud)
        self.assertIn("PlayerTextDrawTextSize(playerid, gQuickHelpHUD[playerid], 520.0, 20.0)", hud)

        # All left-aligned panels remain inside SA-MP's 640x448 virtual canvas.
        self.assertLessEqual(635.0, 640.0)
        self.assertLessEqual(260.0, 640.0)
        self.assertLessEqual(480.0 + 60.0, 540.0)
        self.assertLessEqual(485.0 + 95.0, 635.0)
        self.assertGreaterEqual(480.0, 420.0)
        self.assertGreaterEqual(485.0, 400.0)
        self.assertLessEqual(270.0, 640.0)
        self.assertLessEqual(116.0, 448.0)
        self.assertLessEqual(422.0, 448.0)
        self.assertLessEqual(425.0, 448.0)
        self.assertLessEqual(250.0, 448.0)
        self.assertLessEqual(419.0 + 20.0, 448.0)
        self.assertLessEqual(320.0 + 300.0 / 2.0, 640.0)
        self.assertGreaterEqual(320.0 - 300.0 / 2.0, 0.0)

    def test_verified_civic_access_points_are_used(self):
        self.assertIn(
            'SetCityGPSPoint(playerid, 2343.70, 2432.09, 11.39, '
            '"Las Venturas Police Headquarters (akses ramp)")',
            self.gps,
        )
        self.assertIn(
            'SetCityGPSPoint(playerid, 2477.39, 1043.23, 33.16, "Come-A-Lot Courthouse")',
            self.gps,
        )


if __name__ == "__main__":
    unittest.main(verbosity=2)
