
  Alter procedure    lgt_sp_getPreCntrEntityGraph   
  -- lgt_sp_getPreCntrEntityGraph   2022
 @nEntityRowId int
as  
begin  

 SELECT a.row_id, a.pre_contract_no, a.customer_gst_no , a.customer_id CustomerId_Code,customer_gst_no  CustomerId_Text, a.customer_name,
 a.customer_address,  a.mobile_number,
  Convert(nvarchar(20),format(a.cntr_start_date, 'yyyy-MM-dd')) as cntr_start_date,
   Convert(nvarchar(20),Format(a.cntr_end_date, 'yyyy-MM-dd')) as cntr_end_date ,
   Convert(nvarchar(20),format(a.cntr_effective_date, 'yyyy-MM-dd')) as cntr_effective_date ,
 a.cntr_status2app_elm as CntrStatus2AppElm_Code ,(select name from tbl_app_list_elm where a.cntr_status2app_elm = row_id) as CntrStatus2AppElm_Text,
 a.cntr_Remark, a.cntr_created2bus_acc as CntrCreated2BusAcc_Code,(select name from TBL_BUS_ACC where a.cntr_created2bus_acc = row_id)  CntrCreated2BusAcc_Text,
 a.cntr_created2branch CntrCreated2Branch_Code,(select cust_name from TBL_BUS_CUST where a.cntr_created2branch = row_id) CntrCreated2Branch_Text,
 a.cntr_created2bus_dept as CntrCreated2BusDept_Code,(select name from TBL_BUS_DEPT where a.cntr_created2bus_dept = row_id) CntrCreated2BusDept_Text,
 a.created_date as created_date , a.createdby, a.modify_date, a.modifyby, a.approved_date, a.approvedby, a.approved_remark,Convert(int,isnull(IsApproved,0))  IsApproved, a.nootherdeliverycharges
  
 FROM Tbl_Pre_Contract_Head as a  where row_id = @nEntityRowId;  
   
   Select row_id, cntr_det2cntr_head,express_charges,
        cntfrmbr2branch CntFrmBr2Branch_Code,(Select  b.branch_name From TBL_BRANCH b Where row_id=cntfrmbr2branch) CntFrmBr2Branch_Text,
        frmbr2branch  FrmBr2Branch_Code,(Select  b.branch_name From TBL_BRANCH b Where row_id=frmbr2branch)FrmBr2Branch_Text,
		cnttobr2branch CntToBr2Branch_Code, (Select  b.branch_name From TBL_BRANCH b Where row_id=cnttobr2branch) CntToBr2Branch_Text,
        tobr2branch  ToBr2Branch_Code, (Select  b.branch_name From TBL_BRANCH b Where row_id=tobr2branch) ToBr2Branch_Text,
		genunits2app_elm GenUnits2AppElm_Code,(select name from tbl_app_list_elm where a.genunits2app_elm = row_id) GenUnits2AppElm_Text,
        units2app_elm Units2AppElm_Code,(select name from tbl_app_list_elm where a.units2app_elm = row_id) Units2AppElm_Text, 
		items2app_elm  Items2AppElm_Code,(select name from tbl_app_list_elm where a.items2app_elm = row_id) Items2AppElm_Text,
		pkg_type2app_elm PkgType2AppAlm_Code,(select name from tbl_app_list_elm where a.pkg_type2app_elm = row_id) PkgType2AppAlm_Text  ,FromKM ,ToKM,
		freight_rate,hamali_rate,door_delivery_rate,
		cone2bus_cust  Cone2BusCust_Code,(Select  b.cust_name From TBL_BUS_CUST b Where row_id=cone2bus_cust) Cone2BusCust_Text,
		vehi_type2app_elm VehiType2AppElm_Code,(select Convert(  nvarchar(20),type_id) from tbl_vehicle_type where a.vehi_type2app_elm = row_id) VehiType2AppElm_Text,
		created_date,createdby,modify_date,modifyby,a.charge_type
		From  tbl_pre_contract_details a

 where a.cntr_det2cntr_head = @nEntityRowId;  
end;  
  


 