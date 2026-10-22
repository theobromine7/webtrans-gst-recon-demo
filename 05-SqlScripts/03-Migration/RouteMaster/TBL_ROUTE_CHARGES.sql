IF NOT EXISTS ( SELECT 1 FROM sys.tables WHERE name = 'TBL_ROUTE_CHARGES'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE dbo.TBL_ROUTE_CHARGES
    (
        row_id INT NOT NULL PRIMARY KEY,
        route_charg2route_head INT NULL,
        route_charg2charg_head INT NULL,
        amount_1 FLOAT NULL,
        amount_2 FLOAT NULL
    );
END;
GO
