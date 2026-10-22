IF EXISTS (SELECT 1 From sys.objects Where LOWER(name) = 'lgt_sp_selectdriverstate' AND type = 'P')
BEGIN
    DROP Procedure lgt_sp_selectdriverstate;
End
GO
create procedure lgt_sp_selectdriverstate  
(  
 @nTopRows int,                      
 @sUserSearchText varchar(30),                      
 @sUmbrellaSearchText varchar(30) ,    
 @sExcludeRowIds varchar(2000)  
)  
as  
begin  
  
select   
state.row_id as Code  
,  
state.state_name as Text  
from TBL_STATE state  
end  
  
