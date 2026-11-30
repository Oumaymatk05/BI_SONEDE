--Extraire les valeurs géographiques exactes de  deux tables: Fact_Desserte_Population et Dim_Pluviometrie--

USE DW_SONEDE;
GO

SELECT DISTINCT Gouvernorat FROM dbo.Fact_Desserte_Population ORDER BY Gouvernorat;
SELECT TOP 25 * FROM dbo.Dim_Pluviometrie;