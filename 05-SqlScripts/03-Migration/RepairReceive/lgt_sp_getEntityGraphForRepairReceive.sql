

--exec lgt_sp_getEntityGraphForRepairReceive 2122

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
        RH.createdByUser as CreatedByUser_Code ,
		isnull((select login_id from TBL_USER c where c.row_id=RH.createdByUser),'') as CreatedByUser_Text,
		RH.updatedByUser as UpdatedByUser_Code,
		isnull((select login_id from TBL_USER c where c.row_id=RH.updatedByUser),'') as UpdatedByUser_Text,
		RH.createdIP,
		RH.updatedIP,
		RH.createdByBranch,
		RH.updatedByBranch,
		RH.status2_app_list AS Status_Code,
        al1.name AS Status_Text,
		RH.IsFinal,
		case 
	       when RH.IsFinal=1 then 1 else 0 end 
	       as IsDisable,
		RH.payment_mode2app_elm as PaymentMode_Code,
		pm.name as PaymentMode_Text,
		RH.currency2cur as Currency_Code,
        isnull((select currency_code from tbl_currency c where c.row_id=RH.currency2cur),'') as Currency_Text,
		RH.chq_dt,
		RH.trans_no,
	    RH.chq_bank2ledgers as ChequeBankLedger_Code, (select sub_name from TBL_LEDGERS where row_id= RH.chq_bank2ledgers ) as ChequeBankLedger_Text,
		RH.row_id2repair_issue_head as AssetRepairNo_Code, (select repair_issue_no from TBL_REPAIR_ISSUE_HEAD where row_id= RH.row_id2repair_issue_head ) as  AssetRepairNo_Text,
		RH.uploadimg_cnt,
		RH.attachment_id,
		RH.total_taxable
		, (
    SELECT 
        CASE 
            WHEN EXISTS (
                 (select 1 from [TBL_REFERENCE ] rf  where rf.referenceid= RH.reprec_id and ref_type2app_elm=268435683)
	
            )
           THEN 'Payment Done'
    ELSE 'Payment Pending'
        END
) AS PymentStatus,
createdFinyr,
createdAccount,
createdDept
   FROM
	      TBL_REPAIR_RECEIVE_HEAD  RH 
        
       left JOIN TBL_BUS_CUST BC with (nolock) on BC.row_id = RH.repair_rec_head2bus_cust 
	    left join tbl_address d on BC.bc2primary_addr = d.row_id          
	   left join tbl_state e on d.address2state = e.row_id 
	   left JOIN TBL_TDS_NATURE  TN with (nolock) on TN.row_id = RH.tdsnature2tds_detail
	   LEFT JOIN TBL_STATE ST with (nolock) on ST.row_id = RH.reprcv_2state
	   left JOIN TBL_APP_LIST_ELM pm with (nolock) on pm.row_id = RH.payment_mode2app_elm
	    LEFT JOIN TBL_APP_LIST_ELM al1 WITH (NOLOCK) ON al1.row_id = RH.status2_app_list

    WHERE
        RH.row_id = @nEntityRowId;


-----for Repair Receive details
  select
        RD.row_id,
		RD.row_id2rpr_rcv_head,
		RD.row_id2item_master AS ItemMasterRowId_Code,
		im.ITEM_NAME AS ItemMasterRowId_Text,
	    --RD.inventory2inventory,
		RD.hsn,
		--RD.unit2app_list_elm AS UnitId_Code,
		--u.[name] AS UnitId_Text,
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
		--inner join TBL_APP_LIST_ELM u on u.row_id= RD.unit2app_list_elm 
		left join TBL_COST_CENTERS CC on RD.cost_center = CC.row_id
	    LEFT JOIN TBL_ITEM_PURCHASE im on im.row_id = RD.row_id2item_master
		--LEFT JOIN TBL_INVENTORY INV ON INV.row_id = RD.inventory2inventory
		--LEFT JOIN TBL_INVENTORY INV WITH (NOLOCK) ON INV.row_id = RD.row_id2item_master
  --      LEFT JOIN TBL_ITEM_PURCHASE IM WITH (NOLOCK)ON IM.row_id = INV.stock_det2Purchase_master
		--LEFT JOIN  TBL_CATEGORY_MASTER  CM on im.item2category =CM.row_id
		--LEFT JOIN TBL_LEDGERS LD on CM.category2ledger = LD.row_id
		--Left JOIN TBL_COST_CENTERS CC on  LD.cost_center_appl= CC.row_id
		--LEFT JOIN TBL_COST_CATEGORY CAT on CAT.row_id = CC.center2cost_category 
   where 
       RD.row_id2rpr_rcv_head = @nEntityRowId;


	   --repair recive attachemnt
	select 
	   RRA.row_id,
	   RRA.rr_attachment2rr_head,
	   RRA.img_name,
	   RRA.attachmentid,
	   RRA.img_extension,
	   RRA.linked_dt
      from 
	   TBL_REPAIR_RECEIVE_ATTACHMENT RRA  with (nolock)
	    where 
	          RRA.rr_attachment2rr_head = @nEntityRowId;


    PRINT('Data fetched')
END



