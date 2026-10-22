/* 
	Date			: 06-12-2023
	SP Name		: lgt_sp_populateGdmDetailPocoList
	Description	: Due to screen and data model view differ for tbl_gdm_Details, we need intermediate DB fetch and populate POCO 
	              before 'tbl_gdm_details' are saved by GDM ORM layer save code
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_populateGdmDetailPocoList' and type = 'P')
begin
   drop procedure lgt_sp_populateGdmDetailPocoList;
end

go

create procedure lgt_sp_populateGdmDetailPocoList(
	 @nGdmHeadRowId int,
	 @sDeletedGcRowIds varchar(max),
	 @sAddedGcRowIds  varchar(max)
)	
as
begin
	declare @aAddedGcRowIds table (  
		 gc_row_id int primary key  
	);
	declare @aDeletedGcRowIds table (  
		 gc_row_id int primary key  
	);

	insert into @aDeletedGcRowIds (gc_row_id)
	select val 
	from dbo.fn_String_To_Table(@sDeletedGcRowIds,',',1);

	insert into @aAddedGcRowIds (gc_row_id)
	select val 
	from dbo.fn_String_To_Table(@sAddedGcRowIds,',',1);

	select 
		row_id, lr_itm_qty, gdm_det2gdm_head, lr_dispatched2lr_head, 
		gdm_ref2lr_details, cast(3 as int) as DbAction
	from tbl_gdm_details
	where gdm_det2gdm_head = @nGdmHeadRowId
	and   lr_dispatched2lr_head in (select gc_row_id from @aDeletedGcRowIds)
	union all
	-- To be added GDM details which does not exists in DB
	select 
		cast(row_number() over(order by row_id asc) as int) as row_id,  
		item_qty as lr_itm_qty, @nGdmHeadRowId as gdm_det2gdm_head, 
		lr_details2lr_head as lr_dispatched2lr_head, 
		row_id as gdm_ref2lr_details, cast(0 as int) as DbAction
	from tbl_lr_details
	where lr_details2lr_head in (select gc_row_id from @aAddedGcRowIds);
end;

go

/*
exec lgt_sp_populateGdmDetailPocoList 
	@nGdmHeadRowId = 809470163, 
	@sDeletedGcRowIds = '816775309,816818583', 
	@sAddedGcRowIds = '1744831134,816822205';
go
*/
