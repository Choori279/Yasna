#!/bin/bash
# Genere un certificat TLS auto-signe pour le PoC (nginx/certs/).
# Le dossier certs/ est gitignore : la cle privee ne part jamais dans git.
# Note : "//CN=..." (double slash) — necessaire sous Git Bash/Windows, dont
# la couche MSYS transforme un argument commencant par / en chemin disque.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$DIR/certs"
openssl req -x509 -newkey rsa:2048 -sha256 -days 825 -nodes \
  -keyout "$DIR/certs/yasna.key" \
  -out "$DIR/certs/yasna.crt" \
  -subj "//CN=127.0.0.1" \
  -addext "subjectAltName=IP:127.0.0.1,DNS:localhost"
echo "Certificat genere : nginx/certs/yasna.crt (+ yasna.key)"
