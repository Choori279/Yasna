"""Client LLM Yasna - appels Mistral, cle en variable d'environnement.

Regles (cf. Specification_Detaillee) :
- aucune cle en dur ; jamais loguee, jamais renvoyee dans une reponse ;
- minimisation : seuls le prompt systeme fixe et le message utilisateur
  sont envoyes (aucune ligne de base vers le LLM sans pseudonymisation) ;
- un modele par tache : LLM_MODEL_CADRAGE pour le cadrage (phase 1) ;
- PoC : API Mistral standard, autorisee uniquement car les donnees sont
  fictives. En production, un fournisseur qualifie SecNumCloud serait
  exige (drapeau LLM_PROVIDER_SECNUMCLOUD, a venir).
"""

import logging
import os

import requests

logger = logging.getLogger("uvicorn.error")

DEFAULT_BASE_URL = "https://api.mistral.ai"
DEFAULT_MODEL_CADRAGE = "mistral-large-latest"

SYSTEM_PROMPT_CADRAGE = (
    "Tu es l'assistant de cadrage de Yasna, un PoC d'aide a l'analyse et au "
    "nettoyage de bases de donnees metier pour des administrations. "
    "Les donnees du PoC sont 100% fictives. Reponds en francais, de facon "
    "concise et structuree."
)


class LLMNonDisponible(Exception):
    """Levee quand le LLM n'est pas disponible (config absente ou reseau)."""


def _config():
    """Lit la configuration LLM dans l'environnement. Echoue sans cle."""
    cle = os.environ.get("LLM_API_KEY", "").strip()
    if not cle:
        raise LLMNonDisponible("LLM_API_KEY manquante (voir .env.example)")
    base_url = os.environ.get("LLM_BASE_URL", DEFAULT_BASE_URL).rstrip("/")
    modele = os.environ.get("LLM_MODEL_CADRAGE", DEFAULT_MODEL_CADRAGE)
    return base_url, cle, modele


def cadrage(message: str) -> str:
    """Appelle le modele de cadrage et renvoie le texte de sa reponse."""
    base_url, cle, modele = _config()
    try:
        reponse = requests.post(
            f"{base_url}/v1/chat/completions",
            headers={"Authorization": f"Bearer {cle}"},
            json={
                "model": modele,
                "messages": [
                    {"role": "system", "content": SYSTEM_PROMPT_CADRAGE},
                    {"role": "user", "content": message},
                ],
            },
            timeout=30,
        )
    except requests.RequestException as exc:
        # l'exception requests ne contient pas la cle ; journal serveur uniquement
        logger.error("LLM : echec d'appel : %s", exc)
        raise LLMNonDisponible("LLM injoignable") from exc

    if reponse.status_code != 200:
        # corps tronque au journal ; ni la cle ni les en-tetes ne sont exposes
        logger.error("LLM : HTTP %s : %s", reponse.status_code, reponse.text[:300])
        raise LLMNonDisponible(f"LLM a repondu HTTP {reponse.status_code}")

    try:
        contenu = reponse.json()["choices"][0]["message"]["content"]
    except (ValueError, KeyError, IndexError) as exc:
        # reponse non conforme au contrat d'API : erreur propre, pas de 500
        logger.error("LLM : reponse inattendue : %s", exc)
        raise LLMNonDisponible("reponse LLM inattendue") from exc
    if isinstance(contenu, list):
        # certains modeles renvoient des blocs types (reflexion + texte) :
        # ne renvoyer que le texte final au client
        contenu = "".join(
            bloc.get("text", "") for bloc in contenu if bloc.get("type") == "text"
        )
    return contenu
