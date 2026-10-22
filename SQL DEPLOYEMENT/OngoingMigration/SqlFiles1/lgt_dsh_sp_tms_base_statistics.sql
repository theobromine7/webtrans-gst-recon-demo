/* 
   Date          : 06-04-2026
   SP Name       : lgt_dsh_sp_tms_base_statistics
   Description   : This SP will TMS base statistics as count of custom status of GCs over selected period for logged in branch
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_dsh_sp_tms_base_statistics' and type = 'P')
begin
   drop procedure lgt_dsh_sp_tms_base_statistics;
end

go

create procedure lgt_dsh_sp_tms_base_statistics(
	@nLoggedInBranchRowId int, 
	@nLoggedInUserRowId int,
	@sDateRange varchar(50)
)   
as
begin 
	declare @oFromDate datetime2 = dbo.rwf_fn_getStartDateByMonths(cast(@sDateRange as int)), @oToDate datetime2 = getdate();
	
	declare @aTmsBaseStatistics table (
		id varchar(80) primary key,
		title varchar(500) not null,
		value int default 0	
	);	

	declare @aGcData table (
		gc_row_id int primary key,
		id varchar(80), 	
		creation_dt datetime2,
		from_branch_row_id int,
		to_branch_row_id int,					
		current_branch_row_id int,
		delivery_type varchar(300),
		custom_status varchar(500)
	);

	declare @aDeliveryFlowData as table (
		gc_row_id int primary key, 
		gdm_row_id int, gdm_date datetime2,  
		lhs_row_id int, lhs_date datetime2,  
		lar_row_id int, lar_date datetime2,
		drs_row_id int, drs_date datetime2,
		drs_settle_row_id int, drs_settle_date datetime2, drs_settle_status varchar(50),
		pod_row_id int, pod_date datetime2
	); 	
	
	/* stage 01 get all GCs created by logged in branch */
	insert into @aGcData (gc_row_id, creation_dt, from_branch_row_id, to_branch_row_id, current_branch_row_id, delivery_type, custom_status)
	select lr_head.row_id, lr_head.creation_dt, lr_head.lr_frm2branch, lr_head.lr_to2branch, lr_head.lr_current_br2site,	app_del_type.elm_ref, ''	
	from tbl_lr_head lr_head, tbl_app_list_elm app_del_type
	where lr_head.lr_created_at2branch = @nLoggedInBranchRowId
	and   lr_head.lr_del_typ2app_elm = app_del_type.row_id
	and   lr_head.creation_dt between @oFromDate and @oToDate;	
	
	/* stage 02 get all selected GCs custom status */
	insert into @aDeliveryFlowData (gc_row_id) select gc_row_id from @aGcData;
	
	update @aDeliveryFlowData
		set gdm_row_id = coreqry.gdm_row_id, gdm_date = coreqry.gdm_date
	from @aDeliveryFlowData gc_data 
	inner join (
		select gc_data.gc_row_id, gdm_dtl.gdm_det2gdm_head as gdm_row_id, gdm_head.entry_date as gdm_date,
			row_number() over(partition by gdm_dtl.lr_dispatched2lr_head 
					order by gdm_dtl.row_id desc) as rownum   
		from  @aGcData gc_data
			inner join tbl_gdm_details gdm_dtl on gc_data.gc_row_id = gdm_dtl.lr_dispatched2lr_head 
			inner join tbl_gdm_head gdm_head on gdm_head.row_id = gdm_dtl.gdm_det2gdm_head
		) coreqry on gc_data.gc_row_id = coreqry.gc_row_id
		where coreqry.rownum=1;
		
	update @aDeliveryFlowData
	set lhs_row_id = lhs_det.lhs_det2lhs_head, lhs_date = lhs_head.create_dt
	from @aDeliveryFlowData gc_row_ids
		inner join tbl_lhs_det lhs_det on gc_row_ids.gdm_row_id = lhs_det.lhs_gdm2gdm_head
		inner join tbl_lhs_head lhs_head on lhs_det.lhs_det2lhs_head = lhs_head.row_id;
	
	update @aDeliveryFlowData
		set lar_row_id = lar_head.row_id, lar_date = lar_head.create_dt
	from  @aDeliveryFlowData gc_row_ids
		inner join tbl_lar_head lar_head on gc_row_ids.gdm_row_id = lar_head.lar_gdm2gdm;

	update @aDeliveryFlowData
		set pod_row_id = grpqry.pod_row_id, pod_date = grpqry.pod_date
	from @aDeliveryFlowData gc_row_ids
	inner join (
		select coreqry.gc_row_id, isnull(coreqry.pod_row_id,0) as pod_row_id,  coreqry.pod_date
		from (
		select gc_data.gc_row_id, pod_dtl.row_id as pod_row_id, pod_dtl.del_date as pod_date,
			row_number() over(partition by pod_dtl.pod_lr2lr_head 
			       order by pod_dtl.del_date desc) as rownum   
		from @aDeliveryFlowData gc_data
			left outer join tbl_pod_details pod_dtl on gc_data.gc_row_id = pod_dtl.pod_lr2lr_head 
		) coreqry
		where coreqry.rownum=1
	) grpqry on	gc_row_ids.gc_row_id = grpqry.gc_row_id;

	update @aDeliveryFlowData
	set drs_row_id = coreqry.drs_row_id, drs_date = coreqry.drs_date 
	from @aDeliveryFlowData gc_row_ids
	left outer join (
			select td.ts_det2lr_head, td.ts_det2ts_head as drs_row_id, td.linked_dt as drs_date,
								row_number() over(partition by td.ts_det2lr_head order by td.linked_dt desc) as rownum
			from tbl_temposheet_det td
		) coreqry on gc_row_ids.gc_row_id = coreqry.ts_det2lr_head
		where coreqry.rownum=1;	

	update @aDeliveryFlowData
	set 
		drs_settle_row_id = coreqry.drs_settle_row_id,  drs_settle_date = coreqry.drs_settle_date, drs_settle_status = coreqry.name
	from @aDeliveryFlowData gc_row_ids
		inner join (
			select ts_settle_dtl.ts_set_det2lr_head as gc_row_id, ts_settle_dtl.ts_set_det2ts_set as drs_settle_row_id, ts_settle_dtl.linked_dt as drs_settle_date, 
								app_list_elm.name, row_number() over(partition by ts_settle_dtl.ts_set_det2lr_head order by ts_settle_dtl.linked_dt desc) as rownum 								
         from @aDeliveryFlowData gc_data, tbl_ts_settlement_det ts_settle_dtl, tbl_app_list_elm app_list_elm			
			where gc_data.gc_row_id = ts_settle_dtl.ts_set_det2lr_head
			and   ts_settle_dtl.ts_set_det_status2app_elm = app_list_elm.row_id
			and   ts_settle_dtl.ts_set_det2ts_head = gc_data.drs_row_id
		) coreqry on coreqry.gc_row_id = gc_row_ids.gc_row_id
	where coreqry.rownum = 1;	
	
	update @aGcData 
	set 
		custom_status = case 		
			when delivery_type = 'GODOWN' and isnull(flow_data.pod_row_id, 0) = 0 then 'Godown Delivery Stock' 
			when isnull(flow_data.pod_row_id, 0) <> 0 then 'Delivered'
			when isnull(flow_data.drs_row_id, 0) <> 0 and ISNULL(flow_data.drs_settle_row_id, 0)= 0  then 'Out for Delivery'
			when isnull(flow_data.drs_settle_status,'') ='' and ISNULL(flow_data.drs_row_id, 0) <> 0  then 'Out for Delivery'
			--when isnull(flow_data.drs_settle_status,'') <> '' then flow_data.drs_settle_status + ' @ '  
			when isnull(flow_data.drs_settle_status,'') = '' and isnull(flow_data.gdm_row_id, 0) <> 0 
				and isnull(flow_data.lar_row_id, 0) <> 0 and gc_data.current_branch_row_id <> gc_data.to_branch_row_id then 'Stock for Transshipment' 
			when isnull(flow_data.drs_settle_status,'') = '' and isnull(flow_data.gdm_row_id, 0) <> 0  
				and isnull(flow_data.lar_row_id, 0)<> 0 and gc_data.current_branch_row_id = gc_data.to_branch_row_id then 'Stock for DRS'
			when isnull(flow_data.gdm_row_id, 0) <> 0 and isnull(flow_data.drs_settle_status,'') = '' and isnull(flow_data.lhs_row_id, 0) <> 0 then 'In Transit'
			when isnull(flow_data.gdm_row_id, 0) <> 0 and isnull(flow_data.drs_settle_status,'') = '' and isnull(flow_data.lhs_row_id, 0) = 0 
				and isnull(flow_data.lhs_row_id, 0) = 0 then 'Manifest done but pending for LHS' 
			when isnull(flow_data.drs_settle_status,'') = '' and gc_data.from_branch_row_id = gc_data.to_branch_row_id then 'Booked stock for DRS' 				
			else 'Booking for Transshipment' 
		end
	from @aGcData gc_data
		inner join @aDeliveryFlowData flow_data on gc_data.gc_row_id = flow_data.gc_row_id;	

	update @aGcData set id = replace(lower(custom_status), ' ','_')
	from @aGcData gc_data;
	
	insert into @aTmsBaseStatistics (id, title, value)
	select id, custom_status, count(*) as value
	from @aGcData
	group by id, custom_status;
	
	select * from @aTmsBaseStatistics;
	
	print concat(cast(getdate() as varchar), ' Debug 02 delivery flow data build completed');	
final_exit:
	
end;

go

/*
	exec lgt_dsh_sp_tms_base_statistics 	
		@nLoggedInBranchRowId = 268436349,  @nLoggedInUserRowId = 0, @sDateRange = '6';
*/	
