USE DW_SONEDE;
GO

-- ============================================================================
-- 1. VUE PLUVIOMÉTRIE MENSUELLE, SAISONNIÈRE ET ANNÉE HYDROLOGIQUE
-- ============================================================================
CREATE OR ALTER VIEW dbo.vw_Pluviometrie_Analytique AS
SELECT 
    p.ID_Pluvio,
    p.ID_Gouvernorat,
    g.Nom_Gouvernorat,
    p.Code_Gouvernorat,
    p.Annee,
    p.Mois,
    CASE 
        WHEN p.Mois IN (12, 1, 2) THEN 'Hiver'
        WHEN p.Mois IN (3, 4, 5)  THEN 'Printemps'
        WHEN p.Mois IN (6, 7, 8)  THEN 'Été'
        ELSE 'Automne'
    END AS Saison,
    CASE 
        WHEN p.Mois >= 9 THEN CONCAT(p.Annee, '-', p.Annee + 1)
        ELSE CONCAT(p.Annee - 1, '-', p.Annee)
    END AS Annee_Hydrologique,
    p.Precipitation_mm,
    CASE 
        WHEN p.Precipitation_mm = 0  THEN 'Sec (0 mm)'
        WHEN p.Precipitation_mm < 15 THEN 'Faible (< 15 mm)'
        WHEN p.Precipitation_mm < 50 THEN 'Modéré (15-50 mm)'
        ELSE 'Abondant (>= 50 mm)'
    END AS Niveau_Pluie
FROM dbo.Dim_Pluviometrie p
INNER JOIN dbo.Dim_Gouvernorat g 
    ON p.ID_Gouvernorat = g.ID_Gouvernorat;
GO

-- ============================================================================
-- 2. VUE DESSERTE PAR GOUVERNORAT ET PAR ANNÉE (Communal vs Non-Communal)
-- ============================================================================
CREATE OR ALTER VIEW dbo.vw_Desserte_Analytique AS
WITH Pivot_Pop AS (
    SELECT 
        f.ID_Gouvernorat,
        g.Nom_Gouvernorat,
        f.Annee,
        SUM(CASE WHEN f.Type_Population = 'Effectif-population-Communal' 
                 THEN f.Effectif_Milliers ELSE 0 END) AS Pop_Communale_Totale,
        SUM(CASE WHEN f.Type_Population = 'Effectif-population-non- Communal' 
                 THEN f.Effectif_Milliers ELSE 0 END) AS Pop_Non_Communale_Totale,
        SUM(CASE WHEN f.Type_Population = 'Population-Communal-desservie-par-sonede' 
                 THEN f.Effectif_Milliers ELSE 0 END) AS Pop_Communale_SONEDE,
        SUM(CASE WHEN f.Type_Population = 'Population-non-Communal-desservie-par-sonede' 
                 THEN f.Effectif_Milliers ELSE 0 END) AS Pop_Non_Communale_SONEDE,
        SUM(CASE WHEN f.Type_Population = 'Population-non-Communal-desservie-par-genie-rurale' 
                 THEN f.Effectif_Milliers ELSE 0 END) AS Pop_Non_Communale_Genie_Rural
    FROM dbo.Fact_Desserte_Population f
    INNER JOIN dbo.Dim_Gouvernorat g 
        ON f.ID_Gouvernorat = g.ID_Gouvernorat
    GROUP BY f.ID_Gouvernorat, g.Nom_Gouvernorat, f.Annee
)
SELECT 
    ID_Gouvernorat,
    Nom_Gouvernorat,
    Annee,
    Pop_Communale_Totale,
    Pop_Non_Communale_Totale,
    (Pop_Communale_Totale + Pop_Non_Communale_Totale) AS Pop_Totale_Gouvernorat,
    Pop_Communale_SONEDE,
    Pop_Non_Communale_SONEDE,
    Pop_Non_Communale_Genie_Rural,
    (Pop_Communale_SONEDE + Pop_Non_Communale_SONEDE) AS Pop_Totale_Desservie_SONEDE,
    (Pop_Communale_SONEDE + Pop_Non_Communale_SONEDE + Pop_Non_Communale_Genie_Rural) AS Pop_Totale_Desservie_Globale,
    -- Taux de desserte Communal (SONEDE) en %
    CASE WHEN Pop_Communale_Totale > 0 
         THEN ROUND((Pop_Communale_SONEDE * 100.0) / Pop_Communale_Totale, 2) 
         ELSE NULL END AS Taux_Desserte_Communal_Pct,
    -- Taux de desserte Non-Communal (SONEDE uniquement) en %
    CASE WHEN Pop_Non_Communale_Totale > 0 
         THEN ROUND((Pop_Non_Communale_SONEDE * 100.0) / Pop_Non_Communale_Totale, 2) 
         ELSE NULL END AS Taux_Desserte_NonCommunal_SONEDE_Pct,
    -- Taux de desserte Non-Communal Global (SONEDE + Génie Rural) en %
    CASE WHEN Pop_Non_Communale_Totale > 0 
         THEN ROUND(((Pop_Non_Communale_SONEDE + Pop_Non_Communale_Genie_Rural) * 100.0) / Pop_Non_Communale_Totale, 2) 
         ELSE NULL END AS Taux_Desserte_NonCommunal_Global_Pct,
    -- Taux de desserte Global du Gouvernorat (SONEDE + Génie Rural) en %
    CASE WHEN (Pop_Communale_Totale + Pop_Non_Communale_Totale) > 0 
         THEN ROUND(((Pop_Communale_SONEDE + Pop_Non_Communale_SONEDE + Pop_Non_Communale_Genie_Rural) * 100.0) / (Pop_Communale_Totale + Pop_Non_Communale_Totale), 2) 
         ELSE NULL END AS Taux_Desserte_Global_Gouvernorat_Pct
FROM Pivot_Pop;
GO

-- ============================================================================
-- 3. VUE CROISÉE : DESSERTE VS PLUVIOMÉTRIE ANNUELLE PAR GOUVERNORAT
-- ============================================================================
CREATE OR ALTER VIEW dbo.vw_Croisement_Desserte_Pluvio AS
WITH Pluvio_Annuelle AS (
    SELECT 
        ID_Gouvernorat,
        Annee,
        SUM(Precipitation_mm) AS Cumul_Pluie_mm,
        ROUND(AVG(Precipitation_mm), 2) AS Moyenne_Mensuelle_mm,
        SUM(CASE WHEN Precipitation_mm < 5 THEN 1 ELSE 0 END) AS Nb_Mois_Secs
    FROM dbo.Dim_Pluviometrie
    GROUP BY ID_Gouvernorat, Annee
)
SELECT 
    d.ID_Gouvernorat,
    d.Nom_Gouvernorat,
    d.Annee,
    d.Pop_Totale_Gouvernorat,
    d.Pop_Totale_Desservie_SONEDE,
    d.Pop_Totale_Desservie_Globale,
    d.Taux_Desserte_Communal_Pct,
    d.Taux_Desserte_NonCommunal_SONEDE_Pct,
    d.Taux_Desserte_NonCommunal_Global_Pct,
    d.Taux_Desserte_Global_Gouvernorat_Pct,
    p.Cumul_Pluie_mm,
    p.Moyenne_Mensuelle_mm,
    p.Nb_Mois_Secs
FROM dbo.vw_Desserte_Analytique d
LEFT JOIN Pluvio_Annuelle p 
    ON d.ID_Gouvernorat = p.ID_Gouvernorat 
    AND d.Annee = p.Annee;
GO