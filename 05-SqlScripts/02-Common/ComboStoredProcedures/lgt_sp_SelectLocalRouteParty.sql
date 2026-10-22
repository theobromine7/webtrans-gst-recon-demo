if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectLocalRouteParty' and type = 'P')
begin
   drop procedure lgt_sp_SelectLocalRouteParty;
end

go
   -- lgt_sp_SelectLocalRouteParty 200,'%','%','',268436333
   
 create procedure  lgt_sp_SelectLocalRouteParty 
  @nTopRows int, 
 @sUserSearchText VARCHAR(30) ,  
 @sUmbrellaSearchText varchar(30),
 @sExcludeRowIds varchar(2000),
 @sLoginBranchRowId int = 0
as          
begin     
 select top (@nTopRows)   
    lcr.row_id as Code,  
    lcr.local_route_name as Text  
 from  tbl_local_route lcr    
 where     
   (@sUserSearchText = '%' OR lcr.local_route_name like @sUserSearchText)
   and lcr.branch2branch = @sLoginBranchRowId
 order by lcr.row_id desc;          
end; 