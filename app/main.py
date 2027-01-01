import psycopg
from fastapi import FastAPI
from fastapi.responses import JSONResponse

from app.db import get_connection

app = FastAPI(title="Mailtrack")


@app.get("/health")
def health() -> JSONResponse:
    """Say whether the app is running and can reach the database."""
    try:
        with get_connection() as conn:
            conn.execute("SELECT 1")
    except psycopg.OperationalError:
        return JSONResponse(
            status_code=503,
            content={"status": "error", "database": "unreachable"},
        )
    return JSONResponse(content={"status": "ok", "database": "ok"})
