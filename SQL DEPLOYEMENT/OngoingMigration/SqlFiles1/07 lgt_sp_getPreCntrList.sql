  
  
Alter Procedure lgt_sp_getPreCntrList   
 @nLoginBranch int,  
 @sUmbrellaSearchText varchar(30),  
 @lIsShowOpenPreCntrList bit   
as  
begin  
declare @livedate as date ='07/16/2024'

--- format(a.create_date, 'dd/MM/yyyy')

 SELECT top 1000   a.row_id, a.pre_contract_no, a.customer_gst_no, a.customer_id, a.customer_name,
 a.customer_address, 
  format(a.cntr_start_date, 'dd/MM/yyyy') as cntr_start_date,
  format(a.cntr_end_date, 'dd/MM/yyyy') as cntr_end_date ,
  format(a.cntr_effective_date, 'dd/MM/yyyy') as cntr_effective_date ,
 a.cntr_status2app_elm as CntrStatus2AppElm_Code ,(select name from tbl_app_list_elm where a.cntr_status2app_elm = row_id) as CntrStatus2AppElm_Text,
 a.cntr_Remark, a.cntr_created2bus_acc as CntrCreated2BusAcc_Code,(select name from TBL_BUS_ACC where a.cntr_created2bus_acc = row_id)  CntrCreated2BusAcc_Text,
 a.cntr_created2branch CntrCreated2Branch_Code,(select branch_name from TBL_BRANCH where a.cntr_created2branch = row_id) CntrCreated2Branch_Text,
 a.cntr_created2bus_dept as CntrCreated2BusDept_Code,(select name from TBL_BUS_DEPT where a.cntr_created2bus_dept = row_id) CntrCreated2BusDept_Text,
 a.created_date, a.createdby, a.modify_date, a.modifyby, a.approved_date, a.approvedby, a.approved_remark,IsApproved 
 FROM Tbl_Pre_Contract_Head as a  
   Where  a.cntr_created2branch = @nLoginBranch   
 and convert(date, a.created_date) >@livedate  
 And  (1 = Case When isnull(IsApproved,0)=1 And isnull(@lIsShowOpenPreCntrList,0)=0 then 1   When isnull(IsApproved,0)=0 And isnull(@lIsShowOpenPreCntrList,0)=1 then 1 end)

  
 --and  1 = case when @sUmbrellaSearchText ='%' then 1    when a.pre_contract_no like @sUmbrellaSearchText then 1 else 0   end     
 order by a.pre_contract_no desc;  
end;  
  