-- lgt_sp_get_catagoryEntityGraph 805308382
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_get_catagoryEntityGraph' and type = 'P')
begin
   drop procedure lgt_sp_get_catagoryEntityGraph;
end

go
create procedure lgt_sp_get_catagoryEntityGraph 
   @nEntityRowId INT 
   as  
BEGIN
select 
ca.row_id,
ca.category_name,
ca.category2ledger as ledger_Code,
 (select sub_name from TBL_LEDGERS with(nolock) where row_id = ca.category2ledger) as ledger_Text,
ca.description,
ca.category2busproc_app_list_elm,
ca.isbranch,
ca.isbranch,
ca.isperson,
ca.isvehicle


from TBL_CATEGORY_MASTER ca
where  ca.row_id = @nEntityRowId;

end;
Go