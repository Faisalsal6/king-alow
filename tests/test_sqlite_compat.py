import re
import unittest
from pathlib import Path


SOURCE = Path(__file__).resolve().parents[1] / "gamemodes" / "republik.pwn"


class SQLiteCompatibilityTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")

    def test_seed_inserts_use_single_row_values_for_legacy_samp_sqlite(self):
        sql_lines = [
            line for line in self.source.splitlines()
            if "ExecuteDatabaseStatement(" in line and "INSERT OR IGNORE" in line
        ]
        for line in sql_lines:
            values = re.search(r"\bVALUES\s*(.+?)\s*\"\)", line, re.IGNORECASE)
            if values:
                self.assertNotRegex(
                    values.group(1),
                    r"\)\s*,\s*\(",
                    msg=f"Multi-row VALUES is not supported by the legacy SA-MP SQLite runtime: {line.strip()}",
                )

    def test_all_initial_seed_rows_are_inserted_individually(self):
        required = [
            "INSERT OR IGNORE INTO rp_shop_stock (item_id,quantity) VALUES (1,1000)",
            "INSERT OR IGNORE INTO rp_shop_stock (item_id,quantity) VALUES (2,1000)",
            "INSERT OR IGNORE INTO rp_shop_stock (item_id,quantity) VALUES (3,1000)",
            "INSERT OR IGNORE INTO rp_business_locations (business_id) VALUES (1)",
            "INSERT OR IGNORE INTO rp_business_locations (business_id) VALUES (2)",
            "INSERT OR IGNORE INTO rp_business_wallet (business_id,balance) VALUES (1,0)",
            "INSERT OR IGNORE INTO rp_business_wallet (business_id,balance) VALUES (2,0)",
        ]
        for statement in required:
            self.assertIn(statement, self.source)
        for business_id in (1, 2):
            for item_id in (1, 2, 3):
                self.assertIn(
                    f"INSERT OR IGNORE INTO rp_business_stock (business_id,item_id,quantity) VALUES ({business_id},{item_id},0)",
                    self.source,
                )


if __name__ == "__main__":
    unittest.main()
