
IF NOT EXISTS (
    SELECT 1
    FROM sys.tables t
    INNER JOIN sys.schemas s 
        ON t.schema_id = s.schema_id
    WHERE t.name = 'TBL_LOADINGSHEET_DETAILS'
      AND s.name = 'dbo'
)
BEGIN
CREATE TABLE [dbo].[TBL_LOADINGSHEET_DETAILS](
	[row_id] [int] NOT NULL,
	[lsd_remarks] [varchar](125) NULL,
	[ls_detail2_ls_head] [int] NULL,
	[ls_detail2lr_head] [int] NULL,
	[exclude_remmark] [varchar](max) NULL,
	[is_exclude] [int] NULL,
 CONSTRAINT [PK_tbl_loadingsheet_details] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
end
GO


