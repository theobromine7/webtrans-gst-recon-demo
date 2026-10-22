IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_BILL_FORWARDED_HEAD'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_BILL_FORWARDED_HEAD](
        [row_id] INT NOT NULL,
        [billfwd_no] NVARCHAR(50) NULL,
        [st_date] DATETIME NULL,
        [ut_date] DATETIME NULL,
        [forwarded] INT NULL,
        [received] INT NULL,
        [recvd_entrydate] DATETIME NULL,
        [remarks] NVARCHAR(255) NULL,
        [bill_frm2branch] INT NULL,
        [bill_to2branch] INT NULL,
        [courier_name] NVARCHAR(100) NULL,
        [courier_id] NVARCHAR(50) NULL,
        [bill_fwd2user] INT NULL,
        [sender2contact] INT NULL,
        [receiver2contact] INT NULL,
        [mode2app_list_elm] INT NULL,
        [flight_no] VARCHAR(100) NULL,

        CONSTRAINT [PK_TBL_BILL_FORWARDED_HEAD] PRIMARY KEY CLUSTERED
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

    PRINT 'TBL_BILL_FORWARDED_HEAD table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='billfwd_no',@DataType='NVARCHAR(50)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='st_date',@DataType='DATETIME',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='ut_date',@DataType='DATETIME',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='forwarded',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='received',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='recvd_entrydate',@DataType='DATETIME',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='remarks',@DataType='NVARCHAR(255)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='bill_frm2branch',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='bill_to2branch',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='courier_name',@DataType='NVARCHAR(100)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='courier_id',@DataType='NVARCHAR(50)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='bill_fwd2user',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='sender2contact',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='receiver2contact',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='mode2app_list_elm',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BILL_FORWARDED_HEAD',@ColumnName='flight_no',@DataType='VARCHAR(100)',@IsNullable=1;

    PRINT 'TBL_BILL_FORWARDED_HEAD table already exists. Missing columns checked.'

END