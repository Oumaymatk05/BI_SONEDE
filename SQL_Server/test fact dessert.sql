USE DW_SONEDE;
GO

SELECT 
    COUNT(*) AS Total_Lignes,
    COUNT(DISTINCT Gouvernorat) AS Nb_Gouvernorats,
    SUM(CASE WHEN Effectif_Milliers IS NULL THEN 1 ELSE 0 END) AS Nb_Nulls
FROM dbo.Fact_Desserte_Population;