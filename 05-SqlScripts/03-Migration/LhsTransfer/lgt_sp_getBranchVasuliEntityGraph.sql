--select * from TBL_BRANCHVASULI_PURCHASE_CHARGES where   
--exec lgt_sp_getBranchVasuliEntityGraph 268477433,68776877----  
--select * from TBL_BRANCH_VASULI  
--exec sp_helptext lgt_sp_GetVasuliLRList 


CREATE or alter  PROCEDURE lgt_sp_getBranchVasuliEntityGraph  
    @nEntityRowId INT,  
 @nLoginBranchRowId INT  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    ---------------------------------------------------------  
    -- 1) BRANCH VASULI HEAD  
    ---------------------------------------------------------  
    SELECT   
        h.row_id,  
        h.vehicle_type,  
        h.vasuli_no,  
        h.vasulidate,  
        h.vasulitime,  
        h.branchvas2driver_hd as DriverName_Code,  
  dr.name as DriverName_Text,  
  
        h.remarks,  
        h.createdatetime,  
        h.branchvas_vehicle2vehicle as Vehicle_Code,  
  vh.rto_no as  Vehicle_Text,  
        h.branchvas_from2branch as FromBranch_Code, 
		(select name from tbl_branch where row_id= h.branchvas_from2branch) as FromBranch_Text,
        h.branchvas_create2user,  
        h.branchvas_status2app_elm,  
        h.branchvas_tobr2branch,  
        h.branchvas_Eway_Bill_No,  
        h.branchvas_Driver_Mob_No,  
        h.branchvas_Veh_Arrived,  
        h.branchvas_Veh_Not_Arrived,  
        h.branchvas_Expc_Del_Date,  
        h.delfrom2Area as FromArea_Code, 
		(select name from tbl_area where row_id=h.delfrom2Area) as FromArea_Text,
        h.delto2Area as ToArea_Code,
		(select name from tbl_area where row_id=h.delto2Area) as ToArea_Text,
        h.ConsolidateEwayBills  
    FROM tbl_branch_vasuli h  
 LEFT JOIN TBL_VEHICLE_MASTER vh on vh.row_id=h.branchvas_vehicle2vehicle  
 LEFT JOIN tbl_driver_master dr on dr.row_id=h.branchvas2driver_hd  
    WHERE h.row_id = @nEntityRowId;  
  
  
  
    ---------------------------------------------------------  
    -- 2) DETAILS LIST (RAW DETAIL FKS)  
    ---------------------------------------------------------  
    SELECT  
        d.row_id,  
        d.branchvas_det2lr_head as LrHead_Code,
		(select lr_id from tbl_lr_head where row_id=d.branchvas_det2lr_head) as LrHead_Text,
		d.prev_lrops_status as  PrevOpsStat_Code,
		(select name from tbl_app_list_elm  where row_id=d.prev_lrops_status ) as PrevOpsStat_Text,
		 
        d.linked_dt  
    FROM tbl_branchvasuli_det d  
    WHERE d.branchvas_det2branchvasuli = @nEntityRowId 
    ORDER BY d.row_id;  
  
  
  
    ---------------------------------------------------------  
    -- 3) PURCHASE CHARGES LIST  
    ---------------------------------------------------------  
  SELECT  
    pc.row_id,  
    pc.branchvas_purchase_chrg2branchvas_head ,  
    pc.amount,  
    pc.remark,  
  
    -- Charge Head (FK + Text)  
    pc.branchvas_purchase_chrg2chrg_head AS ChargeHead_Code,  
    chrg.title AS ChargeHead_Text,  
  
    pc.branchvas_purchase_chrg2challen_head  
FROM tbl_branchvasuli_purchase_charges pc  
  
LEFT JOIN TBL_CHRG_HEAD chrg  
       ON chrg.row_id = pc.branchvas_purchase_chrg2chrg_head  
  
WHERE pc.branchvas_purchase_chrg2branchvas_head = @nEntityRowId  
ORDER BY pc.row_id;  
  
  
  
  
    ---------------------------------------------------------  
    -- 4) ADVANCE LIST  
    ---------------------------------------------------------  
    SELECT  
        adv.row_id,  
        adv.branchvasuli_advance2branchvasuli_head AS ParentRowId,  
        adv.amount,  
        adv.pay_mode2app_list_elm,  
        adv.pay_date,  
        adv.payable_at2branch,  
        adv.cheque_or_trans_id,  
        adv.cheque_or_trans_date,  
        adv.bank_name2ledger,  
        adv.remark  
    FROM tbl_branchvasuli_advance adv  
    WHERE adv.branchvasuli_advance2branchvasuli_head = @nEntityRowId  
    ORDER BY adv.row_id;  
  

  --select * from tbl_branchvasuli_advance
  
  
    ---------------------------------------------------------  
    -- 5) SCREEN DETAIL LIST (JOIN + LR DATA)  
    -- Call your existing procedure here  
    ---------------------------------------------------------  
    EXEC lgt_sp_GetVasuliLRList @nEntityRowId;  
  
END 

--exec lgt_sp_getBranchVasuliEntityGraph 268477429,0





