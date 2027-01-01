import psycopg

from app.config import settings


def get_connection() -> psycopg.Connection:
    """Open a new connection to Postgres. The caller must close it."""
    return psycopg.connect(settings.database_url)
