    
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraph_Local_Route') and type = 'P')
  begin
   drop procedure lgt_sp_getEntityGraph_Local_Route;
  end
  go
  
  --    lgt_sp_getEntityGraph_Local_Route 1  
    
  CREATE PROCEDURE lgt_sp_getEntityGraph_Local_Route  
  (  
      @nEntityRowId INT   
  )  
  AS  
  BEGIN  
      SELECT TOP 1  
          lr.row_id,  
		  lr.local_route_name,
		  lr.branch2branch AS Branch_Code,
		 ( select br.branch_name from TBL_BRANCH br WITH (NOLOCK) WHERE br.row_id = lr.branch2branch ) AS Branch_Text		
  
      FROM  
          TBL_LOCAL_ROUTE lr WITH (NOLOCK)   
      WHERE  
          lr.row_id = @nEntityRowId;  
  END










