CREATE TABLE dbo.Dim_Gouvernorat (
    ID_Gouvernorat INT IDENTITY(1,1) PRIMARY KEY,
    Nom_Gouvernorat VARCHAR(50) NOT NULL,      
    Libelle_Desserte VARCHAR(50) NOT NULL,     
    Code_Pluviometrie VARCHAR(50) NOT NULL     
);
GO