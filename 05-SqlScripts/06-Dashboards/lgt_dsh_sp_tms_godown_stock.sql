/* 
   Date          : 26-02-2026
   SP Name       : lgt_dsh_sp_tms_godown_stock
   Description   : Godown stock TMS portlet data fetching SP
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_dsh_sp_tms_godown_stock' and type = 'P')
begin
   drop procedure lgt_dsh_sp_tms_godown_stock;
end

go

create procedure lgt_dsh_sp_tms_godown_stock(
	@nLoggedInBranchRowId int, 
	@nLoggedInUserRowId int,
	@sDateRange varchar(50)	
)   
as
begin 
	declare @aTmsGodownStock table (
		gc_status_row_id int primary key,
		gc_status_text varchar(200),
		status_position int,
		gc_count int not null
	);	
	
	insert into @aTmsGodownStock (gc_status_row_id, gc_status_text, status_position, gc_count) 
	select b.row_id, b.elm_ref as gc_status_text, b.pos, count(*) as gc_count
	from tbl_lr_head a, tbl_app_list_elm b
	where a.lr_ops_status2app_elm = b.row_id
	and   a.lr_current_br2site = @nLoggedInBranchRowId
	and   b.elm_ref not in ('DISPATCHED','DELIVERED','LR_STATUS_CLOSED')
	group by b.row_id, b.pos, b.elm_ref
	order by b.pos, b.elm_ref
	
	select * from @aTmsGodownStock;	
end;

go

/*
	exec lgt_dsh_sp_tms_godown_stock 	
		@nLoggedInBranchRowId = 268436338,  @nLoggedInUserRowId = 0, @sDateRange='';
*/	
