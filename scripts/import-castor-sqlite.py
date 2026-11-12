"""Import a Castor SQLite backup into an empty, migrated PostgreSQL database.

Run with PGHOST/PGPORT/PGDATABASE/PGUSER (and PGPASSFILE when needed).
The source is opened read-only. The target import runs in one transaction.
"""

import csv
import sqlite3
import subprocess
import sys
import tempfile
from datetime import datetime, timezone
from pathlib import Path


def quote(name):
    return '"' + name.replace('"', '""') + '"'


def convert(value, column_type):
    if value is None:
        return None
    if column_type == "timestamp with time zone":
        if not isinstance(value, int):
            raise ValueError("Expected an integer Unix timestamp in SQLite")
        return datetime.fromtimestamp(value, timezone.utc).isoformat()
    if column_type == "boolean":
        if value not in (0, 1):
            raise ValueError("Expected 0 or 1 for a SQLite boolean")
        return "true" if value else "false"
    return value


def main(source_path):
    source = sqlite3.connect(Path(source_path).resolve().as_uri() + "?mode=ro", uri=True)
    source.execute("BEGIN")
    if source.execute("PRAGMA quick_check").fetchall() != [("ok",)]:
        raise ValueError("SQLite integrity check failed")
    if source.execute("PRAGMA foreign_key_check").fetchone():
        raise ValueError("SQLite backup contains broken foreign keys")

    if not source.execute("SELECT 1 FROM sqlite_schema WHERE name = 'scheduled_casts'").fetchone():
        raise ValueError("Expected a Castor database")

    psql = ["psql", "-X", "-v", "ON_ERROR_STOP=1", "-v", "VERBOSITY=terse"]
    metadata = subprocess.check_output(psql + ["-At", "-F", "\t", "-c", """
        SELECT table_name, column_name, data_type, is_nullable, column_default IS NOT NULL
        FROM information_schema.columns
        WHERE table_schema = 'public' ORDER BY table_name, ordinal_position
    """], text=True)
    columns = {}
    for line in metadata.splitlines():
        table, column, data_type, nullable, has_default = line.split("\t")
        columns.setdefault(table, {})[column] = (data_type, nullable, has_default)

    source_tables = {
        row[0] for row in source.execute(
            "SELECT name FROM sqlite_schema WHERE type = 'table' AND name NOT LIKE 'sqlite_%'"
        )
    } - {"__drizzle_migrations"}
    missing = columns.keys() - source_tables - {"ai_generated_casts"}
    extra = source_tables - columns.keys()
    if missing or extra:
        raise ValueError(f"Table mismatch: missing from SQLite={sorted(missing)}, missing from PostgreSQL={sorted(extra)}")

    # Parents before children. PostgreSQL enforces foreign keys during COPY.
    dependencies = subprocess.check_output(psql + ["-At", "-F", "\t", "-c", """
        SELECT child.relname, parent.relname FROM pg_constraint
        JOIN pg_class child ON child.oid = conrelid
        JOIN pg_class parent ON parent.oid = confrelid
        JOIN pg_namespace ns ON ns.oid = child.relnamespace
        WHERE contype = 'f' AND ns.nspname = 'public'
    """], text=True)
    pending = {table: set() for table in columns}
    for line in dependencies.splitlines():
        child, parent = line.split("\t")
        pending[child].add(parent)
    order = []
    while pending:
        ready = sorted(table for table, parents in pending.items() if not parents & pending.keys())
        if not ready:
            raise ValueError("Cyclic PostgreSQL table dependencies")
        for table in ready:
            del pending[table]
        order.extend(ready)

    with tempfile.TemporaryDirectory(prefix="castor-import-") as tmp:
        with tempfile.TemporaryFile(mode="w+", encoding="utf-8") as commands:
            commands.write("BEGIN;\n")
            for table in order:
                target = "public." + quote(table)
                commands.write(f"LOCK TABLE {target} IN SHARE ROW EXCLUSIVE MODE;\n")
                commands.write(
                    f"DO $$ BEGIN IF EXISTS (SELECT 1 FROM {target}) "
                    "THEN RAISE EXCEPTION 'Target tables must be empty'; END IF; END $$;\n"
                )
                if table not in source_tables:
                    print(f"{table}: absent in SQLite, kept empty")
                    continue

                source_columns = [row[1] for row in source.execute(f"PRAGMA table_info({quote(table)})")]
                target_columns = columns[table]
                extra = set(source_columns) - target_columns.keys()
                required = {
                    col for col, (_, nullable, has_default) in target_columns.items()
                    if nullable == "NO" and has_default == "f"
                }
                if extra or not required <= set(source_columns):
                    raise ValueError(f"Column mismatch for {table}: {sorted(extra | (required - set(source_columns)))}")

                names = ", ".join(map(quote, source_columns))
                csv_file = Path(tmp) / (table + ".csv")
                column_types = [target_columns[col][0] for col in source_columns]
                count = 0
                with csv_file.open("w", newline="", encoding="utf-8") as output:
                    # Always quote non-null fields, including empty strings.
                    writer = csv.writer(output, quoting=csv.QUOTE_NOTNULL, lineterminator="\n")
                    for row in source.execute(f"SELECT {names} FROM {quote(table)}"):
                        writer.writerow([convert(value, kind) for value, kind in zip(row, column_types)])
                        count += 1
                commands.write(f"\\copy {target} ({names}) FROM '{csv_file}' WITH (FORMAT csv)\n")
                commands.write(
                    f"DO $$ BEGIN IF (SELECT count(*) FROM {target}) <> {count} "
                    "THEN RAISE EXCEPTION 'Imported row count mismatch'; END IF; END $$;\n"
                )
            commands.write("COMMIT;\n")
            commands.seek(0)
            subprocess.run(psql, stdin=commands, check=True)
    source.close()


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Usage: python3 scripts/import-castor-sqlite.py /path/to/castor.db (Python 3.12+)")
    main(sys.argv[1])
