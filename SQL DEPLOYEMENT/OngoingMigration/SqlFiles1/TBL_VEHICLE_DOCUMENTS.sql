
IF OBJECT_ID('dbo.TBL_VEHICLE_DOCUMENTS', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[TBL_VEHICLE_DOCUMENTS](
		[row_id] [int] NOT NULL,
	[doctype2applist] [int]  NULL,
	[rowid2vehiclemstr] [int]  NULL,
	[docpath] varchar(max)  NULL,
	validfrom datetime2 null,
	validupto datetime2 null,
	renueamt float null,
	filename varchar(200) null,


 CONSTRAINT [PK_tbl_vehicle_documents] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
End
GO


