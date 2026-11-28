"""API Yasna - point d'entree minimal (etape 1 du PoC).

Une seule route pour l'instant : /health, qui verifie que l'API
arrive a se connecter a la base PostgreSQL.
"""

import logging
import os

import psycopg2
from fastapi import FastAPI, HTTPException

logger = logging.getLogger("uvicorn.error")

app = FastAPI(title="Yasna API")


def _db_connection():
    """Ouvre une connexion vers la base.

    Tout vient de l'environnement (fourni par docker-compose).
    Le mot de passe n'existe pas en dur dans le code.
    """
    return psycopg2.connect(
        host=os.environ.get("DB_HOST", "db"),
        port=os.environ.get("DB_PORT", "5432"),
        dbname=os.environ.get("DB_NAME", "yasna"),
        user=os.environ.get("DB_USER", "yasna"),
        password=os.environ["DB_PASSWORD"],
        connect_timeout=3,
    )


@app.get("/health")
def health():
    """Sonde : 200 si la base repond, 503 sinon."""
    try:
        conn = _db_connection()
    except psycopg2.Error as exc:
        # detail journalise cote serveur uniquement ; la reponse HTTP reste generique
        logger.error("sante : base injoignable : %s", exc)
        raise HTTPException(status_code=503, detail="base injoignable")
    conn.close()
    return {"status": "ok", "database": "ok"}
