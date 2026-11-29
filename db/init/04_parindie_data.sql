-- ============================================================
-- Yasna - Donnees PARINDIE (CDC v3.2 - Avril 2026)
-- Donnees synthetiques pour tests et PoC
-- ============================================================

-- Insertion des donnees dans les tables PARINDIE

-- Allocataires (21 personnes fictives)
INSERT INTO allocataires 
    (nom, prenom, civilite, date_naissance, email, telephone, ville, code_postal, 
     identifiant_interne, statut, regime_special, est_travailleur_handicape, date_inscription)
VALUES
    -- Allocataires standards
    ('Martin', 'Alice', 'MME', '1990-04-12', 'alice.martin@example.org', '0612345678', 'Lyon', '69001', 'ALI001', 'actif', 'general', FALSE, '2024-01-15'),
    ('Bernard', 'Karim', 'M', '1985-09-03', 'karim.bernard@example.org', '0623456789', 'Villeurbanne', '69100', 'KAR002', 'actif', 'general', FALSE, '2023-11-02'),
    ('Dubois', 'Sophie', 'MME', '1978-01-27', 'sophie.dubois@example.org', '0734567890', 'Venissieux', '69200', 'SOP003', 'actif', 'general', FALSE, '2024-03-20'),
    ('Thomas', 'Julien', 'M', '1995-12-08', 'julien.thomas@example.org', '0645678901', 'Lyon', '69003', 'JUL004', 'suspendu', 'general', FALSE, '2025-02-10'),
    ('Robert', 'Nadia', 'MME', '1982-06-30', 'nadia.robert@example.org', '0656789012', 'Bron', '69500', 'NAD005', 'actif', 'general', FALSE, '2022-09-14'),
    -- Allocataires avec regimes speciaux
    ('Lefevre', 'Pierre', 'M', '1980-03-15', 'pierre.lefevre@example.org', '0667890123', 'Paris', '75001', 'PIE006', 'actif', 'intermittent_spectacle', FALSE, '2024-01-20'),
    ('Muller', 'Hans', 'M', '1975-08-22', 'hans.muller@example.org', '0678901234', 'Strasbourg', '67000', 'HAN007', 'actif', 'frontalier', FALSE, '2024-02-01'),
    ('Garcia', 'Maria', 'MME', '1988-11-30', 'maria.garcia@example.org', '0689012345', 'Marseille', '13001', 'MAR008', 'actif', 'agricole', FALSE, '2024-03-15'),
    -- Travailleur handicape
    ('Dupont', 'Jacques', 'M', '1972-05-18', 'jacques.dupont@example.org', '0690123456', 'Lille', '59000', 'JAC009', 'actif', 'general', TRUE, '2024-04-01'),
    -- Senior (> 57 ans, pas de degresivite)
    ('Rousseau', 'Genevieve', 'MME', '1960-07-10', 'genevieve.rousseau@example.org', '0601234567', 'Bordeaux', '33000', 'GEN010', 'actif', 'general', FALSE, '2023-12-01'),
    -- Allocataires pour tests
    ('Petit', 'Claire', 'MME', '1993-03-22', 'claire.petit@example.org', '0678901234', 'Vaulx-en-Velin', '69120', 'CLA011', 'actif', 'general', FALSE, '2024-08-01'),
    ('Durand', 'Marc', 'M', '1970-11-15', 'marc.durand@example.org', '0689012345', 'Lyon', '69009', 'MAR012', 'actif', 'general', FALSE, '2024-07-01'),
    ('Leroy', 'Emma', 'MME', '1988-07-19', 'emma.leroy@example.org', '0690123456', 'Villeurbanne', '69100', 'EMM013', 'actif', 'general', FALSE, '2024-01-15'),
    ('Moreau', 'Luc', 'M', '1991-02-11', 'luc.moreau@example.org', '0612903456', 'Lyon', '69006', 'LUC014', 'actif', 'general', FALSE, '2023-06-30'),
    -- Anomalies
    ('Richard', 'Paul', 'M', '1900-01-01', 'paul.richard@example.org', '0667890123', 'Lyon', '69007', 'PAU015', 'actif', 'general', FALSE, '2024-05-05'),
    ('Fontaine', 'Jean', 'M', '1978-09-05', 'jean.fontaine@example.org', '0656789012', 'Lyon', '69004', 'JEA016', 'actif', 'general', FALSE, '2024-01-15'),
    ('Bourgeois', 'Camille', 'MME', '1992-12-25', 'camille.bourgeois@example.org', '0645678901', 'Lyon', '69002', 'CAM017', 'actif', 'general', FALSE, '2030-06-30'),
    ('Renard', 'Thomas', 'M', '1985-04-14', 'thomas.renard@example.org', '06.78.90.12.34', 'Lyon', '69005', 'THO018', 'actif', 'general', FALSE, '2024-09-01'),
    ('Blanc', 'Annie', 'MME', '1973-08-20', 'annie.blanc@example.org', '0623456789', 'Lyon', '69008', 'ANN019', 'clos', 'general', FALSE, '2023-01-15'),
    ('Noir', 'Paul', 'M', '1987-02-28', 'paul.noir@example.org', '0634567890', 'Villeurbanne', '69100', 'PAU020', 'suspendu', 'general', FALSE, '2024-06-01'),
    -- Doublon Emma Leroy
    ('Leroy', 'Emma', 'MME', '1988-07-19', 'emma.leroy2@example.org', '0690123456', 'Villeurbanne', '69100', 'EMM013_DUP', 'actif', 'general', FALSE, '2024-02-01');

-- Periodes d'emploi
INSERT INTO periodes_emploi 
    (allocataire_id, employeur_nom, employeur_siret, date_debut, date_fin, 
     type_contrat, motif_rupture, salaire_brut_mensuel, salaire_brut_total, heures_travaillees, source, date_declaration)
VALUES
    (1, 'TechCorp', '12345678901234', '2021-01-01', '2023-12-31', 'CDI', 'licenciement', 3500.00, 84000.00, 4200, 'DSN', '2024-01-10'),
    (2, 'Web Solutions', '23456789012345', '2023-05-01', '2023-10-31', 'CDD', 'fin_cdd', 2800.00, 14000.00, 1040, 'DSN', '2023-11-05'),
    (3, 'Retail Plus', '34567890123456', '2022-01-01', '2022-06-30', 'CDD', 'fin_cdd', 2200.00, 11000.00, 960, 'DSN', '2022-07-05'),
    (3, 'Service Pro', '45678901234567', '2023-01-15', '2024-03-15', 'CDD', 'fin_cdd', 2400.00, 30000.00, 1440, 'DSN', '2024-03-20'),
    (4, 'InnovTech', '56789012345678', '2020-06-01', NULL, 'CDI', NULL, 3200.00, 144000.00, 5200, 'DSN', '2025-02-05'),
    (5, 'Industrie SA', '67890123456789', '2015-03-01', '2022-09-14', 'CDI', 'rupture_conventionnelle', 2900.00, 210600.00, 6840, 'DSN', '2022-09-20'),
    (6, 'Theatre National', '78901234567890', '2023-01-01', '2023-03-31', 'CDD', 'fin_cdd', 2500.00, 7500.00, 480, 'DSN', '2023-04-10'),
    (6, 'Cie Cine', '89012345678901', '2023-06-01', '2023-08-31', 'CDD', 'fin_cdd', 3000.00, 9000.00, 560, 'DSN', '2023-09-10'),
    (6, 'Studio TV', '90123456789012', '2023-09-01', '2023-12-31', 'CDD', 'fin_cdd', 2800.00, 8400.00, 520, 'DSN', '2024-01-15'),
    (7, 'German Company GmbH', '01234567890123', '2020-01-01', '2024-02-01', 'CDI', 'depart_volontaire', 4500.00, 189000.00, 9120, 'DSN', '2024-02-10'),
    (8, 'Ferme Dupont', '11223344556677', '2022-01-01', '2024-03-15', 'CDI', 'licenciement', 2100.00, 67200.00, 4800, 'DSN', '2024-03-20'),
    (9, 'AccessiTech', '22334455667788', '2018-05-01', '2024-04-01', 'CDI', 'rupture_conventionnelle', 2700.00, 148200.00, 5400, 'DSN', '2024-04-10'),
    (10, 'Experience SA', '33445566778899', '2010-01-01', '2023-12-01', 'CDI', 'retraite', 4000.00, 552000.00, 15600, 'DSN', '2023-12-10'),
    (11, 'Small Corp', '44556677889900', '2022-01-01', '2024-08-01', 'CDI', 'licenciement', 2600.00, 67600.00, 4800, 'DSN', '2024-08-10'),
    (12, 'Test Inc', '55667788990011', '2020-01-01', '2024-07-01', 'CDI', 'licenciement', 3100.00, 158100.00, 6240, 'DSN', '2024-07-10'),
    (13, 'Company A', '66778899001122', '2021-01-01', '2024-01-15', 'CDI', 'licenciement', 2700.00, 78300.00, 4200, 'DSN', '2024-01-20'),
    (14, 'Company B', '77889900112233', '2024-02-01', NULL, 'CDI', NULL, 2800.00, 28000.00, 800, 'DSN', '2024-08-01'),
    (15, 'Old Corp', '99001122334455', '1995-01-01', '2024-05-01', 'CDI', 'licenciement', 1800.00, 144000.00, 7200, 'DSN', '2024-05-10'),
    (16, 'Middle Corp', '00112233445566', '2020-01-01', '2024-01-15', 'CDI', 'licenciement', 2900.00, 130200.00, 5200, 'DSN', '2024-01-20'),
    (17, 'Future Corp', '11223344556678', '2025-01-01', NULL, 'CDI', NULL, 3500.00, 0.00, 0, 'saisie_agent', '2024-11-01'),
    (18, 'Phone Corp', '22334455667789', '2022-01-01', '2024-09-01', 'CDI', 'licenciement', 2800.00, 61600.00, 4400, 'DSN', '2024-09-10'),
    (19, 'Closed Corp', '33445566778890', '2018-01-01', '2023-01-15', 'CDI', 'retraite', 2500.00, 125000.00, 5000, 'DSN', '2023-01-20'),
    (20, 'Company C', '88990011223344', '2022-01-01', '2024-02-01', 'CDD', 'fin_cdd', 2500.00, 50000.00, 3600, 'DSN', '2024-02-10'),
    (21, 'Suspend Corp', '44556677889901', '2020-01-01', NULL, 'CDI', NULL, 2700.00, 129600.00, 5184, 'DSN', '2024-06-10');

-- Droits a indemnisation
INSERT INTO droits 
    (allocataire_id, numero_droit, date_ouverture, date_fin_prevue, date_cloture,
     salaire_journalier_reference, montant_journalier_brut, montant_journalier_net,
     duree_initiale_jours, duree_restante_jours, statut, convention_annee, agent_instructeur)
VALUES
    (1, 'DRT-2024-001', '2024-01-15', '2025-01-14', NULL, 115.38, 54.25, 45.50, 365, 182, 'en_cours', 2023, 'Agent001'),
    (2, 'DRT-2023-002', '2023-11-02', '2024-05-01', NULL, 93.33, 47.80, 40.20, 182, 91, 'en_cours', 2023, 'Agent002'),
    (3, 'DRT-2024-003', '2024-03-20', '2025-03-19', NULL, 82.19, 43.40, 37.20, 365, 273, 'en_cours', 2023, 'Agent003'),
    (4, 'DRT-2025-004', '2025-02-10', '2026-02-09', NULL, 106.67, 55.80, 47.50, 365, 365, 'suspendu', 2023, 'Agent004'),
    (5, 'DRT-2022-005', '2022-09-14', '2024-09-13', '2024-09-13', 96.67, 51.20, 43.80, 730, 0, 'ferme', 2019, 'Agent005'),
    (6, 'DRT-2024-006', '2024-01-20', '2024-07-19', NULL, 150.00, 85.50, 75.00, 182, 91, 'en_cours', 2023, 'Agent006'),
    (7, 'DRT-2024-007', '2024-02-01', '2025-01-31', NULL, 150.00, 85.50, 75.00, 365, 273, 'en_cours', 2023, 'Agent007'),
    (8, 'DRT-2024-008', '2024-03-15', '2025-03-14', NULL, 70.00, 39.80, 33.50, 365, 273, 'en_cours', 2023, 'Agent008'),
    (9, 'DRT-2024-009', '2024-04-01', '2026-03-31', NULL, 90.00, 51.30, 43.80, 730, 615, 'en_cours', 2023, 'Agent009'),
    (10, 'DRT-2023-010', '2023-12-01', '2025-11-30', NULL, 133.33, 74.80, 66.20, 730, 438, 'en_cours', 2023, 'Agent010'),
    (11, 'DRT-2024-011', '2024-08-01', '2025-07-31', NULL, 86.67, 46.20, 39.50, 365, 182, 'en_cours', 2023, 'Agent011'),
    (12, 'DRT-2024-012', '2024-07-01', '2025-06-30', NULL, 103.33, 54.20, 46.50, 365, 365, 'en_cours', 2023, 'Agent012'),
    (13, 'DRT-2024-013', '2024-01-15', '2025-01-14', NULL, 90.00, 51.30, 43.80, 365, 182, 'en_cours', 2023, 'Agent013'),
    (14, 'DRT-2024-014', '2024-02-01', '2025-01-31', NULL, 93.33, 47.80, 40.20, 365, 365, 'en_cours', 2023, 'Agent014'),
    (15, 'DRT-2024-015', '2024-05-05', '2025-05-04', NULL, 60.00, 33.60, 28.00, 365, 182, 'en_cours', 2023, 'Agent015'),
    (16, 'DRT-2024-016', '2024-01-15', '2025-01-14', NULL, 96.67, 51.20, 43.80, 365, 182, 'en_cours', 2023, 'Agent016'),
    (17, 'DRT-2024-017', '2024-11-01', '2025-10-31', NULL, 116.67, 59.80, 52.00, 365, 365, 'en_cours', 2023, 'Agent017'),
    (18, 'DRT-2024-018', '2024-09-01', '2025-08-31', NULL, 93.33, 47.80, 40.20, 365, 365, 'en_cours', 2023, 'Agent018'),
    (19, 'DRT-2023-019', '2023-01-15', '2024-01-14', '2024-01-14', 83.33, 45.80, 39.00, 365, 0, 'ferme', 2019, 'Agent019'),
    (20, 'DRT-2024-019_DUP', '2024-02-01', '2025-01-31', NULL, 85.00, 48.45, 41.30, 365, 182, 'en_cours', 2023, 'Agent014'),
    (21, 'DRT-2024-020', '2024-06-01', '2025-05-31', NULL, 90.00, 51.30, 43.80, 365, 273, 'suspendu', 2023, 'Agent020');

-- Versements
INSERT INTO versements 
    (droit_id, date_versement, date_echeance, montant, statut, motif, numero_operation)
VALUES
    (1, '2024-01-20', '2024-01-20', 1365.00, 'paye', NULL, 'VSM-2024-001-01'),
    (1, '2024-02-20', '2024-02-20', 1266.00, 'paye', NULL, 'VSM-2024-001-02'),
    (2, '2023-11-05', '2023-11-05', 1206.00, 'paye', NULL, 'VSM-2023-002-01'),
    (2, '2024-02-05', '2024-02-05', 1165.80, 'paye', NULL, 'VSM-2024-002-02'),
    (3, '2024-03-25', '2024-03-25', 1153.20, 'paye', NULL, 'VSM-2024-003-01'),
    (3, '2024-05-25', '2024-05-25', 1153.20, 'en_attente', NULL, 'VSM-2024-003-03'),
    (5, '2022-09-20', '2022-09-20', 1314.00, 'paye', NULL, 'VSM-2022-005-01'),
    (6, '2024-02-01', '2024-02-01', 2100.00, 'paye', NULL, 'VSM-2024-006-01'),
    (7, '2024-02-05', '2024-02-05', 2175.00, 'rejete', 'Compte bancaire invalide', 'VSM-2024-007-01'),
    (7, '2024-03-05', '2024-03-05', 2325.00, 'paye', NULL, 'VSM-2024-007-02'),
    (8, '2024-03-20', '2024-03-20', 1038.50, 'paye', NULL, 'VSM-2024-008-01'),
    (9, '2024-04-10', '2024-04-10', 1314.00, 'paye', NULL, 'VSM-2024-009-01'),
    (10, '2023-12-10', '2023-12-10', 2052.20, 'paye', NULL, 'VSM-2023-010-01'),
    (11, '2024-08-10', '2024-08-10', 1224.50, 'paye', NULL, 'VSM-2024-011-01'),
    (12, '2024-07-10', '2024-07-10', 1441.50, 'paye', NULL, 'VSM-2024-012-01'),
    (13, '2024-01-20', '2024-01-20', 1361.70, 'paye', NULL, 'VSM-2024-013-01'),
    (14, '2024-02-10', '2024-02-10', 1125.60, 'paye', NULL, 'VSM-2024-014-01'),
    (15, '2024-05-10', '2024-05-10', 868.00, 'paye', NULL, 'VSM-2024-015-01'),
    (16, '2024-01-20', '2024-01-20', 1361.70, 'paye', NULL, 'VSM-2024-016-01'),
    (17, '2024-11-10', '2024-11-10', 1560.00, 'en_attente', NULL, 'VSM-2024-017-01'),
    (18, '2024-09-10', '2024-09-10', 1206.00, 'paye', NULL, 'VSM-2024-018-01'),
    (19, '2023-01-20', '2023-01-20', 1209.00, 'paye', NULL, 'VSM-2023-019-01'),
    (20, '2024-02-10', '2024-02-10', 1200.05, 'paye', NULL, 'VSM-2024-019_DUP-01'),
    (21, '2024-06-10', '2024-06-10', 1314.00, 'suspendu', 'Controle en cours', 'VSM-2024-020-01');

-- Rattrapages
INSERT INTO rattrapages 
    (versement_id, type, montant, date_detection, date_traitement, motif_code, motif_description, statut, agent_responsable)
VALUES
    (7, 'rappel', 2250.00, '2024-02-10', '2024-02-15', 'ERR_BANQUE', 'Compte bancaire corrigé', 'traite', 'Agent007'),
    (12, 'rappel', 100.00, '2024-04-01', NULL, 'ERR_CALCUL', 'Erreur de calcul SJR', 'en_attente', 'Agent003'),
    (13, 'indu', -500.00, '2024-03-01', '2024-03-15', 'INDU_DETECTE', 'Trop perçu détecté', 'traite', 'Agent013'),
    (21, 'regularisation', -200.00, '2024-02-20', NULL, 'DOUBLON', 'Doublon allocataire détecté', 'en_attente', 'Agent001');

-- Anomalies detectees
INSERT INTO anomalies_detectees 
    (table_concernee, enregistrement_id, type_anomalie, description, gravite, detectee_par)
VALUES
    ('allocataires', 18, 'format_incorrect', 'Telephone avec points au lieu des espaces', 'faible', 'systeme'),
    ('allocataires', 15, 'valeur_aberrante', 'Date de naissance 1900-01-01 (anomalie)', 'moyenne', 'systeme'),
    ('allocataires', 17, 'incoherence', 'Date d ouverture dans le futur (2030-06-30)', 'critique', 'systeme'),
    ('allocataires', 13, 'doublon', 'Meme personne (Emma Leroy) enregistree sous plusieurs identifiants', 'elevee', 'systeme'),
    ('allocataires', 20, 'doublon', 'Doublon de Emma Leroy', 'elevee', 'systeme'),
    ('droits', 12, 'erreur_calcul', 'SJR calcule sans periode de reference valide', 'moyenne', 'systeme'),
    ('versements', 7, 'rejet_bancaire', 'Versement rejete : compte bancaire invalide', 'moyenne', 'systeme'),
    ('versements', 21, 'statut_incoherent', 'Versement suspendu sans motif clair', 'faible', 'systeme'),
    ('rattrapages', 12, 'rattrapage_attente', 'Rattrapage en attente depuis plus de 30 jours', 'moyenne', 'systeme');
