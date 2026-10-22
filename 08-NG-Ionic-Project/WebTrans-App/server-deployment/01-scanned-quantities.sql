-- Manual SQL Server deployment. Verified table names from supplied C# ObjectInfo attributes.
-- Back up and deploy to the intended database. No table, quantity or date columns are created.
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF OBJECT_ID('dbo.tbl_gdm_head','U') IS NULL OR OBJECT_ID('dbo.tbl_gdm_details','U') IS NULL
 OR OBJECT_ID('dbo.TBL_TEMPOSHEET_HEAD','U') IS NULL OR OBJECT_ID('dbo.TBL_TEMPOSHEET_DET','U') IS NULL
 THROW 50001, 'Expected WebTrans tables are missing. Verify database and schema.', 1;
IF COL_LENGTH('dbo.tbl_gdm_head','Scanned_Total_QTY') IS NULL
 ALTER TABLE dbo.tbl_gdm_head ADD Scanned_Total_QTY INT NOT NULL CONSTRAINT DF_gdm_head_Scanned_Total_QTY DEFAULT(0);
IF COL_LENGTH('dbo.tbl_gdm_details','Scanned_QTY') IS NULL
 ALTER TABLE dbo.tbl_gdm_details ADD Scanned_QTY INT NOT NULL CONSTRAINT DF_gdm_details_Scanned_QTY DEFAULT(0);
IF COL_LENGTH('dbo.TBL_TEMPOSHEET_HEAD','Scanned_Total_QTY') IS NULL
 ALTER TABLE dbo.TBL_TEMPOSHEET_HEAD ADD Scanned_Total_QTY INT NOT NULL CONSTRAINT DF_ts_head_Scanned_Total_QTY DEFAULT(0);
IF COL_LENGTH('dbo.TBL_TEMPOSHEET_DET','Scanned_QTY') IS NULL
 ALTER TABLE dbo.TBL_TEMPOSHEET_DET ADD Scanned_QTY INT NOT NULL CONSTRAINT DF_ts_det_Scanned_QTY DEFAULT(0);
-- Existing columns are deliberately left untouched. Verify any pre-existing definition below.
COMMIT;
SELECT OBJECT_SCHEMA_NAME(c.object_id) AS [Schema],OBJECT_NAME(c.object_id) AS [Table],c.name,t.name AS [Type],c.is_nullable,dc.definition
FROM sys.columns c JOIN sys.types t ON c.user_type_id=t.user_type_id
LEFT JOIN sys.default_constraints dc ON dc.object_id=c.default_object_id
WHERE c.object_id IN (OBJECT_ID('dbo.tbl_gdm_head'),OBJECT_ID('dbo.tbl_gdm_details'),OBJECT_ID('dbo.TBL_TEMPOSHEET_HEAD'),OBJECT_ID('dbo.TBL_TEMPOSHEET_DET'))
AND c.name IN ('Scanned_QTY','Scanned_Total_QTY');
