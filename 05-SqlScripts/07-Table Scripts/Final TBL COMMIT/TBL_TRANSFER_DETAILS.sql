IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_TRANSFER_DETAILS'
)
BEGIN
CREATE TABLE [dbo].[TBL_TRANSFER_DETAILS](
	[row_id] [int] NOT NULL,
    foc_obj_id INT,
    foc_row_id INT,
    transdet2transfer_head INT,
    transdet2lr_head INT
 CONSTRAINT [PK_tbl_transfer_details] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_DETAILS','foc_obj_id','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_DETAILS','foc_row_id','INT',0;
--EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_DETAILS','transdet2transfer_head','INT',0;
--EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_DETAILS','transdet2lr_head','INT',0;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_TRANSFER_DETAILS'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_TRANSFER_DETAILS', 
        @sSeqName   = 'seq_TRANSFER_DETAILS';

    GRANT UPDATE ON OBJECT::seq_TRANSFER_DETAILS TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_TRANSFER_DETAILS')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_TRANSFER_DETAILS
    ADD CONSTRAINT DF_TBL_TRANSFER_DETAILS_ROWID
    DEFAULT (NEXT VALUE FOR seq_TRANSFER_DETAILS) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_TRANSFER_DETAILS)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_TRANSFER_DETAILS;

    SET @sql = 'ALTER SEQUENCE seq_TRANSFER_DETAILS RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO


