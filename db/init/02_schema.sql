-- ============================================================
-- Yasna - initialisation de la base (etape 2)
-- Execute par l'image postgres au premier demarrage d'un VOLUME VIERGE.
-- Pour rejouer : docker compose down -v  puis  docker compose up -d --wait
-- Donnees 100 % synthetiques (RGPD) : aucune donnee reelle ici.
-- ============================================================

-- ------------------------------------------------------------
-- 1) Table metier prioritaire du PoC (cf. Specification_Detaillee) :
--    beneficiaires d'aides sociales.
--    Minimisation RGPD : pas de numero de securite sociale, pas d'adresse
--    postale - uniquement les champs necessaires au parcours.
-- ------------------------------------------------------------
CREATE TABLE beneficiaires (
    id                    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom                   VARCHAR(80)  NOT NULL,
    prenom                VARCHAR(80)  NOT NULL,
    date_naissance        DATE,
    telephone             VARCHAR(20),
    email                 VARCHAR(120),
    ville                 VARCHAR(80),
    code_postal           VARCHAR(5),
    type_aide             VARCHAR(50)  NOT NULL,
    montant_aide          NUMERIC(10,2),
    date_ouverture_droits DATE,
    statut                VARCHAR(20)  NOT NULL DEFAULT 'actif',
    date_maj              TIMESTAMP    NOT NULL DEFAULT now(),
    CONSTRAINT chk_statut CHECK (statut IN ('actif', 'suspendu', 'clos'))
);

-- ------------------------------------------------------------
-- 2) Droits du role applicatif : lecture seule, moindre privilege
--    (coherent avec REFERENCES - SECU & RGPD, exigence ANSSI BDD-02 :
--    compte applicatif distinct du compte d'administration)
-- ------------------------------------------------------------
GRANT USAGE ON SCHEMA public TO yasna_readonly;
GRANT SELECT ON beneficiaires TO yasna_readonly;
-- Les futures tables du schema public seront lisibles automatiquement :
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO yasna_readonly;

-- Renfort de defense en profondeur : meme en cas d'erreur de droits,
-- la session du role reste en lecture seule et une requete ne peut pas
-- s'eterniser.
ALTER ROLE yasna_readonly SET default_transaction_read_only = on;
ALTER ROLE yasna_readonly SET statement_timeout = '5s';

-- ------------------------------------------------------------
-- 3) Jeu de donnees synthetique (personnes fictives, emails @example.org
--    qui est un domaine reserve a cet usage).
--    Anomalies injectees VOLONTAIREMENT pour tester les futures analyses :
--    liste de reference en fin de fichier.
-- ------------------------------------------------------------
INSERT INTO beneficiaires
    (nom, prenom, date_naissance, telephone, email, ville, code_postal,
     type_aide, montant_aide, date_ouverture_droits, statut)
VALUES
    -- 5 lignes "saines"
    ('Martin',  'Alice',  '1990-04-12', '06 12 34 56 78', 'alice.martin@example.org',  'Lyon',           '69001', 'RSA', 564.30,  '2024-01-15', 'actif'),
    ('Bernard', 'Karim',  '1985-09-03', '06 23 45 67 89', 'karim.bernard@example.org', 'Villeurbanne',   '69100', 'AAH', 921.60,  '2023-11-02', 'actif'),
    ('Dubois',  'Sophie', '1978-01-27', '07 34 56 78 90', 'sophie.dubois@example.org', 'Venissieux',     '69200', 'RSA', 520.00,  '2024-03-20', 'actif'),
    ('Thomas',  'Julien', '1995-12-08', '06 45 67 89 01', 'julien.thomas@example.org', 'Lyon',           '69003', 'API', 652.02,  '2025-02-10', 'suspendu'),
    ('Robert',  'Nadia',  '1982-06-30', '06 56 78 90 12', 'nadia.robert@example.org',  'Bron',           '69500', 'AAH', 921.60,  '2022-09-14', 'actif'),
    -- anomalies injectees
    ('Richard', 'Paul',   '1900-01-01', '06 67 89 01 23', 'paul.richard@example.org',  'Lyon',           '69007', 'RSA', 433.90,  '2024-05-05', 'actif'),
    ('Petit',   'Claire', '1993-03-22', '06.78.90.12.34', 'claire.petit@example.org',  'Vaulx-en-Velin', '69120', 'RSA', 564.30,  '2024-08-01', 'actif'),
    ('Durand',  'Marc',   '1970-11-15', '06 89 01 23 45', 'marc.durand@example.org',   'Lyon',           '69009', 'APA', 1240.50, NULL,         'actif'),
    ('Leroy',   'Emma',   '1988-07-19', '06 90 12 34 56', 'emma.leroy@example.org',    'Villeurbanne',   '69100', 'RSA', 489.10,  '2024-01-15', 'actif'),
    ('Leroy',   'Emma',   '1988-07-19', '06 90 12 34 56', 'emma.leroy@example.org',    'Villeurbanne',   '69100', 'RSA', 520.75,  '2024-02-01', 'actif'),
    ('Moreau',  'Luc',    '1991-02-11', '06 12 90 34 56', 'luc.moreau@example.org',    'Lyon',           '69006', 'RSA', 512.40,  '2030-06-30', 'actif');

-- ------------------------------------------------------------
-- Liste de reference des anomalies injectees (mini version ;
-- le jeu complet avec CDC PARINDIE sera construit en phase 2 du parcours)
--
-- | Ref | Type             | Ligne(s)      | Detail                                     |
-- |-----|------------------|---------------|--------------------------------------------|
-- | A1  | format incorrect | Petit Claire  | telephone avec points au lieu d'espaces    |
-- | A2  | valeur aberrante | Richard Paul  | date_naissance 1900-01-01                  |
-- | A3  | champ vide       | Durand Marc   | date_ouverture_droits NULL, dossier actif  |
-- | A4  | doublon          | Leroy Emma x2 | meme personne, montants differents         |
-- | A5  | incoherence      | Moreau Luc    | date d'ouverture dans le futur (2030)      |
-- ------------------------------------------------------------
