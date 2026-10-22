IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_FIRSTMILE_HEAD'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN  
CREATE TABLE [dbo].[TBL_FIRSTMILE_HEAD](
	[row_id] [int] NOT NULL,
    firstmile_no VARCHAR(100) NULL,
    fmdate DATETIME2 NULL,
    fmtime DATETIME2 NULL,
    drivername VARCHAR(100) NULL,
    remarks TEXT NULL,
    createdatetime DATETIME2 NULL,
    fm_vehicle2vehicle INT NULL,
    fm_from2branch INT NULL,
    fm_create2user INT NULL,
    fm_status2app_elm INT NULL,
    fm_loader2contact INT NULL,
    contactno VARCHAR(10) NULL,
    no_of_labour INT NULL,
    start_time VARCHAR(20) NULL,
    end_time VARCHAR(20) NULL,
    start_kms VARCHAR(10) NULL,
    fm_superviser2contact INT NULL,
    fm_from2area INT NULL,
    fmto2area INT NULL,
    ConsolidateEwayBills VARCHAR(500) NULL,
    vendor2bus_Cust INT NULL,
    SaveThrAngularPage INT NULL,
    bank_name INT NULL,
    fm_head2trip INT NULL,
	is_final BIT 

 CONSTRAINT [PK_tbl_fisrtmile_head] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','firstmile_no','VARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','fmdate','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','fmtime','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','drivername','VARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','remarks','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','createdatetime','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','fm_vehicle2vehicle','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','fm_from2branch','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','fm_create2user','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','fm_status2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','fm_loader2contact','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','contactno','VARCHAR(10)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','no_of_labour','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','start_time','VARCHAR(20)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','end_time','VARCHAR(20)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','start_kms','VARCHAR(10)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','fm_superviser2contact','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','fm_from2area','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','fmto2area','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','ConsolidateEwayBills','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','vendor2bus_Cust','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','SaveThrAngularPage','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','bank_name','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','fm_head2trip','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_HEAD','is_final','BIT',0;

End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_FIRSTMILE_HEAD'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_FIRSTMILE_HEAD', 
        @sSeqName   = 'seq_FIRSTMILE_HEAD';

    GRANT UPDATE ON OBJECT::seq_FIRSTMILE_HEAD TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_FIRSTMILE_HEAD')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_FIRSTMILE_HEAD
    ADD CONSTRAINT DF_TBL_FIRSTMILE_HEAD_ROWID
    DEFAULT (NEXT VALUE FOR seq_FIRSTMILE_HEAD) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_FIRSTMILE_HEAD)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_FIRSTMILE_HEAD;

    SET @sql = 'ALTER SEQUENCE seq_FIRSTMILE_HEAD RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO

--IF EXISTS (
--    SELECT 1
--    FROM sys.columns
--    WHERE Name = N'temposheet_no'
--      AND Object_ID = Object_ID(N'dbo.TBL_FIRSTMILE_HEAD')
--)
--BEGIN
--    EXEC sp_rename 
--        'dbo.TBL_FIRSTMILE_HEAD.temposheet_no', 
--        'firstmile_no', 
--        'COLUMN';
--END
--GO


