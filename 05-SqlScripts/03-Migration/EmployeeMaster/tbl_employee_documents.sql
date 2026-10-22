IF OBJECT_ID('dbo.tbl_employee_documents', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[tbl_employee_documents](
	[row_id] [int] NOT NULL,
	[doctype2applist] [int] NULL,
	[rowid2employee_master] [int] NULL,
	[docpath] [varchar](max) NULL,
	[validfrom] [datetime] NULL,
	[validupto] [datetime] NULL,
	[renueamt] [float] NULL,
	[filename] [varchar](500) NULL,
	[Doc_Remark] [varchar](255) NULL,
	[Doc_No] [varchar](255) NULL,
	[img_extension] [varchar](255) NULL,
	[img_name] [varchar](max) NULL,
	[attachmentid] [varchar](max) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
End
GO