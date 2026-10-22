IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_HSN_HEAD'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_HSN_HEAD](
	    [row_id] INT NOT NULL,
	    [hsn_no] VARCHAR(50) NULL,
	    [creat_date] DATETIME2(7) NULL,
	    [remarks] VARCHAR(200) NULL,
	    [cgst] FLOAT NULL,
	    [sgst] FLOAT NULL,
	    [igst] FLOAT NULL,
	    [ugst] FLOAT NULL,
	    [hsn_head2app_elm] INT NULL,
	    [isactive] BIT NULL,

    CONSTRAINT [PK_tbl_hsn_head] PRIMARY KEY CLUSTERED
    (
	    row_id ASC
    )
    WITH
    (
	    PAD_INDEX = OFF,
	    STATISTICS_NORECOMPUTE = OFF,
	    IGNORE_DUP_KEY = OFF,
	    ALLOW_ROW_LOCKS = ON,
	    ALLOW_PAGE_LOCKS = ON,
	    FILLFACTOR = 90
    )

    ) ON [PRIMARY]

    PRINT 'TBL_HSN_HEAD table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='hsn_no',@DataType='VARCHAR(50)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='creat_date',@DataType='DATETIME2(7)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='remarks',@DataType='VARCHAR(200)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='cgst',@DataType='FLOAT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='sgst',@DataType='FLOAT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='igst',@DataType='FLOAT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='ugst',@DataType='FLOAT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='hsn_head2app_elm',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='isactive',@DataType='BIT',@IsNullable=1;

    PRINT 'TBL_HSN_HEAD table already exists. Missing columns checked.'

END

GO 

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_HSN_HEAD'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_HSN_HEAD', 
        @sSeqName   = 'seq_HSN_HEAD';

    GRANT UPDATE ON OBJECT::seq_HSN_HEAD TO PUBLIC;
END
GO


---------------------------------------------------------
-- STEP 4: ATTACH DEFAULT (LINK SEQUENCE TO ROW_ID COLUMN)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_HSN_HEAD')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_HSN_HEAD
    ADD CONSTRAINT DF_TBL_HSN_HEAD_ROWID
    DEFAULT (NEXT VALUE FOR seq_HSN_HEAD) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.TBL_HSN_HEAD)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_HSN_HEAD;

    SET @sql = 'ALTER SEQUENCE seq_HSN_HEAD RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO








