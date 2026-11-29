#!/bin/bash
# Yasna - creation du role applicatif lecture seule (etape 2).
# Execute par l'image postgres lors de l'initialisation d'un volume VIERGE.
# Pourquoi un script .sh et pas un .sql : un fichier .sql ne peut pas lire
# une variable d'environnement ; le mot de passe doit venir du .env, jamais en dur.
set -e

if [ -z "${POSTGRES_READONLY_PASSWORD}" ]; then
    echo "ERREUR : variable POSTGRES_READONLY_PASSWORD manquante (voir .env.example)" >&2
    exit 1
fi

# dollar-quoting ($yasna$...$yasna$) : le mot de passe ne peut pas casser
# la chaine SQL, meme s'il contenait une apostrophe.
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<EOSQL
CREATE ROLE yasna_readonly LOGIN PASSWORD \$yasna\$${POSTGRES_READONLY_PASSWORD}\$yasna\$;
EOSQL

echo "Role yasna_readonly cree."
