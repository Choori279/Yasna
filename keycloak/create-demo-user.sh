#!/bin/bash
# Cree (ou verifie) l'utilisateur de demo yasna-demo dans le realm yasna.
# Les mots de passe viennent du .env : rien de secret dans ce fichier ni dans git.
# Utile apres une recreation du conteneur keycloak (base H2 interne, mode dev).
set -e
cd "$(dirname "$0")/.."
set -a; source .env; set +a
python - <<'PY'
import os, json, ssl, urllib.request, urllib.parse
ctx = ssl.create_default_context(); ctx.check_hostname = False; ctx.verify_mode = ssl.CERT_NONE
BASE = "https://127.0.0.1:8443"

def post(url, payload, token=None, form=True):
    if form:
        data = urllib.parse.urlencode(payload).encode(); ct = "application/x-www-form-urlencoded"
    else:
        data = json.dumps(payload).encode(); ct = "application/json"
    headers = {"Content-Type": ct}
    if token: headers["Authorization"] = "Bearer " + token
    req = urllib.request.Request(url, data=data, headers=headers)
    try:
        r = urllib.request.urlopen(req, context=ctx, timeout=15); return r.status, json.loads(r.read())
    except urllib.error.HTTPError as e:
        return e.code, {}

st, tok = post(f"{BASE}/realms/master/protocol/openid-connect/token",
    {"grant_type": "password", "client_id": "admin-cli",
     "username": os.environ["KEYCLOAK_ADMIN"], "password": os.environ["KEYCLOAK_ADMIN_PASSWORD"]})
assert st == 200 and "access_token" in tok, f"jeton admin KO ({st}) : verifier KEYCLOAK_ADMIN* dans .env"

st, _ = post(f"{BASE}/admin/realms/yasna/users",
    {"username": "yasna-demo", "enabled": True, "email": "demo@example.org",
     "firstName": "Demo", "lastName": "Yasna",
     "credentials": [{"type": "password", "value": os.environ["DEMO_USER_PASSWORD"], "temporary": False}]},
    token=tok["access_token"], form=False)
print("utilisateur demo :", "cree (201)" if st == 201 else f"HTTP {st} (409 = deja existant)")

st, r = post(f"{BASE}/realms/yasna/protocol/openid-connect/token",
    {"grant_type": "password", "client_id": "yasna-streamlit",
     "client_secret": os.environ["KEYCLOAK_CLIENT_SECRET"],
     "username": "yasna-demo", "password": os.environ["DEMO_USER_PASSWORD"]})
print("verification login :", "OK - jeton recu" if st == 200 and "access_token" in r else f"ECHEC ({st})")
PY
