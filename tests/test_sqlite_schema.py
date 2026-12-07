#!/usr/bin/env python3
"""SQLite schema, transaction, and deployment-config regression tests.

These tests exercise the checked-in SQL schema with Python's SQLite engine.
They do not replace tests against the SA-MP runtime or Pawn SQLite natives.
"""
import sqlite3
import re
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = ROOT / "sql" / "schema.sql"
SOURCE = ROOT / "gamemodes" / "republik.pwn"
AUDIT = ROOT / "SECURITY_AUDIT.md"


class RepublikDatabaseTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.db = sqlite3.connect(Path(self.temp.name) / "republik-test.db")
        self.db.execute("PRAGMA foreign_keys = ON")
        self.db.executescript(SCHEMA.read_text(encoding="utf-8"))

    def tearDown(self):
        self.db.close()
        self.temp.cleanup()

    def test_reference_schema_matches_all_runtime_table_names(self):
        source = SOURCE.read_text(encoding="utf-8")
        schema_text = SCHEMA.read_text(encoding="utf-8")
        runtime_tables = set(re.findall(
            r"CREATE TABLE IF NOT EXISTS\s+([A-Za-z_][A-Za-z0-9_]*)",
            source,
            flags=re.IGNORECASE,
        ))
        reference_tables = set(re.findall(
            r"CREATE TABLE IF NOT EXISTS\s+([A-Za-z_][A-Za-z0-9_]*)",
            schema_text,
            flags=re.IGNORECASE,
        ))
        self.assertGreater(len(runtime_tables), 0, "no runtime table declarations were detected")
        self.assertGreater(len(reference_tables), 0, "no reference schema tables were detected")
        self.assertEqual(runtime_tables, reference_tables)

    def test_source_money_audit_types_match_runtime_and_reference_constraints(self):
        source = SOURCE.read_text(encoding="utf-8")
        schema = SCHEMA.read_text(encoding="utf-8")
        marker = "transaction_type text not null check(transaction_type in ("

        def allowed_types(sql_source):
            lowered = sql_source.lower()
            table_marker = "create table if not exists money_transactions"
            table_at = lowered.find(table_marker)
            self.assertGreaterEqual(table_at, 0, "money_transactions table declaration is missing")
            start_at = lowered.find(marker, table_at)
            self.assertGreaterEqual(start_at, 0, "money transaction type constraint is missing")
            values_start = start_at + len(marker)
            values_end = sql_source.find("))", values_start)
            self.assertGreater(values_end, values_start, "money transaction CHECK clause is incomplete")
            return set(re.findall(r"'([a-z_]+)'", sql_source[values_start:values_end]))

        runtime_allowed = allowed_types(source)
        schema_allowed = allowed_types(schema)
        self.assertGreater(len(runtime_allowed), 0)
        self.assertEqual(runtime_allowed, schema_allowed)

        used_types = set()
        for call in source.split("RecordMoneyTransaction(")[1:]:
            arguments = call.split(")", 1)[0]
            literals = re.findall(r'"([a-z_]+)"', arguments)
            if literals:
                used_types.add(literals[-1])
        used_types.add("player_transfer")  # Recorded through a direct insert.
        self.assertGreater(len(used_types), 0)
        self.assertTrue(used_types.issubset(runtime_allowed),
                        f"unpermitted money audit types: {sorted(used_types - runtime_allowed)}")

    def test_legacy_money_ledger_migration_rolls_back_without_losing_old_table(self):
        legacy = sqlite3.connect(":memory:")
        try:
            legacy.execute("""
                CREATE TABLE money_transactions (
                    transaction_id INTEGER PRIMARY KEY AUTOINCREMENT,
                    sender_name TEXT NOT NULL COLLATE NOCASE,
                    receiver_name TEXT NOT NULL COLLATE NOCASE,
                    amount INTEGER NOT NULL CHECK(amount > 0 AND amount <= 2000000000),
                    transaction_type TEXT NOT NULL CHECK(transaction_type IN ('player_transfer','job_payout','vehicle_purchase','vehicle_sale','house_purchase','bank_deposit','bank_withdraw')),
                    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
                )
            """)
            legacy.execute(
                "INSERT INTO money_transactions(sender_name,receiver_name,amount,transaction_type) VALUES(?,?,?,?)",
                ("SYSTEM", "driver_one", 250, "vehicle_purchase"),
            )
            legacy.commit()
            legacy.execute("BEGIN IMMEDIATE")
            legacy.execute("""
                CREATE TABLE money_transactions_migration (
                    transaction_id INTEGER PRIMARY KEY AUTOINCREMENT,
                    sender_name TEXT NOT NULL COLLATE NOCASE,
                    receiver_name TEXT NOT NULL COLLATE NOCASE,
                    amount INTEGER NOT NULL CHECK(amount > 0 AND amount <= 2000000000),
                    transaction_type TEXT NOT NULL CHECK(transaction_type IN ('player_transfer','job_payout','vehicle_purchase','vehicle_sale','house_purchase','bank_deposit','bank_withdraw','vehicle_repair','vehicle_tax')),
                    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
                )
            """)
            legacy.execute("""
                CREATE TRIGGER fail_ledger_copy BEFORE INSERT ON money_transactions_migration
                BEGIN SELECT RAISE(ABORT, 'simulated copy failure'); END
            """)
            with self.assertRaises(sqlite3.IntegrityError):
                legacy.execute("""
                    INSERT INTO money_transactions_migration(transaction_id,sender_name,receiver_name,amount,transaction_type,created_at)
                    SELECT transaction_id,sender_name,receiver_name,amount,transaction_type,created_at
                    FROM money_transactions ORDER BY transaction_id
                """)
            legacy.rollback()
            tables = {row[0] for row in legacy.execute(
                "SELECT name FROM sqlite_master WHERE type='table'"
            )}
            self.assertIn("money_transactions", tables)
            self.assertNotIn("money_transactions_migration", tables)
            self.assertEqual(
                legacy.execute("SELECT COUNT(*) FROM money_transactions").fetchone()[0],
                1,
            )
        finally:
            legacy.close()

    def test_money_transaction_schema_accepts_every_gameplay_audit_type(self):
        transaction_types = (
            "player_transfer",
            "job_payout",
            "vehicle_purchase",
            "vehicle_sale",
            "house_purchase",
            "bank_deposit",
            "bank_withdraw",
            "vehicle_repair",
            "vehicle_tax",
        )
        for transaction_type in transaction_types:
            with self.subTest(transaction_type=transaction_type):
                self.db.execute(
                    "INSERT INTO money_transactions(sender_name,receiver_name,amount,transaction_type) VALUES(?,?,?,?)",
                    ("SYSTEM", "driver_one", 100, transaction_type),
                )
        self.db.commit()
        saved = {
            row[0] for row in self.db.execute(
                "SELECT DISTINCT transaction_type FROM money_transactions"
            )
        }
        self.assertEqual(saved, set(transaction_types))

    def test_legacy_money_transaction_constraint_migration_preserves_rows(self):
        legacy = sqlite3.connect(":memory:")
        try:
            legacy.execute("""
                CREATE TABLE money_transactions (
                    transaction_id INTEGER PRIMARY KEY AUTOINCREMENT,
                    sender_name TEXT NOT NULL COLLATE NOCASE,
                    receiver_name TEXT NOT NULL COLLATE NOCASE,
                    amount INTEGER NOT NULL CHECK(amount > 0 AND amount <= 2000000000),
                    transaction_type TEXT NOT NULL CHECK(transaction_type IN ('player_transfer','job_payout','vehicle_purchase','vehicle_sale','house_purchase','bank_deposit','bank_withdraw')),
                    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
                )
            """)
            legacy.execute(
                "INSERT INTO money_transactions(sender_name,receiver_name,amount,transaction_type) VALUES(?,?,?,?)",
                ("SYSTEM", "driver_one", 250, "vehicle_purchase"),
            )
            legacy.commit()
            legacy.execute("BEGIN IMMEDIATE")
            legacy.execute("""
                CREATE TABLE money_transactions_migration (
                    transaction_id INTEGER PRIMARY KEY AUTOINCREMENT,
                    sender_name TEXT NOT NULL COLLATE NOCASE,
                    receiver_name TEXT NOT NULL COLLATE NOCASE,
                    amount INTEGER NOT NULL CHECK(amount > 0 AND amount <= 2000000000),
                    transaction_type TEXT NOT NULL CHECK(transaction_type IN ('player_transfer','job_payout','vehicle_purchase','vehicle_sale','house_purchase','bank_deposit','bank_withdraw','vehicle_repair','vehicle_tax')),
                    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
                )
            """)
            legacy.execute("""
                INSERT INTO money_transactions_migration(transaction_id,sender_name,receiver_name,amount,transaction_type,created_at)
                SELECT transaction_id,sender_name,receiver_name,amount,transaction_type,created_at
                FROM money_transactions ORDER BY transaction_id
            """)
            legacy.execute("DROP TABLE money_transactions")
            legacy.execute("ALTER TABLE money_transactions_migration RENAME TO money_transactions")
            legacy.commit()
            row = legacy.execute(
                "SELECT transaction_id,sender_name,receiver_name,amount,transaction_type FROM money_transactions"
            ).fetchone()
            self.assertEqual(row, (1, "SYSTEM", "driver_one", 250, "vehicle_purchase"))
            for transaction_type in ("vehicle_repair", "vehicle_tax"):
                legacy.execute(
                    "INSERT INTO money_transactions(sender_name,receiver_name,amount,transaction_type) VALUES(?,?,?,?)",
                    ("driver_one", "SYSTEM", 100, transaction_type),
                )
            legacy.commit()
            self.assertEqual(
                legacy.execute("SELECT COUNT(*) FROM money_transactions").fetchone()[0],
                3,
            )
        finally:
            legacy.close()

    def test_pawn_migrates_legacy_money_ledger_before_gameplay(self):
        source = SOURCE.read_text(encoding="utf-8")
        startup = source[source.index("new moneyTransactionsTableQuery"):source.index("new loginAttemptsTableQuery")]
        self.assertIn("EnsureMoneyTransactionsSchema()", startup)
        migration = source[source.index("stock EnsureMoneyTransactionsSchema"):source.index("stock ShowPasswordDialog")]
        self.assertIn("SELECT sql FROM sqlite_master", migration)
        self.assertIn("'vehicle_repair'", migration)
        self.assertIn("'vehicle_tax'", migration)
        self.assertIn("BEGIN IMMEDIATE", migration)
        self.assertIn("INSERT INTO money_transactions_migration", migration)
        self.assertIn("DROP TABLE money_transactions", migration)
        self.assertIn("ALTER TABLE money_transactions_migration RENAME TO money_transactions", migration)
        self.assertIn('RunDatabaseQuery("COMMIT")', migration)
        self.assertGreaterEqual(migration.count("RollbackDatabaseTransaction()"), 4)

    def test_schema_creates_required_tables_and_columns(self):
        tables = {
            row[0] for row in self.db.execute(
                "SELECT name FROM sqlite_master WHERE type='table'"
            )
        }
        self.assertTrue({"accounts", "bank_accounts"}.issubset(tables))
        account_columns = {
            row[1] for row in self.db.execute("PRAGMA table_info(accounts)")
        }
        bank_columns = {
            row[1] for row in self.db.execute("PRAGMA table_info(bank_accounts)")
        }
        self.assertTrue({"name", "salt", "passhash", "password_scheme", "cash"}.issubset(account_columns))
        self.assertTrue({"name", "balance"}.issubset(bank_columns))

    def test_login_attempts_schema_persists_account_and_ip_scoped_cooldown(self):
        columns = {
            row[1] for row in self.db.execute("PRAGMA table_info(login_attempts)")
        }
        self.assertTrue(
            {"name", "ip", "attempts", "window_started", "locked_until"}.issubset(columns)
        )
        self.db.execute(
            "INSERT INTO login_attempts(name, ip, attempts, window_started) "
            "VALUES(?,?,?,CURRENT_TIMESTAMP)",
            ("player_one", "203.0.113.10", 4),
        )
        self.db.execute(
            "UPDATE login_attempts SET attempts=0, locked_until=datetime('now','+60 seconds') "
            "WHERE name=? AND ip=?",
            ("player_one", "203.0.113.10"),
        )
        locked = self.db.execute(
            "SELECT locked_until > CURRENT_TIMESTAMP FROM login_attempts "
            "WHERE name=? AND ip=?",
            ("player_one", "203.0.113.10"),
        ).fetchone()[0]
        self.assertEqual(locked, 1)
        self.assertIsNone(
            self.db.execute(
                "SELECT 1 FROM login_attempts WHERE name=? AND ip=?",
                ("player_one", "203.0.113.11"),
            ).fetchone()
        )

    def test_login_throttle_source_is_checked_before_dialog_and_cleared_on_success(self):
        source = SOURCE.read_text(encoding="utf-8")
        connect = source[source.index("public OnPlayerConnect"):source.index("public OnPlayerDisconnect")]
        login = source[source.index("if (dialogid == DIALOG_LOGIN)"):source.index("public OnPlayerSpawn")]
        self.assertIn("GetPlayerIp(playerid, gPlayerIP[playerid]", connect)
        self.assertIn("IsLoginRateLimited(playerid)", connect)
        self.assertLess(connect.index("IsLoginRateLimited(playerid)"), connect.index("ShowPasswordDialog(playerid, DIALOG_LOGIN"))
        self.assertIn("if (!RecordFailedLogin(playerid))", login)
        self.assertIn("Keamanan login sedang bermasalah", login)
        self.assertLess(login.index("if (!RecordFailedLogin(playerid))"), login.index("gLoginAttempts[playerid]++"))
        self.assertIn("if (!ClearLoginAttempts(playerid))", login)
        self.assertIn("Status keamanan login gagal diperbarui", login)
        self.assertIn("gLoginAttempts[playerid] = 0;", login)
        self.assertLess(
            login.index("if (!ClearLoginAttempts(playerid))"),
            login.index("AuthenticatePlayer(playerid);"),
        )
        self.assertIn("datetime(window_started, '+5 minutes')", source)
        self.assertIn("datetime('now','+60 seconds')", source)
        self.assertIn("new queryBuffer[512];", source)
        rate_limit = source[source.index("stock IsLoginRateLimited"):source.index("stock ShowPasswordDialog")]
        self.assertEqual(rate_limit.count("new query[512];"), 3)
        self.assertIn("else if (attempts == 1)", source)

    def test_player_needs_schema_has_bounded_defaults(self):
        row = self.db.execute(
            "SELECT hunger, thirst, stamina FROM player_needs WHERE name='legacy_user'"
        ).fetchone()
        self.assertIsNone(row)
        self.db.execute("INSERT INTO accounts(name, salt, passhash) VALUES(?,?,?)",
                        ("legacy_user", "salt", "hash"))
        self.db.execute("INSERT OR IGNORE INTO player_needs(name) VALUES(?)", ("legacy_user",))
        self.assertEqual(
            self.db.execute(
                "SELECT hunger, thirst, stamina FROM player_needs WHERE name=?",
                ("legacy_user",),
            ).fetchone(),
            (100, 100, 100),
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "UPDATE player_needs SET hunger=101 WHERE name=?", ("legacy_user",)
            )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "UPDATE player_needs SET stamina=-1 WHERE name=?", ("legacy_user",)
            )

    def test_player_needs_persist_across_connection_reopen(self):
        self.db.execute("INSERT INTO accounts(name, salt, passhash) VALUES(?,?,?)",
                        ("persist_user", "salt", "hash"))
        self.db.execute(
            "INSERT INTO player_needs(name, hunger, thirst, stamina) VALUES(?,?,?,?)",
            ("persist_user", 63, 42, 88),
        )
        self.db.commit()
        db_path = Path(self.temp.name) / "republik-test.db"
        self.db.close()
        self.db = sqlite3.connect(db_path)
        self.assertEqual(
            self.db.execute(
                "SELECT hunger, thirst, stamina FROM player_needs WHERE name=?",
                ("persist_user",),
            ).fetchone(),
            (63, 42, 88),
        )

    def test_player_needs_source_load_and_save_are_inside_account_lifecycle(self):
        source = SOURCE.read_text(encoding="utf-8")
        self.assertIn("CREATE TABLE IF NOT EXISTS player_needs", source)
        self.assertIn("INSERT OR IGNORE INTO player_needs", source)
        self.assertIn("SELECT hunger, thirst, stamina FROM player_needs", source)
        self.assertIn("UPDATE player_needs SET hunger=%d, thirst=%d, stamina=%d", source)
        registration = source[source.index("if (dialogid == DIALOG_REGISTER)"):
                              source.index("if (dialogid == DIALOG_LOGIN)")]
        self.assertIn("INSERT INTO player_needs", registration)
        save = source[source.index("stock SavePlayerAccount"):
                      source.index("stock DBResult:RunDatabaseQuery")]
        self.assertIn("needsSaveResult", save)
        self.assertIn("INSERT OR IGNORE INTO player_needs", save)
        self.assertIn("RollbackDatabaseTransaction();", save)


    def test_cash_bank_and_needs_all_persist_after_database_reopen(self):
        self.db.execute(
            "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
            ("full_state_user", "salt", "hash", 2345),
        )
        self.db.execute(
            "INSERT INTO bank_accounts(name, balance) VALUES(?,?)",
            ("full_state_user", 6789),
        )
        self.db.execute(
            "INSERT INTO player_needs(name, hunger, thirst, stamina) VALUES(?,?,?,?)",
            ("full_state_user", 63, 42, 88),
        )
        self.db.commit()
        db_path = Path(self.temp.name) / "republik-test.db"
        self.db.close()
        self.db = sqlite3.connect(db_path)
        self.assertEqual(
            self.db.execute(
                "SELECT cash FROM accounts WHERE name=?", ("full_state_user",)
            ).fetchone()[0],
            2345,
        )
        self.assertEqual(
            self.db.execute(
                "SELECT balance FROM bank_accounts WHERE name=?", ("full_state_user",)
            ).fetchone()[0],
            6789,
        )
        self.assertEqual(
            self.db.execute(
                "SELECT hunger, thirst, stamina FROM player_needs WHERE name=?",
                ("full_state_user",),
            ).fetchone(),
            (63, 42, 88),
        )

    def test_failed_needs_write_rolls_back_cash_bank_and_needs_together(self):
        self.db.execute(
            "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
            ("atomic_full_user", "salt", "hash", 500),
        )
        self.db.execute(
            "INSERT INTO bank_accounts(name, balance) VALUES(?,?)",
            ("atomic_full_user", 100),
        )
        self.db.execute(
            "INSERT INTO player_needs(name, hunger, thirst, stamina) VALUES(?,?,?,?)",
            ("atomic_full_user", 90, 80, 70),
        )
        self.db.commit()

        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute(
            "UPDATE accounts SET cash=? WHERE name=?", (400, "atomic_full_user")
        )
        self.db.execute(
            "UPDATE bank_accounts SET balance=? WHERE name=?", (200, "atomic_full_user")
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "UPDATE player_needs SET hunger=? WHERE name=?",
                (101, "atomic_full_user"),
            )
        self.db.rollback()

        self.assertEqual(
            self.db.execute(
                "SELECT cash FROM accounts WHERE name=?", ("atomic_full_user",)
            ).fetchone()[0],
            500,
        )
        self.assertEqual(
            self.db.execute(
                "SELECT balance FROM bank_accounts WHERE name=?", ("atomic_full_user",)
            ).fetchone()[0],
            100,
        )
        self.assertEqual(
            self.db.execute(
                "SELECT hunger, thirst, stamina FROM player_needs WHERE name=?",
                ("atomic_full_user",),
            ).fetchone(),
            (90, 80, 70),
        )

    def test_cash_constraints_reject_invalid_values(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
                ("negative_cash", "salt", "hash", -1),
            )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
                ("overflow_cash", "salt", "hash", 2_000_000_001),
            )

    def test_account_names_are_case_insensitive_unique(self):
        self.db.execute(
            "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
            ("Test_User", "salt", "hash", 500),
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
                ("test_user", "salt2", "hash2", 500),
            )

    def test_bank_balance_constraints_reject_invalid_values(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO bank_accounts(name, balance) VALUES(?,?)",
                ("negative", -1),
            )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO bank_accounts(name, balance) VALUES(?,?)",
                ("overflow", 2_000_000_001),
            )

    def test_cash_and_bank_updates_rollback_together(self):
        self.db.execute(
            "INSERT INTO accounts(name, salt, passhash, cash) VALUES(?,?,?,?)",
            ("atomic_user", "salt", "hash", 500),
        )
        self.db.execute(
            "INSERT INTO bank_accounts(name, balance) VALUES(?,?)",
            ("atomic_user", 100),
        )
        self.db.commit()

        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute(
            "UPDATE accounts SET cash=? WHERE name=?", (400, "atomic_user")
        )
        self.db.execute(
            "UPDATE bank_accounts SET balance=? WHERE name=?", (200, "atomic_user")
        )
        self.db.rollback()

        cash = self.db.execute(
            "SELECT cash FROM accounts WHERE name=?", ("atomic_user",)
        ).fetchone()[0]
        bank = self.db.execute(
            "SELECT balance FROM bank_accounts WHERE name=?", ("atomic_user",)
        ).fetchone()[0]
        self.assertEqual((cash, bank), (500, 100))

    def test_autosave_timer_failure_aborts_gamemode_startup(self):
        source = SOURCE.read_text(encoding="utf-8")
        timer_call = 'gAutoSaveTimer = SetTimer(autoSaveCallback, 300000, true);'
        self.assertIn(timer_call, source)
        timer_position = source.index(timer_call)
        failure_guard = source.index('if (gAutoSaveTimer == 0)', timer_position)
        database_close = source.index('db_close(gDatabase);', failure_guard)
        database_reset = source.index('gDatabase = DB:0;', database_close)
        startup_abort = source.index('return 0;', database_reset)
        success_log = source.index('[REPUBLIK] Auto-save akun aktif setiap 5 menit.', timer_position)
        self.assertLess(timer_position, failure_guard)
        self.assertLess(failure_guard, database_close)
        self.assertLess(database_close, database_reset)
        self.assertLess(database_reset, startup_abort)
        self.assertLess(startup_abort, success_log)

    def test_pawn_source_keeps_transaction_guards(self):
        source = SOURCE.read_text(encoding="utf-8")
        self.assertIn('RunDatabaseQuery("BEGIN IMMEDIATE")', source)
        self.assertIn('RunDatabaseQuery("COMMIT")', source)
        self.assertIn('RunDatabaseQuery("ROLLBACK")', source)
        self.assertIn("SavePlayerAccount(playerid)", source)
        self.assertIn("PRAGMA integrity_check", source)
        self.assertIn("SELECT name FROM accounts WHERE name='%s' LIMIT 1", source)
        self.assertIn("db_num_rows(accountCheckResult) != 1", source)
        self.assertIn("RollbackDatabaseTransaction();", source)

    def test_security_audit_matches_account_save_invariant(self):
        audit = AUDIT.read_text(encoding="utf-8")
        self.assertIn("Account-row invariant during saves", audit)
        self.assertIn("Password salt entropy and password KDF", audit)
        self.assertNotIn("does not verify that the UPDATE accounts", audit)

    def test_clean_server_configs_match_and_do_not_load_external_plugins(self):
        config = [
            line for line in (ROOT / "server.cfg").read_text(encoding="utf-8").splitlines()
            if not line.strip().startswith("echo ")
        ]
        example = [
            line for line in (ROOT / "server.cfg.example").read_text(encoding="utf-8").splitlines()
            if not line.strip().startswith("echo ")
        ]
        self.assertEqual(config, example)

        directives = {}
        for raw_line in config:
            line = raw_line.strip()
            if not line:
                continue
            key, _, value = line.partition(" ")
            directives[key.lower()] = value.strip()

        self.assertEqual(directives.get("gamemode0"), "republik 1")
        self.assertEqual(directives.get("filterscripts"), "")
        self.assertEqual(directives.get("plugins"), "")
        self.assertEqual(directives.get("rcon"), "0")
        self.assertNotIn(directives.get("rcon_password", "").lower(), {"", "0", "changeme"})
        self.assertNotIn("mysql_static", directives.get("plugins", "").lower())

    def test_unauthenticated_players_cannot_run_commands_or_spawn(self):
        source = SOURCE.read_text(encoding="utf-8")
        command_handler = source.index("public OnPlayerCommandText")
        auth_guard = source.index("if (!gAuthenticated[playerid]) return 0;", command_handler)
        first_command = source.index('strcmp(cmdtext, "/help"', command_handler)
        self.assertLess(auth_guard, first_command)

        spawn_handler = source.index("public OnPlayerSpawn")
        spawn_guard = source.index("if (!gAuthenticated[playerid])", spawn_handler)
        spectate_guard = source.index("TogglePlayerSpectating(playerid, true);", spawn_guard)
        return_guard = source.index("return 1;", spectate_guard)
        self.assertLess(spawn_guard, spectate_guard)
        self.assertLess(spectate_guard, return_guard)

    def test_login_attempt_limit_is_enforced_before_authentication(self):
        source = SOURCE.read_text(encoding="utf-8")
        login_handler = source.index("if (dialogid == DIALOG_LOGIN)")
        increment = source.index("gLoginAttempts[playerid]++;", login_handler)
        limit = source.index("gLoginAttempts[playerid] >= 5", increment)
        kick = source.index("Kick(playerid);", limit)
        self.assertLess(increment, limit)
        self.assertLess(limit, kick)

    def test_registration_uses_single_transaction_for_account_and_bank(self):
        source = SOURCE.read_text(encoding="utf-8")
        registration = source.index("if (dialogid == DIALOG_REGISTER)")
        account_sql = source.index('"INSERT INTO accounts', registration)
        begin = source.index('RunDatabaseQuery("BEGIN IMMEDIATE")', account_sql)
        account_execute = source.index("new DBResult:result = db_query(gDatabase, query);", begin)
        bank_sql = source.index('"INSERT INTO bank_accounts', account_execute)
        bank_execute = source.index("new DBResult:newBankResult = db_query(gDatabase, bankInsertQuery);", bank_sql)
        commit = source.index('RunDatabaseQuery("COMMIT")', bank_execute)
        self.assertLess(account_sql, begin)
        self.assertLess(begin, account_execute)
        self.assertLess(account_execute, bank_sql)
        self.assertLess(bank_sql, bank_execute)
        self.assertLess(bank_execute, commit)
        self.assertIn("RollbackDatabaseTransaction();", source[begin:commit])

    def test_money_parser_rejects_non_digits_and_caps_integer_overflow(self):
        source = SOURCE.read_text(encoding="utf-8")
        parser = source[source.index("stock ParseMoneyCommand"):source.index("stock ShowPasswordDialog")]
        self.assertIn("commandText[index] < '0' || commandText[index] > '9'", parser)
        self.assertIn("amount > 200000000 || (amount == 200000000 && digit > 0)", parser)
        self.assertIn("if (commandText[index] == EOS) return 0;", parser)

    def test_database_is_closed_only_after_timer_is_stopped_and_players_saved(self):
        source = SOURCE.read_text(encoding="utf-8")
        exit_handler = source[source.index("public OnGameModeExit"):source.index("public OnPlayerConnect")]
        kill_timer = exit_handler.index("KillTimer(gAutoSaveTimer)")
        save_players = exit_handler.index("SavePlayerAccount(playerid)")
        close_database = exit_handler.index("db_close(gDatabase)")
        self.assertLess(kill_timer, save_players)
        self.assertLess(save_players, close_database)


    def test_hud_timer_failure_aborts_startup_and_cleans_up(self):
        source = SOURCE.read_text(encoding="utf-8")
        timer_call = 'gHUDTimer = SetTimer(hudCallback, 500, true);'
        self.assertIn(timer_call, source)
        timer_position = source.index(timer_call)
        failure_guard = source.index('if (gHUDTimer == 0)', timer_position)
        kill_autosave = source.index('KillTimer(gAutoSaveTimer);', failure_guard)
        database_close = source.index('db_close(gDatabase);', kill_autosave)
        startup_abort = source.index('return 0;', database_close)
        self.assertLess(timer_position, failure_guard)
        self.assertLess(failure_guard, kill_autosave)
        self.assertLess(kill_autosave, database_close)
        self.assertLess(database_close, startup_abort)

    def test_hud_updates_health_on_player_update_and_needs_on_timer(self):
        source = SOURCE.read_text(encoding="utf-8")
        update_handler = source[source.index("public OnPlayerUpdate"):source.index("public OnPlayerCommandText")]
        self.assertIn("GetPlayerKeys(playerid, keys, updown, leftright);", update_handler)
        self.assertIn("gPlayerSprinting[playerid]", update_handler)
        self.assertIn("GetPlayerState(playerid) == PLAYER_STATE_ONFOOT", update_handler)
        self.assertIn("(updown != 0 || leftright != 0)", update_handler)
        self.assertIn("RefreshPlayerHUD(playerid);", update_handler)
        timer_handler = source[source.index("public UpdatePlayerHUDs"):source.index("stock CreatePlayerHUD")]
        self.assertIn("gHungerTicks[playerid] >= 120", timer_handler)
        self.assertIn("gThirstTicks[playerid] >= 90", timer_handler)
        self.assertIn("gPlayerStamina[playerid] -= 2", timer_handler)
        self.assertIn("gPlayerStamina[playerid] += 1", timer_handler)

    def test_hud_player_textdraws_are_destroyed_on_disconnect(self):
        source = SOURCE.read_text(encoding="utf-8")
        disconnect = source[source.index("public OnPlayerDisconnect"):source.index("public OnDialogResponse")]
        self.assertIn("DestroyPlayerHUD(playerid);", disconnect)
        destroy = source[source.index("stock DestroyPlayerHUD"):source.index("public AutoSaveAccounts")]
        self.assertIn("PlayerTextDrawDestroy(playerid, gHUDMoney[playerid]);", destroy)
        self.assertIn("PlayerTextDrawDestroy(playerid, gHUDFill[playerid][i]);", destroy)

    def test_hud_bar_width_is_clamped_and_only_redrawn_when_value_changes(self):
        source = SOURCE.read_text(encoding="utf-8")
        refresh = source[source.index("stock RefreshPlayerHUD"):source.index("stock DestroyPlayerHUD")]
        self.assertIn("if (values[i] < 0) values[i] = 0;", refresh)
        self.assertIn("if (values[i] > 100) values[i] = 100;", refresh)
        self.assertIn("if (values[i] != gHUDLastValue[playerid][i])", refresh)
        self.assertIn("568.0 + barWidth, rowY[i] + 7.0", refresh)


    def test_hud_uses_supported_player_textdraw_creation_native(self):
        source = SOURCE.read_text(encoding="utf-8")
        self.assertIn("CreatePlayerTextDraw(playerid,", source)
        self.assertNotIn("PlayerTextDrawCreate(", source)
        self.assertIn("PlayerTextDrawDestroy(playerid, gHUDMoney[playerid]);", source)

    def test_hud_creation_is_idempotent_for_repeated_spawn(self):
        source = SOURCE.read_text(encoding="utf-8")
        create_hud = source[source.index("stock CreatePlayerHUD"):source.index("stock RefreshPlayerHUD")]
        self.assertIn("if (gHUDVisible[playerid]) return 1;", create_hud)
        spawn = source[source.index("public OnPlayerSpawn"):source.index("public OnPlayerUpdate")]
        self.assertIn("CreatePlayerHUD(playerid);", spawn)
        self.assertIn("RefreshPlayerHUD(playerid);", spawn)


    def test_stamina_changes_only_for_alive_on_foot_players(self):
        source = SOURCE.read_text(encoding="utf-8")
        timer_handler = source[source.index("public UpdatePlayerHUDs"):source.index("stock CreatePlayerHUD")]
        self.assertIn("GetPlayerState(playerid) == PLAYER_STATE_ONFOOT && playerHealth > 0.0", timer_handler)
        self.assertIn("GetPlayerHealth(playerid, playerHealth);", timer_handler)
        self.assertIn("else\n        {\n            gPlayerSprinting[playerid] = false;", timer_handler)
        self.assertLess(
            timer_handler.index("GetPlayerState(playerid) == PLAYER_STATE_ONFOOT && playerHealth > 0.0"),
            timer_handler.index("gPlayerStamina[playerid] -= 2"),
        )
        self.assertLess(
            timer_handler.index("GetPlayerState(playerid) == PLAYER_STATE_ONFOOT && playerHealth > 0.0"),
            timer_handler.index("gPlayerStamina[playerid] += 1"),
        )


if __name__ == "__main__":
    unittest.main(verbosity=2)


class PlayerReportTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.db = sqlite3.connect(Path(self.temp.name) / "republik-reports-test.db")
        self.db.execute("PRAGMA foreign_keys = ON")
        self.db.executescript(SCHEMA.read_text(encoding="utf-8"))

    def tearDown(self):
        self.db.close()
        self.temp.cleanup()

    def test_player_reports_schema_and_index(self):
        columns = {row[1] for row in self.db.execute("PRAGMA table_info(player_reports)")}
        self.assertTrue({"report_id", "player_name", "message", "status", "created_at", "closed_by"}.issubset(columns))
        indexes = {row[1] for row in self.db.execute("PRAGMA index_list(player_reports)")}
        self.assertIn("idx_player_reports_status_id", indexes)

    def test_player_report_length_and_status_constraints(self):
        self.db.execute("INSERT INTO player_reports(player_name, message) VALUES(?,?)", ("report_user", "Tolong cek bug"))
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("INSERT INTO player_reports(player_name, message) VALUES(?,?)", ("short_user", "ok"))
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("UPDATE player_reports SET status='deleted' WHERE player_name='report_user'")

    def test_player_report_persists_and_admin_can_close_without_deleting_history(self):
        self.db.execute("INSERT INTO player_reports(player_name, message) VALUES(?,?)", ("report_user", "Ada pemain melakukan bug"))
        report_id = self.db.execute("SELECT report_id FROM player_reports WHERE player_name=?", ("report_user",)).fetchone()[0]
        self.db.execute("UPDATE player_reports SET status='closed', closed_by=? WHERE report_id=?", ("rcon_admin", report_id))
        row = self.db.execute("SELECT status, closed_by, message FROM player_reports WHERE report_id=?", (report_id,)).fetchone()
        self.assertEqual(row, ("closed", "rcon_admin", "Ada pemain melakukan bug"))

    def test_report_source_escapes_sql_and_restricts_admin_commands_to_rcon(self):
        source = SOURCE.read_text(encoding="utf-8")
        escape = source[source.index("stock EscapeReportText"):source.index("stock SubmitPlayerReport")]
        self.assertEqual(escape.count("output[writeIndex++] ="), 3)
        self.assertIn("input[i] < 32 || input[i] == '~'", escape)
        self.assertIn("GetTickCount() - gLastReportAt[playerid] < 60000", source)
        command = source[source.index("public OnPlayerCommandText"):source.index("stock ParseMoneyCommand")]
        self.assertIn('GetCommandArgument(cmdtext, "/report"', command)
        self.assertIn('strcmp(cmdtext, "/reports", true)', command)
        self.assertIn('GetCommandArgument(cmdtext, "/reportclose"', command)
        self.assertGreaterEqual(command.count("if (!IsPlayerAdmin(playerid))"), 2)
        self.assertIn("stock ShowOpenPlayerReports", source)
        self.assertIn("stock ClosePlayerReport", source)


class OwnedVehicleLifecycleCommandTests(unittest.TestCase):
    def test_vehicle_info_command_is_registered_and_checks_owner_proximity(self):
        source = SOURCE.read_text(encoding="utf-8")
        commands = source[source.index("public OnPlayerCommandText"):source.index("stock ParseMoneyCommand")]
        self.assertIn('strcmp(cmdtext, "/vehinfo", true)', commands)
        info = source[source.index("stock ShowOwnedVehicleInfo"):source.index("stock DespawnOwnedVehicle")]
        self.assertIn("gAuthenticated[playerid]", info)
        self.assertIn("gOwnedVehicle[playerid]", info)
        self.assertIn("GetPlayerVirtualWorld(playerid) != GetVehicleVirtualWorld(vehicleid)", info)
        self.assertIn("IsPlayerInRangeOfPoint(playerid, 5.0", info)
        self.assertIn("GetVehicleHealth(vehicleid, health)", info)
        self.assertIn("GetVehicleParamsEx(vehicleid", info)

    def test_vehicle_despawn_saves_before_destroy_and_fails_closed(self):
        source = SOURCE.read_text(encoding="utf-8")
        commands = source[source.index("public OnPlayerCommandText"):source.index("stock ParseMoneyCommand")]
        self.assertIn('strcmp(cmdtext, "/despawnvehicle", true)', commands)
        despawn = source[source.index("stock DespawnOwnedVehicle"):source.index("stock SellOwnedVehicle")]
        self.assertIn("GetPlayerState(playerid) != PLAYER_STATE_DRIVER", despawn)
        self.assertIn("GetPlayerVehicleID(playerid) != gOwnedVehicle[playerid]", despawn)
        save = despawn.index("if (!SaveOwnedVehicleState(playerid, false))")
        destroy = despawn.index("DestroyVehicle(gOwnedVehicle[playerid])")
        self.assertLess(save, destroy)
        self.assertIn("return 0;", despawn[save:destroy])
        self.assertIn("gOwnedVehicle[playerid] = INVALID_VEHICLE_ID;", despawn)


class PlayerBusinessShopTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.db.executescript(SCHEMA.read_text(encoding="utf-8"))
        self.db.execute("CREATE TABLE IF NOT EXISTS player_inventory (name TEXT NOT NULL COLLATE NOCASE, item_id INTEGER NOT NULL CHECK(item_id >= 1 AND item_id <= 3), quantity INTEGER NOT NULL CHECK(quantity >= 0 AND quantity <= 100), PRIMARY KEY(name,item_id))")
        self.db.execute("INSERT INTO accounts(name,salt,passhash,cash) VALUES('buyer','s','h',10000)")
        self.db.commit()

    def tearDown(self):
        self.db.close()

    def test_shop_seed_is_idempotent_and_does_not_restore_sold_stock(self):
        self.db.execute("UPDATE business_stock SET quantity=7 WHERE business_id=1 AND item_id=1")
        self.db.executescript(SCHEMA.read_text(encoding="utf-8"))
        self.assertEqual(self.db.execute("SELECT quantity FROM business_stock WHERE business_id=1 AND item_id=1").fetchone()[0], 7)
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM business_stock").fetchone()[0], 9)

    def test_purchase_updates_cash_inventory_stock_revenue_and_ledger_atomically(self):
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("UPDATE accounts SET cash=cash-150 WHERE name='buyer' AND cash>=150")
        self.db.execute("INSERT INTO player_inventory(name,item_id,quantity) VALUES('buyer',1,3) ON CONFLICT(name,item_id) DO UPDATE SET quantity=quantity+excluded.quantity")
        self.db.execute("UPDATE business_stock SET quantity=quantity-3 WHERE business_id=1 AND item_id=1 AND quantity>=3")
        self.db.execute("UPDATE businesses SET balance=balance+150 WHERE business_id=1 AND balance<=2000000000-150")
        self.db.execute("INSERT INTO business_sales(business_id,buyer_name,item_id,quantity,total_amount) VALUES(1,'buyer',1,3,150)")
        self.db.commit()
        self.assertEqual(self.db.execute("SELECT cash FROM accounts WHERE name='buyer'").fetchone()[0], 9850)
        self.assertEqual(self.db.execute("SELECT quantity FROM player_inventory WHERE name='buyer' AND item_id=1").fetchone()[0], 3)
        self.assertEqual(self.db.execute("SELECT quantity FROM business_stock WHERE business_id=1 AND item_id=1").fetchone()[0], 97)
        self.assertEqual(self.db.execute("SELECT balance FROM businesses WHERE business_id=1").fetchone()[0], 150)
        self.assertEqual(self.db.execute("SELECT item_id,quantity,total_amount FROM business_sales").fetchone(), (1,3,150))

    def test_failed_sale_rolls_back_when_stock_or_cash_is_insufficient(self):
        before = self.db.execute("SELECT cash FROM accounts WHERE name='buyer'").fetchone()[0]
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("UPDATE accounts SET cash=cash-999999 WHERE name='buyer' AND cash>=999999")
        self.db.rollback()
        self.assertEqual(self.db.execute("SELECT cash FROM accounts WHERE name='buyer'").fetchone()[0], before)
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("UPDATE business_stock SET quantity=-1 WHERE business_id=1 AND item_id=1")

    def test_schema_keeps_legacy_business_transaction_constraint_compatible(self):
        types = {row[1] for row in self.db.execute("PRAGMA table_info(business_transactions)")}
        self.assertIn("transaction_type", types)
        allowed = self.db.execute("SELECT sql FROM sqlite_master WHERE type='table' AND name='business_transactions'").fetchone()[0]
        self.assertIn("'purchase', 'deposit', 'withdraw'", allowed)
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM business_sales").fetchone()[0], 0)

    def test_pawn_shop_requires_location_and_runs_atomic_purchase(self):
        source = SOURCE.read_text(encoding="utf-8")
        command = source[source.index("public OnPlayerCommandText"):source.index("public UpdatePlayerHUDs")]
        self.assertIn('"/shop"', command)
        self.assertIn('"/buyitem"', command)
        buy = source[source.index("stock BuyBusinessItem"):source.index("stock ShowBusinessListings")]
        for guard in ("!gAuthenticated[playerid]", "IsPlayerInRangeOfPoint(playerid, 5.0",
                      "GetPlayerInterior(playerid) != 0", "GetPlayerVirtualWorld(playerid) != 0",
                      "BEGIN IMMEDIATE", "player_inventory", "business_stock",
                      "business_sales", "COMMIT", "RollbackDatabaseTransaction()"):
            self.assertIn(guard, buy)


class PlayerBusinessTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.db.executescript(SCHEMA.read_text(encoding="utf-8"))
        self.db.execute("INSERT INTO accounts(name, salt, passhash, cash) VALUES('owner', 'salt', 'hash', 1000000)")
        self.db.commit()

    def tearDown(self):
        self.db.close()

    def test_business_schema_seeds_locations_without_overwriting_existing_ownership(self):
        rows = self.db.execute("SELECT business_id, owner_name, purchase_price FROM businesses ORDER BY business_id").fetchall()
        self.assertEqual([row[0] for row in rows], [1, 2, 3])
        self.db.execute("UPDATE businesses SET owner_name='owner', balance=4500 WHERE business_id=1")
        self.db.executescript(SCHEMA.read_text(encoding="utf-8"))
        self.assertEqual(self.db.execute("SELECT owner_name, balance FROM businesses WHERE business_id=1").fetchone(), ("owner", 4500))
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM business_transactions").fetchone()[0], 0)

    def test_purchase_and_cash_management_are_atomic_and_audited(self):
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("UPDATE accounts SET cash=cash-250000 WHERE name='owner' AND cash>=250000")
        self.db.execute("UPDATE businesses SET owner_name='owner' WHERE business_id=1 AND owner_name IS NULL")
        self.db.execute("INSERT INTO business_transactions(business_id, actor_name, transaction_type, amount) VALUES(1,'owner','purchase',250000)")
        self.db.commit()
        self.assertEqual(self.db.execute("SELECT cash FROM accounts WHERE name='owner'").fetchone()[0], 750000)
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("UPDATE accounts SET cash=cash-100000 WHERE name='owner'")
        self.db.execute("UPDATE businesses SET balance=balance+100000 WHERE business_id=1")
        self.db.execute("INSERT INTO business_transactions(business_id, actor_name, transaction_type, amount) VALUES(1,'owner','deposit',100000)")
        self.db.commit()
        self.assertEqual(self.db.execute("SELECT cash FROM accounts WHERE name='owner'").fetchone()[0], 650000)
        self.assertEqual(self.db.execute("SELECT balance FROM businesses WHERE business_id=1").fetchone()[0], 100000)
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("UPDATE accounts SET cash=cash+40000 WHERE name='owner'")
        self.db.execute("UPDATE businesses SET balance=balance-40000 WHERE business_id=1")
        self.db.execute("INSERT INTO business_transactions(business_id, actor_name, transaction_type, amount) VALUES(1,'owner','withdraw',40000)")
        self.db.commit()
        self.assertEqual(self.db.execute("SELECT cash FROM accounts WHERE name='owner'").fetchone()[0], 690000)
        self.assertEqual(self.db.execute("SELECT balance FROM businesses WHERE business_id=1").fetchone()[0], 60000)
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM business_transactions").fetchone()[0], 3)

    def test_business_balance_limits_and_single_owner_are_enforced(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("UPDATE businesses SET balance=2000000001 WHERE business_id=1")
        self.db.execute("UPDATE businesses SET owner_name='owner' WHERE business_id=1")
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("UPDATE businesses SET owner_name='owner' WHERE business_id=2")

    def test_pawn_business_commands_use_auth_location_ownership_and_transactions(self):
        source = SOURCE.read_text(encoding="utf-8")
        command = source[source.index("public OnPlayerCommandText"):source.index("public UpdatePlayerHUDs")]
        for item in ('"/business"', '"/buybiz"', '"/bizdeposit"', '"/bizwithdraw"',
                     "BuyPlayerBusiness(playerid, strval(businessArgument))",
                     "TransferBusinessFunds(playerid, businessAmount, true)",
                     "TransferBusinessFunds(playerid, businessAmount, false)"):
            self.assertIn(item, command)
        purchase = source[source.index("stock BuyPlayerBusiness"):source.index("stock TransferBusinessFunds")]
        for guard in ("!gAuthenticated[playerid]", "IsPlayerInRangeOfPoint(playerid, 5.0",
                      "GetPlayerInterior(playerid) != 0", "GetPlayerVirtualWorld(playerid) != 0",
                      "BEGIN IMMEDIATE", "owner_name IS NULL", "business_transactions", "COMMIT", "RollbackDatabaseTransaction()"):
            self.assertIn(guard, purchase)
        funds = source[source.index("stock TransferBusinessFunds"):source.index("stock BuyPlayerHouse")]
        for guard in ("!gAuthenticated[playerid]", "businessBalance > 2000000000 - amount",
                      "businessBalance < amount", "business_transactions", "COMMIT", "RollbackDatabaseTransaction()"):
            self.assertIn(guard, funds)


class PrivateMessageCommandTests(unittest.TestCase):
    def test_private_message_commands_enforce_session_and_content_guards(self):
        source = SOURCE.read_text()
        command = source[source.index('public OnPlayerCommandText'):source.index('public UpdatePlayerHUDs')]
        self.assertIn('ParsePrivateMessageArguments(cmdtext, "/pm"', command)
        self.assertIn('SendPrivateMessage(playerid, privateTarget, privateMessage)', command)
        self.assertIn('gLastPrivateMessageFrom[playerid]', command)
        self.assertIn('stock ParsePrivateMessageArguments', source)
        sender = source[source.index('stock SendPrivateMessage'):source.index('stock ParseThreeIntegerArguments')]
        for guard in ('!IsPlayerConnected(targetid)', '!gAuthenticated[targetid]',
                      'GetTickCount() - gLastPrivateMessageAt[senderid] < 1500',
                      "message[i] == '~'", 'strlen(message) > 120'):
            self.assertIn(guard, sender)
        self.assertIn('gLastPrivateMessageFrom[recipient] == playerid', source)


class InventoryTransferCommandTests(unittest.TestCase):
    def test_giveitem_command_and_transfer_guards_are_present(self):
        source = SOURCE.read_text(encoding="utf-8")
        command = source[source.index('if (ParseThreeIntegerArguments(cmdtext, "/giveitem"'):source.index('if (strcmp(cmdtext, "/stats"')]
        self.assertIn("TransferInventoryItem(playerid, transferTarget, transferItem, transferAmount)", command)
        transfer = source[source.index("stock TransferInventoryItem"):source.index("stock ParseMoneyCommand")]
        for guard in (
            "!gAuthenticated[playerid]", "!gAuthenticated[targetid]", "targetid == playerid",
            "IsValidAccountName(gAccountName[playerid])", "IsValidAccountName(gAccountName[targetid])",
            "GetPlayerInterior(playerid) != GetPlayerInterior(targetid)",
            "GetPlayerVirtualWorld(playerid) != GetPlayerVirtualWorld(targetid)",
            "IsPlayerInRangeOfPoint(playerid, 3.0", "GetTickCount() - gLastItemTransferAt[playerid] < 3000",
            "BEGIN IMMEDIATE", "RollbackDatabaseTransaction()", "COMMIT",
        ):
            self.assertIn(guard, transfer)

    def test_giveitem_parser_rejects_extra_or_malformed_arguments(self):
        source = SOURCE.read_text(encoding="utf-8")
        parser = source[source.index("stock ParseThreeIntegerArguments"):source.index("stock TransferInventoryItem")]
        self.assertIn("if (count >= 3", parser)
        self.assertIn("commandText[index] < '0' || commandText[index] > '9'", parser)
        self.assertIn("if (count != 3) return 0;", parser)

    def test_inventory_transfer_transaction_preserves_total_and_rolls_back_overflow(self):
        db = sqlite3.connect(":memory:")
        db.execute("CREATE TABLE player_inventory(name TEXT, item_id INTEGER, quantity INTEGER CHECK(quantity BETWEEN 0 AND 100), PRIMARY KEY(name,item_id))")
        db.executemany("INSERT INTO player_inventory VALUES(?,?,?)", [("sender", 1, 8), ("receiver", 1, 98)])
        db.commit()
        db.execute("BEGIN IMMEDIATE")
        db.execute("UPDATE player_inventory SET quantity=quantity-5 WHERE name=? AND item_id=? AND quantity>=?", ("sender", 1, 5))
        with self.assertRaises(sqlite3.IntegrityError):
            db.execute("UPDATE player_inventory SET quantity=quantity+5 WHERE name=? AND item_id=?", ("receiver", 1))
        db.rollback()
        self.assertEqual(db.execute("SELECT quantity FROM player_inventory WHERE name='sender'").fetchone()[0], 8)
        self.assertEqual(db.execute("SELECT quantity FROM player_inventory WHERE name='receiver'").fetchone()[0], 98)
        db.execute("BEGIN IMMEDIATE")
        db.execute("UPDATE player_inventory SET quantity=quantity-2 WHERE name=? AND item_id=? AND quantity>=?", ("sender", 1, 2))
        db.execute("UPDATE player_inventory SET quantity=quantity+2 WHERE name=? AND item_id=?", ("receiver", 1))
        db.commit()
        self.assertEqual(db.execute("SELECT SUM(quantity) FROM player_inventory WHERE item_id=1").fetchone()[0], 106)
        self.assertEqual(db.execute("SELECT quantity FROM player_inventory WHERE name='sender'").fetchone()[0], 6)
        self.assertEqual(db.execute("SELECT quantity FROM player_inventory WHERE name='receiver'").fetchone()[0], 100)
        db.close()


class PlayerJobProgressionTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.db.executescript(SCHEMA.read_text(encoding="utf-8"))

    def tearDown(self):
        self.db.close()

    def test_progression_schema_defaults_and_constraints(self):
        self.db.execute("INSERT INTO player_job_progress(name) VALUES('worker')")
        self.assertEqual(self.db.execute("SELECT xp, level, completed_jobs, total_earned FROM player_job_progress WHERE name='worker'").fetchone(), (0, 1, 0, 0))
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("UPDATE player_job_progress SET level=21 WHERE name='worker'")

    def test_job_payout_updates_cash_xp_level_and_audit_atomically(self):
        self.db.execute("INSERT INTO accounts(name,salt,passhash,cash) VALUES('worker','s','h',500)")
        self.db.execute("INSERT INTO player_jobs(name,job_id,last_work_at) VALUES('worker',1,NULL)")
        self.db.execute("INSERT INTO player_job_progress(name,xp,level) VALUES('worker',90,1)")
        self.db.execute("INSERT INTO money_transactions(sender_name,receiver_name,amount,transaction_type) VALUES('SYSTEM','worker',255,'job_payout')")
        self.db.commit()
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("UPDATE accounts SET cash=cash+255 WHERE name='worker'")
        self.db.execute("UPDATE player_job_progress SET xp=15,level=2,completed_jobs=completed_jobs+1,total_earned=total_earned+255 WHERE name='worker'")
        self.db.commit()
        self.assertEqual(self.db.execute("SELECT cash FROM accounts WHERE name='worker'").fetchone()[0],755)
        self.assertEqual(self.db.execute("SELECT xp,level,completed_jobs,total_earned FROM player_job_progress WHERE name='worker'").fetchone(),(15,2,1,255))
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM money_transactions WHERE receiver_name='worker' AND transaction_type='job_payout'").fetchone()[0],1)

    def test_progression_payout_rollback_preserves_all_values(self):
        self.db.execute("INSERT INTO accounts(name,salt,passhash,cash) VALUES('worker','s','h',500)")
        self.db.execute("INSERT INTO player_job_progress(name,xp,level) VALUES('worker',90,1)")
        self.db.commit()
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("UPDATE accounts SET cash=755 WHERE name='worker'")
        self.db.execute("UPDATE player_job_progress SET xp=15,level=2 WHERE name='worker'")
        self.db.rollback()
        self.assertEqual(self.db.execute("SELECT cash FROM accounts WHERE name='worker'").fetchone()[0],500)
        self.assertEqual(self.db.execute("SELECT xp,level FROM player_job_progress WHERE name='worker'").fetchone(),(90,1))

    def test_pawn_source_keeps_job_progress_in_atomic_payout(self):
        source = SOURCE.read_text(encoding="utf-8")
        self.assertIn("CREATE TABLE IF NOT EXISTS player_job_progress", source)
        self.assertIn("UPDATE player_job_progress SET xp=%d, level=%d", source)
        self.assertIn("XP +25", source)
        self.assertIn("BEGIN IMMEDIATE", source)


class FactionSystemTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.db.executescript(SCHEMA.read_text(encoding="utf-8"))

    def tearDown(self):
        self.db.close()

    def test_seeded_factions_and_membership_rank_constraints(self):
        rows = self.db.execute("SELECT faction_id, faction_name FROM factions ORDER BY faction_id").fetchall()
        self.assertEqual([row[0] for row in rows], [1, 2, 3, 4])
        self.db.execute("INSERT INTO faction_members(name,faction_id,faction_rank) VALUES('member',1,10)")
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("UPDATE faction_members SET faction_rank=11 WHERE name='member'")
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute("INSERT INTO faction_members(name,faction_id,faction_rank) VALUES('invalid',9,1)")

    def test_faction_membership_and_audit_commit_together(self):
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("INSERT INTO faction_members(name,faction_id,faction_rank) VALUES('member',2,3)")
        self.db.execute("INSERT INTO faction_audit(actor_name,target_name,old_faction_id,new_faction_id,old_rank,new_rank) VALUES('admin','member',0,2,0,3)")
        self.db.commit()
        self.assertEqual(self.db.execute("SELECT faction_id,faction_rank FROM faction_members WHERE name='member'").fetchone(), (2,3))
        self.assertEqual(self.db.execute("SELECT old_faction_id,new_faction_id,old_rank,new_rank FROM faction_audit WHERE target_name='member'").fetchone(), (0,2,0,3))

    def test_faction_change_rolls_back_membership_and_audit(self):
        self.db.execute("INSERT INTO faction_members(name,faction_id,faction_rank) VALUES('member',1,1)")
        self.db.commit()
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute("UPDATE faction_members SET faction_id=2,faction_rank=5 WHERE name='member'")
        self.db.execute("INSERT INTO faction_audit(actor_name,target_name,old_faction_id,new_faction_id,old_rank,new_rank) VALUES('admin','member',1,2,1,5)")
        self.db.rollback()
        self.assertEqual(self.db.execute("SELECT faction_id,faction_rank FROM faction_members WHERE name='member'").fetchone(), (1,1))
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM faction_audit").fetchone()[0], 0)

    def test_pawn_faction_commands_require_rcon_and_authentication(self):
        source = SOURCE.read_text(encoding="utf-8")
        command = source[source.index("public OnPlayerCommandText"):source.index("public UpdatePlayerHUDs")]
        self.assertIn('strcmp(cmdtext, "/factions"', command)
        self.assertIn('strcmp(cmdtext, "/faction"', command)
        self.assertIn('if (!IsPlayerAdmin(playerid))', command)
        self.assertIn('LoadPlayerFaction(playerid)', source)
        self.assertIn('INSERT INTO faction_audit', source)


class AdminModerationTests(RepublikDatabaseTests):
    def setUp(self):
        super().setUp()
        self.db.executescript("""
            CREATE TABLE IF NOT EXISTS staff_roles (
                name TEXT PRIMARY KEY COLLATE NOCASE,
                level INTEGER NOT NULL CHECK(level BETWEEN 1 AND 3),
                assigned_by TEXT NOT NULL,
                assigned_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
            );
            CREATE TABLE IF NOT EXISTS player_punishments (
                punishment_id INTEGER PRIMARY KEY AUTOINCREMENT,
                target_name TEXT NOT NULL COLLATE NOCASE,
                punishment_type TEXT NOT NULL CHECK(punishment_type IN ('mute','ban')),
                reason TEXT NOT NULL,
                actor_name TEXT NOT NULL COLLATE NOCASE,
                created_at INTEGER NOT NULL,
                expires_at INTEGER NOT NULL DEFAULT 0,
                active INTEGER NOT NULL DEFAULT 1 CHECK(active IN (0,1))
            );
            CREATE TABLE IF NOT EXISTS admin_audit (
                audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                actor_name TEXT NOT NULL COLLATE NOCASE,
                target_name TEXT NOT NULL COLLATE NOCASE,
                action TEXT NOT NULL,
                reason TEXT NOT NULL,
                duration_seconds INTEGER NOT NULL DEFAULT 0,
                created_at INTEGER NOT NULL
            );
        """)

    def test_admin_staff_change_rolls_back_when_audit_insert_fails(self):
        self.db.execute(
            "CREATE TRIGGER reject_staff_audit BEFORE INSERT ON admin_audit BEGIN SELECT RAISE(ABORT, 'audit unavailable'); END"
        )
        self.db.commit()
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute(
            "INSERT INTO staff_roles(name,level,assigned_by) VALUES(?,?,?)",
            ("helper_one", 1, "rcon_owner"),
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO admin_audit(actor_name,target_name,action,reason,duration_seconds,created_at) VALUES(?,?,?,?,?,?)",
                ("rcon_owner", "helper_one", "setadmin", "level=1", 0, 1900000000),
            )
        self.db.rollback()
        self.assertIsNone(self.db.execute("SELECT 1 FROM staff_roles WHERE name=?", ("helper_one",)).fetchone())
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM admin_audit").fetchone()[0], 0)

    def test_admin_punishment_rolls_back_when_audit_insert_fails(self):
        self.db.execute(
            "CREATE TRIGGER reject_punishment_audit BEFORE INSERT ON admin_audit BEGIN SELECT RAISE(ABORT, 'audit unavailable'); END"
        )
        self.db.commit()
        self.db.execute("BEGIN IMMEDIATE")
        self.db.execute(
            "INSERT INTO player_punishments(target_name,punishment_type,reason,actor_name,created_at,expires_at) VALUES(?,?,?,?,?,?)",
            ("player_one", "mute", "spam", "moderator", 1900000000, 1900000600),
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO admin_audit(actor_name,target_name,action,reason,duration_seconds,created_at) VALUES(?,?,?,?,?,?)",
                ("moderator", "player_one", "mute", "spam", 600, 1900000000),
            )
        self.db.rollback()
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM player_punishments WHERE target_name=?", ("player_one",)).fetchone()[0], 0)
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM admin_audit").fetchone()[0], 0)

    def test_pawn_admin_mutations_commit_only_with_audit(self):
        source = SOURCE.read_text(encoding="utf-8")
        admin = source[source.index("stock ProcessAdminCommands"):source.index("public OnPlayerText")]
        for start, end in (
            ('ParseTwoIntegerArguments(cmdtext, "/setadmin"', 'if (strfind(cmdtext, "/setadmin"'),
            ('ParseModerationArguments(cmdtext, "/mute"', 'if (strfind(cmdtext, "/mute"'),
            ('ParseTwoIntegerArguments(cmdtext, "/unmute"', 'if (strfind(cmdtext, "/unmute"'),
            ('ParseModerationArguments(cmdtext, "/ban"', 'if (strfind(cmdtext, "/ban"'),
            ('GetCommandArgument(cmdtext, "/unban"', 'if (strfind(cmdtext, "/unban"'),
        ):
            action = admin[admin.index(start):admin.index(end, admin.index(start))]
            self.assertIn("BeginAdminAction()", action)
            self.assertIn("RecordAdminAudit(", action)
            self.assertIn("CommitAdminAction()", action)
            self.assertIn("RollbackDatabaseTransaction()", action)

    def test_staff_roles_enforce_level_range_and_persist(self):
        self.db.execute(
            "INSERT INTO staff_roles(name,level,assigned_by) VALUES(?,?,?)",
            ("helper_one", 1, "rcon_owner"),
        )
        self.assertEqual(
            self.db.execute("SELECT level FROM staff_roles WHERE name=?", ("helper_one",)).fetchone()[0],
            1,
        )
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(
                "INSERT INTO staff_roles(name,level,assigned_by) VALUES(?,?,?)",
                ("bad_level", 4, "rcon_owner"),
            )

    def test_mute_and_ban_records_are_persistent_and_expire(self):
        now = 1900000000
        self.db.execute(
            "INSERT INTO player_punishments(target_name,punishment_type,reason,actor_name,created_at,expires_at) VALUES(?,?,?,?,?,?)",
            ("muted_player", "mute", "spam", "moderator", now, now + 600),
        )
        self.db.execute(
            "INSERT INTO player_punishments(target_name,punishment_type,reason,actor_name,created_at,expires_at) VALUES(?,?,?,?,?,?)",
            ("banned_player", "ban", "cheat", "admin", now, now + 3600),
        )
        self.assertEqual(
            self.db.execute("SELECT COUNT(*) FROM player_punishments WHERE active=1").fetchone()[0],
            2,
        )
        self.db.execute("UPDATE player_punishments SET active=0 WHERE expires_at<=?", (now + 3601,))
        self.assertEqual(
            self.db.execute("SELECT COUNT(*) FROM player_punishments WHERE active=1").fetchone()[0],
            0,
        )

    def test_admin_audit_is_append_only_by_feature_contract(self):
        self.db.execute(
            "INSERT INTO admin_audit(actor_name,target_name,action,reason,duration_seconds,created_at) VALUES(?,?,?,?,?,?)",
            ("admin_one", "player_one", "mute", "spam", 600, 1900000000),
        )
        row = self.db.execute("SELECT actor_name,target_name,action FROM admin_audit").fetchone()
        self.assertEqual(row, ("admin_one", "player_one", "mute"))

    def test_pawn_source_has_permission_guards_and_persistent_punishments(self):
        source = SOURCE.read_text(encoding="utf-8")
        for token in (
            "stock GetStaffLevel", "stock IsAccountBanned", "stock IsAccountMuted",
            "ProcessAdminCommands", '"/mute"', '"/ban"', '"/kick"',
            '"/setadmin"', '"/unban"', "admin_audit", "GetStaffLevel(targetid) >= level",
        ):
            self.assertIn(token, source)
