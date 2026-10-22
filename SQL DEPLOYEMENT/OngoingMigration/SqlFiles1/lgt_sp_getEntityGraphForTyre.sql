-------exec lgt_sp_getEntityGraphForTyreInventory @nEntityRowId=268445737
--exec lgt_sp_getEntityGraphForTyreInventory  @nEntityRowId=2032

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
    TI.[status] as Status_Code,
	elm.[name] as Status_Text,   
    TI.warehouse_location as WarehouseLocation_Code ,	                               
   (select name from tbl_area with(nolock) where row_id = TI.warehouse_location)  as WarehouseLocation_Text, 
    TI.vendor as Vendor_Code,
	BC.cust_name as Vendor_Text,
    TI.invoice_no,	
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
	TI.grand_total

    FROM dbo.TBL_Tyre_Inventory_Head TI 
	  LEFT JOIN TBL_BUS_CUST BC with (nolock) on TI.vendor =BC.row_id	
	--LEFT JOIN tbl_branch B with (nolock) on V.vehicle2branch = B.row_id
	  LEFT JOIN TBL_APP_LIST_ELM elm with (nolock) on TI.[status] = elm.row_id
	  LEFT JOIN TBL_APP_LIST_ELM elm1 with (nolock) on TI.payment_mode2app_elm = elm1.row_id

    WHERE TI.row_id = @nEntityRowId

    SELECT
        ID.row_id,		
		ID.tyre_det2tyre_head,
		ID.tyre_id ,
		ID.tyre_no,
		ID.tyre_size ,
        ID.quantity,
        ID.tyre_det2item_master AS TyreDetailsItem_Code,
        im.itemname AS TyreDetailsItem_Text,		
        --ID.tyre_det2unitapp_list AS StockUnitDetails_Code,
        --u.name AS StockUnitDetails_Text,
		ID.model_no,
		ID.brand_name,
		ID.serial_no

    FROM 
        TBL_Tyre_Inventory_Detail ID WITH (NOLOCK)
        LEFT JOIN TBL_ITEM_MASTER im WITH (NOLOCK) ON im.row_id = ID.tyre_det2item_master
        --LEFT JOIN TBL_APP_LIST_ELM u WITH (NOLOCK) ON u.row_id = ID.tyre_det2unitapp_list
		-- left join TBL_COST_CENTERS CC WITH (NOLOCK) ON ID.cost_center2cost_centres = CC.row_id

    WHERE 
        ID.tyre_det2tyre_head = @nEntityRowId;

	 PRINT('Data fetched')
END


