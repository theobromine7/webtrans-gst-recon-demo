/****** Object:  Table [dbo].[tbl_contract_charges_sales] ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_contract_charges_sales'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[tbl_contract_charges_sales](
        [row_id] [int] NOT NULL,
        [contract_id2contract_head] [int] NOT NULL,
        [charge2charge_head] [int] NOT NULL,
        [charge_apply2app_list_elm] [int] NOT NULL,
        [amount] [float] NOT NULL,
        [min_amount] [float] NULL,
        CONSTRAINT [PK_tbl_contract_charges_sales] PRIMARY KEY CLUSTERED 
        (
            [row_id] ASC
        )WITH (
            PAD_INDEX = OFF,
            STATISTICS_NORECOMPUTE = OFF,
            IGNORE_DUP_KEY = OFF,
            ALLOW_ROW_LOCKS = ON,
            ALLOW_PAGE_LOCKS = ON,
            FILLFACTOR = 90
        ) ON [PRIMARY]
    ) ON [PRIMARY]
END
GO


