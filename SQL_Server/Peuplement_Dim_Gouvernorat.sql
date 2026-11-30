USE DW_SONEDE;
GO

INSERT INTO dbo.Dim_Gouvernorat (Nom_Gouvernorat, Libelle_Desserte, Code_Pluviometrie)
VALUES
    ('Ariana',       'Ariana',       'TUN.2482993'),
    ('Béja',         'Beja',         'TUN.2482994'),
    ('Ben Arous',    'Ben Arous',    'TUN.2482995'),
    ('Bizerte',      'Bizerte',      'TUN.2482996'),
    ('Gabès',        'Gabes',        'TUN.2482997'),
    ('Gafsa',        'Gafsa',        'TUN.2482998'),
    ('Jendouba',     'Jendouba',     'TUN.2482999'),
    ('Kairouan',     'Kairouan',     'TUN.2483000'),
    ('Kasserine',    'Kasserine',    'TUN.2483001'),
    ('Kébili',       'Kebili',       'TUN.2483002'),
    ('Le Kef',       'Le Kef',       'TUN.2483003'),
    ('Mahdia',       'Mahdia',       'TUN.2483004'),
    ('Médenine',     'Medenine',     'TUN.2483005'),
    ('Monastir',     'Monastir',     'TUN.2483006'),
    ('Nabeul',       'Nabeul',       'TUN.2483007'),
    ('Sfax',         'Sfax',         'TUN.2483008'),
    ('Sidi Bouzid',  'Sidi Bouzid',  'TUN.2483009'),
    ('Siliana',      'Siliana',      'TUN.2483010'),
    ('Sousse',       'Sousse',       'TUN.2483011'),
    ('Tataouine',    'Tataouine',    'TUN.2483012'),
    ('Tozeur',       'Tozeur',       'TUN.2483013'),
    ('Tunis',        'Tunis',        'TUN.2483014'),
    ('Zaghouan',     'Zaghouan',     'TUN.2483015'),
    ('La Manouba',   'Manouba',      'TUN.2483016');
GO

ALTER TABLE dbo.Fact_Desserte_Population ADD ID_Gouvernorat INT NULL;
ALTER TABLE dbo.Dim_Pluviometrie ADD ID_Gouvernorat INT NULL;
GO

UPDATE F
SET F.ID_Gouvernorat = G.ID_Gouvernorat
FROM dbo.Fact_Desserte_Population F
INNER JOIN dbo.Dim_Gouvernorat G ON LTRIM(RTRIM(F.Gouvernorat)) = G.Libelle_Desserte;

UPDATE P
SET P.ID_Gouvernorat = G.ID_Gouvernorat
FROM dbo.Dim_Pluviometrie P
INNER JOIN dbo.Dim_Gouvernorat G ON LTRIM(RTRIM(P.Code_Gouvernorat)) = G.Code_Pluviometrie;
GO

SELECT COUNT(*) AS Desserte_Sans_ID FROM dbo.Fact_Desserte_Population WHERE ID_Gouvernorat IS NULL;
SELECT COUNT(*) AS Pluvio_Sans_ID   FROM dbo.Dim_Pluviometrie WHERE ID_Gouvernorat IS NULL;