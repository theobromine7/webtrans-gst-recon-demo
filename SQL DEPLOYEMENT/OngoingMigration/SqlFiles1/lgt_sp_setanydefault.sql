Alter procedure lgt_sp_setanydefault
@elmref varchar(50)
as
begin
select top 1
row_id AS Code,
name as Text
from TBL_APP_LIST_ELM where elm_ref=@elmref
end