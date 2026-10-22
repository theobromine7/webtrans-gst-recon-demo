IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_PO_ATTACHMENT'
)
BEGIN

CREATE TABLE [dbo].[TBL_PO_ATTACHMENT](
	[row_id] [int] NOT NULL,
	[po_attachment2po_head] [int] NULL,
	[img_name] [varchar](max) NULL,
	[attachmentid] [varchar](max) NULL,
	[img_extension] [varchar](max) NULL,
	[linked_dt] [datetime2](7) NULL,
 CONSTRAINT [PK_TBL_PO_ATTACHMENT] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO


