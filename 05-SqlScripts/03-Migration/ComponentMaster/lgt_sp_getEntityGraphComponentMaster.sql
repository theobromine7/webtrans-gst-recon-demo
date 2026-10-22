    
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphComponentMaster') and type = 'P')
  begin
   drop procedure lgt_sp_getEntityGraphComponentMaster;
  end
  go
  
  --    lgt_sp_getEntityGraphComponentMaster 79  
    
  CREATE PROCEDURE lgt_sp_getEntityGraphComponentMaster  
  (  
      @nEntityRowId INT   
  )  
  AS  
  BEGIN  
      SELECT TOP 1  
          cm.row_id,   
		  cm.name,
          cm.description,  		 
		  cm.NavManuHead AS NavManuHead_Code,
		 ( select c.name from TBL_COMPONENT_MASTER c WITH (NOLOCK) WHERE c.row_id = cm.NavManuHead ) AS NavManuHead_Text,
		  cm.IsActive,
		  cm.position
  
      FROM  
          TBL_COMPONENT_MASTER cm WITH (NOLOCK)   
      WHERE  
          cm.row_id = @nEntityRowId;  
  END










