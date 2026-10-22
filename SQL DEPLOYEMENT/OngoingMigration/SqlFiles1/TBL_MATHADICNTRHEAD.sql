IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_MATHADICNTRHEAD'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_MATHADICNTRHEAD](
	    [row_id] INT NOT NULL,
	    [create_date] DATETIME2(7) NULL,
	    [mathadidelbranch2branch] INT NULL,

     CONSTRAINT [PK_tbl_mathadicntrhead] PRIMARY KEY CLUSTERED 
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

    PRINT 'TBL_MATHADICNTRHEAD table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MATHADICNTRHEAD',@ColumnName='create_date',@DataType='DATETIME2(7)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MATHADICNTRHEAD',@ColumnName='mathadidelbranch2branch',@DataType='INT',@IsNullable=1;

    PRINT 'TBL_MATHADICNTRHEAD table already exists. Missing columns checked.'

END

