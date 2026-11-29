-- Donnees PARINDIE avec anomalies injectees (>35% des records)

INSERT INTO allocataires 
    (nom, prenom, civilite, date_naissance, email, telephone, ville, code_postal, 
     identifiant_interne, statut, regime_special, est_travailleur_handicape, date_inscription)
VALUES
    ('Martin', 'Alice', 'MME', '1990-04-12', 'alice.martin@example.org', '0612345678', 'Lyon', '69001', 'ALI001', 'actif', 'general', FALSE, '2024-01-15'),
    ('Bernard', 'Karim', 'M', '1985-09-03', 'karim.bernard@example.org', '0111111111', 'Villeurbanne', '69100', 'KAR002', 'actif', 'general', FALSE, '2025-02-10'),
    ('Dubois', 'Sophie', 'MME', '1978-01-27', 'sophie.dubois@example.org', '0734567890', 'Venissieux', '69200', 'SOP003', 'actif', 'general', FALSE, '2024-03-20'),
    ('Thomas', 'Julien', 'M', '1995-12-08', 'julien.thomas@example.org', '0645678901', 'Lyon', '69003', 'JUL004', 'suspendu', 'general', FALSE, '2023-02-10'),
    ('Robert', 'Nadia', 'MME', '1899-06-30', 'nadia.robert@example.org', '0000000000', 'Bron', '69500', 'NAD005', 'actif', 'general', TRUE, '2022-09-14'),
    ('Lefevre', 'Pierre', 'M', '1980-03-15', 'pierre.lefevre@example.org', '0667890123', 'Paris', '75001', 'PIE006', 'actif', 'intermittent_spectacle', FALSE, '2024-01-20'),
    ('Muller', 'Hans', 'M', '1975-08-22', 'hans.muller@example.org', '0678901234', 'Strasbourg', '67000', 'HAN007', 'actif', 'frontalier', FALSE, '2024-02-01'),
    ('Garcia', 'Maria', 'MME', '1988-11-30', 'maria.garcia@example.org', '0689012345', 'Marseille', '13001', 'MAR008', 'actif', 'agricole', FALSE, '2024-03-15'),
    ('Dupont', 'Jacques', 'M', '1972-05-18', 'jacques.dupont@example.org', '0690123456', 'Lille', '59000', 'JAC009', 'suspendu', 'general', FALSE, '2024-04-01'),
    ('Rousseau', 'Genevieve', 'MME', '1960-07-10', 'genevieve.rousseau@example.org', '0601234567', 'Bordeaux', '33000', 'GEN010', 'actif', 'general', FALSE, '2023-12-01'),
    ('Petit', 'Claire', 'MME', '1993-03-22', 'claire.petit@example.org', '0678901234', 'Vaulx-en-Velin', '69120', 'CLA011', 'actif', 'general', FALSE, '2024-08-01'),
    ('Durand', 'Marc', 'M', '1970-11-15', 'marc.durand@example.org', '0689012345', 'Lyon', '69009', 'MAR012', 'suspendu', 'general', FALSE, '2024-07-01'),
    ('Leroy', 'Emma', 'MME', '1988-07-19', 'emma.leroy@example.org', '0690123456', 'Villeurbanne', '69100', 'EMM013', 'actif', 'general', FALSE, '2024-01-15'),
    ('Moreau', 'Luc', 'M', '1991-02-11', 'luc.moreau@example.org', '06.12.34.56.78', 'Lyon', '69006', 'LUC014', 'actif', 'general', FALSE, '2023-06-30'),
    ('Richard', 'Paul', 'M', '1900-01-01', 'paul.richard@example.org', '0667890123', 'Lyon', '69007', 'PAU015', 'actif', 'general', FALSE, '2024-05-05'),
    ('Fontaine', 'Jean', 'M', '1978-09-05', 'jean.fontaine@example.org', '0222222222', 'Lyon', '69004', 'JEA016', 'actif', 'general', FALSE, '2025-01-15'),
    ('Bourgeois', 'Camille', 'MME', '1992-12-25', 'camille.bourgeois@example.org', '0333333333', 'Lyon', '69002', 'CAM017', 'actif', 'general', FALSE, '2030-06-30'),
    ('Renard', 'Thomas', 'M', '1985-04-14', 'thomas.renard@example.org', '0444444444', 'Lyon', '69005', 'THO018', 'suspendu', 'general', FALSE, '2024-09-01'),
    ('Blanc', 'Annie', 'MME', '1973-08-20', 'annie.blanc@example.org', '0555555555', 'Lyon', '69008', 'ANN019', 'actif', 'general', FALSE, '2023-01-15'),
    ('Noir', 'Paul', 'M', '1850-02-28', 'paul.noir@example.org', '0777777777', 'Villeurbanne', '69100', 'PAU020', 'suspendu', 'general', FALSE, '2024-06-01'),
    ('Leroy', 'Emma', 'MME', '1988-07-19', 'emma.leroy2@example.org', '0611111111', 'Villeurbanne', '69100', 'EMM013_DUP', 'actif', 'general', FALSE, '2024-02-01'),
    ('Martin', 'Alice', 'MME', '1990-04-12', 'alice.martin2@example.org', '0622222222', 'Lyon', '69001', 'ALI001_DUP', 'suspendu', 'general', TRUE, '2024-01-16'),
    ('Dupont', 'Jacques', 'M', '1972-05-18', 'jacques.dupont2@example.org', '0633333333', 'Lille', '59000', 'JAC009_DUP', 'actif', 'general', FALSE, '2024-04-02'),
    ('Robert', 'Nadia', 'MME', '1899-06-30', 'nadia.robert2@example.org', '0644444444', 'Bron', '69500', 'NAD005_DUP', 'suspendu', 'general', FALSE, '2022-09-15'),
    ('Bernard', 'Karim', 'M', '1985-09-03', 'karim.bernard2@example.org', '0655555555', 'Villeurbanne', '69100', 'KAR002_DUP', 'actif', 'general', FALSE, '2025-02-11'),
    ('Legrand', 'Olivier', 'M', '1983-05-12', 'olivier.legrand@example.org', '0688888888', 'Lyon', '69001', 'OLI021', 'actif', 'general', FALSE, '2024-01-01'),
    ('Roux', 'Cecile', 'MME', '1994-09-18', 'cecile.roux@example.org', '0699999999', 'Lyon', '69002', 'CEC022', 'actif', 'general', FALSE, '2024-03-01'),
    ('Faure', 'Nicolas', 'M', '1979-11-25', 'nicolas.faure@example.org', '0600000000', 'Villeurbanne', '69100', 'NIC023', 'actif', 'general', FALSE, '2024-02-15'),
    ('Girard', 'Isabelle', 'MME', '1986-07-30', 'isabelle.girard@example.org', '0611223344', 'Lyon', '69004', 'ISA024', 'actif', 'general', FALSE, '2024-04-15'),
    ('Morel', 'Antoine', 'M', '1990-01-10', 'antoine.morel@example.org', '0622334455', 'Villeurbanne', '69100', 'ANT025', 'suspendu', 'general', FALSE, '2024-05-01');

INSERT INTO periodes_emploi 
    (allocataire_id, employeur_nom, employeur_siret, date_debut, date_fin, 
     type_contrat, motif_rupture, salaire_brut_mensuel, salaire_brut_total, heures_travaillees, source, date_declaration)
VALUES
    (1, 'Tech Corp', '12345678901234', '2023-01-01', '2023-12-31', 'CDI', NULL, 2800.00, 33600.00, 1680, 'DSN', '2024-01-15'),
    (2, 'Web Solutions', '23456789012345', '2023-05-01', '2023-10-31', 'CDD', 'fin_cdd', 2800.00, 14000.00, 1040, 'DSN', '2023-11-05'),
    (3, 'Retail Plus', '34567890123456', '2022-01-01', '2022-06-30', 'CDD', 'fin_cdd', 2200.00, 11000.00, 960, 'DSN', '2022-07-05'),
    (4, 'InnovTech', '56789012345678', '2020-06-01', NULL, 'CDI', NULL, 3200.00, -144000.00, 5200, 'saisie_agent', '2025-02-05'),
    (5, 'Industrie SA', '67890123456789', '2015-03-01', '2022-09-14', 'CDI', 'rupture_conventionnelle', -2900.00, 210600.00, 6840, 'DSN', '2022-09-20'),
    (6, 'Theatre National', '78901234567890', '2023-01-01', '2023-03-31', 'CDD', 'fin_cdd', 2500.00, 7500.00, 480, 'DSN', '2023-04-10'),
    (7, 'Cie Cine', '89012345678901', '2023-06-01', '2023-08-31', 'CDD', 'fin_cdd', 3000.00, 9000.00, 560, 'DSN', '2023-09-10'),
    (8, 'Studio TV', '90123456789012', '2023-09-01', '2023-12-31', 'CDD', 'fin_cdd', 2800.00, 8400.00, 520, 'DSN', '2024-01-15'),
    (9, 'AccessiTech', '22334455667788', '2018-05-01', '2024-04-01', 'CDI', NULL, 2700.00, 148200.00, 5400, 'DSN', '2024-04-10'),
    (10, 'Experience SA', '33445566778899', '2010-01-01', '2023-12-01', 'CDI', NULL, 4000.00, 552000.00, 15600, 'DSN', '2023-12-10'),
    (11, 'Small Corp', '44556677889900', '2022-01-01', NULL, 'CDI', NULL, 2600.00, 67600.00, 4800, 'DSN', '2024-08-10'),
    (12, 'Test Inc', '55667788990011', '2020-01-01', '2024-07-01', 'CDI', NULL, 3100.00, -158100.00, 6240, 'saisie_agent', '2024-07-10'),
    (13, 'Company A', '66778899001122', '2021-01-01', '2024-01-15', 'CDI', NULL, 2700.00, 0.00, 4200, 'saisie_agent', '2024-01-20'),
    (14, 'Company B', '77889900112233', '2024-02-01', NULL, 'CDI', NULL, 2800.00, 28000.00, 800, 'DSN', '2024-08-01'),
    (15, 'Old Corp', '99001122334455', '1995-01-01', '2024-05-01', 'CDI', NULL, 1800.00, 144000.00, 7200, 'DSN', '2024-05-10'),
    (16, 'Middle Corp', '00112233445566', '2020-01-01', '2024-01-15', 'CDI', NULL, 2900.00, 130200.00, 5200, 'DSN', '2024-01-20'),
    (17, 'Future Corp', '11223344556678', '2025-01-01', NULL, 'CDI', NULL, 3500.00, 0.00, 0, 'saisie_agent', '2024-11-01'),
    (18, 'Phone Corp', '22334455667789', '2022-01-01', '2024-09-01', 'CDI', NULL, 2800.00, 61600.00, 4400, 'DSN', '2024-09-10'),
    (19, 'Closed Corp', '33445566778890', '2018-01-01', '2023-01-15', 'CDI', NULL, 2500.00, 125000.00, 5000, 'DSN', '2023-01-20'),
    (20, 'Company C', '88990011223344', '2022-01-01', '2024-02-01', 'CDD', NULL, -2500.00, 50000.00, 3600, 'saisie_agent', '2024-02-10'),
    (21, 'Suspend Corp', '44556677889901', '2020-01-01', NULL, 'CDI', NULL, 2700.00, 129600.00, 5184, 'DSN', '2024-06-10'),
    (22, 'Beta SA', '55667788990012', '2023-01-01', '2023-12-31', 'CDI', NULL, 3300.00, -39600.00, 3200, 'saisie_agent', '2024-01-10'),
    (23, 'Gamma Ltd', '66778899001123', '2022-06-01', '2024-03-15', 'CDD', NULL, 2200.00, -37400.00, 1600, 'saisie_agent', '2024-03-20'),
    (24, 'Delta Corp', '77889900112234', '2023-01-01', NULL, 'CDI', NULL, 3600.00, -43200.00, 1200, 'saisie_agent', '2024-01-10'),
    (25, 'Epsilon SARL', '88990011223345', '2023-03-01', '2023-09-30', 'CDD', NULL, 2400.00, -43200.00, 1440, 'saisie_agent', '2023-10-05'),
    (1, 'Tech Corp 2', '12345678901234', '2023-01-01', '2023-06-30', 'CDD', NULL, 2800.00, 16800.00, 840, 'DSN', '2023-07-05'),
    (5, 'Industrie SA 2', '67890123456789', '2023-01-01', '2023-06-30', 'CDD', NULL, -3000.00, 18000.00, 960, 'saisie_agent', '2023-07-10'),
    (10, 'Experience SA 2', '33445566778899', '2025-01-01', '2023-12-31', 'CDI', NULL, 4000.00, 48000.00, 4000, 'saisie_agent', '2024-01-10');

INSERT INTO droits 
    (allocataire_id, numero_droit, date_ouverture, date_fin_prevue, date_cloture, salaire_journalier_reference, montant_journalier_brut, montant_journalier_net, duree_initiale_jours, duree_restante_jours, statut, convention_annee, agent_instructeur)
VALUES
    (1, 'D001-ARE-2024', '2024-01-01', '2024-12-31', NULL, 100.00, 75.00, 75.00, 365, 400, 'en_cours', 2024, 'AGENT_001'),
    (2, 'D002-ARE-2024', '2024-01-15', '2024-12-31', NULL, 90.00, 65.00, 65.00, 345, -50, 'en_cours', 2024, 'AGENT_002'),
    (3, 'D003-ASS-2024', '2024-02-01', '2024-12-31', NULL, 60.00, 35.00, 35.00, 330, 400, 'en_cours', 2024, 'AGENT_003'),
    (4, 'D004-ARE-2024', '2024-01-01', '2024-06-30', NULL, 120.00, 90.00, 90.00, 180, 100, 'en_cours', 2024, 'AGENT_004'),
    (5, 'D005-ARE-2023', '2025-09-01', '2023-12-31', NULL, -110.00, 80.00, 80.00, 120, 200, 'en_cours', 2023, 'AGENT_005'),
    (6, 'D006-ARE-2024', '2024-03-01', '2024-12-31', NULL, 95.00, 70.00, 70.00, 300, -150, 'suspendu', 2024, 'AGENT_006'),
    (7, 'D007-ARE-2024', '2024-01-01', '2024-12-31', NULL, 105.00, 78.00, 78.00, 365, 500, 'en_cours', 2024, 'AGENT_007'),
    (8, 'D008-ASS-2024', '2024-02-01', '2024-12-31', NULL, 55.00, 30.00, 30.00, 330, -30, 'en_cours', 2024, 'AGENT_008'),
    (9, 'D009-ARE-2024', '2024-01-01', '2024-06-30', NULL, 85.00, 60.00, 60.00, 180, 250, 'suspendu', 2024, 'AGENT_009'),
    (10, 'D010-ARE-2023', '2023-01-01', '2023-12-31', NULL, 95.00, 70.00, 70.00, 365, -100, 'en_cours', 2023, 'AGENT_010'),
    (11, 'D011-ARE-2024', '2024-03-01', '2024-12-31', NULL, 115.00, 85.00, 85.00, 300, -80, 'en_cours', 2024, 'AGENT_011'),
    (12, 'D012-ARE-2024', '2024-01-01', '2024-12-31', NULL, 100.00, 75.00, 75.00, 365, -100, 'en_cours', 2024, 'AGENT_012'),
    (13, 'D013-ARE-2024', '2024-01-01', '2024-03-31', NULL, 100.00, 75.00, 75.00, 90, 365, 'en_cours', 2024, 'AGENT_013'),
    (14, 'D014-ARE-2024', '2024-01-01', '2024-12-31', NULL, 110.00, 80.00, 80.00, 365, -400, 'suspendu', 2024, 'AGENT_014'),
    (15, 'D015-ASS-2024', '2024-01-01', '2024-06-30', NULL, 60.00, 35.00, 35.00, 180, -150, 'en_cours', 2024, 'AGENT_015'),
    (16, 'D016-ARE-2024', '2024-01-01', NULL, NULL, 90.00, 65.00, 65.00, 150, 200, 'en_cours', 2024, 'AGENT_016'),
    (17, 'D017-ARE-2024', '2024-02-01', '2024-12-31', NULL, 110.00, 80.00, 80.00, 330, -350, 'en_cours', 2024, 'AGENT_017'),
    (18, 'D018-ASS-2024', '2024-01-01', '2024-12-31', NULL, 55.00, 30.00, 30.00, 365, 300, 'suspendu', 2024, 'AGENT_018'),
    (19, 'D019-ARE-2024', '2024-01-01', '2024-09-30', NULL, 85.00, 60.00, 60.00, 270, 400, 'en_cours', 2024, 'AGENT_019'),
    (20, 'D020-ARE-2024', '2024-01-01', '2024-06-30', NULL, 95.00, 70.00, 70.00, 180, -200, 'en_cours', 2024, 'AGENT_020'),
    (21, 'D021-ARE-2024', '2024-02-01', '2024-12-31', NULL, 100.00, 75.00, 75.00, 330, -350, 'suspendu', 2024, 'AGENT_021'),
    (22, 'D022-ARE-2024', '2024-01-01', '2024-12-31', NULL, 90.00, 65.00, 65.00, 365, -300, 'en_cours', 2024, 'AGENT_022'),
    (23, 'D023-ASS-2024', '2024-01-01', '2024-12-31', NULL, -55.00, 30.00, 30.00, 365, 500, 'en_cours', 2024, 'AGENT_023'),
    (24, 'D024-ARE-2024', '2024-01-01', '2024-06-30', NULL, 120.00, 90.00, 90.00, 180, -170, 'en_cours', 2024, 'AGENT_024'),
    (25, 'D025-ARE-2024', '2024-03-01', '2024-12-31', NULL, 110.00, 80.00, 80.00, 300, 400, 'en_cours', 2024, 'AGENT_025');

INSERT INTO versements 
    (droit_id, date_versement, date_echeance, montant, statut, motif, numero_operation)
VALUES
    (1, '2024-01-05', '2024-01-01', 2250.00, 'paye', NULL, 'VSM-2024-001-01'),
    (2, '2024-01-05', '2024-01-01', -2000.00, 'paye', NULL, 'VSM-2024-002-01'),
    (3, '2024-02-05', '2024-02-01', 1050.00, 'paye', NULL, 'VSM-2024-003-01'),
    (4, '2024-01-05', '2024-01-01', 2700.00, 'paye', NULL, 'VSM-2024-004-01'),
    (5, '2024-01-05', '2024-01-01', -2400.00, 'paye', NULL, 'VSM-2024-005-01'),
    (6, '2024-03-05', '2024-03-01', -2100.00, 'suspendu', NULL, 'VSM-2024-006-01'),
    (7, '2024-01-05', '2024-01-01', 2340.00, 'paye', NULL, 'VSM-2024-007-01'),
    (8, '2024-02-05', '2024-02-01', -900.00, 'paye', NULL, 'VSM-2024-008-01'),
    (9, '2024-01-05', '2024-01-01', -1800.00, 'suspendu', NULL, 'VSM-2024-009-01'),
    (10, '2024-01-05', '2024-01-01', 2100.00, 'paye', NULL, 'VSM-2024-010-01'),
    (11, '2024-03-05', '2024-03-01', -2550.00, 'paye', NULL, 'VSM-2024-011-01'),
    (12, '2024-01-05', '2024-01-01', -2250.00, 'paye', NULL, 'VSM-2024-012-01'),
    (13, '2024-04-05', '2024-03-01', 3150.00, 'paye', NULL, 'VSM-2024-013-01'),
    (14, '2024-01-05', '2024-01-01', -3200.00, 'suspendu', NULL, 'VSM-2024-014-01'),
    (15, '2024-02-05', '2024-02-01', -1050.00, 'paye', NULL, 'VSM-2024-015-01'),
    (16, '2024-01-05', '2024-01-01', -1950.00, 'paye', NULL, 'VSM-2024-016-01'),
    (17, '2024-03-05', '2024-03-01', -3120.00, 'paye', NULL, 'VSM-2024-017-01'),
    (18, '2024-02-05', '2024-02-01', -900.00, 'en_attente', NULL, 'VSM-2024-018-01'),
    (19, '2024-01-05', '2024-01-01', -2700.00, 'paye', NULL, 'VSM-2024-019-01'),
    (20, '2024-01-05', '2024-01-01', -1800.00, 'paye', NULL, 'VSM-2024-020-01'),
    (21, '2024-02-05', '2024-02-01', -2250.00, 'paye', NULL, 'VSM-2024-021-01'),
    (22, '2024-01-05', '2024-01-01', -1950.00, 'suspendu', NULL, 'VSM-2024-022-01'),
    (23, '2024-02-05', '2024-02-01', -1350.00, 'paye', NULL, 'VSM-2024-023-01'),
    (24, '2024-01-05', '2024-01-01', -2700.00, 'paye', NULL, 'VSM-2024-024-01'),
    (25, '2024-03-05', '2024-03-01', -4050.00, 'paye', NULL, 'VSM-2024-025-01'),
    (1, '2024-01-05', '2024-01-01', 2250.00, 'paye', NULL, 'VSM-2024-001-02'),
    (1, '2024-01-05', '2024-01-01', 2250.00, 'paye', NULL, 'VSM-2024-001-03'),
    (2, '2024-01-05', '2024-01-01', -2000.00, 'paye', NULL, 'VSM-2024-002-02'),
    (2, '2024-01-05', '2024-01-01', -2000.00, 'paye', NULL, 'VSM-2024-002-03'),
    (5, '2025-01-05', '2024-01-01', -2400.00, 'paye', NULL, 'VSM-2024-005-FUT'),
    (10, '2025-12-05', '2024-01-01', 2100.00, 'paye', NULL, 'VSM-2024-010-FUT');

INSERT INTO rattrapages 
    (versement_id, type, montant, date_detection, date_traitement, motif_code, motif_description, statut, agent_responsable)
VALUES
    (1, 'rappel', 150.00, '2024-01-10', '2024-01-15', 'ERR_CALCUL', 'Erreur de calcul initial', 'traite', 'AGENT_001'),
    (13, 'indu', -250.00, '2024-03-15', '2024-03-20', 'INDU', 'Trop percu', 'traite', 'AGENT_002'),
    (6, 'rappel', 450.00, '2024-03-10', NULL, 'ERR_BANQUE', 'IBAN incorrect', 'en_attente', 'AGENT_003'),
    (22, 'regularisation', -150.00, '2024-02-20', NULL, 'DOUBLON', 'Doublon detecte', 'en_attente', 'AGENT_004');

INSERT INTO anomalies_detectees 
    (table_concernee, enregistrement_id, type_anomalie, description, gravite, detectee_par)
VALUES
    ('allocataires', 15, 'valeur_aberrante', 'Date de naissance 1900-01-01', 'moyenne', 'systeme'),
    ('allocataires', 18, 'format_incorrect', 'Telephone avec points', 'faible', 'agent');
