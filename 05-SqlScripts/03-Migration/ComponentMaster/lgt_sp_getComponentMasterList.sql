
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getComponentMasterList') and type = 'P')
begin
 drop procedure lgt_sp_getComponentMasterList;
end
go

--   lgt_sp_getComponentMasterList  '%%'  
    
  create PROCEDURE lgt_sp_getComponentMasterList (  
    @sUmbrellaSearchText varchar(100)  
  )  
  AS  
  BEGIN  
    SELECT TOP 1000   
    
   cm.row_id,
   ISNULL(cm.name, '' )  as Name,
   ISNULL(cm.description, '') as Description,
   ISNULL(parentcm.name, '') AS NavMenuHeadName,
   ISNULL(cm.position, 0) AS Position
 
      
    FROM TBL_COMPONENT_MASTER cm	

	LEFT JOIN TBL_COMPONENT_MASTER parentcm
    ON parentcm.row_id = cm.NavManuHead

  
    
   WHERE   
    cm.name LIKE '%' + @sUmbrellaSearchText + '%'  
      
    ORDER BY cm.row_id DESC;  
  END;    


