
--exec lgt_sp_getEntityGraphForPurchaseOrder 2167

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphForPurchaseOrder') and type = 'P')
begin
 drop procedure lgt_sp_getEntityGraphForPurchaseOrder;
end
go

CREATE PROCEDURE lgt_sp_getEntityGraphForPurchaseOrder 
(
    @nEntityRowId INT
)

AS
BEGIN
    SELECT
        PH.row_id,       
        PH.po_number,
        PH.create_date,
		PH.row_id2supplier AS SupplierId_Code,
	    BC.cust_name AS SupplierId_Text, 
		d.address2state as SupplierState_Code ,              
		e.state_name as SupplierState_Text , 
		PH.supplier_contact2partyContact As SupplierContactPerson_Code,----------
		PC.[NAME] AS SupplierContactPerson_Text ,
		PH.ship_from_address ,
		PH.state_2state as State_Code,
		ST.state_name as State_Text,
		PH.ref_quot_no ,
		PH.req_no ,
		PH.po2created_branch AS CreatedBranchId_Code,
		BR.branch_name AS CreatedBranchId_Text,
		PH.total_amount,
		PH.total_discount,
		PH.total_cgst,
		PH.total_sgst,
		PH.total_igst,
		PH.total_ugst,
		PH.total_tds,
		PH.rounding_amount,
		PH.grand_amount,
		PH.po_status2app_list_elm AS  POStatusId_Code,
		al1.name AS POStatusId_Text,
		PH.gst_type2app_elm AS  GSTType_Code,
		gt.name AS GSTType_Text,
		PH.item_nature2app_elm AS  ItemNature_Code,
		gn.name AS ItemNature_Text,

		PH.supply_type,
		PH.item_type,
		--PH.tds_per_row_id AS TDSPercentageRowId_Code, 
		--isnull(td.TITLE,'') AS TDSPercentageRowId_Text,
		PH.tds_per_row_id,		
		PH.row_id2challen_head AS ChallanHeadRowId,--
		--CH.challen_id as  ChallanHeadRowId_
		PH.tds_per,
		PH.final_grand_amount,
		PH.IsFinal,
	    PH.update_date,                    
        PH.createdby_user,
		PH.updatedby_user,
		PH.createdIP,
		PH.updatedIP,
		PH.createdby_branch,
		PH.updatedby_branch,
		PH.po_date,

		PH.tdsnature2tds_detail AS TDSNature_Code,
		--TS.TITLE as TDSNature_Text 
		TN.tds_nature as TDSNature_Text,
			PH.sup_bill_no,
		   PH.remarks,
		   PH.termsandcon,
		   PH.Sup_bill_date,
		   case 
	       when PH.IsFinal=1 then 1 else 0 end 
	       as IsDisable,
		   PH.uploadimg_cnt,
		   PH.attachment_id,
		   PH.tdspercent
    FROM
	      TBL_PURCHASE_ORDER_HEAD  PH with (nolock)
        
       left JOIN TBL_BUS_CUST BC with (nolock) on BC.row_id = PH.row_id2supplier
	   left join tbl_address d on BC.bc2primary_addr = d.row_id          
	   left join tbl_state e on d.address2state = e.row_id 
	   --left join tbl_tds_detail td on td.row_id= PH.tds_per_row_id 
	   left JOIN tbl_branch BR with (nolock) on BR.row_id = PH.po2created_branch
	   left JOIN TBL_CHALLEN_HEAD CH with (nolock) on CH.row_id = PH.row_id2challen_head    
       left JOIN TBL_APP_LIST_ELM al1 with (nolock) on al1.row_id = PH.po_status2app_list_elm
	   left JOIN TBL_APP_LIST_ELM gt with (nolock) on gt.row_id = PH.gst_type2app_elm
	   left JOIN TBL_APP_LIST_ELM gn with (nolock) on gn.row_id = PH.item_nature2app_elm


	   -- left JOIN tbl_tds_detail TS with (nolock) on TS.row_id = PH.tdsnature2tds_detail
       left JOIN TBL_TDS_NATURE  TN with (nolock) on TN.row_id = PH.tdsnature2tds_detail
	   LEFT JOIN PARTY_CONTACT PC WITH (NOLOCK) ON PH.supplier_contact2partyContact = PC.ROW_ID
	   LEFT JOIN TBL_STATE ST with (nolock) on ST.row_id = PH.state_2state
    WHERE
        PH.row_id = @nEntityRowId;

	
-----for Purchase details
  select
        PD.row_id,
		PD.row_id2purchase_order_head,
		PD.row_id2item_master AS ItemMasterRowId_Code,
		im.ITEM_NAME AS ItemMasterRowId_Text,
		PD.unit2app_list_elm AS UnitId_Code,
		u.[name] AS UnitId_Text,
		PD.quantity,
		PD.rate,
		PD.amount,		
		PD.discount,
		PD.taxable_Amount,
		PD.cgst,
		PD.sgst,
		PD.igst,
		PD.ugst,
		--PD.grand_amount,
		PD.net_Amount,
		PD.PerCGST,
		PD.PerSGST,
		PD.PerIGST,
		PD.PerUGST,
		PD.hsn,
		--CC.name AS CostCenter 
		PD.cost_center as CostCenter_Code
		,CC.name as CostCenter_Text,PD.req_detailrow_id2purchase_det

  FROM 
       Tbl_Purchase_Order_Details PD with (nolock)
	    inner join TBL_PURCHASE_ORDER_HEAD ph on ph.row_id= PD.row_id2purchase_order_head  	 
		left join TBL_APP_LIST_ELM u on u.row_id= PD.unit2app_list_elm 
		left join TBL_COST_CENTERS CC on PD.cost_center = CC.row_id

	    LEFT JOIN TBL_ITEM_PURCHASE im on im.row_id = PD.row_id2item_master
		--LEFT JOIN  TBL_CATEGORY_MASTER  CM on im.item2category =CM.row_id
		--LEFT JOIN TBL_LEDGERS LD on CM.category2ledger = LD.row_id
		--Left JOIN TBL_COST_CENTERS CC on  LD.cost_center_appl= CC.row_id
		--LEFT JOIN TBL_COST_CATEGORY CAT on CAT.row_id = CC.center2cost_category
	     
   where 
       PD.row_id2purchase_order_head = @nEntityRowId;

	   -----for poattachment details

	 select 
	   POA.row_id,
	   POA.po_attachment2po_head,
	   POA.img_name,
	   POA.attachmentid,
	   POA.img_extension,
	   POA.linked_dt
      from 
	   TBL_PO_ATTACHMENT POA  with (nolock)
	    where 
	          POA.po_attachment2po_head = @nEntityRowId;
    PRINT('Data fetched')
END



