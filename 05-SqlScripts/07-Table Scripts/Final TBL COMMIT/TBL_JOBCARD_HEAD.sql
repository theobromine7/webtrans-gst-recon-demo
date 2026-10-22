

-- =========================================
-- CREATE TABLE: TBL_JOBCARD_HEAD
-- =========================================

IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'TBL_JOBCARD_HEAD'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[TBL_JOBCARD_HEAD](
        [row_id] INT NOT NULL ,
        [job_no] NVARCHAR(100) NULL,
        [vehicle2vehicle] BIGINT NOT NULL,
        [trailer_no] NVARCHAR(50) NULL,
        [vehicle_model2app_elm] BIGINT NULL,
        [vehicle_type2app_elm] BIGINT NULL,
        [driver_to2driver_master] BIGINT NULL,
        [assigned_to2user] INT NULL,
        [entry_datetime] DATETIME NULL,
        [estimated_datetime] DATETIME NULL,
        [out_datetime] DATETIME NULL,
        [invoice_date] DATETIME NULL,
        [payment_mode2app_elm] BIGINT NULL,
        [paid_date] DATETIME NULL,
        [transactionid] NVARCHAR(100) NULL,
        [created_br2branch] BIGINT NULL,
        [odometer] INT NULL,
        [workorderid2WorkOrder_Head] INT NULL,
        [initial_notes] NVARCHAR(MAX) NULL,
        [service_job_type] BIGINT NULL,
        [labour_charges] DECIMAL(18,2) NULL,
        [parts_charges] DECIMAL(18,2) NULL,
        [total_charges] DECIMAL(18,2) NULL,
        [currency] NVARCHAR(10) NULL,
        [is_approved] BIT NULL,
        [approved_by2user] BIGINT NULL,
        [approved_date] DATETIME NULL,
        [created_for2account] BIGINT NULL,
        [created2bus_dept] BIGINT NULL,
        [createdIp] NVARCHAR(100) NULL,
        [created_by2user] INT NULL,
        [created_date] DATETIME NULL,
        [updated_by2user] INT NULL,
        [updated_date] DATETIME NULL,
        [jobcard_cust2bc_cust] BIGINT NULL,
        [remarks] NVARCHAR(MAX) NULL,
        [vender_to2vender_master] BIGINT NULL,
        [parkslot_to2app_elm] BIGINT NULL,
        [clocktime] DATETIME NULL,
        [pausetime] DATETIME2 NULL,
        [resumetime] DATETIME2 NULL,
        [ops_status2app_elm] INT NULL,
        [is_waiting_for_part] BIT NULL,
        [waiting_for_part_datetime] DATETIME NULL,
        [start_datetime] DATETIME NULL,
        [next_service_due] INT NULL,
        [next_service_datetime] DATETIME NULL
    );
END
ELSE

BEGIN

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='job_no',@DataType='nvarchar(100)',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='vehicle2vehicle',@DataType='bigint',@isnullable=0;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='trailer_no',@DataType='nvarchar(50)',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='vehicle_model2app_elm',@DataType='bigint',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='vehicle_type2app_elm',@DataType='bigint',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='driver_to2driver_master',@DataType='bigint',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='assigned_to2user',@DataType='int',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='entry_datetime',@DataType='datetime',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='estimated_datetime',@DataType='datetime',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='out_datetime',@DataType='datetime',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='invoice_date',@DataType='datetime',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='payment_mode2app_elm',@DataType='bigint',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='paid_date',@DataType='datetime',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='transactionid',@DataType='nvarchar(100)',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='created_br2branch',@DataType='bigint',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='odometer',@DataType='int',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='workorderid2WorkOrder_Head',@DataType='int',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='initial_notes',@DataType='nvarchar(max)',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='service_job_type',@DataType='bigint',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='labour_charges',@DataType='decimal(18,2)',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='parts_charges',@DataType='decimal(18,2)',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='total_charges',@DataType='decimal(18,2)',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='currency',@DataType='nvarchar(10)',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='is_approved',@DataType='bit',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='approved_by2user',@DataType='bigint',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='approved_date',@DataType='datetime',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='created_for2account',@DataType='bigint',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='created2bus_dept',@DataType='bigint',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='createdIp',@DataType='nvarchar(100)',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='created_by2user',@DataType='int',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='created_date',@DataType='datetime',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='updated_by2user',@DataType='int',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='updated_date',@DataType='datetime',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='jobcard_cust2bc_cust',@DataType='bigint',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='remarks',@DataType='nvarchar(max)',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='vender_to2vender_master',@DataType='bigint',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='parkslot_to2app_elm',@DataType='bigint',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='clocktime',@DataType='datetime',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='pausetime',@DataType='datetime2',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='resumetime',@DataType='datetime2',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='ops_status2app_elm',@DataType='int',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='is_waiting_for_part',@DataType='bit',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='waiting_for_part_datetime',@DataType='datetime',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='start_datetime',@DataType='datetime',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='next_service_due',@DataType='int',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_HEAD',@ColumnName='next_service_datetime',@DataType='datetime',@isnullable=1;

END
GO


IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_JobCard_head'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_JobCard_head', 
        @sSeqName   = 'seq_JobCard_head';

    GRANT UPDATE ON OBJECT::seq_JobCard_head TO PUBLIC;
END
GO


IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_JobCard_head')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_JobCard_head
    ADD CONSTRAINT DF_tbl_JobCard_head_ROWID
    DEFAULT (NEXT VALUE FOR seq_JobCard_head) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_JobCard_head)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_JobCard_head;

    SET @sql = 'ALTER SEQUENCE seq_JobCard_head RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO
GO