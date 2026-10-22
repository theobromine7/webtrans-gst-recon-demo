
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getLocalRouteList') and type = 'P')
begin
 drop procedure lgt_sp_getLocalRouteList;
end
go

--   lgt_sp_getLocalRouteList  '%%'  
    
  create PROCEDURE lgt_sp_getLocalRouteList (  
    @sUmbrellaSearchText varchar(100)  
  )  
  AS  
  BEGIN  
    SELECT TOP 1000   
    
   lr.row_id,
   isnull(lr.local_route_name,'') as [Local Route Name],
   isnull(br.branch_name,'') as [Branch Name] 
      
    FROM TBL_LOCAL_ROUTE lr	
    LEFT JOIN tbl_branch br ON br.row_id = lr.branch2branch 

    
   WHERE   
    lr.local_route_name LIKE '%' + @sUmbrellaSearchText + '%'  
      
    ORDER BY lr.row_id DESC;  
  END;    

