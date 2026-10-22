if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetEwaybillDetailsForGDM') and type = 'P')
begin
   drop procedure lgt_sp_GetEwaybillDetailsForGDM;
end

go

-- lgt_sp_GetEwaybillDetailsForGDM 274164019
create Proc lgt_sp_GetEwaybillDetailsForGDM
@gdmRowId int

as 

begin 

	SELECT  lrw.eway_bill_no as EwayBillNo, lh.row_id AS LrRowId , LH.lr_current_br2site as CurrentBranch, 
	ADDR.address2state CurrentBranchState , STUD.id AS StateId
         
  FROM TBL_GDM_DETAILS GDMD   with (nolock)  
  inner join TBL_LR_HEAD LH with (nolock) ON LH.row_id = GDMD.lr_dispatched2lr_head    
  inner join tbl_lr_ewaybills lrw with (nolock) on lrw.lr_id2lr_head=  LH.row_id       
  LEFT OUTER JOIN TBL_BRANCH AS CU_BR ON CU_BR.row_id = LH.lr_current_br2site    
  LEFT OUTER JOIN tbl_address as ADDR ON ADDR.row_id = CU_BR.br_primary_add2address    
  LEFT OUTER JOIN TBL_STATEWISEUSERDATA AS STUD ON STUD.STATEROW_ID = ADDR.address2state AND company2bus_acc  =  CU_BR.branch2bus_acc    
    
   WHERE GDMD.gdm_det2gdm_head = @gdmRowId     

end
