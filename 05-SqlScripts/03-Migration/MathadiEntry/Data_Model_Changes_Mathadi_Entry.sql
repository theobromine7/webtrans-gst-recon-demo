

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'IsFinal'
      AND Object_ID = Object_ID('dbo.TBL_MATHADIHEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_MATHADIHEAD
    ADD IsFinal BIT;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'lr_id'
      AND Object_ID = Object_ID('dbo.TBL_MATHADIDETAILS')
)
BEGIN
    ALTER TABLE dbo.TBL_MATHADIDETAILS
    ADD lr_id varchar(200);
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'doc_no'
      AND Object_ID = Object_ID('dbo.TBL_MATHADIDETAILS')
)
BEGIN
    ALTER TABLE dbo.TBL_MATHADIDETAILS
    ADD doc_no varchar(200);
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'doc_row_id'
      AND Object_ID = Object_ID('dbo.TBL_MATHADIDETAILS')
)
BEGIN
    ALTER TABLE dbo.TBL_MATHADIDETAILS
    ADD doc_row_id INT;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'doc_date'
      AND Object_ID = Object_ID('dbo.TBL_MATHADIDETAILS')
)
BEGIN
    ALTER TABLE dbo.TBL_MATHADIDETAILS
    ADD doc_date DATETIME;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'vehicle_no'
      AND Object_ID = Object_ID('dbo.TBL_MATHADIDETAILS')
)
BEGIN
    ALTER TABLE dbo.TBL_MATHADIDETAILS
    ADD vehicle_no Varchar(200);
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'vehicle_no_row_id'
      AND Object_ID = Object_ID('dbo.TBL_MATHADIDETAILS')
)
BEGIN
    ALTER TABLE dbo.TBL_MATHADIDETAILS
    ADD vehicle_no_row_id INT;
END
GO







