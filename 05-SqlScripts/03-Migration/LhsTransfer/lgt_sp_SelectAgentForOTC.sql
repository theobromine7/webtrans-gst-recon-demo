if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectAgentForOTC') and type = 'P')
begin
 drop procedure lgt_sp_SelectAgentForOTC;
end
go
create procedure lgt_sp_SelectAgentForOTC
   @nTopRows INT = 200,    
    @sUserSearchText VARCHAR(30) = '',    
    @sUmbrellaSearchText VARCHAR(30) = '',    
    @sExcludeRowIds VARCHAR(2000) = '' 
as
begin
set NOCOUNT ON

select 

row_id as Code,
cust_name as Text


from tbl_bus_cust where bc_type2app_elm=268435518;
end;









