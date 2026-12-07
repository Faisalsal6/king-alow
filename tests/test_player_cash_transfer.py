"""Regression tests for proximity player-to-player cash transfer."""
import sqlite3
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class PlayerCashTransferTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.db = sqlite3.connect(Path(self.temp.name) / "rp.db")
        self.db.executescript((ROOT / "sql" / "schema.sql").read_text(encoding="utf-8"))
        self.db.executemany(
            "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
            [
                ("sender_one", "salt", "hash", 1000),
                ("receiver_one", "salt", "hash", 200),
            ],
        )
        self.db.commit()

    def tearDown(self):
        self.db.close()
        self.temp.cleanup()

    def test_transfer_debits_and_credits_atomically(self):
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute(
            "UPDATE accounts SET cash=cash-300 WHERE name=? AND cash>=300",
            ("sender_one",),
        )
        self.db.execute(
            "UPDATE accounts SET cash=cash+300 WHERE name=? AND cash<=2000000000-300",
            ("receiver_one",),
        )
        self.db.execute(
            "INSERT INTO money_transactions(sender_name, receiver_name, amount, transaction_type) VALUES(?,?,?,?)",
            ("sender_one", "receiver_one", 300, "player_transfer"),
        )
        self.db.commit()
        self.assertEqual(self.db.execute("SELECT cash FROM accounts WHERE name='sender_one'").fetchone()[0], 700)
        self.assertEqual(self.db.execute("SELECT cash FROM accounts WHERE name='receiver_one'").fetchone()[0], 500)
        audit = self.db.execute(
            "SELECT sender_name, receiver_name, amount, transaction_type FROM money_transactions"
        ).fetchone()
        self.assertEqual(audit, ("sender_one", "receiver_one", 300, "player_transfer"))

    def test_failed_receiver_credit_rolls_back_sender_debit(self):
        self.db.execute(
            "UPDATE accounts SET cash=2000000000 WHERE name='receiver_one'"
        )
        self.db.commit()
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute(
            "UPDATE accounts SET cash=cash-300 WHERE name='sender_one' AND cash>=300"
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "UPDATE accounts SET cash=cash+300 WHERE name='receiver_one'"
            )
        self.db.rollback()
        self.assertEqual(self.db.execute("SELECT cash FROM accounts WHERE name='sender_one'").fetchone()[0], 1000)
        self.assertEqual(self.db.execute("SELECT cash FROM accounts WHERE name='receiver_one'").fetchone()[0], 2000000000)
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM money_transactions").fetchone()[0], 0)

    def test_audit_schema_accepts_known_economy_events_and_rejects_unknown_types(self):
        known_types = (
            "player_transfer", "job_payout", "vehicle_purchase",
            "vehicle_sale", "house_purchase", "bank_deposit", "bank_withdraw",
        )
        for event_type in known_types:
            with self.subTest(event_type=event_type):
                self.db.execute(
                    "INSERT INTO money_transactions(sender_name, receiver_name, amount, transaction_type) VALUES(?,?,?,?)",
                    ("sender_one", "receiver_one", 250, event_type),
                )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO money_transactions(sender_name, receiver_name, amount, transaction_type) VALUES(?,?,?,?)",
                ("sender_one", "receiver_one", 250, "unknown_event"),
            )

    def test_economy_functions_write_audit_before_commit(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        functions = (
            ("stock PerformPlayerWork", "stock IsAllowedCarModel", "job_payout"),
            ("stock BuyPlayerVehicle", "stock SpawnOwnedVehicle", "vehicle_purchase"),
            ("stock SellOwnedVehicle", "stock BuyPlayerHouse", "vehicle_sale"),
            ("stock BuyPlayerHouse", "stock ShowPlayerHouse", "house_purchase"),
        )
        for start, end, event_type in functions:
            with self.subTest(event_type=event_type):
                body = source[source.index(start):source.index(end)]
                self.assertIn('RecordMoneyTransaction(', body)
                self.assertIn(f'"{event_type}"', body)
                self.assertLess(body.index("RecordMoneyTransaction("), body.index('RunDatabaseQuery("COMMIT")'))
        helper = source[source.index("stock RecordMoneyTransaction"):source.index("stock IsValidAccountName")]
        self.assertIn("INSERT INTO money_transactions", helper)
        self.assertIn("amount > 2000000000", helper)

    def test_bank_deposit_and_withdraw_update_both_balances_and_audit_atomically(self):
        self.db.execute("INSERT INTO bank_accounts(name, balance) VALUES('sender_one', 1000)")
        self.db.commit()
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("UPDATE accounts SET cash=700 WHERE name='sender_one'")
        self.db.execute("UPDATE bank_accounts SET balance=1300 WHERE name='sender_one'")
        self.db.execute(
            "INSERT INTO money_transactions(sender_name, receiver_name, amount, transaction_type) VALUES(?,?,?,?)",
            ("sender_one", "SYSTEM", 300, "bank_deposit"),
        )
        self.db.commit()
        self.assertEqual(self.db.execute("SELECT cash FROM accounts WHERE name='sender_one'").fetchone()[0], 700)
        self.assertEqual(self.db.execute("SELECT balance FROM bank_accounts WHERE name='sender_one'").fetchone()[0], 1300)
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("UPDATE accounts SET cash=900 WHERE name='sender_one'")
        self.db.execute("UPDATE bank_accounts SET balance=1100 WHERE name='sender_one'")
        self.db.execute(
            "INSERT INTO money_transactions(sender_name, receiver_name, amount, transaction_type) VALUES(?,?,?,?)",
            ("SYSTEM", "sender_one", 200, "bank_withdraw"),
        )
        self.db.commit()
        self.assertEqual(self.db.execute("SELECT cash FROM accounts WHERE name='sender_one'").fetchone()[0], 900)
        self.assertEqual(self.db.execute("SELECT balance FROM bank_accounts WHERE name='sender_one'").fetchone()[0], 1100)
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM money_transactions").fetchone()[0], 2)

    def test_failed_bank_audit_rolls_back_both_balances(self):
        self.db.execute("INSERT INTO bank_accounts(name, balance) VALUES('sender_one', 1000)")
        self.db.execute(
            "CREATE TRIGGER reject_bank_audit BEFORE INSERT ON money_transactions "
            "WHEN NEW.transaction_type='bank_deposit' BEGIN SELECT RAISE(ABORT, 'audit unavailable'); END"
        )
        self.db.commit()
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("UPDATE accounts SET cash=700 WHERE name='sender_one'")
        self.db.execute("UPDATE bank_accounts SET balance=1300 WHERE name='sender_one'")
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO money_transactions(sender_name, receiver_name, amount, transaction_type) VALUES(?,?,?,?)",
                ("sender_one", "SYSTEM", 300, "bank_deposit"),
            )
        self.db.rollback()
        self.assertEqual(self.db.execute("SELECT cash FROM accounts WHERE name='sender_one'").fetchone()[0], 1000)
        self.assertEqual(self.db.execute("SELECT balance FROM bank_accounts WHERE name='sender_one'").fetchone()[0], 1000)
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM money_transactions").fetchone()[0], 0)

    def test_bank_commands_use_atomic_audited_transaction_helper(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        self.assertIn('ProcessPlayerBankTransaction(playerid, amount, true)', source)
        self.assertIn('ProcessPlayerBankTransaction(playerid, amount, false)', source)
        helper = source[source.index("stock ProcessPlayerBankTransaction"):source.index("stock RecordMoneyTransaction")]
        self.assertIn('RunDatabaseQuery("BEGIN IMMEDIATE")', helper)
        self.assertIn("SELECT name FROM accounts", helper)
        self.assertIn("if (verifyAccountResult == DBResult:0)", helper)
        self.assertIn("if (db_num_rows(verifyAccountResult) != 1)", helper)
        self.assertIn("INSERT OR IGNORE INTO bank_accounts", helper)
        self.assertIn("UPDATE accounts SET cash=", helper)
        self.assertIn("UPDATE bank_accounts SET balance=", helper)
        self.assertIn('"bank_deposit"', helper)
        self.assertIn('"bank_withdraw"', helper)
        self.assertIn('SendClientMessage(playerid, COLOR_GREEN, "Deposit berhasil.")', helper)
        self.assertIn('SendClientMessage(playerid, COLOR_GREEN, "Penarikan berhasil.")', helper)
        self.assertLess(helper.index("RecordMoneyTransaction("), helper.index('RunDatabaseQuery("COMMIT")'))

    def test_jobs_are_checkpoint_missions_and_payout_only_after_arrival(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        start = source[source.index("stock PerformPlayerWork"):source.index("stock CompletePlayerWork")]
        self.assertIn("SetPlayerCheckpoint(playerid", start)
        self.assertIn("gWorkMissionActive[playerid] = true", start)
        self.assertNotIn("RecordMoneyTransaction(", start)
        self.assertNotIn("SetPlayerCash(playerid", start)
        callback = source[source.index("public OnPlayerEnterCheckpoint"):source.index("public OnPlayerUpdate")]
        self.assertIn("gWorkMissionActive[playerid]", callback)
        self.assertIn("GetPlayerInterior(playerid) != 0", callback)
        self.assertIn("GetPlayerVirtualWorld(playerid) != 0", callback)
        self.assertIn("GetPlayerDistanceFromPoint", callback)
        self.assertIn("CancelPlayerWorkMission(playerid)", callback)
        self.assertIn("CompletePlayerWork(playerid)", callback)

    def test_work_mission_cleans_up_on_disconnect_and_spawn(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        disconnect = source[source.index("public OnPlayerDisconnect"):source.index("public OnDialogResponse")]
        spawn = source[source.index("public OnPlayerSpawn"):source.index("public OnPlayerUpdate")]
        cancel = source[source.index("stock CancelPlayerWorkMission"):source.index("stock PerformPlayerWork")]
        self.assertIn("CancelPlayerWorkMission(playerid)", disconnect)
        self.assertIn("CancelPlayerWorkMission(playerid)", spawn)
        self.assertIn("DisablePlayerCheckpoint(playerid)", cancel)
        self.assertIn("gWorkMissionActive[playerid] = false", cancel)

    def test_pawn_command_has_proximity_and_transaction_guards(self):
        source = (ROOT / "gamemodes" / "republik.pwn").read_text(encoding="utf-8")
        self.assertIn('/pay [playerid] [jumlah]', source)
        self.assertIn("stock ParsePayArguments", source)
        self.assertIn("stock TransferPlayerCash", source)
        self.assertIn("IsPlayerInRangeOfPoint(targetPlayer, 5.0", source)
        self.assertIn('RunDatabaseQuery("BEGIN IMMEDIATE")', source)
        self.assertIn('RunDatabaseQuery("COMMIT")', source)
        transfer = source[source.index("stock TransferPlayerCash"):source.index("stock IsValidAccountName")]
        self.assertIn("INSERT INTO money_transactions", transfer)
        self.assertLess(transfer.index("INSERT INTO money_transactions"), transfer.index('RunDatabaseQuery("COMMIT")'))


if __name__ == "__main__":
    unittest.main()
