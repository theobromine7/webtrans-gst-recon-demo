/* 
   Date          : 26-02-2026
   SP Name       : lgt_dsh_sp_tms_operational_alerts
   Description   : shipment trend TMS portlet data fetching SP
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_dsh_sp_tms_operational_alerts' and type = 'P')
begin
   drop procedure lgt_dsh_sp_tms_operational_alerts;
end

go

create procedure lgt_dsh_sp_tms_operational_alerts(
	@nLoggedInBranchRowId int, 
	@nLoggedInUserRowId int,
	@sDateRange varchar(50)	
)   
as
begin 
	declare @aTmsOpsAlerts table (		
		alert_id varchar(80) primary key,
		title varchar(500) not null
	);
	
	insert into @aTmsOpsAlerts (alert_id, title) values ('vehicle_delay', 'Vehicle MG54675 delayed at Satara Hub');
	insert into @aTmsOpsAlerts (alert_id, title) values ('pod_updates', '5 shipments pending POD updates');
	insert into @aTmsOpsAlerts (alert_id, title) values ('fuel_cost', 'Fuel cost exceeeded daily limits');
	
	select * from @aTmsOpsAlerts;	
end;

go

/*
	exec lgt_dsh_sp_tms_operational_alerts 	
		@nLoggedInBranchRowId = 268436333,  @nLoggedInUserRowId = 0;
*/	
