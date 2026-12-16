-- Atelier 13 · base « cyclowallonie_it », remplie au premier lancement
-- Données inventées (entreprise fictive). Relancer ce script ne crée rien en double.
-- Variable sqlcmd attendue : MOT_DE_PASSE_AGENT (compte en lecture seule de l'agent)

IF DB_ID(N'cyclowallonie_it') IS NULL
    CREATE DATABASE cyclowallonie_it;
GO
USE cyclowallonie_it;
GO

IF OBJECT_ID(N'dbo.magasins') IS NULL
CREATE TABLE dbo.magasins (
    code        CHAR(3)       NOT NULL PRIMARY KEY,
    ville       NVARCHAR(50)  NOT NULL,
    adresse_ip  VARCHAR(15)   NOT NULL,
    version_caisse VARCHAR(10) NOT NULL
);
IF OBJECT_ID(N'dbo.vm') IS NULL
CREATE TABLE dbo.vm (
    nom         VARCHAR(30)   NOT NULL PRIMARY KEY,
    role        NVARCHAR(200) NOT NULL,
    adresse_ip  VARCHAR(15)   NOT NULL,
    systeme     NVARCHAR(50)  NOT NULL
);
IF OBJECT_ID(N'dbo.changements') IS NULL
CREATE TABLE dbo.changements (
    id          INT IDENTITY  PRIMARY KEY,
    quand       DATETIME2(0)  NOT NULL,
    vm          VARCHAR(30)   NULL,
    service     VARCHAR(30)   NULL,
    quoi        NVARCHAR(300) NOT NULL,
    qui         NVARCHAR(50)  NOT NULL
);
IF OBJECT_ID(N'dbo.incidents') IS NULL
CREATE TABLE dbo.incidents (
    id          VARCHAR(12)   NOT NULL PRIMARY KEY,
    debut       DATETIME2(0)  NOT NULL,
    fin         DATETIME2(0)  NULL,
    vm          VARCHAR(30)   NOT NULL,
    service     VARCHAR(30)   NULL,
    gravite     VARCHAR(10)   NOT NULL,
    statut      VARCHAR(10)   NOT NULL,
    symptome    NVARCHAR(300) NOT NULL,
    cause       NVARCHAR(300) NULL,
    resolution  NVARCHAR(300) NULL
);
IF OBJECT_ID(N'dbo.releves_disque') IS NULL
CREATE TABLE dbo.releves_disque (
    releve_le   DATETIME2(0)  NOT NULL,
    vm          VARCHAR(30)   NOT NULL,
    point_montage VARCHAR(20) NOT NULL,
    occupe_go   DECIMAL(5,1)  NOT NULL,
    taille_go   DECIMAL(5,1)  NOT NULL,
    PRIMARY KEY (releve_le, vm, point_montage)
);
IF OBJECT_ID(N'dbo.astreinte') IS NULL
CREATE TABLE dbo.astreinte (
    semaine_du  DATE          NOT NULL PRIMARY KEY,
    technicien  NVARCHAR(30)  NOT NULL
);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.magasins)
INSERT INTO dbo.magasins (code, ville, adresse_ip, version_caisse) VALUES
 ('ARL', N'Arlon', '192.0.2.11', '4.1'), ('CHA', N'Charleroi', '192.0.2.12', '4.1'),
 ('GEM', N'Gembloux', '192.0.2.13', '4.1'), ('HUY', N'Huy', '192.0.2.14', '4.1'),
 ('LIE', N'Liège', '192.0.2.15', '4.2'), ('LLN', N'Louvain-la-Neuve', '192.0.2.16', '4.1'),
 ('MAR', N'Marche-en-Famenne', '192.0.2.17', '4.1'), ('MON', N'Mons', '192.0.2.18', '4.1'),
 ('NAM', N'Namur', '192.0.2.19', '4.1'), ('TOU', N'Tournai', '192.0.2.20', '4.1'),
 ('VER', N'Verviers', '192.0.2.21', '4.1'), ('WAV', N'Wavre', '192.0.2.22', '4.1');

IF NOT EXISTS (SELECT 1 FROM dbo.vm)
INSERT INTO dbo.vm (nom, role, adresse_ip, systeme) VALUES
 ('vm-boutique-01', N'Boutique en ligne : nginx devant l''API de stock cw-stock (port 8080 en local)', '192.0.2.101', N'Ubuntu 24.04 LTS'),
 ('vm-boutique-02', N'Boutique en ligne : nginx devant l''API de stock cw-stock (port 8080 en local)', '192.0.2.102', N'Ubuntu 24.04 LTS'),
 ('vm-caisses',     N'Serveur central des caisses, synchronisation SSH chaque nuit à 03:00', '192.0.2.110', N'Ubuntu 24.04 LTS'),
 ('vm-sauvegarde',  N'Archives de toutes les VM, dans /srv/sauvegardes/<nom de la VM>/', '192.0.2.120', N'Ubuntu 24.04 LTS');

IF NOT EXISTS (SELECT 1 FROM dbo.changements)
INSERT INTO dbo.changements (quand, vm, service, quoi, qui) VALUES
 ('2026-11-26T22:00:00', 'vm-boutique-02', 'cw-stock', N'Déploiement de cw-stock 2.6', N'Prestataire web'),
 ('2026-11-26T22:00:00', 'vm-boutique-01', 'cw-stock', N'Déploiement de cw-stock 2.6', N'Prestataire web'),
 ('2026-12-10T15:00:00', 'vm-boutique-02', 'cw-stock', N'Compression des anciens logs de cw-stock, active dès la rotation de la nuit', N'Karim'),
 ('2026-12-11T19:30:00', NULL, 'caisse', N'Mise à jour 4.2 de la caisse du magasin de Liège', N'Thomas'),
 ('2026-12-12T13:45:00', 'vm-boutique-02', 'cw-stock', N'cw-stock redémarré pour préparer le déploiement', N'Prestataire web'),
 ('2026-12-12T14:01:00', 'vm-boutique-02', 'cw-stock', N'Déploiement de cw-stock 2.7', N'Prestataire web'),
 ('2026-12-12T14:20:00', 'vm-boutique-02', 'cw-stock', N'cw-stock redémarré à la main après un appel de Sarah', N'Prestataire web');

IF NOT EXISTS (SELECT 1 FROM dbo.incidents)
INSERT INTO dbo.incidents (id, debut, fin, vm, service, gravite, statut, symptome, cause, resolution) VALUES
 ('INC-2026-041', '2026-11-26T22:01:00', '2026-11-26T22:07:00', 'vm-boutique-02', 'cw-stock', 'moyenne', 'clos',
  N'Erreurs 502 sur /api/stock et /panier pendant 6 minutes',
  N'cw-stock 2.6 ne répondait pas sur le port 8080 après le déploiement de 22:00',
  N'Redémarrage de cw-stock par le prestataire ; demande de vérification de démarrage ajoutée au contrat'),
 ('INC-2026-044', '2026-12-04T06:00:00', '2026-12-04T09:30:00', 'vm-boutique-02', NULL, 'faible', 'clos',
  N'Alerte disque : /var à 91 %',
  N'Journaux de cw-stock non compressés',
  N'Anciens journaux purgés après accord du responsable d''astreinte (RB-02)'),
 ('INC-2026-047', '2026-12-12T14:02:00', '2026-12-12T14:20:00', 'vm-boutique-02', 'cw-stock', 'haute', 'ouvert',
  N'Erreurs 502 sur la boutique en ligne, signalées par Sarah', NULL, NULL),
 ('INC-2026-048', '2026-12-13T03:00:00', NULL, 'vm-caisses', 'sshd', 'moyenne', 'ouvert',
  N'Alerte « échecs SSH » sur vm-caisses, reçue par Thomas d''astreinte', NULL, NULL);

IF NOT EXISTS (SELECT 1 FROM dbo.releves_disque)
INSERT INTO dbo.releves_disque (releve_le, vm, point_montage, occupe_go, taille_go) VALUES
 ('2026-12-01T06:00:00','vm-boutique-02','/var',21.4,40),('2026-12-02T06:00:00','vm-boutique-02','/var',22.6,40),
 ('2026-12-03T06:00:00','vm-boutique-02','/var',23.1,40),('2026-12-04T06:00:00','vm-boutique-02','/var',24.5,40),
 ('2026-12-05T06:00:00','vm-boutique-02','/var',24.8,40),('2026-12-06T06:00:00','vm-boutique-02','/var',26.3,40),
 ('2026-12-07T06:00:00','vm-boutique-02','/var',27.2,40),('2026-12-08T06:00:00','vm-boutique-02','/var',27.9,40),
 ('2026-12-09T06:00:00','vm-boutique-02','/var',29.4,40),('2026-12-10T06:00:00','vm-boutique-02','/var',30.1,40),
 ('2026-12-11T06:00:00','vm-boutique-02','/var',23.6,40);

IF NOT EXISTS (SELECT 1 FROM dbo.astreinte)
INSERT INTO dbo.astreinte (semaine_du, technicien) VALUES
 ('2026-11-30', N'Sarah'), ('2026-12-07', N'Thomas'), ('2026-12-14', N'Karim');
GO

-- Le compte de l'agent : lecture seule, rien d'autre
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'agent_lecture')
    CREATE LOGIN agent_lecture WITH PASSWORD = N'$(MOT_DE_PASSE_AGENT)', CHECK_POLICY = ON;
GO
USE cyclowallonie_it;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'agent_lecture')
BEGIN
    CREATE USER agent_lecture FOR LOGIN agent_lecture;
    ALTER ROLE db_datareader ADD MEMBER agent_lecture;
END
GO
PRINT N'Base cyclowallonie_it prête.';
GO
