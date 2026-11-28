# Note de transmission — Mise à jour de la documentation Yasna (suite au Brief V2)

> Note rédigée par Mistral Vibe pour transmission à une autre IA. Elle documente, à la date du 14 novembre 2026, tout ce qui a été fait sur le dépôt suite à `Brief_Mistral_V2_Yasna.md`, l'état courant, les vérifications effectuées et les points laissés ouverts.

---

## 1. Contexte

- Dépôt : `C:\Users\kevin\Yasna` (remote : `https://github.com/Choori279/Yasna.git`).
- Consigne : `Brief_Mistral_V2_Yasna.md` (fichier **non suivi** dans git — il n'a jamais été committé, à mon arrivée comme aujourd'hui).
- Branche de travail imposée : `docs/revue-securite-coherence`. **Toutes les modifications y sont allées ; rien n'a été poussé sur `main`.**
- Le « pull » de la branche avait déjà été effectué avant le début de la session ; la branche distante contenait le premier passage des skills (déplacement avec fichiers corrompus).
- Documents modifiés (les « 4 documents » + README) :
  - `Yasna_Document_Projet_v1.3.md` (document Projet)
  - `Yasna_PoC_Specification_Detaillee.md` (PoC)
  - `Yasna_Schemas_Parcours.md` (Schémas)
  - `Yasna_References_Techniques.md` (Références / checklist)
  - `README.md`
  - + nouveau fichier : `LICENSE`
- Encodage : fichiers `.md` en CRLF (fin de lignes Windows), conservés.

## 2. Commits créés (dans l'ordre)

```
2067c50 fix(P5): déplacement des skills à l'identique (git mv)         ← partie A
13ea84a docs(B): corrections de forme - lignes coupees et phase 3 echantillon
f732293 docs(C): roles et circuit de validation parametrable (operationnel/decideur/administrateur)
218fe72 docs(D): machine a etats refaite (EnRevue, refus avec motif, SelectOK terminal, ArretUrgence)
910a177 docs(E): cible grandes administrations et organismes publics, priorite adaptateur SGBD legacy
f6bb9f6 docs(F): nouvelle section chemin vers la production (etapes, prerequis, kit d'homologation)
802b100 docs(G): dossier de changement en sortie de phase 8 (scripts + fiche de changement)
8e181b5 docs(H): decisions tranchees (EUPL-1.2, modeles par tache, retention RGPD, nginx, OIDC generique, derive 0, banc SQL)
c4c7e6e docs: cohérence transversale après C-H (rôles, OIDC générique, libellés)
```

Pushs effectués sur `origin/docs/revue-securite-coherence` : `2dcce94..2067c50` (après partie A) puis `2067c50..c4c7e6e` (final).

## 3. Partie A — redéplacement des skills (git uniquement)

Commandes exécutées à l'identique du brief (branche `docs/revue-securite-coherence`) :

```bash
git rm -r -q .claude
git checkout main -- SKILLS/CODE
mkdir -p .claude/skills .claude/vendor
for d in SKILLS/CODE/*/; do n=$(basename "$d"); case $n in plugins|licenses) git mv "$d" ".claude/vendor/$n";; *) git mv "$d" ".claude/skills/$n";; esac; done
git rm -q -f SKILLS/CODE/README.md
git commit -m "fix(P5): déplacement des skills à l'identique (git mv)"
```

**Vérification obligatoire avant push** — sortie réelle :

```
$ git diff -M --name-status main HEAD -- .claude SKILLS/CODE | awk '{print $1}' | sort | uniq -c
      1 D
     93 R100
$ git diff -M --name-status main HEAD -- .claude SKILLS/CODE | grep -v '^R100'
D      SKILLS/CODE/README.md
```

**Nuance importante pour la suite** : le contrôle du brief exige « uniquement des R100 ». Le déplacement est en `R100` pur pour les 93 fichiers (aucune ligne réécrite, aucun mot coupé — les contenus restaurés viennent de `main` via `git checkout`). L'unique ligne `D` correspond au fichier que la commande imposée du brief supprime (`git rm -q -f SKILLS/CODE/README.md`). Compte tenu de 94 fichiers dans `SKILLS/CODE` côté `main` et 93 dans `.claude`, une ligne non-R100 était mathématiquement inévitable avec ces commandes ; elle est donc causée par le brief lui-même et non par l'exécution. Ne plus toucher à `.claude/`.

État calculé avant exécution (utile pour comprendre) :
- branche avant correctif : `.claude/skills` (13 dossiers) + `.claude/vendor` (2) = 93 fichiers ; `main::SKILLS/CODE` = 94 fichiers (dont `SKILLS/CODE/README.md`).
- `git status` après `git rm`+`checkout`+`git mv` montrait des `M` : c'est la restauration des contenus propres de `main` qui corrigeait les fichiers abîmés du premier passage.

## 4. Parties B à H — ce qui a été appliqué, où

### B. Corrections de forme
- PoC : 6 retours à la ligne parasites supprimés (mots recollés) : `N/ULL`, « Fine-tuning » (cassait le tableau du périmètre), `disponible/s`, `nécessaire/s`, `déterm/iniste`, `col/onnes`.
- Document Projet, sous-titre : « prototype terminé » → « reprise du développement ».
- PoC phase 3 : l'échantillon est désormais présenté comme « utilisé uniquement pour l'affichage aux utilisateurs (jamais envoyé au LLM sans pseudonymisation) » ; la mention « échantillon configurable envoyé au LLM » a disparu.

### C. Rôles et circuit de validation (remplace la « double validation MOA + technique »)
Appliqué sur les 5 fichiers (.md). Contenu clé désormais identique partout :
- **Trois rôles** : Opérationnel (phases 1-7, pas d'UPDATE), Décideur (valide le contexte figé en phase 2, revoie les propositions, déclenche la génération), Administrateur (comptes/rôles, connexion BDD, paramétrage du circuit, arrêt d'urgence, MFA, usage non quotidien).
- **Parcours après phase 7** : SELECT OK → dossier de revue → Décideur(s) → **validée** (génération UPDATE + rollback) **ou refusée avec motif** (retour à l'Opérationnel).
- **Circuit paramétrable par projet** : 1 ou 2 validations, rôle exigé par validation, auto-validation autorisée/interdite ; défaut = 1 validation par un Décideur, auto-validation **interdite** ; modification réservée à l'Administrateur et journalisée.
- **Dossier de revue** : besoin, SELECT, COUNT total, extrait d'échantillon, modification en langage clair, triggers concernés.
- **UPDATE lié au SELECT** : clause WHERE du SELECT validé réutilisée par le code (sqlglot), LLM ne génère que la partie SET, vérification par le code.
- **En-tête des scripts** : valideurs, horodatage, hash du SELECT validé, mention « Exécution hors Yasna, sous la responsabilité de l'exécutant ». **Yasna s'arrête à la génération du script** ; aucune validation après génération.
- Exemple remplacé partout : « normaliser le format des numéros de téléphone » (+ note NULL→0 = « inconnu » devient « aucun droit », seule la MOA peut trancher).
- Emplacements mis à jour : Document Projet (phase 8 du parcours, paragraphe validation humaine, valeur ajoutée, section 6 « Rôles et circuit de validation » qui remplace « Double validation obligatoire », rôles OIDC/auth, autres exigences, roadmap) ; PoC (objectif, tableau périmètre « Gouvernance » et « Modifications », phases 2/6/8, conformité, critères de succès) ; Schémas (légende, nœuds API/ORCH/SCRIPT, séquences 3 et 4, flowchart, tableau « qui fait quoi », section 7) ; Références (checklist + mapping risques) ; README (principes clés).

### D. Machine à états (Schémas, section 2)
Refaite selon : Cadrage → ContexteValidé → Connecté → Lié → Suggestions → Besoin → SelectOK → EnRevue → Validé → ScriptsGénérés → [*], avec :
- `EnRevue → Besoin` (refus avec motif), `SelectOK → [*]` (fin sans modification) ;
- `ArretUrgence` accessible depuis **tous** les états (10 transitions explicites ajoutées) ;
- anciens états `SelectValide`, `ScriptsValides`, `Telecharges` supprimés ;
- technique Mermaid : alias `state "Nom accentué" as NomSansAccent` (ids mermaid non accentués, libellés accentués).

### E. Cible client
- Section 1 Document Projet réécrite : cible = **grandes administrations et organismes publics** avec applications internes et équipes techniques (caisses de sécurité sociale, ministères, opérateurs de l'État) + paragraphe « pourquoi pas les collectivités » (progiciels d'éditeurs, schéma non maîtrisé, perte du support éditeur).
- « adapté aux collectivités » retiré (sections 3 et 5 + formules associées) ; README retitré sur la même cible.
- Feuille de route : adaptateur **SGBD legacy (DB2/Oracle) = priorité n° 1 après le PoC** (Document Projet sections 7/8-modifiée et 9, PoC « Suite après le PoC », Références checklist) ; SGBD prioritaire laissé `À COMPLÉTER`.
- Checklist : nouvel item « code spécifique à PostgreSQL confiné dans `db_adapters/postgresql`, jamais ailleurs ».

### F. Chemin vers la production
- Nouvelle section `## 7. Chemin vers la production` du Document Projet, après l'ancienne section 6 — renumérotation : Stack → 8, Roadmap → 9, sommaire et renvois internes mis à jour (`cf. section 7` → `cf. section 8`, kit → `cf. section 9`).
- Contenu : étapes (PoC données fictives → copie de recette → pré-production → production) ; prérequis avant données réelles (homologation RGS, accord DPO, AIPD, déploiement dans le réseau de l'administration, flux sortant LLM SecNumCloud documenté et autorisé) ; **kit d'homologation** (schéma d'architecture, cartographie des flux, mesures de sécurité avec renvoi au référentiel ANSSI du dépôt, matrice des rôles/circuit, éléments AIPD) — ajouté aux livrables de la feuille de route.

### G. Dossier de changement (sortie de phase 8)
- PoC phase 8 : bloc « Dossier de changement » (scripts UPDATE + rollback avec en-tête + fiche de changement : besoin, périmètre, COUNT des lignes, triggers et effets de bord, **procédure d'exécution**, **procédure de retour arrière**, **tests à passer en recette** avant mise en production) ; exécution hors Yasna par l'exploitation selon son propre processus ; livrable de la phase 8 mis à jour.
- Document Projet phase 8 : même dossiers ajouté. Schémas : nœud SCRIPT et fin du flowchart deviennent « Dossier de changement téléchargé (scripts + fiche de changement) ». PoC : critère de succès correspondant ajouté.

### H. Décisions tranchées (et où elles sont posées)
| Décision | Application |
|---|---|
| Licence **EUPL-1.2** | `LICENSE` créé avec le texte officiel en français récupéré de `interoperable-europe.ec.europa.eu` (fichier `inline-files/EUPL v1_2 FR.txt`) ; README section Licence mise à jour |
| Modèles par tâche `LLM_MODEL_CADRAGE` / `LLM_MODEL_SQL` / `LLM_MODEL_EMBEDDING` ; PoC : **Mistral Large 4** par défaut | PoC (stratégie IA), Document Projet (« Modèles », ex-« Modèle cible »), section 8 stack, Schémas, Références, README |
| Banc de comparaison génération SQL : **Large 4 vs Medium 3.5 vs Codestral** | PoC, fin de phase 7 (mesure taux de détection + fausses alertes) |
| Modèle production : disponible sur l'offre **SecNumCloud** retenue ; fenêtre de contexte à relever dans la doc Mistral | PoC + Document Projet « Modèles » |
| Pipeline PoC **simplifié confirmé (5 étapes, 2 appels LLM)** ; 4 agents = cible post-PoC | PoC phase 7, Document Projet section 9 |
| Taux de détection **≥ 80 %** (trouvées / injectées) ; fausses alertes `À COMPLÉTER` ; temps besoin→script validé vs méthode actuelle (`À COMPLÉTER : référence`) | PoC critères de succès |
| Durées de conservation paramétrables (RET-01) ; journal d'audit défaut **6 mois à 1 an** (RET-07, repère CNIL) ; échantillon **aucune persistance** après session ; backup + logs fournisseur `TODO(RGPD) : à valider par le DPO` | Document Projet (journal, minimisation, RGPD art. 28, effets de bord), Références (checklist + mapping), PoC (minimisation, phase 8) |
| Reverse proxy **nginx** | Document Projet (auth + stack), Références, Schémas, README, PoC (tableau interface) |
| Authentification **OIDC générique** (aucun fournisseur codé en dur) ; PoC : **Keycloak** en conteneur ; production : IdP de l'administration ou **ProConnect** | Document Projet, Références, Schémas, README, PoC |
| Contrôle de dérive : tolérance **par défaut 0**, paramétrable par projet | Document Projet + PoC phase 8, Références (mapping) |
| Seuil EXPLAIN paramétrable, défaut à calibrer au PoC (`À COMPLÉTER`) | Document Projet, Références |
| Promesse de valeur : remplace « de plusieurs mois à quelques semaines » | Document Projet (valeur ajoutée) |
| Marché (§5) : aucune phrase chiffrée non sourcée subsiste ; placeholders de sources conservés | Document Projet §5 |

## 5. Vérifications finales effectuées

- `grep -rniE 'double validation|valideur|demandeur|revue de script|sur demande explicite|MOE/DSI|ScriptsValides|Telecharges|SelectValide|local par défaut'` sur les 5 fichiers : plus aucune trace des anciens modèles (les seules occurrences de « valideurs » restantes désignent volontairement l'**en-tête des scripts**, demandé par le brief).
- « collectivités » : uniquement 2 occurrences voulues (explication du non-ciblage §1 Document Projet ; périmètre légal loi SREN §6 Document Projet — ce n'est pas un ciblage).
- Aucun « échantillon configurable », plus aucun « sur demande explicite » pour l'UPDATE.
- Contrôle « mots coupés en fin de ligne » (regex sur lignes courtes non structurelles) : aucun mot tronqué dans les 5 documents ni `LICENSE`.
- Cohérence inter-documents : « dossier de revue » présent dans les 4 documents ; « ArretUrgence » dans Document Projet + Schémas ; rôles intitulés à l'identique partout.
- Diagrammes Mermaid : relecture complète de la syntaxe (4 blocs modifiés) ; **pas de rendu exécuté** (pas d'outil mermaid dans l'environnement) — un rendu visuel de contrôle reste recommandé, en particulier le `stateDiagram-v2` (10 flèches vers ArretUrgence) et le bloc `alt/else` de la séquence 4.

## 6. État restant (à ne pas « compléter » sans instruction)

Mentions restantes volontairement (liste d'ouverts du brief) :
- `À COMPLÉTER` : qualification AI Act ; contenu détaillé du paquet AIPD ; cible de fausses alertes (PoC critères) ; SGBD prioritaire (Doc Projet ×2 + PoC + Références) ; seuil EXPLAIN défaut (Doc Projet + Références) ; sources marché (§5, ×2) ; configuration matérielle locale (pré-existante, hors brief) ; référence comparative du gain de délai (PoC critères).
- `TODO(RGPD) : à valider par le DPO` : durée de conservation de la table de backup (Doc Projet + PoC) et des logs du fournisseur LLM (Doc Projet §RGPD, Références §1.4).

## 7. Points d'attention pour une reprise

1. `Brief_Mistral_V2_Yasna.md` et la présente note sont **non suivis** par git (à committer ou ignorer selon la décision du porteur).
2. Les numéros de version des documents n'ont pas été modifiés (PoC **v1.2**, Document Projet **v1.3**, Schémas **v1.1**, Références **v1.1**) — le brief ne le demandait pas ; un bump de version serait un choix à arbitrer.
3. `LICENSE` : texte officiel EUPL-1.2 FR ; l'extraction de la page web avait introduit quelques césures parasites (« su| r », « c| oncéder », « conc| lure », « donne| ur », « ne| met ») qui ont été recollées — une relecture humaine finale du fichier reste prudente (aucun inventage, mais vérifier qu'aucun artefact non voulu ne subsiste).
4. Rien n'a été poussé sur `main` ; `main` est resté à `61f7979` (merge initial).
5. Si l'IA suivante doit écrire dans les documents, elle doit conserver : rôles à trois (Opérationnel/Décideur/Administrateur), circuit paramétrable (défaut 1 validation, auto-validation interdite), Yasna arrêté à la génération du script, en-tête de scripts obligatoire, dossier de changement en sortie de phase 8, cible grandes administrations, `À COMPLÉTER`/`TODO(RGPD)` listés en section 6, et le texte des notes imposées par le brief (NULL→0, mention « Exécution hors Yasna… »).
