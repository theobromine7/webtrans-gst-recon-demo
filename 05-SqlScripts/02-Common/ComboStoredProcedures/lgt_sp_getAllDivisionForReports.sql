if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getAllDivisionForReports') and type = 'P')
begin
   drop procedure lgt_sp_getAllDivisionForReports;
end
go  

  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getAllDivisionForReports' and type = 'P')
begin
   drop procedure lgt_sp_getAllDivisionForReports;
end

go
create procedure lgt_sp_getAllDivisionForReports(  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000)
)     
as  
begin   

 
  select row_id as Code,name as Text
from tbl_bus_dept 

 

end;  
  