"""Interface Yasna - point de depart (etape 3 du PoC).

Regle d'architecture : Streamlit parle UNIQUEMENT a l'API, jamais
directement a la base. L'adresse de l'API vient de l'environnement
(API_URL, fournie par le compose via le DNS interne Docker).
"""

import os

import requests
import streamlit as st

API_URL = os.environ.get("API_URL", "http://api:8000")

st.set_page_config(page_title="Yasna")

st.title("Yasna - PoC")
st.caption("Analyse securisee de bases de donnees metier. Interface branchee sur l'API Yasna.")

st.subheader("Sante du systeme")

if st.button("Verifier l'API"):
    try:
        reponse = requests.get(f"{API_URL}/health", timeout=5)
    except requests.RequestException as exc:
        st.error(f"API injoignable : {exc}")
    else:
        if reponse.status_code == 200:
            st.success(f"API et base operationnelles : {reponse.json()}")
        else:
            st.error(f"L'API a repondu {reponse.status_code} : {reponse.text}")

st.subheader("Etapes suivantes")

st.markdown(
    """
- Etape 4 : integration du LLM (API Mistral, cote API uniquement)
- Etape 5 : fiabilisation transverse (README, relectures, secrets)
"""
)
