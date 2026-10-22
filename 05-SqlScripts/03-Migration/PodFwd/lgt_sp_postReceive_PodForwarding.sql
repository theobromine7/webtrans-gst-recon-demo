IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_postReceive_PodForwarding' AND type = 'P')
BEGIN
    DROP PROCEDURE dbo.lgt_sp_postReceive_PodForwarding;
END
GO

CREATE PROCEDURE lgt_sp_postReceive_PodForwarding  
(  
    @nRowId INT,
    @lIsNewEntry BIT,
    @nLoginBranchRowId INT,
    @sFinancialYear VARCHAR(20),
    @sAddedRowIds VARCHAR(3000),
    @sDeletedRowIds VARCHAR(3000),
    @sJsonEntity VARCHAR(MAX)
)  
AS  
BEGIN  
    SET NOCOUNT ON;  

   -- DECLARE @RECEIVED_STATUS INT;  
    DECLARE @CurrentBranch INT;    
    DECLARE @FromBranch INT;
    DECLARE @IsFinal BIT;  

 
    --SELECT @RECEIVED_STATUS = elm.row_id  
    --FROM tbl_app_list lst  
    --INNER JOIN tbl_app_list_elm elm 
    --    ON lst.row_id = elm.list_elm2app_list  
    --WHERE lst.list_ref = 'PODFORWARDING'  
    --  AND elm.name = 'RECEIVED';  

	  declare @RECEIVED_STATUS int = dbo.rwf_fn_getAppListElmRowId('PODFORWARDING','RECEIVED');
	print @RECEIVED_STATUS
      
	  SELECT @IsFinal = 
        CASE 
            WHEN JSON_VALUE(@sJsonEntity, '$.PodForwardedHead.IsFinal') IN ('true','1') THEN 1 
            ELSE 0 
        END;

    
    SELECT 
        @CurrentBranch = h.pod_to2branch,
        @FromBranch   = h.pod_frm2branch
    FROM tbl_pod_forwarded_head h
    WHERE h.row_id = @nRowId;

   
    UPDATE d
    SET d.received = 
        CASE 
            WHEN JSON_VALUE(value, '$.Received') IN ('true','1') THEN 1
            ELSE 0
        END,
        d.received_date = JSON_VALUE(value, '$.ReceivedDate')
    FROM tbl_pod_forwarded_detail d
    INNER JOIN OPENJSON(@sJsonEntity, '$.PodForwardedDetails')
    ON d.row_id = JSON_VALUE(value, '$.RowId');
  
 
    IF (@IsFinal = 1)
    BEGIN
        
        UPDATE lr  
        SET 
            lr.pod_fwd_status2app_list_elm = @RECEIVED_STATUS,
            lr.pod_current_branch = @CurrentBranch
        FROM tbl_lr_head lr  
        INNER JOIN tbl_pod_forwarded_detail d  
            ON d.pod2lr_head = lr.row_id  
        WHERE d.detailid2pod_forwarded = @nRowId
          AND ISNULL(d.received,0) = 1;

        ---------------------------------------------------
        -- Unchecked LRs Reset 
        ---------------------------------------------------
        UPDATE lr
        SET 
            lr.pod_fwd_status2app_list_elm = NULL,
            lr.pod_current_branch = @FromBranch
        FROM tbl_lr_head lr
        INNER JOIN tbl_pod_forwarded_detail d 
            ON d.pod2lr_head = lr.row_id
        WHERE d.detailid2pod_forwarded = @nRowId
          AND ISNULL(d.received,0) = 0;
    END

END
GO