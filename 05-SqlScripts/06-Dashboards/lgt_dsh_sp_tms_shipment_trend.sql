/* 
   Date          : 26-02-2026
   SP Name       : lgt_dsh_sp_tms_shipment_trend
   Description   : shipment trend TMS portlet data fetching SP.  Date Range has to be numeric in terms of #months and in range of 1 to 12
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_dsh_sp_tms_shipment_trend' and type = 'P')
begin
   drop procedure lgt_dsh_sp_tms_shipment_trend;
end

go

create procedure lgt_dsh_sp_tms_shipment_trend(
	@nLoggedInBranchRowId int, 
	@nLoggedInUserRowId int,
	@sDateRange varchar(50)		
)   
as
begin 
	declare @oStartDate datetime2 = null,  @oEndDate datetime2 = getdate(), @nNoOfMonths int = cast(@sDateRange as int);
	
	declare @aTmsShipmentTrend table (
		year_no int,
		month_no int,
		month_name varchar(50),
		gc_count int not null
	);	
	
	if (@nNoOfMonths < 13) begin
		set @oStartDate = dbo.rwf_fn_getStartDateByMonths(@sDateRange);
		
		insert into @aTmsShipmentTrend (year_no, month_no, month_name, gc_count)	
		select year(creation_dt) as year_no, month(creation_dt) as month_no, format(creation_dt,'MMMM') as month_name, 
				count(*) as gc_count
		from tbl_lr_head 
		where creation_dt between @oStartDate and @oEndDate
		and   lr_created_at2branch = @nLoggedInBranchRowId
		group by year(creation_dt), month(creation_dt), format(creation_dt,'MMMM')
		order by year(creation_dt), month(creation_dt)
	end;
	
	select * from @aTmsShipmentTrend;	
end;

go

/*
	exec lgt_dsh_sp_tms_shipment_trend 	
		@nLoggedInBranchRowId = 268436338,  @nLoggedInUserRowId = 0, @sDateRange = '8';
*/	
