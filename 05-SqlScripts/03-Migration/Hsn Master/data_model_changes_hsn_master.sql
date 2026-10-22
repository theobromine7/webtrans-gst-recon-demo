

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'isactive'
      AND Object_ID = Object_ID('dbo.TBL_HSN_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_HSN_HEAD
    ADD isactive bit;
END
GO



