#!/usr/bin/env python3
"""Regression checks: an incompatible optional faction schema must not block login."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "gamemodes" / "republik.pwn"


class FactionStartupDegradationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")
        start = cls.source.index("// Factions are optional for account login.")
        end = cls.source.index("new vehiclesTableQuery[]", start)
        cls.init_block = cls.source[start:end]
        load_start = cls.source.index("stock LoadPlayerFaction(playerid)")
        load_end = cls.source.index("stock ShowFactionList(playerid)", load_start)
        cls.load_function = cls.source[load_start:load_end]
        show_start = cls.source.index("stock ShowFactionList(playerid)")
        show_player_start = cls.source.index("stock ShowPlayerFaction(playerid)", show_start)
        set_start = cls.source.index("stock SetPlayerFaction(adminid, targetid, factionId, factionRank)")
        cls.show_list = cls.source[show_start:show_player_start]
        cls.show_player = cls.source[show_player_start:set_start]
        cls.set_faction = cls.source[set_start:cls.source.index("stock ", set_start + 10)]

    def test_seed_failure_disables_only_faction_feature(self):
        self.assertIn("gFactionsAvailable = false;", self.init_block)
        self.assertIn("LogFactionTableSchema();", self.init_block)
        self.assertNotIn("db_close(gDatabase);", self.init_block)
        self.assertNotIn("return 0;", self.init_block)

    def test_login_skips_optional_faction_query_when_schema_is_unavailable(self):
        self.assertIn("if (!gFactionsAvailable) return 1;", self.load_function)
        self.assertIn("gPlayerFaction[playerid] = 0;", self.load_function)
        self.assertIn("gPlayerFactionRank[playerid] = 0;", self.load_function)

    def test_player_faction_commands_are_guarded(self):
        self.assertIn("if (!gFactionsAvailable)", self.show_list)
        self.assertIn("if (!gFactionsAvailable)", self.show_player)
        self.assertIn("if (!gFactionsAvailable)", self.set_faction)

    def test_schema_diagnostic_logs_only_column_metadata(self):
        start = self.source.index("stock LogFactionTableSchema()")
        end = self.source.index("stock EnsurePasswordSchemeColumn()", start)
        helper = self.source[start:end]
        self.assertIn("PRAGMA table_info(factions)", helper)
        self.assertIn('db_get_field_assoc(columnsResult, "name"', helper)
        self.assertIn("[REPUBLIK][DB_SCHEMA] factions.%s", helper)
        self.assertIn("sqlite_master", helper)
        self.assertIn("SELECT sqlite_version()", helper)
        self.assertIn("EXPLAIN INSERT OR IGNORE INTO factions", helper)
        self.assertIn("PRAGMA index_list(factions)", helper)
        self.assertIn("type='trigger'", helper)
        self.assertIn("SELECT faction_id, faction_name, faction_type FROM factions", helper)

    def test_startup_checkpoints_identify_late_initialization_failures(self):
        markers = [
            "[REPUBLIK][BOOT_STAGE] faction-subsystem-complete",
            "[REPUBLIK][BOOT_STAGE] owned-vehicles-table-ready",
            "[REPUBLIK][BOOT_STAGE] vehicle-runtime-tables-ready",
            "[REPUBLIK][BOOT_STAGE] house-table-ready",
            "[REPUBLIK][BOOT_STAGE] businesses-table-ready",
            "[REPUBLIK][BOOT_STAGE] business-seed-ready",
            "[REPUBLIK][BOOT_STAGE] business-stock-ready",
            "[REPUBLIK][BOOT_STAGE] money-ledger-ready",
            "[REPUBLIK][BOOT_STAGE] moderation-tables-ready",
            "[REPUBLIK][BOOT_STAGE] reports-tables-ready",
            "[REPUBLIK][BOOT_STAGE] runtime-tables-ready",
            "[REPUBLIK][BOOT_STAGE] schema-version-checked",
            "[REPUBLIK][BOOT_STAGE] sqlite-integrity-ok",
            "[REPUBLIK][BOOT_STAGE] sqlite-initialization-complete",
        ]
        positions = [self.source.index(marker) for marker in markers]
        self.assertEqual(positions, sorted(positions))
        self.assertIn("[REPUBLIK] Gamemode bersih berhasil dimuat.", self.source)


if __name__ == "__main__":
    unittest.main(verbosity=2)
