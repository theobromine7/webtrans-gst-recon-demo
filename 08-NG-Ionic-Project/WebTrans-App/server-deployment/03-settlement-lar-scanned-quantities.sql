-- SQL Server. Deploy with the supplied models and existing API save/read integration.
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF OBJECT_ID('dbo.TBL_Settlement_Head','U') IS NULL OR OBJECT_ID('dbo.tbl_settlement_detail','U') IS NULL
 OR OBJECT_ID('dbo.TBL_LAR_HEAD','U') IS NULL OR OBJECT_ID('dbo.TBL_LAR_DETAILS','U') IS NULL
 THROW 50001, 'Expected Settlement/LAR tables are missing. Check database and schema.', 1;
IF COL_LENGTH('dbo.TBL_Settlement_Head','Scanned_Total_QTY') IS NULL
 ALTER TABLE dbo.TBL_Settlement_Head ADD Scanned_Total_QTY INT NOT NULL CONSTRAINT DF_set_head_scan DEFAULT(0);
IF COL_LENGTH('dbo.tbl_settlement_detail','Scanned_QTY') IS NULL
 ALTER TABLE dbo.tbl_settlement_detail ADD Scanned_QTY INT NOT NULL CONSTRAINT DF_set_detail_scan DEFAULT(0);
IF COL_LENGTH('dbo.TBL_LAR_HEAD','Scanned_Total_QTY') IS NULL
 ALTER TABLE dbo.TBL_LAR_HEAD ADD Scanned_Total_QTY INT NOT NULL CONSTRAINT DF_lar_head_scan DEFAULT(0);
IF COL_LENGTH('dbo.TBL_LAR_DETAILS','Scanned_QTY') IS NULL
 ALTER TABLE dbo.TBL_LAR_DETAILS ADD Scanned_QTY INT NOT NULL CONSTRAINT DF_lar_detail_scan DEFAULT(0);
COMMIT;
-- Ensure existing SELECT projections include the columns under their C# property names.
-- Settlement detail: det.Scanned_QTY AS ScannedQty; head: head.Scanned_Total_QTY AS ScannedTotalQty.
-- LAR detail: det.Scanned_QTY AS ScannedQty; head: head.Scanned_Total_QTY AS ScannedTotalQty.
-- Do not project GDM scan counts into LAR or DRS scan counts into Settlement: each operation counts independently.
