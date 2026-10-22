
IF NOT EXISTS (
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_PAIDTOPAY_OS_DATA'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_PAIDTOPAY_OS_DATA](
	[lr_id] [varchar](100) NOT NULL,
	[grand_total] [float] NULL,
	[consigner] [varchar](200) NULL,
	[consigni] [varchar](200) NULL,
	[BillingParty] [varchar](200) NULL,
	[ToBranch] [varchar](100) NULL,
	[FromBranch] [varchar](100) NULL,
	[title] [varchar](7) NOT NULL,
	[PayType] [varchar](50) NULL,
	[amount] [float] NULL,
	[creation_dt] [datetime2](7) NOT NULL,
	[reference_no] [varchar](100) NULL,
	[DELIVERYTYPE] [varchar](100) NULL,
	[PayTypeElmRef] [varchar](50) NULL,
	[lar_numer] [varchar](50) NULL,
	[dsno] [varchar](100) NULL,
	[Billing_Station] [varchar](100) NULL,
	[TUR_Date] [datetime2](7) NULL,
	[TOBRANCHNEW] [varchar](100) NULL,
	[CaseId] [int] NULL,
	[CreateDate] [datetime] NULL,
	[lr_type] [varchar](50) NULL,
	[gc_status] [varchar](16) NOT NULL
) ON [PRIMARY]
end


