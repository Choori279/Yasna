# Installation locale (PoC Yasna)

Guide de demarrage du PoC. Les donnees du PoC sont 100 % synthetiques (RGPD).

## Prerequis

- Docker Desktop (WSL2 sous Windows 11) — verifier : `docker compose version`
- Un editeur de texte pour le fichier `.env`
- Optionnel : DBeaver pour explorer la base (`127.0.0.1:5432`)
- Optionnel : une cle API Mistral (console.mistral.ai) pour la fonctionnalite LLM

## 1. Recuperer le code

```
git clone https://github.com/Choori279/Yasna.git
cd Yasna
```

## 2. Configurer les secrets

```
cp .env.example .env
```

Renseigner dans `.env` (ce fichier n'est JAMAIS commite, il est protege par `.gitignore`) :

- `POSTGRES_PASSWORD` et `POSTGRES_READONLY_PASSWORD` : deux mots de passe de ton choix
- `LLM_API_KEY` : ta cle Mistral personnelle — tant qu'elle est vide, la
  fonctionnalite LLM repond `503` avec un message clair, le reste fonctionne

## 3. Demarrer

```
docker compose up -d --build --wait
```

| Service | URL | Role |
|---|---|---|
| Streamlit | http://127.0.0.1:8501 | interface (ne parle qu'a l'API) |
| API | http://127.0.0.1:8000/health | sonde + `POST /llm/cadrage` |
| PostgreSQL | 127.0.0.1:5432 | base (DBeaver, optionnel) |

Conteneurs sains attendus : `docker compose ps`.

## 4. Reinitialiser la base (rejouer le SQL d'initialisation)

L'initdb ne s'execute que sur un volume VIERGE :

```
docker compose down -v
docker compose up -d --build --wait
```

## 5. Arret

```
docker compose down      # conserve le volume (donnees du PoC)
docker compose down -v   # efface aussi les donnees
```

## Securite par defaut

- Tous les ports sont publies sur **127.0.0.1 uniquement** (inaccessibles depuis le reseau local).
- Conteneurs applicatifs en utilisateur **non-root** ; base accessible uniquement via le role lecture seule `yasna_readonly`.
- Aucun secret dans le code, l'historique git ou les journaux.
