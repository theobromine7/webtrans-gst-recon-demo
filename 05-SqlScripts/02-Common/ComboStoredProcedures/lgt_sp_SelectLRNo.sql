 --select * from TBL_POD_FORWARDED_HEAD where podfwd_no ='PODFWD0052600011'
	-- select row_id,lr_id,is_pod_created,pod_fwd_status2app_list_elm,pod_sub_status2app_list_elm,
	-- pod_current_branch from TBL_LR_HEAD where lr_id ='25F2400204'
	-- 	select * from TBL_APP_LIST_ELM  where row_id =999539167

	--lgt_sp_SelectLRNo '','','','',-1

 IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_SelectLRNo' AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectLRNo;
END
GO  
  
 CREATE  PROCEDURE [dbo].[lgt_sp_SelectLRNo]    
(    
   @nTopRows INT = 200, 
   @sUserSearchText VARCHAR(30) = '%',
   @sUmbrellaSearchText VARCHAR(30) = NULL, 
   @sExcludeRowIds VARCHAR(2000) = NULL  ,
   @sLoginBranchRowId INT
  -- @sCurrentPodId VARCHAR(200) = NULL
   
)    
AS    
BEGIN TRY  

	

    SELECT  TOP (200)   
        lr.row_id AS Code,    
        lr.lr_id AS Text,
		-- Latest POD (delivery sheet) date of the LR. An OUTER APPLY keeps exactly one
		-- row per LR (an LR can have more than one delivery sheet) and returns the same
		-- date that lgt_sp_getPodFwdEntityGraph shows on the POD forwarding screen.
		podinfo.PodCreationDate as PODcreationDate,
		lr.creation_dt as LrDate,
		lr.lr_billingparty2bc_cust as BillingParty_Code,
		bilprty.cust_name as BillingParty_Text,
		lr.lr_cor2bc_cust as Consignor_Code,
		cor.cust_name as Consignor_Text,
		lr.lr_con2bc_cust as Consignee_Code,
		con.cust_name as Consignee_Text

    FROM tbl_lr_head lr  
	OUTER APPLY (
		SELECT MAX(DH.ds_date) AS PodCreationDate
		FROM TBL_POD_DETAILS PODdet
		INNER JOIN TBL_DS_HEAD DH ON DH.row_id = PODdet.pod_details2ds_head
		WHERE PODdet.pod_lr2lr_head = lr.row_id
	) podinfo
	LEFT join   TBL_BUS_CUST bilprty
            ON bilprty.row_id = lr.lr_billingparty2bc_cust
	LEFT join   TBL_BUS_CUST cor
            ON cor.row_id = lr.lr_cor2bc_cust
	LEFT join   TBL_BUS_CUST con
            ON con.row_id = lr.lr_con2bc_cust

	
    WHERE    
       
 
    lr.is_pod_created = 1

    -- Not yet submitted
    AND lr.pod_sub_status2app_list_elm IS NULL
	AND lr.pod_fwd_status2app_list_elm IS NULL

	-- Belongs to current login branch 
       -- AND lr.pod_current_branch = @sLoginBranchRowId
	     -- Branch filter
        AND (
            @sLoginBranchRowId = -1
            OR lr.pod_current_branch = @sLoginBranchRowId
        )

	-- IMPORTANT: Exclude already used LRs
--       AND NOT EXISTS (
--    SELECT 1 
--    FROM TBL_POD_FORWARDED_DETAIL d
--    INNER JOIN TBL_POD_FORWARDED_HEAD h 
--        ON d.detailid2pod_forwarded = h.row_id
--    WHERE d.pod2lr_head = lr.row_id
--    AND (@sCurrentPodId IS NULL OR h.row_id <> @sCurrentPodId)
--)

    -- Search
    AND (lr.lr_id LIKE @sUserSearchText + '%' OR lr.lr_id IS NULL)

    -- Exclude rows
    AND (
        @sExcludeRowIds IS NULL
        OR lr.row_id NOT IN (
            SELECT TRY_CAST(value AS INT)
            FROM STRING_SPLIT(@sExcludeRowIds, ',')
        )
    ) 
    ORDER BY lr.lr_id  

END TRY    
BEGIN CATCH    
    DECLARE    
        @ErrMsg NVARCHAR(1000),    
        @ErrSeverity SMALLINT,    
        @ErrState SMALLINT;    
  
    SELECT    
        @ErrMsg = ERROR_MESSAGE(),    
        @ErrSeverity = ERROR_SEVERITY(),    
        @ErrState = ERROR_STATE();    
  
    RAISERROR (@ErrMsg, @ErrSeverity, @ErrState) WITH NOWAIT;    
END CATCH;  

GO