CREATE TABLE [dbo].[tbl_indent_workflow](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[access_class_row_id] [int] NULL,
	[status_code2app_elm] [int] NULL,
	[status_text] [varchar](200) NULL,
	[status_ref] [varchar](50) NULL,
	[action_text] [varchar](100) NULL,
	[action_ref] [varchar](100) NULL,
	[url] [varchar](200) NULL,
	[remark] [varchar](100) NULL
) ON [PRIMARY]
GO

