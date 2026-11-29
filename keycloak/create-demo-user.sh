#!/bin/bash
# Cree (ou verifie) l'utilisateur de demo yasna-demo dans le realm yasna.
# Les mots de passe viennent du .env : rien de secret dans ce fichier ni dans git.
# Utile apres une recreation du conteneur keycloak (base H2 interne, mode dev).
set -e
cd "$(dirname "$0")/.."
set -a; source .env; set +a

# Attendre keycloak : le listener HTTPS (8443) ouvre APRES le healthcheck TCP
# (8080), et le premier demarrage dure environ une minute. 24 essais de 5 s.
TOKEN=""
for i in $(seq 1 24); do
    TOKEN=$(python - <<'PY' 2>/dev/null || true
import os, json, ssl, urllib.request, urllib.parse
ctx = ssl.create_default_context(); ctx.check_hostname = False; ctx.verify_mode = ssl.CERT_NONE
def post(url, payload):
    data = urllib.parse.urlencode(payload).encode()
    req = urllib.request.Request(url, data=data, headers={"Content-Type": "application/x-www-form-urlencoded"})
    try:
        r = urllib.request.urlopen(req, context=ctx, timeout=10); return r.status, r.read()
    except urllib.error.HTTPError as e: return e.code, e.read()
    except Exception: return 0, b""
st, raw = post("https://127.0.0.1:8443/realms/master/protocol/openid-connect/token",
    {"grant_type": "password", "client_id": "admin-cli",
     "username": os.environ["KEYCLOAK_ADMIN"], "password": os.environ["KEYCLOAK_ADMIN_PASSWORD"]})
if st == 200:
    print(json.loads(raw)["access_token"])
PY
)
    [ -n "$TOKEN" ] && break
    echo "keycloak pas pret, nouvelle tentative ($i/24)..."
    sleep 5
done
[ -n "$TOKEN" ] || { echo "ECHEC : keycloak injoignable (verifier KEYCLOAK_ADMIN* dans .env et les logs)"; exit 1; }

# Creer l'utilisateur : 201 = cree, 409 = deja existant.
CODE=$(python - <<PY
import os, json, ssl, urllib.request
ctx = ssl.create_default_context(); ctx.check_hostname = False; ctx.verify_mode = ssl.CERT_NONE
payload = json.dumps({"username": "yasna-demo", "enabled": True, "email": "demo@example.org",
    "emailVerified": True,
    "firstName": "Demo", "lastName": "Yasna",
    "credentials": [{"type": "password", "value": os.environ["DEMO_USER_PASSWORD"], "temporary": False}]}).encode()
req = urllib.request.Request("https://127.0.0.1:8443/admin/realms/yasna/users", data=payload,
    headers={"Content-Type": "application/json", "Authorization": "Bearer $TOKEN"})
try:
    r = urllib.request.urlopen(req, context=ctx, timeout=10); print(r.status)
except urllib.error.HTTPError as e: print(e.code)
PY
)
echo "creation utilisateur demo : HTTP $CODE (201 = cree, 409 = deja existant)"

# Preuve de bout en bout : obtenir un jeton avec les identifiants du .env.
python - <<PY
import os, json, ssl, urllib.request, urllib.parse
ctx = ssl.create_default_context(); ctx.check_hostname = False; ctx.verify_mode = ssl.CERT_NONE
data = urllib.parse.urlencode({"grant_type": "password", "client_id": "yasna-streamlit",
    "client_secret": os.environ["KEYCLOAK_CLIENT_SECRET"],
    "username": "yasna-demo", "password": os.environ["DEMO_USER_PASSWORD"]}).encode()
req = urllib.request.Request("https://127.0.0.1:8443/realms/yasna/protocol/openid-connect/token",
    data=data, headers={"Content-Type": "application/x-www-form-urlencoded"})
try:
    r = urllib.request.urlopen(req, context=ctx, timeout=10)
    assert "access_token" in json.loads(r.read())
    print("verification login : OK - jeton recu")
except Exception as e:
    print("verification login : ECHEC", e)
PY
