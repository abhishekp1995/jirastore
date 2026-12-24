
import sqlite3
from pathlib import Path

DB_DIR = Path(__file__).resolve().parent
DB_PATH = DB_DIR / "database.db"
SCHEMA_PATH = DB_DIR / "schema.sql"


def initialize_db():
    conn = sqlite3.connect(DB_PATH, timeout=10)

    try:
        conn.execute("PRAGMA journal_mode = WAL")

        with open(SCHEMA_PATH, "r", encoding="utf-8") as file:
            conn.executescript(file.read())

        print("Database initialized successfully!")

    finally:
        conn.close()


if __name__ == "__main__":
    initialize_db()
