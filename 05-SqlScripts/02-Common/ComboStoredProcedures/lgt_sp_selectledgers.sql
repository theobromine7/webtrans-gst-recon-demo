if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_selectledgers') and type = 'P')
	drop procedure lgt_sp_selectledgers;	
	
go	

create procedure [dbo].[lgt_sp_selectledgers] (
	--@nTopRows int,
	--@sUserSearchText varchar(30),
	--@sUmbrellaSearchText varchar(30),
	--@sExcludeRowIds varchar(2000),
	--@sVoucherType int
    @SearchText VARCHAR(100) = NULL,   -- incoming typed text
    @nLoginBranch INT = NULL,
    @nLoginUser INT = NULL
	,@sVoucherType bigint = NULL
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
	if(@sVoucherType <> -1)
	begin
	    SET @SearchText = LTRIM(RTRIM(ISNULL(@SearchText, '')));

	select TOP 501
	lg.row_id as Code,
	lg.sub_name as Text,
	lg.groupname as GroupName
	,lg.billwisebalance as BillWiseBalance
	from TBL_LEDGERS lg
where
(
           @SearchText = '' 
           OR lg.sub_name LIKE '%' + @SearchText + '%'
          
      )
	  end
	else
	begin
	select
	'' as Code,
	'' as Text,
	'' as GroupName
	end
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

/*
exec lgt_sp_SelectCommonOtherVendor @nTopRows = 400, @sUserSearchText = '%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/