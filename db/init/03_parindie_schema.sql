-- ============================================================
-- Yasna - Schema PARINDIE (CDC v3.2 - Avril 2026)
-- ============================================================

-- ENUM Types
CREATE TYPE statut_allocataire_enum AS ENUM ('actif', 'suspendu', 'clos', 'en_attente', 'radie');
CREATE TYPE statut_droit_enum AS ENUM ('ouvert', 'en_cours', 'suspendu', 'epuise', 'ferme', 'annule');
CREATE TYPE statut_versement_enum AS ENUM ('paye', 'en_attente', 'suspendu', 'rejete', 'annule', 'en_cours');
CREATE TYPE type_rattrapage_enum AS ENUM ('rappel', 'indu', 'regularisation', 'correction');
CREATE TYPE civilite_enum AS ENUM ('M', 'MME', 'MLLE', 'AUTRE');
CREATE TYPE type_contrat_enum AS ENUM ('CDI', 'CDD', 'INTERIM', 'APPRENTISSAGE', 'CONTRAT_PRO', 'STAGE', 'AUTRE');
CREATE TYPE motif_rupture_enum AS ENUM ('licenciement', 'depart_volontaire', 'fin_cdd', 'rupture_conventionnelle', 'retraite', 'invalidite', 'deces', 'autre');
CREATE TYPE regime_special_enum AS ENUM ('general', 'intermittent_spectacle', 'frontalier', 'agricole', 'expatrie', 'fonction_publique');

-- TABLE: ALLOCATAIRES
CREATE TABLE allocataires (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom VARCHAR(80) NOT NULL,
    prenom VARCHAR(80) NOT NULL,
    civilite civilite_enum NOT NULL,
    date_naissance DATE NOT NULL,
    email VARCHAR(120),
    telephone VARCHAR(20),
    ville VARCHAR(80),
    code_postal VARCHAR(5),
    identifiant_interne VARCHAR(20) UNIQUE NOT NULL,
    statut statut_allocataire_enum NOT NULL DEFAULT 'actif',
    regime_special regime_special_enum NOT NULL DEFAULT 'general',
    est_travailleur_handicape BOOLEAN NOT NULL DEFAULT FALSE,
    date_inscription DATE NOT NULL,
    date_derniere_actualisation TIMESTAMP NOT NULL DEFAULT now(),
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    updated_at TIMESTAMP NOT NULL DEFAULT now(),
    CONSTRAINT chk_date_naissance CHECK (date_naissance <= CURRENT_DATE)
);

CREATE INDEX idx_allocataires_nom_prenom ON allocataires (nom, prenom);
CREATE INDEX idx_allocataires_identifiant ON allocataires (identifiant_interne);

-- TABLE: PERIODES_EMPLOI
CREATE TABLE periodes_emploi (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    allocataire_id INTEGER NOT NULL,
    employeur_nom VARCHAR(120) NOT NULL,
    employeur_siret VARCHAR(14),
    date_debut DATE NOT NULL,
    date_fin DATE,
    type_contrat type_contrat_enum NOT NULL,
    motif_rupture motif_rupture_enum,
    salaire_brut_mensuel NUMERIC(10,2),
    salaire_brut_total NUMERIC(12,2) NOT NULL,
    heures_travaillees INTEGER,
    valide BOOLEAN NOT NULL DEFAULT TRUE,
    source VARCHAR(20) NOT NULL,
    date_declaration DATE NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    CONSTRAINT chk_dates_emploi CHECK (date_debut <= COALESCE(date_fin, CURRENT_DATE)),
    CONSTRAINT chk_salaire_positif CHECK (salaire_brut_total >= 0),
    CONSTRAINT fk_periodes_emploi_allocataire FOREIGN KEY (allocataire_id) REFERENCES allocataires(id) ON DELETE CASCADE
);

CREATE INDEX idx_periodes_emploi_allocataire ON periodes_emploi (allocataire_id);

-- TABLE: DROITS
CREATE TABLE droits (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    allocataire_id INTEGER NOT NULL,
    numero_droit VARCHAR(20) UNIQUE NOT NULL,
    date_ouverture DATE NOT NULL,
    date_fin_prevue DATE,
    date_cloture DATE,
    salaire_journalier_reference NUMERIC(10,2) NOT NULL,
    montant_journalier_brut NUMERIC(10,2) NOT NULL,
    montant_journalier_net NUMERIC(10,2) NOT NULL,
    duree_initiale_jours INTEGER NOT NULL,
    duree_restante_jours INTEGER NOT NULL DEFAULT 0,
    statut statut_droit_enum NOT NULL DEFAULT 'ouvert',
    convention_annee INTEGER NOT NULL,
    agent_instructeur VARCHAR(80),
    date_derniere_mise_a_jour TIMESTAMP NOT NULL DEFAULT now(),
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    CONSTRAINT chk_dates_droits CHECK (date_ouverture <= COALESCE(date_fin_prevue, CURRENT_DATE)),
    CONSTRAINT chk_sjr_positif CHECK (salaire_journalier_reference > 0),
    CONSTRAINT chk_montants_positifs CHECK (montant_journalier_brut > 0 AND montant_journalier_net > 0),
    CONSTRAINT chk_duree_positive CHECK (duree_initiale_jours > 0),
    CONSTRAINT fk_droits_allocataire FOREIGN KEY (allocataire_id) REFERENCES allocataires(id) ON DELETE CASCADE
);

CREATE INDEX idx_droits_allocataire ON droits (allocataire_id);
CREATE INDEX idx_droits_numero ON droits (numero_droit);

-- TABLE: VERSEMENTS
CREATE TABLE versements (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    droit_id INTEGER NOT NULL,
    date_versement DATE NOT NULL,
    date_echeance DATE NOT NULL,
    montant NUMERIC(10,2) NOT NULL,
    statut statut_versement_enum NOT NULL DEFAULT 'en_attente',
    motif VARCHAR(255),
    numero_operation VARCHAR(50),
    date_creation TIMESTAMP NOT NULL DEFAULT now(),
    date_mise_a_jour TIMESTAMP NOT NULL DEFAULT now(),
    CONSTRAINT chk_date_versement CHECK (date_versement <= CURRENT_DATE),
    CONSTRAINT chk_montant CHECK (montant != 0),
    CONSTRAINT fk_versements_droit FOREIGN KEY (droit_id) REFERENCES droits(id) ON DELETE CASCADE
);

CREATE INDEX idx_versements_droit ON versements (droit_id);

-- TABLE: RATTRAPAGES
CREATE TABLE rattrapages (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    versement_id INTEGER NOT NULL,
    type type_rattrapage_enum NOT NULL,
    montant NUMERIC(10,2) NOT NULL,
    date_detection DATE NOT NULL,
    date_traitement DATE,
    motif_code VARCHAR(20) NOT NULL,
    motif_description VARCHAR(255),
    statut VARCHAR(20) NOT NULL DEFAULT 'en_attente' CHECK (statut IN ('en_attente', 'traite', 'annule')),
    agent_responsable VARCHAR(80),
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    updated_at TIMESTAMP NOT NULL DEFAULT now(),
    CONSTRAINT chk_montant_rattrapage CHECK (montant != 0),
    CONSTRAINT fk_rattrapages_versement FOREIGN KEY (versement_id) REFERENCES versements(id) ON DELETE CASCADE
);

-- TABLE: ANOMALIES_DETECTEES
CREATE TABLE anomalies_detectees (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    table_concernee VARCHAR(50) NOT NULL,
    enregistrement_id INTEGER NOT NULL,
    type_anomalie VARCHAR(50) NOT NULL,
    description TEXT NOT NULL,
    gravite VARCHAR(20) NOT NULL CHECK (gravite IN ('faible', 'moyenne', 'elevee', 'critique')),
    corrigee BOOLEAN NOT NULL DEFAULT FALSE,
    date_detection TIMESTAMP NOT NULL DEFAULT now(),
    detectee_par VARCHAR(50) NOT NULL
);

-- VUES
CREATE VIEW vue_droits_actifs AS
SELECT d.id, d.numero_droit, a.id AS allocataire_id, a.nom, a.prenom, a.identifiant_interne,
       d.date_ouverture, d.date_fin_prevue, d.montant_journalier_net, d.duree_restante_jours,
       d.statut, d.salaire_journalier_reference
FROM droits d JOIN allocataires a ON d.allocataire_id = a.id
WHERE d.statut IN ('ouvert', 'en_cours', 'suspendu');

CREATE VIEW vue_versements_a_traiter AS
SELECT v.id, v.droit_id, d.allocataire_id, a.nom, a.prenom, v.date_versement, v.montant, v.statut, v.motif
FROM versements v JOIN droits d ON v.droit_id = d.id JOIN allocataires a ON d.allocataire_id = a.id
WHERE v.statut IN ('en_attente', 'rejete', 'suspendu');

-- FONCTIONS
CREATE OR REPLACE FUNCTION calculer_age(date_naissance DATE) RETURNS INTEGER AS $$
BEGIN RETURN EXTRACT(YEAR FROM AGE(date_naissance)); END;
$$ LANGUAGE plpgsql;

-- GRANTS
GRANT USAGE ON SCHEMA public TO yasna_readonly;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO yasna_readonly;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO yasna_readonly;
