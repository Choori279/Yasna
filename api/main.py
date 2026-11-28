"""API Yasna (PoC).

Routes :
- /health : sonde API + base (etape 1)
- /llm/cadrage : appel du modele de cadrage Mistral (etape 4)
"""

import logging
import os

import psycopg2
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

from llm import LLMNonDisponible, cadrage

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


class MessageCadrage(BaseModel):
    """Corps attendu par la route de cadrage."""

    message: str


@app.post("/llm/cadrage")
def llm_cadrage(message: MessageCadrage):
    """Appelle le modele de cadrage (donnees fictives du PoC uniquement)."""
    try:
        reponse = cadrage(message.message)
    except LLMNonDisponible as exc:
        raise HTTPException(status_code=503, detail=str(exc))
    return {"reponse": reponse}
