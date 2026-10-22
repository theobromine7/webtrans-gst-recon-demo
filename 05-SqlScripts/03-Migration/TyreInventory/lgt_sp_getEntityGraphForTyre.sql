-------exec lgt_sp_getEntityGraphForTyreInventory @nEntityRowId=268445737  select * from TBL_Tyre_Inventory_Head  order by row_id desc
--exec lgt_sp_getEntityGraphForTyreInventory  @nEntityRowId=2045  qelvzdz2idu

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphForTyreInventory') and type = 'P')
begin
   drop procedure lgt_sp_getEntityGraphForTyreInventory;
end

go
create PROCEDURE lgt_sp_getEntityGraphForTyreInventory  -- lgt_sp_getEntityGraphForTyreInventory 1
(
    @nEntityRowId INT
)
AS
BEGIN
    SELECT	
	    
	TI.row_id ,               
    TI.tyre_inv_number,            
 --   TI.[status] as Status_Code,
	--elm.[name] as Status_Text,   
    TI.warehouse_location as WarehouseLocation_Code,	 
	B.branch_name as WarehouseLocation_Text  ,
  -- (select name from tbl_area with(nolock) where row_id = TI.warehouse_location)  as WarehouseLocation_Text, 
    TI.vendor as Vendor_Code,
	BC.cust_name as Vendor_Text,
    TI.invoice_no,	
    TI.IsFinal,	
    TI.invoice_date,
	TI.invoice_amt,
    TI.payment_mode2app_elm as PaymentMode_Code ,
	elm1.name as PaymentMode_Text,
	TI.cash_trans_no,
	TI.cash_trans_date,
	TI.manual_indent_no ,
    --TI.unit2app_list_elm AS UnitId_Code,
	--elm1.[name] AS UnitId_Text,
    TI.total_quantity ,
    TI.unit_cost ,              
    TI.amount, 
	TI.discount,
    TI.taxable_Amount ,  
	TI.cgst,
	TI.sgst,
	TI.igst,
	TI.ugst,
	TI.net_Amount,
	TI.rounding_amount,
	TI.grand_total,
	TI.create_date,
	TI.currency2app_list AS Currency_Code,
	elm3.name as Currency_Text,
	TI.tyre2ledgers AS TyreLedger_Code,
	LG.sub_name as TyreLedger_Text,
	TI.created2bus_dept,
    TI.createdFinyr,
    TI.createdAccount

    FROM dbo.TBL_Tyre_Inventory_Head TI 
	  LEFT JOIN TBL_BUS_CUST BC with (nolock) on TI.vendor =BC.row_id	
	  LEFT JOIN tbl_branch B with (nolock) on TI.warehouse_location = B.row_id
	  --LEFT JOIN TBL_APP_LIST_ELM elm with (nolock) on TI.[status] = elm.row_id
	  LEFT JOIN TBL_APP_LIST_ELM elm1 with (nolock) on TI.payment_mode2app_elm = elm1.row_id
	   LEFT JOIN TBL_APP_LIST_ELM elm3 with (nolock) on TI.currency2app_list = elm3.row_id
	   left JOIN tbl_ledgers LG with (nolock) on LG.row_id = TI.tyre2ledgers

    WHERE TI.row_id = @nEntityRowId

    SELECT
        ID.row_id,		
		ID.tyre_det2tyre_head,
		ID.tyre_id ,
		ID.tyre_no,
		ID.tyre_size ,
        ID.quantity,
        ID.tyre_det2item_master AS TyreDetailsItem_Code,
        im.ITEM_NAME AS TyreDetailsItem_Text,		
        --ID.tyre_det2unitapp_list AS StockUnitDetails_Code,
        --u.name AS StockUnitDetails_Text,
		ID.model_no,
		ID.brand_name,
		ID.serial_no,
		ID.[status] as Status_Code,
		elm2.[name] as Status_Text

    FROM 
        TBL_Tyre_Inventory_Detail ID WITH (NOLOCK)
          LEFT JOIN tbl_item_purchase im WITH (NOLOCK) ON im.row_id = ID.tyre_det2item_master
		LEFT JOIN TBL_APP_LIST_ELM elm2 with (nolock) on ID.[status] = elm2.row_id
        --LEFT JOIN TBL_APP_LIST_ELM u WITH (NOLOCK) ON u.row_id = ID.tyre_det2unitapp_list
		-- left join TBL_COST_CENTERS CC WITH (NOLOCK) ON ID.cost_center2cost_centres = CC.row_id

    WHERE 
        ID.tyre_det2tyre_head = @nEntityRowId;

	 PRINT('Data fetched')
END


