#!/usr/bin/env python3
"""Safely migrate legacy REPUBLIK ROLEPLAY SQLite balance constraints.

This tool is intentionally offline: stop the SA-MP server before running it.
It creates a consistent SQLite backup and refuses unknown schemas or invalid data.
"""
from __future__ import annotations

import argparse
import sqlite3
import sys
from pathlib import Path

MAX_BALANCE = 2_000_000_000
EXPECTED_ACCOUNT_COLUMNS = {"name", "salt", "passhash", "cash", "created_at"}
EXPECTED_BANK_COLUMNS = {"name", "balance"}


def columns(connection: sqlite3.Connection, table: str) -> set[str]:
    return {row[1] for row in connection.execute(f'PRAGMA table_info("{table}")')}


def has_balance_checks(connection: sqlite3.Connection) -> bool:
    rows = dict(connection.execute(
        "SELECT name, sql FROM sqlite_master WHERE type='table' "
        "AND name IN ('accounts', 'bank_accounts')"
    ))
    if set(rows) != {"accounts", "bank_accounts"}:
        return False
    normalized = {
        name: "".join((sql or "").lower().split())
        for name, sql in rows.items()
    }
    return (
        "check(cash>=0andcash<=2000000000)" in normalized["accounts"]
        and "check(balance>=0andbalance<=2000000000)" in normalized["bank_accounts"]
    )


def migrate(database: Path) -> str:
    database = database.resolve()
    if not database.is_file():
        raise FileNotFoundError(f"Database tidak ditemukan: {database}")

    backup = database.with_name(database.name + ".pre-balance-migration.bak")
    connection = sqlite3.connect(database, isolation_level=None)
    try:
        integrity = connection.execute("PRAGMA integrity_check").fetchone()
        if not integrity or integrity[0] != "ok":
            raise RuntimeError(f"Database tidak lolos integrity_check: {integrity}")

        tables = {
            row[0] for row in connection.execute(
                "SELECT name FROM sqlite_master WHERE type='table'"
            )
        }
        if not {"accounts", "bank_accounts"}.issubset(tables):
            raise RuntimeError("Schema tidak dikenal: tabel accounts/bank_accounts wajib ada.")

        if has_balance_checks(connection):
            return f"Tidak ada perubahan: batas saldo sudah aktif. Cadangan sebelumnya: {backup if backup.exists() else 'tidak diperlukan'}"

        if backup.exists():
            raise RuntimeError(
                f"File cadangan sudah ada: {backup}. Periksa/arsipkan cadangan tersebut "
                "sebelum menjalankan migrasi ulang."
            )

        if columns(connection, "accounts") != EXPECTED_ACCOUNT_COLUMNS:
            raise RuntimeError("Kolom accounts tidak sesuai schema yang didukung; migrasi dibatalkan.")
        if columns(connection, "bank_accounts") != EXPECTED_BANK_COLUMNS:
            raise RuntimeError("Kolom bank_accounts tidak sesuai schema yang didukung; migrasi dibatalkan.")

        custom_objects = connection.execute(
            "SELECT type, name FROM sqlite_master "
            "WHERE tbl_name IN ('accounts', 'bank_accounts') "
            "AND type IN ('index', 'trigger') AND name NOT LIKE 'sqlite_autoindex_%'"
        ).fetchall()
        if custom_objects:
            raise RuntimeError(
                f"Index/trigger tambahan ditemukan ({custom_objects}); migrasi otomatis dibatalkan."
            )

        invalid_cash = connection.execute(
            "SELECT name, cash FROM accounts WHERE cash < 0 OR cash > ? LIMIT 1",
            (MAX_BALANCE,),
        ).fetchone()
        invalid_bank = connection.execute(
            "SELECT name, balance FROM bank_accounts WHERE balance < 0 OR balance > ? LIMIT 1",
            (MAX_BALANCE,),
        ).fetchone()
        if invalid_cash:
            raise RuntimeError(f"Saldo cash tidak valid pada akun {invalid_cash[0]!r}; data tidak diubah.")
        if invalid_bank:
            raise RuntimeError(f"Saldo bank tidak valid pada akun {invalid_bank[0]!r}; data tidak diubah.")

        # Create a consistent backup only after schema/data validation and
        # immediately before the first write to the live database.
        destination = sqlite3.connect(backup)
        try:
            connection.backup(destination)
        finally:
            destination.close()

        connection.execute("BEGIN IMMEDIATE")
        try:
            connection.execute(
                "CREATE TABLE accounts__new ("
                "name TEXT PRIMARY KEY COLLATE NOCASE, salt TEXT NOT NULL, "
                "passhash TEXT NOT NULL, cash INTEGER NOT NULL DEFAULT 500 "
                "CHECK(cash >= 0 AND cash <= 2000000000), "
                "created_at TEXT DEFAULT CURRENT_TIMESTAMP)"
            )
            connection.execute(
                "INSERT INTO accounts__new(name, salt, passhash, cash, created_at) "
                "SELECT name, salt, passhash, cash, created_at FROM accounts"
            )
            connection.execute(
                "CREATE TABLE bank_accounts__new ("
                "name TEXT PRIMARY KEY COLLATE NOCASE, balance INTEGER NOT NULL DEFAULT 0 "
                "CHECK(balance >= 0 AND balance <= 2000000000))"
            )
            connection.execute(
                "INSERT INTO bank_accounts__new(name, balance) "
                "SELECT name, balance FROM bank_accounts"
            )
            connection.execute("DROP TABLE accounts")
            connection.execute("DROP TABLE bank_accounts")
            connection.execute("ALTER TABLE accounts__new RENAME TO accounts")
            connection.execute("ALTER TABLE bank_accounts__new RENAME TO bank_accounts")
            check = connection.execute("PRAGMA integrity_check").fetchone()
            if not check or check[0] != "ok":
                raise RuntimeError(f"Integrity check setelah migrasi gagal: {check}")
            connection.execute("COMMIT")
        except Exception:
            connection.execute("ROLLBACK")
            raise

        return (
            "Migrasi berhasil: saldo cash/bank kini dibatasi 0..2.000.000.000. "
            f"Cadangan asli: {backup}"
        )
    finally:
        connection.close()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("database", type=Path, help="Path ke scriptfiles/republik.db")
    args = parser.parse_args()
    try:
        print(migrate(args.database))
        return 0
    except Exception as error:
        print(f"ERROR: {error}", file=sys.stderr)
        print("Database asli tidak boleh dihapus. Periksa file cadangan sebelum tindakan manual.")
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
