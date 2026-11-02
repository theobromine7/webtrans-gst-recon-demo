if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphAdditionalCharge') and type = 'P')
begin
 drop procedure lgt_sp_getEntityGraphAdditionalCharge;
end
go

-- lgt_sp_getEntityGraphAdditionalCharge 2038
CREATE PROCEDURE lgt_sp_getEntityGraphAdditionalCharge
(
    @nEntityRowId INT 
)

AS
BEGIN
SET NOCOUNT ON;
   
    -- AdditionalChargeHead Fetch  
    select 
	addh.row_id,
	addh.additionalcharge_status2app_elm as Status_Code,
	(select name from TBL_APP_LIST_ELM where row_id = addh.additionalcharge_status2app_elm) as Status_Text,
	addh.doc_no ,
	addh.doc_date,
	addh.vendor2bus_cust as Vendor_Code,
	(select cust_name from TBL_BUS_CUST where row_id = addh.vendor2bus_cust) as Vendor_Text,
	isnull(addh.tds_nature2tds_nature,-1) as TDSNature_Code ,
	isnull((Select tds_nature from TBL_TDS_NATURE where row_id = addh.tds_nature2tds_nature),'') as TDSNature_Text,
	addh.payment_mode2app_elm as PaymentMode_Code,
	ale.name as PaymentMode_Text,
	addh.bank2ledgers as BankName_Code,
	(Select sub_name from TBL_LEDGERS where row_id = addh.bank2ledgers) as BankName_Text,
	addh.transaction_no,
	addh.transaction_date,
	addh.remark,
	addh.total_amount,
	isnull(addh.tds_amount,0.0) as tds_amount,
	isnull(addh.rounding_amount,0) as rounding_amount,
	isnull(addh.grand_total,0) asgrand_total ,
	addh.branch2branch as CreatedByBranch_Code,
	br.branch_name as CreatedByBranch_Text,
	addh.dept2bus_dept as CreatedByDept_Code,
	bdept.name AS CreatedByDept_Text,
	addh.busacc2bus_acc as CreatedForAccount_Code,
	bac.name AS CreatedForAccount_Text,
	addh.create_date,
	addh.create_user as CreatedByUser_Code,
	u.login_id AS CreatedByUser_Text,
	addh.update_date,
	addh.update_user as UpdatedByUser_Code,
	u2.login_id as UpdatedByUser_Text,
	addh.charge_amount,
	addh.uploadimg_cnt,
    addh.attachment_id,
	addh.IsFinal,
	--addh.tdspercent,
	CAST(addh.tdspercent AS FLOAT) AS tdspercent,
	addh.fin_year2fin_year as CreatedForYear_Code,
    CAST(YEAR(y.year1) AS VARCHAR(4)) + '-' + CAST(YEAR(y.year2) AS VARCHAR(4)) AS CreatedForYear_Text,
	case 
	 when addh.IsFinal=1 then 1 else 0 end as IsDisable
	from tbl_additional_charge_head addh
	left join TBL_APP_LIST_ELM ale With (NoLock) On ale.row_id = addh.payment_mode2app_elm
	left join TBL_BRANCH br With (NoLock) On br.row_id = addh.branch2branch
	left join TBL_BUS_DEPT bdept With (NoLock) On bdept.row_id = addh.dept2bus_dept
	left join TBL_BUS_ACC bac With (NoLock) On bac.row_id = addh.busacc2bus_acc
	left join tbl_user u With (NoLock) On u.row_id = addh.create_user 
	left join tbl_user u2 With (NoLock) On u2.row_id = addh.update_user
	left join TBL_APP_LIST_ELM apl With (NoLock) On apl.row_id = addh.additionalcharge_status2app_elm
	left join TBL_FIN_YEAR y with (nolock) on y.row_id=	addh.fin_year2fin_year
	where addh.row_id =  @nEntityRowId;

	-- Fetch AdditionalCharge Detail 
	 select  
	 acd.row_id,
	 acd.parent2additional_charge_head,
	 acd.doc_type2doc_type as DocType_Code,
	 (Select case when row_id = 268435633 then 'DRS' else doc_type end from TBL_DOCUMENT_TYPES where row_id = acd.doc_type2doc_type) as DocType_Text,
	 acd.doc_row_id as DocNo_Code,
	 (case 
    when acd.doc_type2doc_type = 268435633  then  
      (Select temposheet_no from TBL_TEMPOSHEET_HEAD where row_id = acd.doc_row_id)
    
    when acd.doc_type2doc_type = 268435574 then  
      (Select lr_id from TBL_LR_HEAD where row_id = acd.doc_row_id)
    
    when acd.doc_type2doc_type = 268435577 then  
      (Select lhs_no from TBL_LHS_HEAD where row_id = acd.doc_row_id)
    
    else null
  end) as DocNo_Text,
	 acd.lr_row_ids as CN_Code, -- lr_row_id 
	 lrh.lr_id as CN_Text,
	 cust.cust_name as Consignor,
	 cust2.cust_name as Consignee,
	 acd.charge_head2chrg_head as ChargeHead_Code,
	 (Select title from TBL_CHRG_HEAD where row_id = acd.charge_head2chrg_head) as ChargeHead_Text,
	 acd.cost_center2cost_centres as CostCenter_Code,
	 (Select cst.name from TBL_COST_CENTERS cst where cst.row_id = acd.cost_center2cost_centres) as CostCenter_Text,
	 acd.amount,
	 acd.billable_amount,
	 acd.is_billable,
	 acd.IsExcluded
	 from tbl_additional_charge_detail acd
	 join tbl_additional_charge_head addh with (NoLock) On addh.row_id = acd.parent2additional_charge_head
	 left join TBL_LR_HEAD lrh on lrh.row_id = acd.lr_row_ids
	 left join TBL_BUS_CUST cust On cust.row_id = lrh.lr_cor2bc_cust
	 left join TBL_BUS_CUST cust2 On cust2.row_id = lrh.lr_con2bc_cust
	 where acd.parent2additional_charge_head = @nEntityRowId;
	SET NOCOUNT OFF;


	
	 select 
	   POA.row_id,
	   POA.additonalchr_attachment2additionalchr_head,
	   POA.img_name,
	   POA.attachmentid,
	   POA.img_extension,
	   POA.linked_dt
      from 
	   TBL_ADDITIONALCHARGES_ATTACHMENT POA  with (nolock)
	    where 
	          POA.additonalchr_attachment2additionalchr_head = @nEntityRowId;
    PRINT('Data fetched')

END;
GO
