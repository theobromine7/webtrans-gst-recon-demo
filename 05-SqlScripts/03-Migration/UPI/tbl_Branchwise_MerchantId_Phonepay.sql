

CREATE TABLE [dbo].[tbl_Branchwise_MerchantId_Phonepay](
	[BranchRow_id] [int] NULL,
	[BranchName] [nvarchar](1000) NULL,
	[Merchant_Id] [nvarchar](max) NULL,
	[Merchant_Key] [nvarchar](max) NULL,
	[MerchantBankledger] [int] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


