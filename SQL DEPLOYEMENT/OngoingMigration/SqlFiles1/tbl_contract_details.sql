IF EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_contract_details' 
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    DROP TABLE [dbo].[tbl_contract_details];
END
GO

CREATE TABLE [dbo].[tbl_contract_details](
	[row_id] [int] NULL,
	[contract_id2contract_head] [int] NULL,
	[geo_scope2app_elm] [int] NULL,
	[from_location] [int] NULL,
	[to_location] [int] NULL,
	[transport_mode2app_elm] [int] NULL,
	[charge2charge_head] [int] NULL,
	[km_start] [int] NULL,
	[km_end] [int] NULL,
	[weight_start] [int] NULL,
	[weight_end] [int] NULL,
	[charge_unit2app_elm] [int] NULL,
	[charge_apply_type2app_elm] [int] NULL,
	[rate_amount] [float] NULL,
	[consignor2bus_cust] [int] NULL,
	[consignee2bus_cust] [int] NULL,
	[minimum_weight] [int] NULL,
	[Pkg_type2app_elm] [int] NULL,
	[item2item_master] [int] NULL,
	[vehicle_type2app_elm] [int] NULL,
	[lr_type2app_elm] [int] NULL,
	[minAmt] [float] NULL,
	[is_club_charges] [bit] NULL
) ON [PRIMARY]
GO


