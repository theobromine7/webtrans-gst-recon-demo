

  
 IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_SelectLRNoForPODEntry' AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectLRNoForPODEntry;
END
GO  
  
 CREATE  PROCEDURE [dbo].[lgt_sp_SelectLRNoForPODEntry]    
(    
   @nTopRows INT = 200, @sUserSearchText VARCHAR(30) = '%', @sUmbrellaSearchText VARCHAR(30) = NULL, @sExcludeRowIds VARCHAR(2000) = NULL  
   
)    
AS    
BEGIN TRY    
  
    DECLARE @DispatchedSTATUS INT;  
      --------------------------------------------
    -- Get dispatched status
    --------------------------------------------
    SELECT @DispatchedSTATUS =  elm.row_id  
    FROM TBL_APP_LIST_ELM elm  
    INNER JOIN TBL_APP_LIST lst  
       ON lst.row_id = elm.list_elm2app_list 
    WHERE lst.list_ref = 'LR_OPS_STATUS'  
      AND elm.name = 'Dispatched';  

    SELECT  TOP (200)   
        lr.row_id AS Code,    
        lr.lr_id AS Text ,
		lr.creation_dt as CreationDate
    FROM tbl_lr_head lr    
    WHERE    
        -- User search  
        (lr.lr_id LIKE @sUserSearchText + '%' OR lr.lr_id IS NULL)  
  
        -- Only NOT-forwarded LRs  
        -- AND lr.pod_fwd_status2app_list_elm IS NULL  
		-- AND lr.is_pod_upload = 1

		 -- AND lr.lr_ops_status2app_elm = @DispatchedSTATUS
        -- Exclude already selected rows  
		 AND lr.is_pod_created = 0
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