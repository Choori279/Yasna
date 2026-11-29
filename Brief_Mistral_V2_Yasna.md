# Brief V2 — Mise à jour de la documentation Yasna

Ce brief **remplace** les messages précédents, qui n'ont pas été appliqués : le dernier commit de la branche date de la première passe. Il regroupe toutes les décisions prises depuis.

## Règles de travail

1. Branche `docs/revue-securite-coherence`. Ne pousse rien sur `main`.
2. **Ordre imposé** : la partie A (skills) d'abord, poussée et vérifiée, puis les parties B à H.
3. Modifie chaque document **en entier** et vérifie qu'aucune ligne n'est coupée au milieu d'un mot.
4. N'invente aucun chiffre ni aucune source. Ce qui reste ouvert est marqué `À COMPLÉTER`.
5. À la fin : pousse, puis donne la liste des commits créés et la sortie de la vérification de la partie A.

---

## A. Skills : à refaire uniquement avec des commandes git (terminal obligatoire)

Les fichiers de `.claude/` ont été corrompus lors du premier déplacement : lignes coupées, fichiers tronqués, scripts qui ne compilent plus. Refais le déplacement **sans jamais lire ni réécrire le contenu d'un fichier** :

```bash
git rm -r -q .claude
git checkout main -- SKILLS/CODE
mkdir -p .claude/skills .claude/vendor
for d in SKILLS/CODE/*/; do n=$(basename "$d"); case $n in plugins|licenses) git mv "$d" ".claude/vendor/$n";; *) git mv "$d" ".claude/skills/$n";; esac; done
git rm -q -f SKILLS/CODE/README.md
git commit -m "fix(P5): déplacement des skills à l'identique (git mv)"
```

**Vérification obligatoire avant push** : `git diff -M --name-status main HEAD -- .claude SKILLS/CODE` ne doit afficher **que** des lignes commençant par `R100`. Sans accès à un terminal git, ne fais rien sur cette partie et signale-le.

Ne touche plus au dossier `.claude/` ensuite.

---

## B. Corrections de forme

1. `Yasna_PoC_Specification_Detaillee.md` : supprime les retours à la ligne parasites qui coupent des mots (lignes 21, 36, 62, 94, 118, 144). La ligne 36 casse le tableau du périmètre.
2. Document Projet, sous-titre : remplace « prototype terminé » par « reprise du développement ».
3. PoC, phase 3 : retire la mention de l'échantillon configurable envoyé au LLM. L'échantillon sert uniquement à l'affichage pour les utilisateurs. Il n'est jamais envoyé au LLM sans pseudonymisation.

---

## C. Rôles et circuit de validation (remplace la « double validation MOA + technique »)

À appliquer dans les 4 documents et le README.

### Trois rôles
| Rôle | Profil réel | Droits |
|---|---|---|
| **Opérationnel** | Chargé de qualité des données, MOE applicative, analyste de données (pas un agent d'instruction) | Phases 1 à 7 : cadrage, analyse, SELECT sur petit échantillon. Ne peut pas générer d'UPDATE. |
| **Décideur** | MOA propriétaire des données (responsable métier de l'application) ; éventuellement un responsable technique selon l'organisation | Valide le contexte métier figé (phase 2), revoit les propositions, les valide ou les refuse, déclenche la génération de l'UPDATE. |
| **Administrateur** | Équipe technique / exploitation de l'administration | Comptes et rôles, connexion BDD, paramétrage du circuit de validation, arrêt d'urgence. MFA obligatoire. N'est pas utilisé au quotidien. |

### Parcours après la phase 7
SELECT OK sur l'échantillon → proposition transmise au(x) Décideur(s) → revue → **validée** (génération du script UPDATE + rollback) ou **refusée avec motif** (retour à l'Opérationnel).

### Circuit de validation paramétrable par projet
Le circuit **reproduit le processus de validation réel de l'organisation**. Il est recueilli lors du cadrage avec la MOA et la DSI, puis paramétré par l'Administrateur à l'initialisation du projet (phase 2) :
- nombre de validations distinctes requises (1 ou 2) ;
- rôle ou profil exigé pour chaque validation (ex. MOA seule, ou MOA + responsable technique) ;
- auto-validation (un Décideur valide sa propre proposition) : autorisée ou interdite.

**Valeurs par défaut** : 1 validation par un Décideur, auto-validation **interdite**. Toute modification du circuit est réservée à l'Administrateur et journalisée.

### Règles
- **Dossier de revue** : besoin, SELECT, COUNT total des lignes concernées, extrait d'échantillon, modification envisagée en langage clair, triggers concernés.
- **UPDATE lié au SELECT validé** : le code réutilise la clause WHERE du SELECT validé (sqlglot), le LLM ne génère que la partie SET. Vérification par le code.
- **Responsabilité** : Yasna s'arrête à la génération du script. L'en-tête du script indique les valideurs, l'horodatage, le hash du SELECT validé et la mention « Exécution hors Yasna, sous la responsabilité de l'exécutant ». Supprime l'étape « validation après génération du script ».
- **Exemple** : remplace « passer les valeurs NULL à 0 dans la table des montants » par « normaliser le format des numéros de téléphone ». Ajoute en note : « Remplacer NULL par 0 sur un montant transforme "inconnu" en "aucun droit" : seule la MOA peut trancher. »

Mets à jour : tableau des rôles, flowchart, diagrammes de séquence, tableau « qui fait quoi », mapping des risques, critères de succès du PoC.

---

## D. Machine à états (Schémas)

Refais-la selon le nouveau parcours : Cadrage → ContexteValidé → Connecté → Lié → Suggestions → Besoin → SelectOK → EnRevue → Validé → ScriptsGénérés → [*].
Ajoute :
- EnRevue → Besoin (refus avec motif) ;
- SelectOK → [*] (fin sans modification) ;
- un état ArretUrgence accessible depuis tous les états.

---

## E. Cible client

- Cible : **grandes administrations et organismes publics** disposant d'applications développées en interne et d'équipes techniques (caisses de sécurité sociale, ministères, opérateurs de l'État).
- Document Projet sections 1, 3, 5 et README : retire « adapté aux collectivités » et « outil léger, abordable et adapté aux collectivités ».
- Ajoute pourquoi les collectivités ne sont pas visées en priorité : elles utilisent surtout des progiciels d'éditeurs dont elles ne maîtrisent pas le schéma, et une modification directe en base peut faire perdre le support de l'éditeur.
- Feuille de route : un adaptateur pour un SGBD legacy (DB2 / Oracle) devient la priorité n°1 après le PoC. SGBD prioritaire : `À COMPLÉTER`.
- Checklist « base saine » : tout code spécifique à PostgreSQL reste dans `db_adapters/postgresql`, jamais ailleurs.

---

## F. Chemin vers la production (nouvelle section du Document Projet, après la section 6)

- Étapes : PoC sur données fictives → copie de recette → pré-production → production.
- Prérequis avant toute connexion à une base contenant des données réelles : homologation de sécurité (RGS) de l'administration, accord du DPO, AIPD réalisée par l'administration, déploiement de Yasna dans le réseau de l'administration, flux sortant vers le fournisseur LLM qualifié SecNumCloud documenté et autorisé.
- **Kit d'homologation** fourni par Yasna : schéma d'architecture, cartographie des flux de données (ce qui part vers le LLM, ce qui reste), mesures de sécurité appliquées (renvoi au référentiel ANSSI du dépôt), matrice des rôles et du circuit de validation, éléments pour l'AIPD. À ajouter aux livrables de la feuille de route.

---

## G. Dossier de changement (sortie de la phase 8)

Yasna produit un dossier de changement prêt à déposer dans le processus de l'administration, pas seulement un script :
- scripts UPDATE + rollback (avec l'en-tête défini en C) ;
- fiche de changement : besoin, périmètre, COUNT des lignes, triggers et effets de bord, procédure d'exécution, procédure de retour arrière, tests à passer en recette avant mise en production.

L'exécution reste hors Yasna, par l'exploitation de l'administration, selon son propre processus de changement.

---

## H. Décisions tranchées (remplace les `À COMPLÉTER` correspondants)

| Sujet | Décision |
|---|---|
| Licence | **EUPL-1.2**. Ajoute le fichier `LICENSE` (texte officiel EUPL v1.2 en français, interoperable-europe.ec.europa.eu) et mets à jour le README. |
| Modèles | Un modèle par tâche : `LLM_MODEL_CADRAGE`, `LLM_MODEL_SQL`, `LLM_MODEL_EMBEDDING`. PoC : **Mistral Large 4** par défaut. Ajoute au PoC un banc de comparaison pour la génération SQL : Large 4, Medium 3.5, Codestral. En production, le modèle doit être disponible sur l'offre SecNumCloud retenue. Fenêtre de contexte : à relever dans la documentation Mistral du modèle retenu. |
| Pipeline du PoC | **Pipeline simplifié confirmé** (5 étapes, 2 appels LLM). Les 4 agents restent la cible post-PoC. |
| Taux de détection | Anomalies injectées trouvées / anomalies injectées : **≥ 80 %**. Ajoute le taux de fausses alertes (cible `À COMPLÉTER`). |
| Durées de conservation | Toutes paramétrables, valeur fixée par le responsable de traitement ou son DPO (RET-01). Valeurs par défaut : journal d'audit **6 mois à 1 an** (repère CNIL, RET-07) ; échantillon : **aucune persistance** après la session ; table de backup et logs du fournisseur LLM : `TODO(RGPD) : à valider par le DPO`. |
| Reverse proxy | **nginx**. |
| Authentification | **OIDC générique** (aucun fournisseur codé en dur). PoC : Keycloak en conteneur. Production : fournisseur d'identité de l'administration ou ProConnect. |
| Contrôle de dérive | Tolérance par défaut **0** (tout écart de comptage annule la transaction), paramétrable par projet. |
| Seuil EXPLAIN | Paramétrable, valeur par défaut à calibrer pendant le PoC (`À COMPLÉTER`). |
| Promesse de valeur | Remplace « de plusieurs mois à quelques semaines » par « accélération de l'analyse et de la production des scripts ; gain à mesurer pendant le PoC ». Ajoute aux critères de succès : temps entre l'expression du besoin et le script validé, comparé à la méthode actuelle (`À COMPLÉTER : référence`). |
| Marché (§5) | Supprime les phrases chiffrées non sourcées. Garde l'analyse qualitative. |

## Restent ouverts (garder `À COMPLÉTER`)
Qualification AI Act, contenu détaillé du paquet AIPD, cible de fausses alertes, SGBD prioritaire, seuil EXPLAIN, durée de la table de backup et des logs fournisseur (DPO).

## Critères de fin
- [ ] Partie A vérifiée : uniquement des `R100`
- [ ] Plus aucune mention de « double validation MOA + technique » imposée, ni de « local par défaut », ni de « collectivités » comme cible
- [ ] Les 4 documents cohérents entre eux (rôles, parcours, machine à états)
- [ ] Diagrammes Mermaid vérifiés
- [ ] Liste des commits + sortie de la vérification A fournies
