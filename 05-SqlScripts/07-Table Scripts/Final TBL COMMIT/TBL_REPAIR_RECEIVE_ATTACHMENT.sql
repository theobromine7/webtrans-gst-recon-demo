IF NOT EXISTS (
    SELECT 1
    FROM sys.tables 
    WHERE name = 'TBL_REPAIR_RECEIVE_ATTACHMENT'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[TBL_REPAIR_RECEIVE_ATTACHMENT](
        [row_id] [int] NOT NULL,
        [rr_attachment2rr_head] [int] NULL,
        [img_name] [varchar](max) NULL,
        [attachmentid] [varchar](max) NULL,
        [img_extension] [varchar](max) NULL,
        [linked_dt] datetime2 NULL,
         

        CONSTRAINT [PK_TBL_REPAIR_RECEIVE_ATTACHMENT] PRIMARY KEY CLUSTERED 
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
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_REPAIR_RECEIVE_ATTACHMENT'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_REPAIR_RECEIVE_ATTACHMENT', 
        @sSeqName   = 'seq_REPAIR_RECEIVE_ATTACHMENT';

    GRANT UPDATE ON OBJECT::seq_REPAIR_RECEIVE_ATTACHMENT TO PUBLIC;
END
GO
