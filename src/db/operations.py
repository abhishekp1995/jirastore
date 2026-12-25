import sqlite3
from contextlib import contextmanager
from pathlib import Path

from db import sql_queries as sq

DB_DIR = Path(__file__).resolve().parent
DB_PATH = DB_DIR / "database.db"

@contextmanager
def get_connection():
    conn = sqlite3.connect(DB_PATH, timeout=10)
    conn.row_factory = sqlite3.Row

    try:
        yield conn
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()

def create_jira(jira_id, problem_statement, system, status, dev_assigned, jira_url):
    with get_connection() as conn:
        conn.execute(sq.queries["insert_jira"],(jira_id, problem_statement, system, status, dev_assigned, jira_url))

def get_jira(jira_id):
    with get_connection() as conn:
        return conn.execute(sq.queries["select_jira"],(jira_id,)).fetchone()

def update_jira(jira_id, problem_statement, system, status, dev_assigned):
    with get_connection() as conn:
        cursor = conn.execute(sq.queries["update_jira"], (problem_statement, system, status, dev_assigned, jira_id))
        return cursor.rowcount

def search_jira(problem_statement=None, system=None, status=None, date_from=None, date_to=None):
    keyword = f"%{problem_statement}%" if problem_statement else None
    params = (problem_statement, keyword, system, system, status, status, date_from, date_from, date_to, date_to)
    with get_connection() as conn:
        return conn.execute(sq.queries["search_jira"],params).fetchall()