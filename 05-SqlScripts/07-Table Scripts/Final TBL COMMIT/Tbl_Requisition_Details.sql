
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'Tbl_Requisition_Details'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE Tbl_Requisition_Details
    (
    [row_id] [int] NOT NULL,
	[req_det2jobcard_head] [int] NOT NULL,
	[req_det2req_head] [int] NOT NULL,
	[IsBillable] [bit] NOT NULL,
	[item_desc] [nvarchar](300) NULL,
	[req_det2partno] [nvarchar](100) NULL,
	[remarks] [nvarchar](500) NULL,
	[quantity] [float] NULL,
	[rate] [float] NULL,
	[amount] [float] NULL,
	[reqdet_status2app_list_elm] [bigint] NULL,
	[ImagePath] [nvarchar](500) NULL,
	[reqdetstock_status2app_list_elm] [bigint] NULL,
	[issue_quantity] [float] NULL,
	po_number NVARCHAR(50) NULL,
	po_status2app_list_elm BIGINT NULL,
	attachment_id varchar(300)
    );
END
ELSE
BEGIN
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='req_det2jobcard_head', @DataType='int', @isnullable=0;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='req_det2req_head', @DataType='int', @isnullable=0;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='IsBillable', @DataType='bit', @isnullable=0;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='item_desc', @DataType='nvarchar(300)', @isnullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='req_det2partno', @DataType='nvarchar(100)', @isnullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='remarks', @DataType='nvarchar(500)', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='quantity', @DataType='float', @isnullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='rate', @DataType='float', @isnullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='amount', @DataType='float', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='reqdet_status2app_list_elm', @DataType='bigint', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='ImagePath', @DataType='nvarchar(500)', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='reqdetstock_status2app_list_elm', @DataType='bigint', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='issue_quantity', @DataType='float', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='po_number', @DataType='nvarchar(50)', @isnullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='po_status2app_list_elm', @DataType='bigint', @isnullable=1;
	EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='attachment_id', @DataType='varchar(300)', @isnullable=1;
	EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='inventory_item_row_ids', @DataType='nvarchar(500)', @isnullable=1;
	EXEC lgt_sp_AddColumnIfNotExists @TableName='Tbl_Requisition_Details', @ColumnName='specifications', @DataType='nvarchar(500)', @isnullable=1;


END
GO

-- ===============================
-- SEQUENCE FOR REQUISITION DETAILS
-- ===============================
IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_tbl_requisition_details'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_requisition_details', 
        @sSeqName   = 'seq_tbl_requisition_details';

    GRANT UPDATE ON OBJECT::seq_tbl_requisition_details TO PUBLIC;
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
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_requisition_details')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_requisition_details
    ADD CONSTRAINT DF_tbl_requisition_details_ROWID
    DEFAULT (NEXT VALUE FOR seq_tbl_requisition_details) FOR row_id;
END
GO

-- ===============================
-- RESET SEQUENCE BASED ON DATA
-- ===============================
IF EXISTS (SELECT 1 FROM dbo.tbl_requisition_details)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_requisition_details;

    SET @sql = 'ALTER SEQUENCE seq_tbl_requisition_details RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO