/* 
   Date          : 29-05-2024
   Description   : Update new field in 'load_type2app_list_elm' to default value
*/
declare @nUpdatedRows int = 0, @nGdmLoadTypeRowId int = (
	select
		b.row_id
	from tbl_app_list a, tbl_app_list_elm b
	where b.list_elm2app_list = a.row_id
	and   a.list_ref = 'GDM_TYPE'
	and   b.elm_ref = 'REGULAR_GDM'
)

select @nUpdatedRows = count (*) from tbl_gdm_head;
select @nGdmLoadTypeRowId as GdmLoadTypeDefaultRowId, @nUpdatedRows as TotalRecordsMustbeUpdated;

begin transaction;

update tbl_gdm_head
set load_type2app_list_elm = @nGdmLoadTypeRowId;

select @@rowcount as TotalRecordsActuallyUpdated;

commit;	

