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
ca.isvehicle,
ca.createdate,
ca.updatedate,
ca.createdBy AS CreatedBy_Code,
ISNULL(creBy.login_id, '') AS CreatedBy_Text,

ca.updatedBy AS UpdatedBy_Code,
ISNULL(updBy.login_id, '') AS UpdatedBy_Text

from TBL_CATEGORY_MASTER ca

 
     left join tbl_user creBy with (nolock) on creBy.row_id=ca.createdBy 
    left join tbl_user updBy with (nolock) on updBy.row_id=ca.updatedBy 
      
where  ca.row_id = @nEntityRowId;

end;
Go