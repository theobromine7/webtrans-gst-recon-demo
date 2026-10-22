

CREATE TABLE [dbo].[TBL_BRANCHVASULI_DET](
	[row_id] [int] NOT NULL,
	[linked_dt] [datetime2](7) NULL,
	[walkin_partyname] [varchar](max) NULL,
	[branchvas_det2branchvasuli] [int] NULL,
	[branchvas_det2lr_head] [int] NULL,
	[branchvas_walkinparty2lr_head] [int] NULL,
	[branchvap_det2cust_head] [int] NULL,
	[party_Name] [varchar](max) NULL,
	[prev_lrops_status] [int] NULL,
 CONSTRAINT [PK_tbl_branchvasuli_det] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


