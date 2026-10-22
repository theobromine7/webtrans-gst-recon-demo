---------------------------------------------------------
-- STEP 1: CREATE TABLE (IF NOT EXISTS)
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_AREA' 
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
   CREATE TABLE [dbo].[TBL_AREA](
	[row_id] [int] NOT NULL,
	[name] [varchar](50) NULL,
	[pincode] [varchar](6) NULL,
	[note] [varchar](max) NULL,
	[reserv1] [varchar](50) NULL,
	[reserv2] [varchar](max) NULL,
	[area_belongs2district] [int] NULL,
	[area_belongs2city] [int] NULL,
	[createdate] [datetime2](7) NULL,
	[updatedate] [datetime2](7) NULL,
	[category] [varchar](100) NULL,
	[is_crossing] [bit] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
ELSE
BEGIN
    ---------------------------------------------------------
    -- STEP 2: SYNC COLUMNS USING YOUR SP
    ---------------------------------------------------------
    
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_AREA','name','VARCHAR(50)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_AREA','pincode','VARCHAR(6)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_AREA','note','VARCHAR(MAX)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_AREA','reserv1','VARCHAR(50)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_AREA','reserv2','VARCHAR(MAX)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_AREA','area_belongs2district','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_AREA','area_belongs2city','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_AREA','createdate','DATETIME2(7)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_AREA','updatedate','DATETIME2(7)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_AREA','category','VARCHAR(100)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_AREA','is_crossing','BIT',1;
END
GO


---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (IF NOT EXISTS)
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_TBL_area'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_AREA', 
        @sSeqName   = 'seq_TBL_area';

    GRANT UPDATE ON OBJECT::seq_TBL_area TO PUBLIC;
END
GO


---------------------------------------------------------
-- STEP 4: ATTACH DEFAULT TO row_id (IF NOT EXISTS)
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_AREA')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_AREA
    ADD CONSTRAINT DF_TBL_AREA_ROWID
    DEFAULT (NEXT VALUE FOR seq_TBL_area) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC WITH DATA)
---------------------------------------------------------
IF EXISTS (SELECT 1 FROM dbo.TBL_AREA)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_AREA;

    SET @sql = 'ALTER SEQUENCE seq_TBL_area RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO