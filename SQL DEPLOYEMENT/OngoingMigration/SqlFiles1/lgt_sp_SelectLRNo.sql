  
 IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_SelectLRNo' AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectLRNo;
END
GO  
  
 CREATE  PROCEDURE [dbo].[lgt_sp_SelectLRNo]    
(    
   @nTopRows INT = 200, @sUserSearchText VARCHAR(30) = '%', @sUmbrellaSearchText VARCHAR(30) = NULL, @sExcludeRowIds VARCHAR(2000) = NULL  
   
)    
AS    
BEGIN TRY    
  
    SELECT  TOP (200)   
        lr.row_id AS Code,    
        lr.lr_id AS Text    
    FROM tbl_lr_head lr  
	
    WHERE    
        -- User search  
        (lr.lr_id LIKE @sUserSearchText + '%' OR lr.lr_id IS NULL)  
  
        -- Only NOT-forwarded LRs  
        AND lr.pod_fwd_status2app_list_elm IS NULL  
		-- AND lr.is_pod_upload = 1
        -- Exclude already selected rows  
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