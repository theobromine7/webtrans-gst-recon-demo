IF NOT EXISTS (
    SELECT 1
    FROM sys.tables 
    WHERE name = 'TBL_ADDITIONALCHARGES_ATTACHMENT'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[TBL_ADDITIONALCHARGES_ATTACHMENT](
        [row_id] [int] NOT NULL,
        [additonalchr_attachment2additionalchr_head] [int] NULL,
        [img_name] [varchar](max) NULL,
        [attachmentid] [varchar](max) NULL,
        [img_extension] [varchar](max) NULL,
		[linked_dt][datetime2] NULL
        CONSTRAINT [PK_TBL_ADDITIONALCHARGES_ATTACHMENT] PRIMARY KEY CLUSTERED 
        (
            [row_id] ASC
        )
        WITH (
            PAD_INDEX = OFF, 
            STATISTICS_NORECOMPUTE = OFF, 
            IGNORE_DUP_KEY = OFF, 
            ALLOW_ROW_LOCKS = ON, 
            ALLOW_PAGE_LOCKS = ON, 
            FILLFACTOR = 90
        ) ON [PRIMARY]
    ) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_ADDITIONALCHARGES_ATTACHMENT','additonalchr_attachment2additionalchr_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_ADDITIONALCHARGES_ATTACHMENT','img_name','VARCHAR(max)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_ADDITIONALCHARGES_ATTACHMENT','attachmentid','VARCHAR(max)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_ADDITIONALCHARGES_ATTACHMENT','img_extension','VARCHAR(max)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_ADDITIONALCHARGES_ATTACHMENT','linked_dt','datetime2',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_ADDITIONALCHARGES_ATTACHMENT'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_ADDITIONALCHARGES_ATTACHMENT', 
        @sSeqName   = 'seq_ADDITIONALCHARGES_ATTACHMENT';

    GRANT UPDATE ON OBJECT::seq_ADDITIONALCHARGES_ATTACHMENT TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_ADDITIONALCHARGES_ATTACHMENT')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_ADDITIONALCHARGES_ATTACHMENT
    ADD CONSTRAINT DF_TBL_ADDITIONALCHARGES_ATTACHMENT_ROWID
    DEFAULT (NEXT VALUE FOR seq_ADDITIONALCHARGES_ATTACHMENT) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_ADDITIONALCHARGES_ATTACHMENT)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_ADDITIONALCHARGES_ATTACHMENT;

    SET @sql = 'ALTER SEQUENCE seq_ADDITIONALCHARGES_ATTACHMENT RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO
