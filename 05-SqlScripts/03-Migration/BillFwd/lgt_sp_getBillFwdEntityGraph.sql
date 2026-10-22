IF EXISTS (SELECT 1 
           FROM sys.objects 
           WHERE LOWER(name) = LOWER('lgt_sp_getBillFwdEntityGraph') 
           AND type = 'P')
BEGIN
   DROP PROCEDURE lgt_sp_getBillFwdEntityGraph;
END
GO
CREATE PROCEDURE lgt_sp_getBillFwdEntityGraph    
    @nEntityRowId INT    
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    -- 1) Pod Forwarded Head    
    SELECT    
        h.row_id,    
        h.billfwd_no,    
        h.st_date,    
        h.forwarded,    
        h.received,    
        h.recvd_entrydate,    
        
        h.remarks,    
    
        -- PodFromBranch object reference    
        h.bill_frm2branch AS BillFromBranch_Code,    
        b1.branch_name AS BillFromBranch_Text,    
    
        -- PodToBranch object reference    
        h.bill_to2branch AS BillToBranch_Code,    
        b2.branch_name AS BillToBranch_Text,    
    
        -- PodByUser object reference    
        h.bill_fwd2user,    
    
        -- Sender contact reference    
        h.sender2contact AS SenderContact_Code,    
        c1.fname + ' ' + c1.mname AS SenderContact_Text,    
    
        -- Receiver contact reference    
        h.receiver2contact AS ReceiverContact_Code,    
        c2.fname + ' ' + c2.mname AS ReceiverContact_Text,    
    
        h.courier_name,    
        h.courier_id,
		h.flight_no,
		h.mode2app_list_elm as TransportMode_Code,
		el.name as TransportMode_Text

    
    FROM dbo.TBL_BILL_FORWARDED_HEAD h    
    LEFT JOIN tbl_branch b1 ON b1.row_id = h.bill_frm2branch    
    LEFT JOIN tbl_branch b2 ON b2.row_id = h.bill_to2branch    
    LEFT JOIN tbl_user u ON u.row_id = h.bill_fwd2user    
    LEFT JOIN tbl_contact c1 ON c1.row_id = h.sender2contact    
    LEFT JOIN tbl_contact c2 ON c2.row_id = h.receiver2contact    
    LEFT JOIN tbl_app_list_elm el ON el.row_id = h.mode2app_list_elm    
    WHERE h.row_id = @nEntityRowId;    
    
    -- 2) Pod Forwarded Details    
    SELECT    
        d.row_id,    
        d.remarks,    
        d.detailid2bill_forwarded,   
		d.received,    
        d.received_date, 
    
        -- PodToLrHead reference    
        d.bill2chall_head_sales AS BillToChallenHeadSales_Code,    
        ch.challen_id AS BillToChallenHeadSales_Text,    
    
        -- Status reference    
        d.status2app_elm AS Status2AppElm_Code,    
        s.name AS Status2AppElm_Text,    
    
        -- LrFromBranch    
        d.challen_from2branch AS ChallenFromBranch_Code,    
        b1.branch_name AS ChallenFromBranch_Text,    
    
        -- LrToBranch    
        d.challen_to2branch AS ChallenToBranch_Code,    
        b2.branch_name AS ChallenToBranch_Text,    
    
        -- ForwardedDetailToDsHead    
        d.Forwardeddet2ds_head,
		d.invoice_date,
		d.billingparty2bc_cust as BillingParty_Code,
		bc.cust_name as BillingParty_Text,
		d.invoice_value

           
    FROM dbo.TBL_BILL_FORWARDED_DETAIL d    
    LEFT JOIN TBL_CHALLEN_HEAD_SALES ch ON ch.row_id = d.bill2chall_head_sales    
    LEFT JOIN tbl_app_list_elm s ON s.row_id = d.status2app_elm    
    LEFT JOIN tbl_branch b1 ON b1.row_id = d.challen_from2branch    
    LEFT JOIN tbl_branch b2 ON b2.row_id = d.challen_to2branch    
    LEFT JOIN tbl_ds_head ds ON ds.row_id = d.Forwardeddet2ds_head    
    LEFT JOIN TBL_BUS_CUST bc ON bc.row_id = d.billingparty2bc_cust    

    WHERE d.detailid2bill_forwarded = @nEntityRowId    
    ORDER BY d.row_id;    
END;  
