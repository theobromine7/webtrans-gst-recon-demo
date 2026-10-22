  
  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getEntityGraphForPODEntry' and type = 'P')
begin
   drop procedure lgt_sp_getEntityGraphForPODEntry; --lgt_sp_getEntityGraphForPODEntry 268737536
end

go
CREATE PROCEDURE lgt_sp_getEntityGraphForPODEntry    
    @nEntityRowId INT    
AS    
BEGIN    
    SET NOCOUNT ON;    
      
    SELECT    
        h.row_id,    
        h.ds_id,    
        h.ds_date,    
        h.ds_ref,         
        h.ds_head2branch AS DsHeadTobranch_Code,    
        b1.branch_name AS DsHeadTobranch_Text,     
		h.ds_head2bus_acc AS DsHeadToBusAcc_Code,    
        c1.[name] AS DsHeadToBusAcc_Text,         
        h.ds_head2bus_dept AS DsHeadToBusdept_Code,    
        dpt.[name] AS DsHeadToBusdept_Text,  
		h.ds_entry_type2app_elm AS DsEntryToAppElm_Code,    
        elm.name AS DsEntryToAppElm_Text  
    FROM dbo.TBL_DS_HEAD h    
    LEFT JOIN tbl_branch b1 ON b1.row_id = h.ds_head2branch    
    LEFT JOIN TBL_BUS_DEPT dpt ON dpt.row_id = h.ds_head2bus_dept    
	-- LEFT JOIN tbl_user u ON u.row_id = h.pod_fwd2user    
    LEFT JOIN TBL_BUS_ACC c1 ON c1.row_id = h.ds_head2bus_acc  
	-- LEFT JOIN tbl_contact c2 ON c2.row_id = h.receiver2contact    
	LEFT JOIN TBL_APP_LIST_ELM elm  ON elm.row_id = h.ds_entry_type2app_elm    
      
 WHERE h.row_id = @nEntityRowId;    
    
    SELECT    
        d.row_id,    
        d.remarks,    
        d.pod_details2ds_head,      
        d.pod_lr2lr_head AS PODlrTolrHead_Code,    
        lr.lr_id AS PODlrTolrHead_Text,    
        d.pod_status2app_elm AS PODStatus_Code,    
        s.[name] AS PODStatus_Text,  
        --d.lr_frm2branch AS LrFromBranch_Code,    
        --b1.branch_name AS LrFromBranch_Text,      
        ---- LrToBranch    
        --d.lr_to2branch AS LrToBranch_Code,    
        --b2.branch_name AS LrToBranch_Text,    
		d.del_date,  
		d.arr_date,  
		d.acknoldged_date,  
		d.pod_sender2contact AS Sender_Code,    
        c1.fname AS Sender_Text,   
        d.pod_receiver2contact AS Receiver_Code,    
        c2.fname AS Receiver_Text,   
		d.is_settled,  
		d.pod_date,  
        d.is_clean,  
		d.pod_details2user AS User_Code,    
        u.login_id  AS User_Text,   
		d.pod_details2reason_master AS Reason_Code,    
        rm.reason AS Reason_Text,  
		d.remarks,  
		d.is_pod_upload  ,
		d.pay_type2app_elm AS PayType_Code,    
        ps.[name] AS PayType_Text ,
		d.cheque,
		d.cheque_date,
		d.chq_bank as BankName_Code,
		l.sub_name as BankName_Text
           
    FROM dbo.TBL_POD_DETAILS d    
  
	 LEFT JOIN TBL_USER u ON u.row_id = d.pod_details2user    
	 LEFT JOIN TBL_REASON_MASTER rm ON rm.row_id = d.pod_details2reason_master    
     LEFT JOIN tbl_contact c2 ON c2.row_id = d.pod_receiver2contact    
     LEFT JOIN tbl_contact c1 ON c1.row_id = d.pod_receiver2contact   
	 LEFT JOIN tbl_app_list_elm s ON s.row_id = d.pod_status2app_elm    
     LEFT JOIN tbl_lr_head lr ON lr.row_id = d.pod_lr2lr_head  
     LEFT JOIN tbl_ds_head ds ON ds.row_id = d.pod_details2ds_head   
     LEFT JOIN tbl_app_list_elm ps ON ps.row_id = d.pay_type2app_elm   
	 Left Join TBL_LEDGERS l on l.row_id=d.chq_bank


   -- LEFT JOIN tbl_branch b1 ON b1.row_id = d.lr_frm2branch    
    WHERE d.pod_details2ds_head = @nEntityRowId     
    
END;  

GO