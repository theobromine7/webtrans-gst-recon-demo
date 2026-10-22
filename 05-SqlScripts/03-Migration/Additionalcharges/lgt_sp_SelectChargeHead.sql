if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectChargeHead') and type = 'P')
	drop procedure lgt_sp_SelectChargeHead;	
	
go

create procedure lgt_sp_SelectChargeHead(
    @nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
	select top (@nTopRows)
		ch.row_id as Code,
		ch.title as Text
	from 
		TBL_CHRG_HEAD ch

	WHERE ch.row_id IN (
    SELECT b.chrg_tmpl_det2chrg_head
    FROM tbl_chrg_tmpl_def a INNER JOIN tbl_chrg_tmpl_det b ON b.chrg_tmpl_det2chrg_tmpl_def = a.row_id
    WHERE a.tml_id = 'OTHERPURCHASE'
)
		order by
		ch.title;
		goto Normal_Exit;

Custom_Error_Exit:
	raiserror (@sCustomErrMsg, 0, 0) with nowait;

Normal_Exit:
end try    
begin catch  
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;

go