
IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'Tbl_REQUISITION_HEAD'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE Tbl_REQUISITION_HEAD
([row_id] [int] NOT NULL,
	[jobcard2head] [int] NOT NULL,
	[req_no] [nvarchar](100) NULL,
	[req2created_branch] [bigint] NULL,
	[req_status2app_list_elm] [bigint] NULL,
	[create_date] [datetime] NULL,
	[update_date] [datetime] NULL,
	[createdby_user] [int] NULL,
	[updatedby_user] [int] NULL,
	[createdIP] [nvarchar](50) NULL,
	[updatedIP] [nvarchar](50) NULL,
	[updatedby_branch] [int] NULL,
	[remarks] [nvarchar](500) NULL,
	[requisition_date] [datetime] NULL,
	--[po_number] [nvarchar](50) NULL,
	--[po_status2app_list_elm] [bigint] NULL,
	[vehicle2vehicle] [bigint] NULL,
	[requisition2jobcard] [int] NULL,
	approved_date DATETIME NULL,
	approvedby_user BIGINT NULL,
	req_statusid INT NULL
);
END
ELSE
BEGIN
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='jobcard2head', @DataType='int', @isnullable=0;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='req_no', @DataType='nvarchar(100)', @isnullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='req2created_branch', @DataType='bigint', @isnullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='req_status2app_list_elm', @DataType='bigint', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='create_date', @DataType='datetime', @isnullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='update_date', @DataType='datetime', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='createdby_user', @DataType='int', @isnullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='updatedby_user', @DataType='int', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='createdIP', @DataType='nvarchar(50)', @isnullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='updatedIP', @DataType='nvarchar(50)', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='updatedby_branch', @DataType='int', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='remarks', @DataType='nvarchar(500)', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='requisition_date', @DataType='datetime', @isnullable=1;

   
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='vehicle2vehicle', @DataType='bigint', @isnullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='requisition2jobcard', @DataType='int', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='approved_date', @DataType='datetime', @isnullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='approvedby_user', @DataType='bigint', @isnullable=1;
	EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='req_statusid', @DataType='INT', @isnullable=1;
   EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='po_number', @DataType='nvarchar(500)', @isnullable=1;
      EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_REQUISITION_HEAD', @ColumnName='po_status2app_list_elm', @DataType='bigint', @isnullable=1;



END


-- ===============================
-- SEQUENCE FOR REQUISITION HEAD
-- ===============================
IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_tbl_requisition_head'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_requisition_head', 
        @sSeqName   = 'seq_tbl_requisition_head';

    GRANT UPDATE ON OBJECT::seq_tbl_requisition_head TO PUBLIC;
END
GO

-- ===============================
-- DEFAULT CONSTRAINT FOR ROW_ID
-- ===============================
IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_requisition_head')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_requisition_head
    ADD CONSTRAINT DF_tbl_requisition_head_ROWID
    DEFAULT (NEXT VALUE FOR seq_tbl_requisition_head) FOR row_id;
END
GO

-- ===============================
-- RESET SEQUENCE BASED ON DATA
-- ===============================
IF EXISTS (SELECT 1 FROM dbo.tbl_requisition_head)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_requisition_head;

    SET @sql = 'ALTER SEQUENCE seq_tbl_requisition_head RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO
GO