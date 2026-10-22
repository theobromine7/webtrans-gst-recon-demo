

CREATE TABLE [dbo].[tbl_lr_tracking](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[lr_id2lr_head] [int] NULL,
	[status2app_elm] [int] NULL,
	[status] [varchar](50) NULL,
	[_f_row_id] [int] NULL,
	[_f_obj_id] [int] NULL,
	[doc_type] [varchar](100) NULL,
	[branch2branch] [int] NULL,
	[createDate] [datetime] NULL,
	[createBy] [varchar](100) NULL,
	[updateDate] [datetime] NULL,
	[updateBy] [varchar](100) NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[tbl_lr_tracking] ADD  DEFAULT (getdate()) FOR [createDate]
GO


