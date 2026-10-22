
declare @row_id int, @nAppList int, @sElmRef varchar(50), @sElmName varchar(50), @sAppList varchar(50);

set @sElmRef = 'DELIVERY_DONE'
set @sElmName = 'DELIVERY DONE'
if not exists(select * from TBL_APP_LIST_ELM where elm_ref =@sElmRef)
begin
	insert into TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate)
	values ( @row_id,	@sElmName 0,  0,  elm_ref,		0 ,	1 ,	@nAppList, getdate())
	
end