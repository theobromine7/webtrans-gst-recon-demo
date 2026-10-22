
IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = 'lgt_sp_SelectLRNoPodSub'
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_SelectLRNoPodSub;
END
GO
CREATE    PROCEDURE lgt_sp_SelectLRNoPodSub        
(        
   @nTopRows INT = 200, @sUserSearchText VARCHAR(30) = '%', @sUmbrellaSearchText VARCHAR(30) = NULL, @sExcludeRowIds VARCHAR(2000) = NULL      
       
)        
AS        
BEGIN TRY        
      
    SELECT  TOP (200)       
        lr.row_id AS Code,        
        lr.lr_id AS Text ,
		PFWD.fwd_date as ForwardedDate
		--lr.creation_dt as CreatedDate
		
    FROM tbl_lr_head lr 
	
	 LEFT JOIN TBL_POD_FORWARDED_DETAIL PD WITH (NOLOCK) ON lr.row_id = PD.pod2lr_head
	 LEFT JOIN TBL_POD_FORWARDED_HEAD PFWD WITH (NOLOCK) ON PFWD.row_id = PD.detailid2pod_forwarded
	  
    WHERE        
        -- User search      
        (lr.lr_id LIKE @sUserSearchText + '%' OR lr.lr_id IS NULL)      
      
        -- Only NOT-submitted LRs      
        AND lr.pod_sub_status2app_list_elm IS NULL      
      
        -- Exclude already selected rows      
        AND (      
            @sExcludeRowIds IS NULL        
            OR lr.row_id NOT IN (      
                SELECT TRY_CAST(value AS INT)        
                FROM STRING_SPLIT(@sExcludeRowIds, ',')      
            )      
        )      
    ORDER BY lr.lr_id      
  
   SELECT  TOP (200)   
        lr.row_id AS Code,    
        lr.lr_id AS Text    
    FROM tbl_lr_head lr    
    WHERE    
        -- User search  
        (lr.lr_id LIKE @sUserSearchText + '%' OR lr.lr_id IS NULL)  
  
        -- Only NOT-forwarded LRs  
        AND lr.pod_fwd_status2app_list_elm IS NULL  
  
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