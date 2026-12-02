
CREATE TABLE [dbo].[TBL_BANK_API_CALL_LOG](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[lr_row_id] [int] NULL,
	[lr_id] [nvarchar](50) NULL,
	[api_request] [nvarchar](max) NULL,
	[api_response] [nvarchar](max) NULL,
	[status] [tinyint] NULL,
	[exception_msg] [nvarchar](max) NULL,
	[create_dt] [datetime] NOT NULL,
	[document_row_id] [nvarchar](50) NULL,
	[document_id] [nvarchar](max) NULL,
	[document_key] [nvarchar](300) NULL,
	[respStatus] [nvarchar](100) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


