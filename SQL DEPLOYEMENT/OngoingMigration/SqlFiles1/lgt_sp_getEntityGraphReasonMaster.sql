    
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphReasonMaster') and type = 'P')
  begin
   drop procedure lgt_sp_getEntityGraphReasonMaster;
  end
  go
  
  --    lgt_sp_getEntityGraphReasonMaster 2  
    
  CREATE PROCEDURE lgt_sp_getEntityGraphReasonMaster  
  (  
      @nEntityRowId INT   
  )  
  AS  
  BEGIN  
      SELECT
          head.row_id,   
		  head.title,
          head.[description],  	  
          head.[status] 	  
		
      FROM  
          tbl_reason_head head WITH (NOLOCK)   
      WHERE  
          head.row_id = @nEntityRowId; 
		  

		  Select   
		  det.row_id,
		  det.reason,		
		  det.reason2reason_head,
		  det.[status]	  
  
		  FROM		  
		  tbl_reason_detail  det  WITH (NOLOCK)

		  where reason2reason_head = @nEntityRowId

  END



















