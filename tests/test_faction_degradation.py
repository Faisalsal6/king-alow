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


    def test_runtime_seed_statements_are_single_row_and_idempotent(self):
        start = self.source.index("// Factions are optional for account login.")
        end = self.source.index("new factionMembersQuery[]", start)
        faction_seed = self.source[start:end]
        self.assertNotIn("VALUES(1,'San Andreas Police Department','law'),(", faction_seed)
        self.assertIn("VALUES(1,'San Andreas Police Department','law')", faction_seed)
        self.assertIn("VALUES(2,'San Andreas Medical Department','medical')", faction_seed)
        self.assertIn("VALUES(3,'Pemerintah Los Santos','government')", faction_seed)
        self.assertIn("VALUES(4,'Bengkel Resmi Los Santos','service')", faction_seed)
        business_start = self.source.index("new businessSeedQuery[")
        business_end = self.source.index("new businessLedgerQuery[]", business_start)
        business_seed = self.source[business_start:business_end]
        self.assertNotIn("), (", business_seed)
        stock_start = self.source.index("new stockSeedQuery[")
        stock_end = self.source.index("// Append-only audit trail", stock_start)
        stock_seed = self.source[stock_start:stock_end]
        self.assertNotIn("),(", stock_seed)
        self.assertIn("VALUES (1,1,100)", stock_seed)
        self.assertIn("VALUES (3,3,30)", stock_seed)

    def test_registration_starter_items_are_inserted_separately_inside_transaction(self):
        start = self.source.index("// Starter supplies are granted once")
        end = self.source.index("gPlayerHunger[playerid] = 100;", start)
        section = self.source[start:end]
        self.assertEqual(section.count("db_query(gDatabase, starterItemsQuery)"), 2)
        self.assertNotIn("), ('%s'", section)
        self.assertIn("RollbackDatabaseTransaction();", section)

    def test_startup_checkpoints_identify_late_initialization_failures(self):
        markers = [
            "[REPUBLIK][BOOT_STAGE] faction-subsystem-complete",
            "[REPUBLIK][BOOT_STAGE] owned-vehicles-table-ready",
            "[REPUBLIK][BOOT_STAGE] vehicle-maintenance-table-ready",
            "[REPUBLIK][BOOT_STAGE] vehicle-tax-table-ready",
            "[REPUBLIK][BOOT_STAGE] vehicle-damage-query-start",
            "[REPUBLIK][BOOT_STAGE] vehicle-damage-query-returned",
            "[REPUBLIK][BOOT_STAGE] vehicle-service-history-query-start",
            "[REPUBLIK][BOOT_STAGE] vehicle-service-history-query-returned",
            "[REPUBLIK][BOOT_STAGE] vehicle-odometer-query-start",
            "[REPUBLIK][BOOT_STAGE] vehicle-odometer-query-returned",
            "[REPUBLIK][BOOT_STAGE] vehicle-service-schedule-query-start",
            "[REPUBLIK][BOOT_STAGE] vehicle-service-schedule-query-returned",
            "[REPUBLIK][BOOT_STAGE] vehicle-state-query-start",
            "[REPUBLIK][BOOT_STAGE] vehicle-state-query-returned",
            "[REPUBLIK][BOOT_STAGE] vehicle-damage-table-ready",
            "[REPUBLIK][BOOT_STAGE] vehicle-service-history-table-ready",
            "[REPUBLIK][BOOT_STAGE] vehicle-odometer-table-ready",
            "[REPUBLIK][BOOT_STAGE] vehicle-service-schedule-table-ready",
            "[REPUBLIK][BOOT_STAGE] vehicle-state-table-ready",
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
