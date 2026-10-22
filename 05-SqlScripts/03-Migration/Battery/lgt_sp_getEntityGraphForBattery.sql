-------exec lgt_sp_getEntityGraphForBattery @nEntityRow`=268445737
--exec lgt_sp_getEntityGraphForBattery  @nEntityRowId=2024
 
 	--select * from TBL_Battery_Head
	 --   select * from TBL_Battery_Detail

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphForBattery') and type = 'P')
begin
   drop procedure lgt_sp_getEntityGraphForBattery;
end

go
create PROCEDURE lgt_sp_getEntityGraphForBattery  -- lgt_sp_getEntityGraphForBattery 2071
(
    @nEntityRowId INT
)
AS
BEGIN
    SELECT	
	    
	BH.row_id ,               
    BH.battery_id,            
 --   BH.[status] as Status_Code,
	--elm.[name] as Status_Text,   
    BH.warehouse_location as WarehouseLocation_Code ,	
	B.branch_name as WarehouseLocation_Text  ,
   --(select name from tbl_area with(nolock) where row_id = BH.warehouse_location)  as WarehouseLocation_Text, 
    BH.vendor as Vendor_Code,
	BC.cust_name as Vendor_Text,
    BH.invoice_no,	
    BH.invoice_date,
	BH.invoice_amt,
	BH.IsFinal,
    BH.payment_mode2app_elm as PaymentMode_Code ,
	elm1.name as PaymentMode_Text,
	BH.cash_trans_no,
	BH.cash_trans_date,
	BH.manual_indent_no ,
    --TI.unit2app_list_elm AS UnitId_Code,
	--elm1.[name] AS UnitId_Text,
    BH.total_quantity ,
    BH.unit_cost ,              
    BH.amount, 
	BH.discount,
    BH.taxable_Amount ,  
	BH.cgst,
	BH.sgst,
	BH.igst,
	BH.ugst,
	BH.net_Amount,
	BH.rounding_amount,
	BH.grand_total,
	BH.create_date,
	BH.currency2app_list AS Currency_Code,
	elm3.name as Currency_Text,
	BH.battery2ledgers AS BatteryLedger_Code,
	LG.sub_name as BatteryLedger_Text,
	BH.created2bus_dept,
	BH.createdFinyr,
    BH.createdAccount

    FROM dbo.TBL_Battery_Head BH 
	  LEFT JOIN TBL_BUS_CUST BC with (nolock) on BH.vendor =BC.row_id	
	  LEFT JOIN tbl_branch B with (nolock) on BH.warehouse_location = B.row_id
	  --LEFT JOIN TBL_APP_LIST_ELM elm with (nolock) on BH.[status] = elm.row_id
	  LEFT JOIN TBL_APP_LIST_ELM elm1 with (nolock) on BH.payment_mode2app_elm = elm1.row_id
	 LEFT JOIN TBL_APP_LIST_ELM elm3 with (nolock) on BH.currency2app_list = elm3.row_id
    --LEFT JOIN TBL_APP_LIST_ELM elm4 with (nolock) on V.vehicle_ownership2app_elm = elm4.row_id
	  LEFT JOIN TBL_LEDGERS LG with (nolock) on LG.row_id = BH.battery2ledgers
    
    WHERE BH.row_id = @nEntityRowId

	 -- battery DETAILS select * from TBL_Tyre_Inventory_Detail  select * from tbl_grn_detail
	 -- select * from tbl_item_master
    SELECT
        BD.row_id,		
		BD.battery_det2battery_head,
		--BD.battery_id ,
		BD.battery_no,
		BD.battery_size ,
        BD.quantity,        
        --BD.battery_det2item_master AS BatteryDetailsItem_Code,
        --im.itemname AS BatteryDetailsItem_Text,		
        --BD.battery_det2unitapp_list AS StockUnitDetails_Code,
        --u.name AS StockUnitDetails_Text,
		--BD.rate,
		BD.model_no,
		BD.brand_name,		
		BD.capacityAh,
		BD.Voltage,
		BD.manufacture_date,
		BD.[expiry_date],
		BD.serial_no  ,
		BD.[status] as Status_Code,
		elm3.[name] as Status_Text
	
    FROM 
        TBL_Battery_Detail BD WITH (NOLOCK)
       -- LEFT JOIN TBL_ITEM_MASTER im WITH (NOLOCK) ON im.row_id = BD.battery_det2item_master
		LEFT JOIN TBL_APP_LIST_ELM elm3 with (nolock) on BD.[status] = elm3.row_id
        --LEFT JOIN TBL_APP_LIST_ELM u WITH (NOLOCK) ON u.row_id = BD.battery_det2unitapp_list
		-- left join TBL_COST_CENTERS CC WITH (NOLOCK) ON BD.cost_center2cost_centres = CC.row_id
	

    WHERE 
        BD.battery_det2battery_head = @nEntityRowId;

	 PRINT('Data fetched')
END


