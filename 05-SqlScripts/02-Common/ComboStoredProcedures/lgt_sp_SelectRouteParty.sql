if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectRouteParty' and type = 'P')
begin
   drop procedure lgt_sp_SelectRouteParty;
end

go
   -- lgt_sp_SelectRouteParty 200,'%','%',''
   
 create procedure  lgt_sp_SelectRouteParty 
 @nTopRows int, 
 @sUserSearchText VARCHAR(30) ,  
 @sUmbrellaSearchText varchar(30),
 @sExcludeRowIds varchar(2000)
as          
begin     
 select top (@nTopRows)   
    bcst.row_id as Code,  
    bcst.cust_name as Text  
 from  TBL_BUS_CUST bcst    
 where     
   (@sUserSearchText = '%' OR bcst.cust_name like @sUserSearchText)
 order by bcst.row_id desc;          
end; 