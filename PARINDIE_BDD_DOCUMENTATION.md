# PARINDIE - Base de Données de Calcul et de Versement des Allocations Chômage

## Vue d'ensemble

Ce document décrit la base de données PARINDIE implémentée dans le cadre du PoC Yasna, basée sur le **Cahier des Charges PARINDIE v3.2 (Avril 2026)**.

## Architecture

### Tables principales (6 tables basées sur CDC Section 6)

| Table | Description | Enregistrements |
|-------|-------------|-----------------|
| `allocataires` | Référentiel allocataire | 21 |
| `periodes_emploi` | Periodes d'emploi (base SJR) | 24 |
| `droits` | Ouvertures de droits | 21 |
| `versements` | Paiements | 24 |
| `rattrapages` | Régularisations | 4 |
| `anomalies_detectees` | Tracking anomalies | 9 |

### Table existante conservée
| `beneficiaires` | Table PoC initial | 11 |

## Sécurité

- Rôle `yasna_readonly` : lecture seule sur toutes les tables
- Transaction read-only activée
- Pas de données sensibles (NIR, adresses complètes)
- Standardisation des valeurs via ENUM

## Données de Test

- 21 allocataires (dont régimes spéciaux, travailleurs handicapés, seniors)
- 9 anomalies injectées documentées
- Données 100% synthétiques (emails @example.org)

## Fichiers

- `db/init/03_parindie_schema.sql` : Schéma PARINDIE
- `db/init/04_parindie_data.sql` : Données synthétiques

## Validation

- docker compose up -d --wait : tous conteneurs healthy
- API /health : OK
- yasna_readonly peut lire toutes les tables
- yasna_readonly ne peut pas écrire (read-only transaction)
