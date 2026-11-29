# Yasna - État du projet et prochaines étapes

> Document de contexte à destination de l'agent de code local. À déposer à la racine du repo (par ex. `CONTEXTE_PROJET.md`) et à maintenir à jour à la fin de chaque session de travail. L'agent doit le lire au démarrage de chaque session.

**Dernière mise à jour : 29/11/2026**

## 1. Vue d'ensemble

Yasna est un PoC (preuve de concept) dont l'objectif est de valider un flux fonctionnel, pas la performance. Le PoC est né d'un besoin social (accompagnement de bénéficiaires) et s'inscrit dans un contexte RGPD : **données de test synthétiques uniquement**.

Architecture cible :

- **API** : FastAPI (Python)
- **Interface** : Streamlit, branchée sur l'API
- **Base de données** : PostgreSQL 17 (conteneur Docker)
- **LLM** : API Mistral (0 calcul lourd local)
- **Orchestration** : Docker Compose

Stack choisie et validée : Postgres est pertinent pour un PoC (SQL standard + couche ORM = transférable vers Oracle/SQL Server). Ne pas rouvrir ce choix.

## 2. État d'avancement au 28/11/2026

### Fait

- **Documentation projet poussée sur GitHub** : Brief_Mistral_V2, Document_Projet_v1.3, Specification_Detaillee, References_Techniques, Schemas_Parcours, README, LICENSE, dossier REFERENCES - SECU & RGPD.
- **Squelette Docker minimal en place** :
  - `docker-compose.yml` : service `db` (postgres:17-alpine), variable de mot de passe par interpolation `${POSTGRES_PASSWORD}`, volume nommé `pgdata`, publication du port 5432 **sur 127.0.0.1 uniquement** (usage DBeaver, optionnel).
  - Healthcheck sur `db` : `pg_isready`, avec `interval`/`timeout`/`retries` explicites.
  - `restart: unless-stopped` sur `db`.
  - Pattern secrets : `.env` (dans `.gitignore`, jamais commité) + `.env.example` (commité).
- **Montée en compétences Docker du porteur du projet : terminée et validée** (concepts : images/conteneurs, volumes nommés vs bind mounts, réseau Docker, DNS par nom de service, healthchecks, restart policies, interpolation compose). Ce socle n'est plus à retravailler.
- **Étape 1 terminée et validée (28/11/2026)** :
  - `api/` : FastAPI minimal (`main.py`), route `/health` qui vérifie la connexion à la base (200 si OK, 503 sinon), configuration 100 % variables d'environnement.
  - `api/Dockerfile` : dépendances copiées avant le code (cache de couches) ; `requirements.txt` avec versions épinglées (fastapi 0.115.6, uvicorn 0.34.0, psycopg2-binary 2.9.10), conforme aux Références Techniques.
  - Service `api` dans le compose : `depends_on: db` avec `condition: service_healthy`, port 8000 publié sur 127.0.0.1 uniquement.
  - `.env.example` commité (modèle du pattern secrets) ; `.gitignore.txt` corrigé en `.gitignore` (protection de `.env` devenue effective, vérifiée via `git status`).
  - Validation machine passée : `docker compose config` sans erreur, `up -d --build --wait` sain (db et api), `curl http://127.0.0.1:8000/health` → `{"status":"ok","database":"ok"}`.
- **Étape 2 terminée et validée (28/11/2026)** :
  - `db/init/01_roles.sh` : crée le rôle LOGIN `yasna_readonly`, mot de passe lu dans l'environnement (un `.sql` ne peut pas lire une variable d'env, d'où ce petit script shell, commité exécutable).
  - `db/init/02_schema.sql` : table `beneficiaires` (minimisation RGPD : pas de NIR, pas d'adresse), `GRANT SELECT` uniquement, `default_transaction_read_only = on` et `statement_timeout = 5s` sur le rôle, seed synthétique de 11 lignes (emails @example.org) avec 5 anomalies injectées documentées en fin de fichier — mini liste de référence ; le jeu complet avec CDC PARINDIE reste à construire en phase 2 du parcours.
  - Compose : montage `./db/init:/docker-entrypoint-initdb.d:ro` ; **l'API se connecte maintenant avec `yasna_readonly`** au lieu du superuser (exigence ANSSI BDD-02 du dépôt : compte applicatif distinct, pas de superutilisateur).
  - Validation machine passée : volume recréé via `down -v` (il était prouvé vide : aucune relation, aucun utilisateur applicatif), initdb jouée, table + rôle + 11 lignes vérifiés, `SELECT` OK et `INSERT` refusé en `SET ROLE yasna_readonly`, `/health` → HTTP 200 en tant que `yasna_readonly`.
  - `.gitattributes` ajouté ensuite (`*.sh` et `*.sql` forcés en LF) : les scripts d'init avaient été écrits en CRLF par Windows, d'où l'échec `/bin/bash^M: bad interpreter` du premier initdb.
- **Étape 3 terminée et validée (28/11/2026)** :
  - `streamlit/app.py` : page minimale avec bouton « Vérifier l'API » — Streamlit ne parle qu'à l'API (`API_URL` fournie par le compose, DNS interne Docker), jamais directement à la base.
  - `streamlit/Dockerfile` + `requirements.txt` épinglés (streamlit 1.41.1, requests 2.32.3), headless, dépendances copiées avant le code.
  - Compose : service `streamlit`, `depends_on: api`, port 8501 publié sur 127.0.0.1 uniquement ; `.gitkeep` retiré (dossier désormais occupé).
  - Validation machine passée : image construite, `up -d --wait` sain (db, api, streamlit), page `http://127.0.0.1:8501` → 200, `/health` de l'API joignable depuis le conteneur streamlit.
- **Étape 4 terminée et validée (28/11/2026)** :
  - `api/llm.py` : client Mistral — config 100 % env (`LLM_BASE_URL`, `LLM_API_KEY`, `LLM_MODEL_CADRAGE`), appel `/v1/chat/completions`, timeout 30 s, journalisation sans la clé ni les en-têtes ; un modèle par tâche (pattern de la spec, `LLM_MODEL_CADRAGE` pour la phase 1).
  - `api/main.py` : route `POST /llm/cadrage` — erreurs LLM → 503 générique, jamais de clé dans la réponse ni les journaux. Entrée bornée : message limité à 4000 caractères (validation pydantic, rejet 422) — application du skill du dépôt `security-and-hardening` (toute entrée externe validée à la frontière).
  - `api/requirements.txt` : requests 2.32.3 (épinglé) ; Dockerfile corrigé (`COPY . .` — il ne copiait que `main.py`, d'où un crash au démarrage).
  - Points de vigilance de la revue traités : `/health` sans détail psycopg2 dans la réponse (journalisé côté serveur), dollar-quoting du mot de passe dans `01_roles.sh`, `.gitattributes` corrigé (ligne 2 invalide + couverture élargie).
  - Validation machine passée : conteneurs sains, `/health` → 200, `/llm/cadrage` sans clé → 503 avec message clair, appel Mistral avec clé factice → 401 « Invalid API Key » (réseau + format de requête corrects ; reste la clé personnelle dans `.env`).
- **Étape 5 terminée et validée (28/11/2026)** :
  - Relectures finales (skills `code-review-and-quality` + `security-and-hardening`) ; robustesse LLM (réponse non conforme → erreur propre au lieu d'un 500).
  - Conteneurs en utilisateur non-root `appuser` (ANSSI ARCH-05), vérifié (`id -u` = 1000 sur api et streamlit) ; `.dockerignore` dans les deux images (jamais de `.env` ni de venv dans les contextes de build).
  - `INSTALL.md` : guide d'installation locale + lien depuis le README.
  - Pattern secrets vérifié : `.env` jamais apparu dans l'historique git, aucun secret en dur, variables interpolées partout.
- **Étape 6 terminée et validée (28/11/2026 — ajout lié au développement)** :
  - Entrée unique : `https://127.0.0.1` (nginx, TLS auto-signé, headers de sécurité, redirection HTTP→HTTPS) — Streamlit n'a plus de port direct, l'authentification OIDC est obligatoire.
  - OIDC générique : Keycloak (realm `yasna` importé, secret client par variable d'environnement, HTTPS natif 8443) + oauth2-proxy (session + websockets).
  - LLM : clé personnelle ajoutée par le porteur — `/llm/cadrage` répond 200 ; correction du client (réponses en blocs réflexion+texte → seul le texte final est renvoyé).
  - Validation machine passée : 6 conteneurs sains ; **parcours OIDC complet rejoué en headless** (entrée → login Keycloak → callback → session → page Streamlit authentifiée 200) ; la cause de l'erreur 500 initiale (issuer épinglé par Keycloak à l'URL vue navigateur) corrigée via `KC_HOSTNAME` + mode manuel oauth2-proxy.
- **CDC PARINDIE reçu et analysé (29/11/2026)** :
  - `JDD/PARINDIE_CDC_v3.2.docx` : cahier des charges fictif France Travail (FT-DSI-PARINDIE-2026-03, v3.2, avril 2026, 13 sections) — documentation d'entrée du parcours métier. Dossier `JDD/` laissé non suivi (non commité).
  - Texte extrait et analysé. **Règles métier chiffrées** (futur référentiel de la phase cadrage) : calcul AJ = max(40,4 % × SJR + 12,62 € ; 57 % × SJR), plafond 75 % du SJR, plancher 31,97 € (droits complets) / 20,40 € (partiels), dégressivité −30 % à partir du 183e jour si SJR > 4 855,62 €/mois (exceptions : >57 ans, RQTH, licenciement éco avec PSE homologué ≤ 18 mois), durées 730/913/1 095 j selon âge et affiliation, rechargement ≥ 88 h (150 h annexes VIII/X, contentieux en cours).
  - **Catalogue d'anomalies legacy documentées (§6 du CDC)** à reproduire dans le seed : ALLOCATAIRES (champ âge figé, civilités non normalisées 'M'/'MME'/'1'/'2'/'99'/NULL, identifiants hétérogènes : 8 chiffres ALEX vs 12 alphanumériques DIANE), DROITS (lien sans clé étrangère vers ALLOCATAIRES, montants brut/net sans règle de dérivation), VERSEMENTS (14 statuts hétérogènes 'PAYE'/'OK'/'KO'/'0'/'1'/'2'/'99'..., montants négatifs), RATTRAPAGES (pas de clé primaire, motif texte libre, liens orphelins), PERIODES_EMPLOI (salaires en francs pré-2002 non convertis). Typologie officielle §8.1 : doublons ~2,3 %, erreur SJR ~1,8 %, erreur durée ~0,7 %, erreur statut ~0,4 %.
  - **Incohérences volontaires du CDC** (pièges à faire repérer par l'IA de cadrage) : logs 10 ans (§5.3) vs sauvegardes 1 an (§9.3), Oracle 11g en fin de support mais interopérabilité « non précisée », coefficient 2026 « non encore arrêté », tests prévus en production (§11.1), « trimestre validé » explicitement non défini (glossaire).
- **Étape 7 réalisée par une seconde session agent (29/11/2026)** — committée (`5843894`) et poussée par cette session ; revue faite par l'agent CLI :
  - `db/init/03_parindie_schema.sql` : 6 tables PARINDIE (`allocataires`, `periodes_emploi`, `droits`, `versements`, `rattrapages`, `anomalies_detectees`), 8 types ENUM, FK + CHECK + index, 2 vues (`vue_droits_actifs`, `vue_versements_a_traiter`), fonction `calculer_age` ; table `beneficiaires` (étape 2) conservée pour compatibilité.
  - `db/init/04_parindie_data.sql` : jeu synthétique (21 allocataires dont régimes spéciaux, travailleur handicapé, senior > 57 ans ; 24 périodes d'emploi ; 21 droits ; 24 versements ; 4 rattrapages) + 9 anomalies injectées tracées dans `anomalies_detectees`.
  - `PARINDIE_BDD_DOCUMENTATION.md` : documentation du schéma.
  - Validation machine (faite par l'autre session) : conteneurs healthy après replay, 7 tables créées, lecture `yasna_readonly` OK / écriture refusée, `/health` OK.
  - **Points de vigilance de la revue (non bloquants, à trancher avant la phase métier)** :
    1. Choix « état cible » plutôt que « état legacy » : ENUM + CHECK + FK normalisent ce que le CDC §6 présente comme désordre legacy (14 statuts hétérogènes, pas de clé étrangère, rattrapages sans clé primaire) — certaines anomalies du CDC ne peuvent plus être simulées ; la démonstration reposera sur les 9 anomalies injectées.
    2. `anomalies_detectees` pré-remplie avec les 9 anomalies déjà « détectées par systeme » : l'outil Yasna « redétectera » ce qui est déjà marqué — prévoir de vider cette table au replay ou de la réserver au suivi post-analyse.
    3. Écart commit/réalité : la fonction `calculer_allocation_journaliere` (formule CDC §4.1) est annoncée dans le message de commit `5843894` mais absente du code (seule `calculer_age` existe).
    4. L'affirmation « coordonnées bancaires stockées sous forme de hash » ne correspond à rien dans le schéma (aucun champ bancaire ; le rejet bancaire est simulé par un motif).
    5. Alignement incertain `anomalies_detectees` ↔ lignes (l'anomalie A5 « SJR sans période de référence » pointe le droit 12 alors que le cas visible est le droit 17 / Future Corp, salaire_brut_total 0).
    6. `ON DELETE CASCADE` sur toutes les FK : pratique en PoC, à requestionner en production (supprimer un allocataire effacerait ses versements).

### Pas encore fait

- La fonction `calculer_allocation_journaliere` (formule CDC §4.1 : max(40,4 % × SJR + 12,62 € ; 57 % × SJR), plafond, plancher) : annoncée au commit `5843894` mais absente du code — à livrer avec les règles de calcul (dégressivité, rechargement) en phase métier.
- Les 8 phases métier du parcours (cadrage figé, analyse SELECT contrôlée, revue décisionnelle…) : le socle technique est prêt (étapes 1-6) et le socle données l'est désormais (étape 7), la fonctionnalité métier reste à construire.
- À savoir : l'utilisateur de démo (`yasna-demo`) vit dans la base interne H2 de Keycloak (mode dev) et disparaît si le conteneur est recréé — utiliser l'auto-inscription ou relancer `bash keycloak/create-demo-user.sh`.

## 3. Roadmap de la phase CONSTRUCTION

> Révision du 28/11/2026 : l'étape 6 est un **ajout lié au développement** — elle découle des points de vigilance de la revue de sécurité (headers, authentification), éléments prévus par la spécification mais absents de la roadmap initiale.

### Étape 1 (terminée et validée le 28/11/2026) : squelette + API minimale

1. Arborescence : `api/`, `streamlit/` (vide pour l'instant), vérifier `.gitignore` (`.env` déjà présent).
2. Service `api` dans le compose : `build: ./api`, `depends_on: db` avec `condition: service_healthy` (premier healthcheck applicatif), port 8000 publié sur 127.0.0.1 uniquement.
3. FastAPI minimal : route `/health` qui vérifie la connexion à la base via `DB_HOST=db` (DNS interne Docker, ne passe pas par le port publié). Mot de passe uniquement via variable d'environnement.
4. Dockerfile simple dans `api/` : copier les fichiers de dépendances **avant** le code (cache de couches).

**Validation** : `docker compose config` sans erreur, `docker compose up -d --wait` sain, `curl http://127.0.0.1:8000/health` répond OK.

### Étape 2 (terminée et validée le 28/11/2026) : SQL d'initialisation

- Fichier `.sql` dans `/docker-entrypoint-initdb.d/` monté dans `db` : création du schéma métier + rôle applicatif `yasna_readonly` (principe du moindre privilège, cohérent avec le dossier REFERENCES - SECU & RGPD).
- Données de seed : synthétiques uniquement.
- Attention : initdb ne s'exécute que sur un volume vierge (`down -v` puis `up` pour rejouer).

### Étape 3 (terminée et validée le 28/11/2026) : Streamlit

- Service `streamlit` branché sur l'API (jamais directement sur la base).
- Port publié sur 127.0.0.1 uniquement.

### Étape 4 (terminée et validée le 28/11/2026) : intégration LLM

- Appel à l'API Mistral depuis `api/` (clé API en variable d'environnement, jamais commitée).

### Étape 5 (terminée et validée le 28/11/2026) : fiabilisation

- Relectures complètes (skills du dépôt `code-review-and-quality` + `security-and-hardening`).
- Durcissement conteneurs : utilisateur `appuser` non-root dans les images api et streamlit (ANSSI ARCH-05), vérifié en machine (`id -u` = 1000) ; `.dockerignore` dans les deux images (jamais de `.env` ni de venv dans les contextes de build).
- README d'installation : `INSTALL.md` (prérequis, secrets, démarrage, réinitialisation de la base) + lien depuis le README.
- Vérification finale du pattern secrets : `.env` jamais apparu dans l'historique git, aucun secret en dur dans le code, variables interpolées depuis `.env` partout.
- Validation machine passée : conteneurs sains, `/health` → 200, page Streamlit → 200.

### Étape 6 (terminée et validée le 28/11/2026 — ajout lié au développement) : reverse proxy nginx + authentification OIDC

Ajout lié au développement, issu des points de vigilance de la revue (headers de sécurité, authentification) : la spécification met ces éléments dans le périmètre PoC, la roadmap initiale (étapes 1-5) ne les prévoyait pas.

1. Service `nginx` (nginx:1.27-alpine) : entrée unique `https://127.0.0.1` — TLS auto-signé (`nginx/gen-cert.sh`, dossier `certs/` gitigné), redirection HTTP→HTTPS, headers de sécurité (HSTS, CSP, X-Frame-Options, X-Content-Type-Options, Referrer-Policy), websockets streamlit, port 443 sur 127.0.0.1 uniquement.
2. Service `keycloak` (26.3) : OIDC générique — aucun fournisseur codé en dur (production : IdP de l'administration ou ProConnect). Realm `yasna` importé au démarrage (`--import-realm`), secret client injecté par variable d'environnement (substitution `${...}` du realm JSON — vérifiée), HTTPS natif sur 8443 (même certificat que nginx) pour des pages de login/inscription accessibles au navigateur.
3. Service `oauth2-proxy` (v7.6.0) : session OIDC devant streamlit — le port direct 8501 n'est plus publié, l'authentification est obligatoire.
4. Choix techniques notables :
   - healthcheck keycloak sans curl (image minimaliste) = test TCP bash sur 8080, port qui n'accepte les connexions qu'après l'import du realm ;
   - `proxy_redirect` nginx : la redirection OIDC pointait vers l'URL interne `keycloak:8080` (irrésoluble pour le navigateur) → réécrite vers l'URL publiée ;
   - **issuer OIDC** (cause de l'erreur 500 initiale) : Keycloak épingle l'issuer des jetons selon la session de login (vue navigateur) — corrigé via `KC_HOSTNAME=https://127.0.0.1:8443` + oauth2-proxy en mode manuel (`skip-oidc-discovery` : issuer = URL navigateur, token/JWKS = DNS interne) ;
   - email : `verifyEmail: false` dans le realm + `emailVerified` sur le compte démo (pas de SMTP en PoC) ;
   - cookies oauth2-proxy volumineux → buffers proxy nginx élargis (sinon 502 « upstream sent too big header »).

**Validation machine passée** : 6 conteneurs sains ; discovery OIDC 200 (interne + publié) ; jeton client_credentials (secret valide) ; utilisateur démo `yasna-demo` créé et authentifié ; **parcours OIDC complet rejoué en headless** : entrée → login Keycloak → callback → session → page Streamlit authentifiée (200) ; HTTP→HTTPS 301 ; 5 headers de sécurité présents.

### Étape 7 : données métier PARINDIE (terminée le 29/11/2026 — réalisée par une seconde session agent)

Ajout lié au développement (29/11/2026) : le CDC PARINDIE v3.2 a été reçu dans `JDD/` et analysé ; il devient la source du jeu de données métier et du référentiel de cadrage. La construction a été déléguée à une seconde session agent (décision du porteur) : réalisée, committée (`5843894`) et poussée par cette session, puis revue par l'agent CLI (points de vigilance en section 2).

- Livré : 6 tables PARINDIE + 8 types ENUM + FK/CHECK/index + 2 vues + `calculer_age` (`db/init/03_parindie_schema.sql`) ; jeu synthétique complet + 9 anomalies injectées et tracées (`db/init/04_parindie_data.sql`) ; `PARINDIE_BDD_DOCUMENTATION.md`. Table `beneficiaires` conservée.
- Impact : le replay du schéma nécessite un `down -v` (réinitialisation base + session Keycloak).
- Reste de l'étape : la fonction `calculer_allocation_journaliere` (formule CDC §4.1) — annoncée mais non livrée, à coupler aux règles de calcul (dégressivité §4.3, rechargement §4.5) en phase métier.

## 4. Règles de travail (important)

- **Deux sessions agents travaillent en parallèle sur ce dépôt** (depuis le 29/11/2026) : vérifier `git status` / `git log` juste avant toute action git ; ne jamais `git add -A` ni `git add .` — ajouter uniquement des fichiers nommés ; `git fetch` avant chaque push ; ne pas toucher aux fichiers en cours dans l'autre session.
- **Le porteur du projet débute** : expliquer chaque fichier créé ou modifié, pas de changement massif non expliqué.
- Il **lit chaque diff** avant d'accepter : proposer des changements ciblés et lisibles, pas des rewrites complets.
- Valider machine avant de déclarer une étape finie : `docker compose config` puis `up -d --wait`.
- Secrets : jamais de mot de passe ni clé en dur. Toujours interpolation compose `${...}` depuis `.env`, `.env` jamais commité.
- Ports publiés sur `127.0.0.1` uniquement (jamais `0.0.0.0`).
- Base de données : volume nommé (pas de bind mount) pour des raisons de fsync/permissions/perf.
- Ne pas supprimer ou réécrire la documentation existante ni le dossier REFERENCES - SECU & RGPD.
- Commits : petits, message explicite, pas de secret dans l'historique.

## 5. Environnement

- Windows 11, Docker Desktop (WSL2), DBeaver disponible côté hôte (localhost:5432).
- Repo : `C:\Users\kevin\Yasna`, git poussé sur GitHub.
- Travail du 28/11/2026 : étapes 1 à 6 terminées et validées sur la branche de dev `vibe/poc-etapes-1-2-2af435` (rebasée sur `main`, commits de dev uniquement), poussées sur origin — PR de dev ouverte. La clé Mistral a été ajoutée par le porteur : le LLM répond. Prochain chantier : les phases métier du parcours (phase 1 : cadrage).
- Usage : le porteur travaille avec un agent CLI local, l'état du projet est suivi dans sa Knowledge Vibe (ce document en est le pendant technique pour l'agent).