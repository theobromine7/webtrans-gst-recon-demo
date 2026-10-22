

--exec lgt_sp_getEntityGraphForRepairReceive 2001

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphForRepairReceive') and type = 'P')
begin
 drop procedure lgt_sp_getEntityGraphForRepairReceive;
end
go

CREATE PROCEDURE lgt_sp_getEntityGraphForRepairReceive 
(
    @nEntityRowId INT
)

AS
BEGIN
    SELECT
        RH.row_id,       
        RH.reprec_id,
        RH.reprec_date,
		RH.repair_rec_head2bus_cust AS Party_Code,
	    BC.cust_name AS Party_Text,	
		d.address2state as PartyState_Code ,              
		e.state_name as PartyState_Text , 		  
		RH.reprcv_2state as State_Code,
		ST.state_name as State_Text,
		RH.total_amount,
		RH.total_discount,
		RH.remarks,
		RH.cgst,
		RH.sgst,
		RH.igst,
		RH.ugst,
		RH.extra_amount,
		RH.tdsnature2tds_detail AS TDSNature_Code,
		--TS.TITLE as TDSNature_Text 
		TN.tds_nature as TDSNature_Text,
				
		RH.total_tds,	
		RH.tds_per,
		RH.final_grand_amount,	
		RH.created_date,
	    RH.updated_date,                    
        RH.createdByUser,
		RH.updatedByUser,
		RH.createdIP,
		RH.updatedIP,
		RH.createdByBranch,
		RH.updatedByBranch		
		
   FROM
	      TBL_REPAIR_RECEIVE_HEAD  RH 
        
       left JOIN TBL_BUS_CUST BC with (nolock) on BC.row_id = RH.repair_rec_head2bus_cust 
	    left join tbl_address d on BC.bc2primary_addr = d.row_id          
	   left join tbl_state e on d.address2state = e.row_id 
	   left JOIN TBL_TDS_NATURE  TN with (nolock) on TN.row_id = RH.tdsnature2tds_detail
	   LEFT JOIN TBL_STATE ST with (nolock) on ST.row_id = RH.reprcv_2state
    WHERE
        RH.row_id = @nEntityRowId;


-----for Repair Receive details
  select
        RD.row_id,
		RD.row_id2rpr_rcv_head,
		RD.row_id2item_master AS ItemMasterRowId_Code,
		im.ITEM_NAME AS ItemMasterRowId_Text,
		RD.hsn,
		RD.unit2app_list_elm AS UnitId_Code,
		u.[name] AS UnitId_Text,
		RD.quantity,
		RD.rate,
		RD.amount,		
		RD.discount,
		RD.taxable_Amount,
		RD.cgst,
		RD.sgst,
		RD.igst,
		RD.ugst,
		--RD.net_Amount,
		RD.PerCGST,
		RD.PerSGST,
		RD.PerIGST,
		RD.PerUGST,		
		RD.extra_Amount,		
		RD.grand_amount,		
		
		RD.cost_center as CostCenter_Code
		,CC.name as CostCenter_Text		
		

  FROM 
       TBL_REPAIR_RECEIVE_Detail RD with (nolock)

	    inner join TBL_REPAIR_RECEIVE_HEAD RH on RH.row_id= RD.row_id2rpr_rcv_head  	 
		inner join TBL_APP_LIST_ELM u on u.row_id= RD.unit2app_list_elm 
		left join TBL_COST_CENTERS CC on RD.cost_center = CC.row_id

	    LEFT JOIN TBL_ITEM_PURCHASE im on im.row_id = RD.row_id2item_master
		--LEFT JOIN  TBL_CATEGORY_MASTER  CM on im.item2category =CM.row_id
		--LEFT JOIN TBL_LEDGERS LD on CM.category2ledger = LD.row_id
		--Left JOIN TBL_COST_CENTERS CC on  LD.cost_center_appl= CC.row_id
		--LEFT JOIN TBL_COST_CATEGORY CAT on CAT.row_id = CC.center2cost_category
	     
   where 
       RD.row_id2rpr_rcv_head = @nEntityRowId;


    PRINT('Data fetched')
END



