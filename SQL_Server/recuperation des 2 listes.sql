--Récupérer les 2 listes complètes--

USE DW_SONEDE;
GO

-- Liste 1 : Les 24 libellés exacts de Desserte
SELECT DISTINCT Gouvernorat 
FROM dbo.Fact_Desserte_Population 
ORDER BY Gouvernorat;

-- Liste 2 : Les 24 codes exacts de Pluviométrie
SELECT DISTINCT Code_Gouvernorat 
FROM dbo.Dim_Pluviometrie 
ORDER BY Code_Gouvernorat;