USE DW_SONEDE;
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_FactDesserte_DimGouvernorat')
BEGIN
    ALTER TABLE dbo.Fact_Desserte_Population
    ADD CONSTRAINT FK_FactDesserte_DimGouvernorat
    FOREIGN KEY (ID_Gouvernorat) REFERENCES dbo.Dim_Gouvernorat(ID_Gouvernorat);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_DimPluviometrie_DimGouvernorat')
BEGIN
    ALTER TABLE dbo.Dim_Pluviometrie
    ADD CONSTRAINT FK_DimPluviometrie_DimGouvernorat
    FOREIGN KEY (ID_Gouvernorat) REFERENCES dbo.Dim_Gouvernorat(ID_Gouvernorat);
END
GO