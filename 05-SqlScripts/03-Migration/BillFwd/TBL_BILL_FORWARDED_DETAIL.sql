DECLARE @TableName VARCHAR(200) = 'TBL_BILL_FORWARDED_DETAIL'

IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = @TableName
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    PRINT @TableName + ' table does not exist. Creating table...'

    CREATE TABLE dbo.TBL_BILL_FORWARDED_DETAIL
    (
        row_id INT NOT NULL PRIMARY KEY,
        fwd_date DATETIME NULL,
        recvd_date DATETIME NULL,
        remarks NVARCHAR(255) NULL,
        detailid2bill_forwarded INT NULL,
        status2app_elm INT NULL,
        bill_frm2branch INT NULL,
        Forwardeddet2ds_head INT NULL,
        bill2chall_head_sales INT NULL,
        challen_from2branch INT NULL,
        challen_to2branch INT NULL,
		received BIT NULL,
		received_date DATETIME NULL,
		invoice_date DATETIME NULL,
		billingparty2bc_cust INT NULL,
		invoice_value float NULL

    )

    PRINT @TableName + ' table created successfully.'

END
ELSE
BEGIN

    PRINT @TableName + ' table already exists. Checking columns...'

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='fwd_date',@DataType='DATETIME',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='recvd_date',@DataType='DATETIME',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='remarks',@DataType='NVARCHAR(255)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='detailid2bill_forwarded',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='status2app_elm',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='bill_frm2branch',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='Forwardeddet2ds_head',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='bill2chall_head_sales',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='challen_from2branch',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='challen_to2branch',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='received ',@DataType='BIT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='received_date',@DataType='DATETIME',@IsNullable=1
    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='invoice_date',@DataType='DATETIME',@IsNullable=1
    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='billingparty2bc_cust',@DataType='INT',@IsNullable=1
    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='invoice_value',@DataType='float',@IsNullable=1



    PRINT 'Column validation completed.'

END