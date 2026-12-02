 
 
 
 --    lgt_sp_getPodFwdEntityGraph 141
  --  select is_pod_upload,pod_current_branch,pod_fwd_status2app_list_elm,lr_ops_status2app_elm,* from tbl_lr_head where lr_id= '26390327249'
	-- select is_pod_upload,pod_current_branch,pod_fwd_status2app_list_elm,lr_ops_status2app_elm,* from tbl_lr_head where lr_id= '26390327250'
 
 --select *  from TBL_POD_FORWARDED_HEAD where podfwd_no ='PODFWD392600019'
 -- select *  from TBL_APP_LIST_ELM  where row_id = 999539063

 --   lgt_sp_getPodFwdEntityGraph  146


IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_getPodFwdEntityGraph' AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getPodFwdEntityGraph;
END
GO

CREATE PROCEDURE lgt_sp_getPodFwdEntityGraph  
    @nEntityRowId INT  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    -- 1) Pod Forwarded Head  
    SELECT  
        h.row_id,  
        h.podfwd_no,  
        h.st_date,  
        h.forwarded,  
        h.received,  
        h.recvd_entrydate,  
        h.fwd_date,  
        h.recvd_date,  
        h.remarks,  
  
        -- PodFromBranch object reference  
        h.pod_frm2branch AS PodFromBranch_Code,  
        b1.branch_name AS PodFromBranch_Text,  
  
        -- PodToBranch object reference  
        h.pod_to2branch AS PodToBranch_Code,  
        b2.branch_name AS PodToBranch_Text,  
  
        -- PodByUser object reference  
        h.pod_fwd2user,  
  
        -- Sender contact reference  
        h.sender2contact AS SenderContact_Code,  
        c1.fname + ' ' + c1.mname AS SenderContact_Text,  
  
        -- Receiver contact reference  
        h.receiver2contact AS ReceiverContact_Code,  
        c2.fname + ' ' + c2.mname AS ReceiverContact_Text,  
  
        h.courier_name,  
        h.courier_id,
	    h.mode2app_list_elm AS TransportMode_Code,  
        elm.name AS TransportMode_Text,
		h.flight_no
  
    FROM dbo.TBL_POD_FORWARDED_HEAD h  
    LEFT JOIN tbl_branch b1 ON b1.row_id = h.pod_frm2branch  
    LEFT JOIN tbl_branch b2 ON b2.row_id = h.pod_to2branch  
    LEFT JOIN tbl_user u ON u.row_id = h.pod_fwd2user  
    LEFT JOIN tbl_contact c1 ON c1.row_id = h.sender2contact  
    LEFT JOIN tbl_contact c2 ON c2.row_id = h.receiver2contact  
    LEFT JOIN TBL_APP_LIST_ELM  elm ON elm.row_id = h.mode2app_list_elm  
    WHERE h.row_id = @nEntityRowId;  
  
   
    SELECT  
        d.row_id,          
        d.remarks, 
		d.received,
		d.received_date,	
		d.detailid2pod_forwarded,
        -- PodToLrHead reference  
        d.pod2lr_head AS PodToLrHead_Code,  
        lr.lr_id AS PodToLrHead_Text,    
        -- Status reference  
        d.status2app_elm AS Status2AppElm_Code,  
        s.name AS Status2AppElm_Text,   
        -- LrFromBranch  
        d.lr_frm2branch AS LrFromBranch_Code,  
        b1.branch_name AS LrFromBranch_Text,   
        -- LrToBranch  
        d.lr_to2branch AS LrToBranch_Code,  
        b2.branch_name AS LrToBranch_Text,    
        -- ForwardedDetailToDsHead  
        d.Forwardeddet2ds_head
		,d.lr_date,
		d.billingparty2bc_cust as BillingParty_Code,
		billprt.cust_name as BillingParty_Text,
		d.cor2bc_cust as Consignor_Code,
		cor.cust_name as Consignor_Text,
		d.con2bc_cust as Consignee_Code,
		con.cust_name as Consignee_Text,
		-- POD creation date of the LR (delivery sheet date), shown on the POD forwarding screen
		podinfo.PodCreationDate

          
    FROM dbo.TBL_POD_FORWARDED_DETAIL d  
    LEFT JOIN tbl_lr_head lr ON lr.row_id = d.pod2lr_head  
    LEFT JOIN tbl_app_list_elm s ON s.row_id = d.status2app_elm  
    LEFT JOIN tbl_branch b1 ON b1.row_id = d.lr_frm2branch  
    LEFT JOIN tbl_branch b2 ON b2.row_id = d.lr_to2branch  
    LEFT JOIN tbl_ds_head ds ON ds.row_id = d.Forwardeddet2ds_head  
    LEFT JOIN tbl_bus_cust billprt ON billprt.row_id = d.billingparty2bc_cust  
    LEFT JOIN tbl_bus_cust cor ON cor.row_id = d.cor2bc_cust  
    LEFT JOIN tbl_bus_cust con ON con.row_id = d.con2bc_cust  
    OUTER APPLY (
        SELECT MAX(pds.ds_date) AS PodCreationDate
        FROM dbo.TBL_POD_DETAILS pd
        INNER JOIN dbo.TBL_DS_HEAD pds ON pds.row_id = pd.pod_details2ds_head
        WHERE pd.pod_lr2lr_head = lr.row_id
    ) podinfo

    WHERE d.detailid2pod_forwarded = @nEntityRowId  
   


END;
