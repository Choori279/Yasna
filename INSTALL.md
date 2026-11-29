# Installation locale (PoC Yasna)

Guide de demarrage du PoC. Les donnees du PoC sont 100 % synthetiques (RGPD).

## Architecture

```
Navigateur → nginx (TLS + headers de securite) → oauth2-proxy (OIDC) → Streamlit → API → PostgreSQL (lecture seule)
                                                        ↕
                                                   Keycloak (OIDC generique, aucun fournisseur code en dur)
```

L'interface n'est accessible qu'apres authentification : le port direct de
Streamlit (8501) n'est plus publie.

## Prerequis

- Docker Desktop (WSL2 sous Windows 11) — verifier : `docker compose version`
- OpenSSL, inclus dans Git Bash (pour le certificat TLS)
- Optionnel : DBeaver (`127.0.0.1:5432`), cle API Mistral (console.mistral.ai)

## 1. Recuperer le code

```
git clone https://github.com/Choori279/Yasna.git
cd Yasna
```

## 2. Certificat TLS auto-signe (une seule fois)

```
bash nginx/gen-cert.sh
```

Genere `nginx/certs/yasna.crt` + `yasna.key` (dossier gitignore : la cle
privee ne part pas dans git). Le navigateur affichera un avertissement de
securite (certificat auto-signe, normal pour un PoC local) : accepter
l'exception pour `127.0.0.1`.

## 3. Configurer les secrets

```
cp .env.example .env
```

Renseigner dans `.env` (ce fichier n'est JAMAIS commite) :

- `POSTGRES_PASSWORD` et `POSTGRES_READONLY_PASSWORD` : deux mots de passe au choix
- `LLM_API_KEY` : ta cle Mistral personnelle (sans elle, la route LLM
  repond 503 avec un message clair, le reste fonctionne)
- `KEYCLOAK_ADMIN_PASSWORD`, `KEYCLOAK_CLIENT_SECRET`,
  `OAUTH2_PROXY_COOKIE_SECRET`, `DEMO_USER_PASSWORD` : valeurs aleatoires
  (generees a l'installation de la branche de dev ; a regenerer sinon)

## 4. Demarrer

```
docker compose up -d --build --wait
```

Le premier demarrage de Keycloak prend environ une minute (import du realm).

| Service | URL | Role |
|---|---|---|
| nginx | **https://127.0.0.1** | entree principale (TLS, authentification) |
| Keycloak | https://127.0.0.1:8443 | login / inscription / console d'admin |
| API | http://127.0.0.1:8000/health | sonde + `POST /llm/cadrage` (usage local) |
| PostgreSQL | 127.0.0.1:5432 | base (DBeaver, optionnel) |

Tous les ports sont publies sur **127.0.0.1 uniquement**.

## 5. Se connecter

- Ouvrir **https://127.0.0.1** : redirection vers la page de login Keycloak.
- Compte de demo : `yasna-demo`, mot de passe = `DEMO_USER_PASSWORD` dans `.env`.
  - Ce compte vit dans la base interne de Keycloak (mode dev) : il disparait
    si le conteneur est recree. Le recree avec `bash keycloak/create-demo-user.sh`,
    ou inscris-toi via le bouton « S'inscrire » (auto-inscription activee pour le PoC).
- Console d'administration Keycloak : `https://127.0.0.1:8443/admin/`
  (`KEYCLOAK_ADMIN` / `KEYCLOAK_ADMIN_PASSWORD`).

## 6. Reinitialiser la base (rejouer le SQL d'initialisation)

L'initdb ne s'execute que sur un volume VIERGE :

```
docker compose down -v
docker compose up -d --build --wait
```

## 7. Arret

```
docker compose down      # conserve les volumes (donnees du PoC)
docker compose down -v   # efface aussi les donnees
```

## Securite par defaut

- Tous les ports sont publies sur **127.0.0.1 uniquement** (inaccessibles depuis le reseau local).
- Tout le trajet navigateur est en **HTTPS** (HSTS actif) ; le backchannel OIDC reste interne au reseau Docker.
- Conteneurs applicatifs en utilisateur **non-root** ; base accessible uniquement via le role lecture seule `yasna_readonly`.
- Headers de securite (CSP, X-Frame-Options, X-Content-Type-Options, Referrer-Policy).
- Aucun secret dans le code, l'historique git ou les journaux.
