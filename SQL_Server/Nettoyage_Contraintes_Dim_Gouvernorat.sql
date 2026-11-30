USE DW_SONEDE;
GO

-- 1. Supprimer les 24 lignes en double (garder uniquement ID_Gouvernorat de 1 à 24)
DELETE FROM dbo.Dim_Gouvernorat
WHERE ID_Gouvernorat > 24;
GO

-- 2. Ajouter des contraintes d'unicité pour empêcher tout futur doublon
ALTER TABLE dbo.Dim_Gouvernorat ADD CONSTRAINT UQ_DimGouv_Desserte UNIQUE (Libelle_Desserte);
ALTER TABLE dbo.Dim_Gouvernorat ADD CONSTRAINT UQ_DimGouv_Pluvio   UNIQUE (Code_Pluviometrie);
GO

-- 3. Contrôle final : doit afficher 24 gouvernorats et 0 ligne sans ID
SELECT COUNT(*) AS Total_Gouvernorats FROM dbo.Dim_Gouvernorat;
SELECT COUNT(*) AS Desserte_Sans_ID   FROM dbo.Fact_Desserte_Population WHERE ID_Gouvernorat IS NULL;
SELECT COUNT(*) AS Pluvio_Sans_ID     FROM dbo.Dim_Pluviometrie WHERE ID_Gouvernorat IS NULL;