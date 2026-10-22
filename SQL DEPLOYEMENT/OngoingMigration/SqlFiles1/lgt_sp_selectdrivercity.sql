IF EXISTS (SELECT 1 From sys.objects Where LOWER(name) = 'lgt_sp_selectdrivercity' AND type = 'P')
BEGIN
    DROP Procedure lgt_sp_selectdrivercity;
End
GO
CREATE procedure lgt_sp_selectdrivercity  
(  
 @nTopRows int,                      
 @sUserSearchText varchar(30),                      
 @sUmbrellaSearchText varchar(30) ,    
 @sExcludeRowIds varchar(2000)  
)  
as  
begin  
  
select   
city.row_id as Code  
,  
city.city_name as Text  
from TBL_CITY city  
end  
