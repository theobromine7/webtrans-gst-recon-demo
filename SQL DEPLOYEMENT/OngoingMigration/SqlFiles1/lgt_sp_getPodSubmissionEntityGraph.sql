IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_getPodSubmissionEntityGraph' AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getPodSubmissionEntityGraph;
END
GO
CREATE OR ALTER PROCEDURE dbo.lgt_sp_getPodSubmissionEntityGraph  
    @nEntityRowId INT  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    SELECT  
        h.row_id,  
        h.pod_submission_no,  
        h.pod_submission_date,
        h.pod_submitted_sender AS SubmittedSender_Code,
        br1.fname AS SubmittedSender_Text,
        br2.fname AS SubmittedReceiver_Text,
        h.pod_submitted_receiver AS SubmittedReceiver_Code,
        h.is_submitted,
        h.remarks,
        h.party AS Party_Code,  
        p1.cust_name AS Party_Text,
        h.tracking_no
    FROM dbo.TBL_POD_SUBMISSION_HEAD h  
    LEFT JOIN TBL_BUS_CUST p1 
        ON p1.row_id = h.party
    LEFT JOIN tbl_contact br1 
        ON br1.row_id = h.pod_submitted_sender
    LEFT JOIN tbl_contact br2 
        ON br2.row_id = h.pod_submitted_receiver
    WHERE h.row_id = @nEntityRowId;  
  
    -- POD Submission Details  
    SELECT  
        d.row_id,  
        d.remarks,  
        d.submissiondet2_submissionhd,
        d.pod2lr_head AS PodToLrHead_Code,  
        lr.lr_id AS PodToLrHead_Text,
		--isnull(lr.creation_dt,'') AS LRcreateDate
		lr.creation_dt AS LRcreateDate
		
    FROM dbo.TBL_POD_SUBMISSION_DETAIL d  
    LEFT JOIN tbl_lr_head lr 
        ON lr.row_id = d.pod2lr_head  
    WHERE d.submissiondet2_submissionhd = @nEntityRowId  
    ORDER BY d.row_id;  
END;
