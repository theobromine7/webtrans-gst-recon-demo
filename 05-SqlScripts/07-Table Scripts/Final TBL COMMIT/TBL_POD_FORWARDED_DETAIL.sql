IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'TBL_POD_FORWARDED_DETAIL'
      AND schema_id = SCHEMA_ID('dbo')
)
Begin
    CREATE TABLE [dbo].[TBL_POD_FORWARDED_DETAIL](
        [row_id] INT NOT NULL,
        [remarks] VARCHAR(150) NULL,
        [detailid2pod_forwarded] INT NULL,
        [pod2lr_head] INT NULL,
        [status2app_elm] INT NULL,
        [lr_to2branch] INT NULL,
        [lr_frm2branch] INT NULL,
        [Forwardeddet2ds_head] INT NULL,
        [received] BIT NULL,
        [received_date] DATETIME NULL,
		lr_date DATETIME,
		billingparty2bc_cust INT, 
		cor2bc_cust INT,
		con2bc_cust INT
    );
END
Else
begin
 EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_DETAIL',@ColumnName='remarks',@DataType='VARCHAR(150)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_DETAIL',@ColumnName='detailid2pod_forwarded',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_DETAIL',@ColumnName='pod2lr_head',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_DETAIL',@ColumnName='status2app_elm',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_DETAIL',@ColumnName='lr_to2branch',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_DETAIL',@ColumnName='lr_frm2branch',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_DETAIL',@ColumnName='Forwardeddet2ds_head',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_DETAIL',@ColumnName='received',@DataType='BIT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_DETAIL',@ColumnName='received_date',@DataType='DATETIME',@IsNullable=1;
	
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_DETAIL',@ColumnName='lr_date',@DataType='DATETIME',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_DETAIL',@ColumnName='billingparty2bc_cust',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_DETAIL',@ColumnName='cor2bc_cust',@DataType='INT',@IsNullable=1;

   
 END  
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_POD_FORWARDED_DETAIL'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_POD_FORWARDED_DETAIL', 
        @sSeqName   = 'seq_POD_FORWARDED_DETAIL';

    GRANT UPDATE ON OBJECT::TBL_POD_FORWARDED_DETAIL TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_POD_FORWARDED_DETAIL')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_POD_FORWARDED_DETAIL
    ADD CONSTRAINT DF_TBL_POD_FORWARDED_DETAIL_ROWID
    DEFAULT (NEXT VALUE FOR seq_POD_FORWARDED_DETAIL) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_POD_FORWARDED_DETAIL)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_POD_FORWARDED_DETAIL;

    SET @sql = 'ALTER SEQUENCE seq_POD_FORWARDED_DETAIL RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO
