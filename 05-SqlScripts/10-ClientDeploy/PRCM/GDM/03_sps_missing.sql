/* [PRCM-GDM — 2026-11-27] 03 - GDM module SPs that PRCM lacked (16), snapshotted from
   05-SqlScripts/03-Migration/Gdm/ as deployed to WEBTRANS_PRCMUAT. These are for the GDM list,
   entry dropdowns, dashboard counts and e-way consolidation; the ~11 GDM SPs PRCM already had
   were NOT touched. Needs 01_columns_save_path.sql + 02_columns_additional.sql first.
   Two USP_* files were missing a GO before CREATE PROC (Msg 111) in the source; fixed here.
   Do NOT run lgt_gdm_data_model_changes.sql's filtered index unique_gdm_details_gc (ORM err 1934).
   sqlcmd -I. */


/* ===== GetRevert_GDMDetails_Failuer_Consoledate ===== */
GO
     if exists(select 1 from sys.objects where lower(name) = 'GetRevert_GDMDetails_Failuer_Consoledate' and type = 'P')
begin
   drop procedure GetRevert_GDMDetails_Failuer_Consoledate;
end

go      
  --  select * from tbl_gdm_head where gdm_id='2316700451'    
CREATE procedure GetRevert_GDMDetails_Failuer_Consoledate         
-- GetRevert_GDMDetails_Failuer_Consoledate '809294067','Insert',''      
@gdm_id varchar(max)  ,    
@mode varchar(max)=null ,    
@lr_row_id  varchar(max)=null      
as          
begin          
  if @mode='Insert'     
  begin    
  delete from TBL_DOC_TOAVOID_DBgdm where foc_obj_id=42 and foc_row_id=@gdm_id          
          
update TBL_LR_HEAD set lr_ops_status2app_elm=(select top(1) row_id from TBL_APP_LIST_ELM where elm_ref='BOOKING')          
where row_id in (select lr_dispatched2lr_head from TBL_GDM_DETAILS where gdm_det2gdm_head=@gdm_id)          
and lr_frm2branch=lr_current_br2site           
          
update TBL_LR_HEAD set lr_ops_status2app_elm=(select top(1) row_id from TBL_APP_LIST_ELM where elm_ref='CROSSING')          
where row_id in (select lr_dispatched2lr_head from TBL_GDM_DETAILS where gdm_det2gdm_head=@gdm_id)          
and lr_frm2branch<>lr_current_br2site and lr_current_br2site<>lr_to2branch          
          
delete from TBL_GDM_DETAILS where gdm_det2gdm_head=@gdm_id          
          
delete from TBL_GDM_HEAD where row_id=@gdm_id          
  end      
      
    
          
end    
    
--select * from tbl_nms where tbl_id =42    
    
--select * from TBL_GDM_HEAD where row_id=809294089
GO


/* ===== lgt_sp_getControllingReportingBranches ===== */
GO
/* 
   Date         : 8-7-2024
   SP Name      : lgt_sp_getControllingReportingBranches
   Description  : Get controlling branches (to branches from GDM page) and child branches
   Calling 		 : Gets called from GDM combo to get to controlling branches and after got to branch it's associated 
                  child branches
	Usage notes  : @sContext = 'RWF' called from combo framework. = 'GDM' called by GDM UI code
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getcontrollingreportingbranches' and type = 'P')
begin
   drop procedure lgt_sp_getControllingReportingBranches;
end

go

create procedure lgt_sp_getControllingReportingBranches(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sContext varchar(3),
	@sLoginBranchRowId varchar(15),
	@sControllingBranchRowId varchar(15)	
)   
as
begin
	declare @nBranchActiveRowId  int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'),
			@nControllingBranchTypeRowId int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','CONTROLLING_BRANCH'); 
   declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int), @nControllingBranchRowId int = cast(@sControllingBranchRowId as int);
   
   -- Called combo framework from GDM page controlling to Branch Combo control
   if (upper(@sContext) = 'RWF') begin
		select 
			a.row_id as Code, a.branch_name as Text, a.branch_id as BranchId, b.name as BranchType
		from tbl_branch a, tbl_app_list_elm b  
		where a.branch_type2app_elm = b.row_id
		and   a.branch_status2app_elm = @nBranchActiveRowId
		and   a.row_id <> @nLoginBranchRowId
		and   b.row_id = @nControllingBranchTypeRowId
		order by a.branch_name;   
   -- Called from GDM page ASAP combo select controlling branch this SP gets called to get child branches
   end else begin
		select 
			a.row_id as Code, a.branch_name as Text, a.branch_id as BranchId, b.name as BranchType
		from tbl_branch a, tbl_app_list_elm b  
		where a.branch_type2app_elm = b.row_id
		and   a.branch_status2app_elm = @nBranchActiveRowId
		and   a.row_id <> @nLoginBranchRowId
		and   a.rep_branch2branch = @nControllingBranchRowId
		order by a.branch_name;
   end;             
end;

go

/*
   exec lgt_sp_getControllingReportingBranches   
		@nTopRows = 10000,
		@sUserSearchText = '%',
		@sUmbrellaSearchText = '%',
		@sExcludeRowIds = '',
		@sContext = 'GDM',
		@sLoginBranchRowId = '268436333',
		@sControllingBranchRowId = '268436224'   
*/
GO


/* ===== lgt_sp_getLhsNoToLinkGdm ===== */
GO
/* 
	Date			: 28-11-2023, 12-01-2024, 25-07-2024
	SP Name		: lgt_sp_getLhsNoToLinkGdm
	Description	: Get LHS No to link GDM to LHS from GDM new save process/flow
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getLhsNoToLinkGdm' and type = 'P')
begin
   drop procedure lgt_sp_getLhsNoToLinkGdm;
end

go
--select * from TBL_BRANCH where branch_name like '%jai%'
--select * from TBL_BRANCH where branch_name like '%hub bhi%'

 --lgt_sp_getLhsNoToLinkGdm  @nVehicleNoRowId=268438306 ,@nLoginBranchRowId=268436372,@GdmBranchRowId=268436372
create procedure lgt_sp_getLhsNoToLinkGdm(
	@nVehicleNoRowId int,
	@nLoginBranchRowId int	
	,@GdmBranchRowId int=0
)	
as
begin
declare @Isroute int;
   select @Isroute= def_value  from tbl_APP_CONFIG_VAR where var_name ='IsRouteComp'
		select 
			cast(a.row_id as varchar) as Code, a.lhs_no as Text 
		from tbl_lhs_head a, tbl_vehicle_master b, tbl_app_list_elm c  ,TBL_LHS_ROUTE_SEQ d
		where b.row_id2lhs_Head = a.row_id
		and   a.lhs_status2app_elm = c.row_id		
		and   b.vehicle2branch = @nLoginBranchRowId
		and   a.lhs_curr_br2branch = @nLoginBranchRowId  -- take care of org and curr both branches
		and   b.row_id = @nVehicleNoRowId
		and   c.elm_ref in ('INITIATED','LHS_DISPATCHED','PARKED')
		and d.lhs_route2lhs_head =a.row_id
		and (@Isroute != 1 or d.lhs_via_br_2branches = @GdmBranchRowId)

	
		--select lhs_curr_br2branch,lhs_curr_br2branch,lhs_status2app_elm, veh_no2vehicle_master,* from TBL_LHS_HEAD where lhs_no='2500200226'
		--select vehicle2branch,row_id2lhs_Head,* from tbl_vehicle_master where rto_no='MH12EF7644'
		----select * from TBL_APP_LIST_ELM where row_id=268435499
		--select * from TBL_BRANCH where row_id=268436372
		--select lhs_via_br_2branches,* from TBL_LHS_ROUTE_SEQ where lhs_route2lhs_head=268564599
		----update tbl_vehicle_master set row_id2lhs_Head=268564596 where rto_no='MH12AU7525'



end;

go

/*
	exec lgt_sp_getLhsNoToLinkGdm @nVehicleNoRowId = 268435641, @nLoginBranchRowId = 268436333;
	go
*/
GO


/* ===== lgt_sp_getPreviousDayGdmCountPendingForLhs ===== */
GO
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getPreviousDayGdmCountPendingForLhs' and type = 'P')
begin
   drop procedure lgt_sp_getPreviousDayGdmCountPendingForLhs;
end

go
-- exec lgt_sp_getPreviousDayGdmCountPendingForLhs 268436378
--create procedure lgt_sp_getPreviousDayGdmCountPendingForLhs
--	@nLoginBranch int
--as
--begin
--	select count(1) as gdm_count from TBL_GDM_HEAD a 
--					left join TBL_LHS_DET b on a.row_id = b.lhs_gdm2gdm_head
--					where 
--					a.create_date > '2025/05/01' and
--					cast(a.create_date as date) < cast(getdate() as date) and
--					 b.lhs_gdm2gdm_head is null  and
--					 a.gdm_create2branch = @nLoginBranch 
--end
create PROCEDURE [dbo].[lgt_sp_getPreviousDayGdmCountPendingForLhs]        
 @nLoginBranch INT       
AS      
BEGIN 
DECLARE @IsApplyCondition INT=0;
SELECT @IsApplyCondition = ISNULL(def_value, 0)
FROM TBL_APP_CONFIG_VAR
WHERE var_name = 'GdmlockpendingForLHS';
--select  @IsApplyCondition


    SELECT COUNT(1) AS gdm_count
    FROM TBL_GDM_HEAD a       
    LEFT JOIN TBL_LHS_DET b ON a.row_id = b.lhs_gdm2gdm_head      
    WHERE       
        a.create_date > '2025-05-25' 
        AND DATEDIFF(DAY, a.create_date, GETDATE()) > 3 
        AND CAST(a.create_date AS DATE) < CAST(GETDATE() AS DATE) 
        AND b.lhs_gdm2gdm_head IS NULL  
        AND a.gdm_create2branch = @nLoginBranch    
		and @IsApplyCondition=1;
END
GO


/* ===== lgt_sp_getRouteConfigToBranchList ===== */
GO
/* 
	Date			: 15-12-2023
	SP Name		: lgt_sp_getRouteConfigToBranchList
	Description	: Get allowed to branch list for GC list filter only for regular GDM type
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getRouteConfigToBranchList' and type = 'P')
begin
   drop procedure lgt_sp_getRouteConfigToBranchList;
end

go

create procedure lgt_sp_getRouteConfigToBranchList(
	@nGdmFromBranchRowId int,
	@nGdmToBranchRowId int
)	
as
begin
	select distinct 
		t1.to_allowed_station_branch_id as gc_allowed_to_branch_row_id
	from tbl_route_file_detail t1      
	inner join 
		tbl_route_file_gdm_master t2 on t2.row_id = t1.route_file_gdm_master_id      
		and t2.route_file_master_id = t1.route_file_master_id      
		and t2.gdm_from_branch_id = @nGdmFromBranchRowId         
		and t2.gdm_to_branch_id = @nGdmToBranchRowId;    
end;

go

/*
	exec lgt_sp_getRouteConfigToBranchList @nGdmFromBranchRowId = 268436254, @nGdmToBranchRowId = 268436238;
	go
*/
GO


/* ===== lgt_sp_GetUnSettledCashInvoiceCount ===== */
GO
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_GetUnSettledCashInvoiceCount') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_GetUnSettledCashInvoiceCount;
END
GO
-- lgt_sp_GetUnSettledCashInvoiceCount 268436333
CREATE PROCEDURE [dbo].[lgt_sp_GetUnSettledCashInvoiceCount]
    
	@nLoginBranch INT
AS
BEGIN

DECLARE @isApplycndtn INT=0;
SELECT @isApplycndtn = ISNULL(def_value, 0)
FROM TBL_APP_CONFIG_VAR
WHERE var_name = 'GDM_TS_SET_BALANCELRLOCK';
    DECLARE @nUnsettledCashInvoiceCount INT = 0,@PaymentType int ;
	declare @nSettled int;
	select @nSettled = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS','SETTLED') 
	 
 select @PaymentType = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH')
    -- Count unsettled cash invoices created by this branch, yesterday or earlier
    SELECT @nUnsettledCashInvoiceCount = COUNT(1)
    FROM TBL_CHALLEN_HEAD_SALES
    WHERE chal_createdby2branch = @nLoginBranch
      --AND chal_status <> @nSettled  
      AND isFinal <> 1
      AND create_dt < CAST(GETDATE() AS DATE)  
      AND create_dt > '2025-01-01'
	 and @isApplycndtn=1  
	  and  receiptmode2AppElm=@PaymentType ;
    -- Return the result
    SELECT @nUnsettledCashInvoiceCount AS unsettled_cash_invoice_count;
END
GO


/* ===== lgt_sp_IsVehicleInTransit ===== */
GO
if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_IsVehicleInTransit') and type = 'P')
	drop procedure lgt_sp_IsVehicleInTransit;	
	
go	

create procedure [dbo].[lgt_sp_IsVehicleInTransit] (
	@nVehicleRowId int
)
as    
begin
	declare @VehicleInTranEffDate varchar(10) = (
			select format(convert(datetime, def_value, 103),'yyyy/MM/dd') 
			from tbl_app_config_var 
			where upper(var_name) = 'VEH_INTRANSIT_EFFDATE'
		);

	declare @nNeedTransitCheck int = (
		select count(*)
		from tbl_vehicle_master a, tbl_app_list_elm b
		where a.veh_status2app_list_elm = b.row_id
		and   upper(b.elm_ref) <> 'READYFORLOADING'
		and   a.row_id = @nVehicleRowId
	);

	if (@nNeedTransitCheck < 1) 
		select '' as GdmId, '' as BranchName where 1 = 0;
	else 
		select top 1
			a.gdm_id as GdmId, b.branch_name as BranchName 
		from vw_LHSwithGDMLAR a, tbl_branch b
		where a.veh_no2vehicle_master = @nVehicleRowId
		and   a.create_dt > @VehicleInTranEffDate
		and   a.gdm_to_br2branch = b.row_id;
	end;

	select case when @nNeedTransitCheck > 0 then 'true' else 'false' end as IsVehicleInTransitStatus; 
go

/*
	exec lgt_sp_IsVehicleInTransit @nVehicleRowId = 268457130;  -- 268473746
	go
*/
GO


/* ===== lgt_sp_saveGdmEntityGraph ===== */
GO
/* 
	Date			: 04-12-2023
	SP Name		: lgt_sp_saveGdmEntityGraph
	Description	: Confusion on data model of GDM details so READ and save has to be rewritten started on 04-12-2023 with SP option
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_saveGdmEntityGraph' and type = 'P')
begin
   drop procedure lgt_sp_saveGdmEntityGraph;
end

go

create procedure lgt_sp_saveGdmEntityGraph(
	@sGdmEntityGraphAsJson nvarchar(max),
	@lIsNewGdmEntry bit,
	@sFinancialYear varchar(4),
   @sAddedGcRowIds varchar(3000),  
   @sDeletedGcRowIds varchar(3000),  	
	@nLoginBranchRowId int,  
	@nLhsHeadRowId int	
)	
as
begin try
	declare @sErrMsg as varchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
	declare @nGdmEntityRowId int = cast(json_value(@sGdmEntityGraphAsJson,'$.gdmHead.RowId') as int), @sNewGdmId varchar(20) = '';
	declare @nNewGdmDtlRowId int = 0, @nGcIndex int = 0, @nGcHeadRowId int = 0, @nGcCounts int = 0;
	declare @nGcLinesCount int = 0, @nGcLineIndex int = 0;  
	
	declare @aGcRowIds table (  
      gc_row_id int primary key,  
      gc_index int  
   );
   
	declare @aGcLineDetails table (  
      gc_line_row_id int primary key,  
      gc_line_index int  
   );
   
	/*
		1) If new GDM get Gdm Id and Header Row id (row id gets lost if save fail but Gdm Id counter cannot have gaps)
		2) If new gdm then insert else update Gdm Head 	
		
		3) Add GC nos using Add GC row ids parameter (due to row id generation while loop needed, though complex 
		   json reading not needed, just GC no list enough to insert) 
		4) Delete GC nos using Delete GC row ids parameter (hope can be done in single SQL - no need to use complex JSON 
		   reading or while loop also not needed, just GC no list enough to delete) 
		   
		5) Pass parameters to post save SP and for 3 items (a) GC status change, (b) LHS No link (c) vehicle status change 
		   out of 3 (c) pending (a) & (b) already done
	*/   
   
	
	/* Root or main transaction for all child stored procedures called */
	begin transaction;
	
	if (@lIsNewGdmEntry > 0) begin
		exec rwf_sp_getNewRowId @sSeqObjectName = 'seq_gdm_head', @nNewRowId = @nGdmEntityRowId output;
		exec lgt_sp_getNewGdmId @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear, @sNewGdmId = @sNewGdmId output;				
	
		insert into tbl_gdm_head
			(
				row_id,	gdm_id,
				gdm_vm_type2app_elm,
				gdm_status2app_elm,
				gdm_state2app_elm,
				gdm_create2branch,
				gdm_created2bus_acc,
				gdm_created2bus_dept,
				gdm_from_br2branch,
				gdm_to_br2branch,
				loader2contact,
				gdm_loader2bus_cust,
				gdm_veh2bus_cust,
				gdm_vehicle2vehicle,
				gdm_vehicletype2vehicle_type,
				gdm_veh_own2app_elm,
				gdm_city2city,
				vehile_no,
				note,
				gdm_weight,
				remarks,
				veh_cell_no,
				user_weight,
				driver_name,
				driver_amount,
				cons_eway_bill_no,
				entry_date, reporting_date, create_date,
				gdm_create2user
			)
		values
			(
				@nGdmEntityRowId, @sNewGdmId, 
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VasuliMemoType.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmStatus.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmState.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.CreatedByBranch.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.CreatedForAccount.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.CreatedByDept.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.FromBranch.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.ToBranch.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Loader.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Supervisor.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleVendor.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleRtoNo.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleType.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleNature.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmToCity.Code'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleRtoNo.Text'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Note'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmWeight'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Remarks'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleCellNo'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.UserWeight'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.DriverName'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.DriverAmount'),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.ConsolidatedEwayBillNo'),
				getdate(), getdate(), getdate(),
				json_value(@sGdmEntityGraphAsJson,'$.gdmHead.CreatedByUser.Code')				
			);					
	end else begin
		update tbl_gdm_head
		set 
			gdm_vm_type2app_elm = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VasuliMemoType.Code'),
			gdm_status2app_elm = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmStatus.Code'),
			gdm_state2app_elm = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmState.Code'),
			gdm_create2branch = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.CreatedByBranch.Code'),
			gdm_created2bus_acc = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.CreatedForAccount.Code'),
			gdm_created2bus_dept = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.CreatedByDept.Code'),
			gdm_from_br2branch = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.FromBranch.Code'),
			gdm_to_br2branch = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.ToBranch.Code'),
			loader2contact = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Loader.Code'),
			gdm_loader2bus_cust = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Supervisor.Code'),
			gdm_veh2bus_cust = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleVendor.Code'),
			gdm_vehicle2vehicle = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleRtoNo.Code'),
			gdm_vehicletype2vehicle_type = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleType.Code'),
			gdm_veh_own2app_elm = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleNature.Code'),
			gdm_city2city = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmToCity.Code'),
			vehile_no = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleRtoNo.Text'),
			note = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Note'),
			gdm_weight = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.GdmWeight'),
			remarks = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.Remarks'),
			veh_cell_no = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.VehicleCellNo'),
			user_weight = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.UserWeight'),
			driver_name = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.DriverName'),
			driver_amount = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.DriverAmount'),
			cons_eway_bill_no = json_value(@sGdmEntityGraphAsJson,'$.gdmHead.ConsolidatedEwayBillNo')
		where row_id = @nGdmEntityRowId;	
	end;
	
   /* Process added GC nos for insert into gdm details */
   insert into @aGcRowIds (gc_index,gc_row_id)
   select cast(row_number() over(order by val asc) as int) as row_num, val 
   from dbo.fn_String_To_Table(@sAddedGcRowIds,',',1);
   
   set @nGcCounts = @@rowcount;
   set @nGcIndex = 1;
   
   while (@nGcIndex <= @nGcCounts) begin
   	select @nGcHeadRowId = gc_row_id from @aGcRowIds where gc_index = @nGcIndex; 
   	
		delete from @aGcLineDetails;
		insert into @aGcLineDetails (gc_line_row_id,gc_line_index)
			select row_id, cast(row_number() over(order by row_id asc) as int) as row_num 
			from tbl_lr_details where lr_details2lr_head = @nGcHeadRowId;   		
		set @nGcLinesCount = @@rowcount;
   	set @nGcLineIndex = 1;

   	while (@nGcLineIndex <= @nGcLinesCount) begin
			exec rwf_sp_getNewRowId @sSeqObjectName = 'seq_gdm_details', @nNewRowId = @nNewGdmDtlRowId output;

			insert into tbl_gdm_details 
				(row_id, gdm_det2gdm_head, lr_dispatched2lr_head, gdm_ref2lr_details) 
			select @nNewGdmDtlRowId, @nGdmEntityRowId, @nGcHeadRowId, gc_line_row_id 
			from @aGcLineDetails 
			where gc_line_index = @nGcLineIndex;
			
			set @nGcLineIndex = @nGcLineIndex + 1;
   	end;
      
      set @nGcIndex = @nGcIndex + 1;
   end;
   
   /* Process deleted GC nos for delete from gdm details */
   delete from @aGcRowIds;
   insert into @aGcRowIds (gc_index,gc_row_id)
   select cast(row_number() over(order by val asc) as int) as row_num, val 
   from dbo.fn_String_To_Table(@sDeletedGcRowIds,',',1);
   
   set @nGcCounts = @@rowcount;
   if (@nGcCounts > 0) begin
		delete from tbl_gdm_details
		where lr_dispatched2lr_head in (select gc_row_id from @aGcRowIds);
   end;
	
	commit transaction;
	select @nGdmEntityRowId as GdmEntityRowId;   -- send to C# to re-fetch new or updated GDM, to send to UI	
end try
begin catch
	 select @sErrMsg = concat('SQL error in GDM Save Block : ', error_message()), @nErrServ = error_severity(), @nErrState = error_state();
	 if @@trancount > 0 rollback transaction;
	 throw 50001, @sErrMsg, @nErrState;
end catch;   

go

/*
exec lgt_sp_saveGdmEntityGraph 
	@sGdmEntityGraphAsJson=N'{"gdmHead":{"RowId":809470276,"GdmId":"2308320161","VasuliMemoType":{"Code":"-1","Text":""},"GdmStatus":{"Code":"268435488","Text":"Loading"},"GdmState":{"Code":"268435485","Text":"New"},"EntryDate":"2023-11-08T13:37:33","ReportingDate":"2023-11-08","Note":"","GdmWeight":1962.0,"CreatedByBranch":{"Code":"268436190","Text":"VAPI HUB"},"CreatedForAccount":{"Code":"268435457","Text":"AVINASH CARGO PVT LTD"},"CreatedByDept":{"Code":"268435502","Text":"SALES"},"FromBranch":{"Code":"268436190","Text":"VAPI HUB"},"ToBranch":{"Code":"268436611","Text":"TURBHE HUB"},"Remarks":"","Loader":{"Code":"268451005","Text":"Mr. SASHIDHAR PANDAY"},"Supervisor":{"Code":"269428330","Text":"RAVIKANT PRAMOD SINGH"},"VehicleVendor":{"Code":"268473891","Text":"MARKET VEH VENDOR"},"VehicleNo":"GJ15AV8592","VehicleRtoNo":{"Code":"268500742","Text":"GJ15AV8592"},"VehicleType":{"Code":"268435545","Text":"TATA 1613"},"VehicleNature":{"Code":"268435527","Text":"MARKET"},"VehicleCellNo":"0","UserWeight":0.0,"GdmToCity":{"Code":"-1","Text":""},"DriverName":"0","DriverAmount":null,"ConsolidatedEwayBillNo":"","IsDisableModify":false,"IsDisableCancel":false,"SingleGcNoToAdd":{"Code":"-1","Text":null},"LhsNoToLink":{"Code":null,"Text":null},"CreatedByUser":{"Code":"268437026","Text":"VIVEKANAND SUTAR"},"CreatedDate":"2023-11-08","DataState":{"DBAction":1,"Valid":true,"Filtered":false}},"gdmDetail":[{"RowId":1,"ParentRowId":809470276,"DispatchedLr":{"Code":"816815210","Text":"2306709893"},"LrDate":"07-11-2023","LrInvoiceValue":8708.0,"LrAmount":445.0,"LrQuantity":1.0,"LrWeight":70.0,"LrChargedWeight":70.0,"LrActualWeight":70.0,"LrConsignor":"SHREE BHADRAKALI INDUSTRIES","LrConsignee":"SURETECH INFRASTRUCTURE PVT LTD","LrDeliveryArea":"KAMOTHE","LrToBranch":"MUM-PANVEL (KAMOTHE)","LrDeliveryType":"GODOWN","LrOrginalQuantity":0.0,"DirectDelivery":false,"LrPaymentType":{"Code":"268435463","Text":"To Pay"},"DataState":{"DBAction":1,"Valid":true,"Filtered":false}},{"RowId":2,"ParentRowId":809470276,"DispatchedLr":{"Code":"816815937","Text":"2306709898"},"LrDate":"07-11-2023","LrInvoiceValue":121564.0,"LrAmount":3248.0,"LrQuantity":34.0,"LrWeight":1020.0,"LrChargedWeight":1020.0,"LrActualWeight":1020.0,"LrConsignor":"ZYTEX CORPORATION","LrConsignee":"QUEST PERFORMANCE ADDITIVES INDIA PRIVATE LIMITED TALOJA ADDL","LrDeliveryArea":"TALOJA L BLOCK","LrToBranch":"MUM-TALOJA ADDL","LrDeliveryType":"GODOWN","LrOrginalQuantity":0.0,"DirectDelivery":false,"LrPaymentType":{"Code":"268435463","Text":"To Pay"},"DataState":{"DBAction":1,"Valid":true,"Filtered":false}},{"RowId":3,"ParentRowId":809470276,"DispatchedLr":{"Code":"816818614","Text":"2306709909"},"LrDate":"07-11-2023","LrInvoiceValue":49228.0,"LrAmount":1560.0,"LrQuantity":9.0,"LrWeight":360.0,"LrChargedWeight":360.0,"LrActualWeight":360.0,"LrConsignor":"MNM COMPOSITES PVT LTD SILVASSA","LrConsignee":"ADVANCE COOLING SYSTEMS PVT LTD","LrDeliveryArea":"GHANSOLI","LrToBranch":"MUM-VASHI-RABALE","LrDeliveryType":"LOCAL DELIVERY","LrOrginalQuantity":0.0,"DirectDelivery":false,"LrPaymentType":{"Code":"268435462","Text":"TBB"},"DataState":{"DBAction":1,"Valid":true,"Filtered":false}},{"RowId":4,"ParentRowId":809470276,"DispatchedLr":{"Code":"816818947","Text":"2306709914"},"LrDate":"07-11-2023","LrInvoiceValue":23777.0,"LrAmount":661.0,"LrQuantity":1.0,"LrWeight":70.0,"LrChargedWeight":70.0,"LrActualWeight":70.0,"LrConsignor":"MNM COMPOSITES PVT LTD SILVASSA","LrConsignee":"ABAK ELECTROFAB ENGINEERING PRIVATE LIMITED","LrDeliveryArea":"TURBHE","LrToBranch":"MUM-VASHI-TURBHE","LrDeliveryType":"LOCAL DELIVERY","LrOrginalQuantity":0.0,"DirectDelivery":false,"LrPaymentType":{"Code":"268435463","Text":"To Pay"},"DataState":{"DBAction":1,"Valid":true,"Filtered":false}},{"RowId":5,"ParentRowId":809470276,"DispatchedLr":{"Code":"816819016","Text":"2306709915"},"LrDate":"07-11-2023","LrInvoiceValue":28255.0,"LrAmount":966.0,"LrQuantity":3.0,"LrWeight":210.0,"LrChargedWeight":210.0,"LrActualWeight":210.0,"LrConsignor":"MNM COMPOSITES PVT LTD SILVASSA","LrConsignee":"POWERICA LTD PATALGANGA","LrDeliveryArea":"LOHOP","LrToBranch":"RGD-KHOPOLI ADDL","LrDeliveryType":"GODOWN","LrOrginalQuantity":0.0,"DirectDelivery":false,"LrPaymentType":{"Code":"268435462","Text":"TBB"},"DataState":{"DBAction":1,"Valid":true,"Filtered":false}},{"RowId":6,"ParentRowId":809470276,"DispatchedLr":{"Code":"816819288","Text":"2306911267"},"LrDate":"06-11-2023","LrInvoiceValue":49000.0,"LrAmount":1.0,"LrQuantity":16.0,"LrWeight":100.0,"LrChargedWeight":100.0,"LrActualWeight":82.0,"LrConsignor":"AVINASH CARGO PVT LTD DAMAN","LrConsignee":"AVINASH CARGO PVT LTD AIR CARGO","LrDeliveryArea":"CARGO","LrToBranch":"MUM-AIRCARGO","LrDeliveryType":"GODOWN","LrOrginalQuantity":0.0,"DirectDelivery":false,"LrPaymentType":{"Code":"268435464","Text":"Paid"},"DataState":{"DBAction":1,"Valid":true,"Filtered":false}},{"RowId":7,"ParentRowId":809470276,"DispatchedLr":{"Code":"816820279","Text":"2306709924"},"LrDate":"07-11-2023","LrInvoiceValue":16165.0,"LrAmount":921.0,"LrQuantity":5.0,"LrWeight":150.0,"LrChargedWeight":150.0,"LrActualWeight":150.0,"LrConsignor":"RADCOM PACKAGING PVT LTD","LrConsignee":"PAVO CREATIONS PVT LTD MUM","LrDeliveryArea":"BORIVALI","LrToBranch":"MUM-KANDIVALI","LrDeliveryType":"LOCAL DELIVERY","LrOrginalQuantity":0.0,"DirectDelivery":false,"LrPaymentType":{"Code":"268435463","Text":"To Pay"},"DataState":{"DBAction":1,"Valid":true,"Filtered":false}}]}',
		@lIsNewGdmEntry = 0,
		@sFinancialYear = '23',
		@sAddedGcRowIds = '',  
		@sDeletedGcRowIds '',  	
		@nLoginBranchRowId = 90,  
		@nLhsHeadRowId = -1	
go
*/
GO


/* ===== lgt_sp_SelectCommonContact ===== */
GO
if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectCommonContact') and type = 'P')
	drop procedure lgt_sp_SelectCommonContact;	
	
go	

create procedure [dbo].[lgt_sp_SelectCommonContact] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sLoginBranchRowId varchar(15)		
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
	declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);	
	
	select coreqry.* from 
	(
	select top (@nTopRows)
		a.row_id as Code, a.salutation + ' ' + a.fname + ' ' + a.lname as Text, b.branch_name as Branch
	from tbl_contact a, tbl_branch b, tbl_cntct_wrkng_brnch c, tbl_app_list_elm d
	where a.row_id = c.wrkng_cntact2contact
	and   c.wrk_branch2branch = b.row_id
	and   a.contact_role2app_elm = d.row_id
	and   d.elm_ref = 'LOADER'
	and   b.row_id = @nLoginBranchRowId
	) coreqry
	where coreqry.Text like @sUserSearchText
	order by coreqry.Text
	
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
exec lgt_sp_SelectCommonContact @nTopRows = 400, @sLoginBranchRowId = '', @sUserSearchText = '%pa%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/
GO


/* ===== lgt_sp_SelectCommonSupervisor ===== */
GO
if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectCommonSupervisor') and type = 'P')
	drop procedure lgt_sp_SelectCommonSupervisor;	
	
go	

create procedure [dbo].[lgt_sp_SelectCommonSupervisor] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sLoginBranchRowId varchar(15)	
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';	
	declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);
	
	select top (@nTopRows)
		a.row_id as Code, a.cust_name as Text, d.branch_name as Branch
	from tbl_bus_cust a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_branch d 
	where a.bc_type2app_elm = b.row_id
	and   a.bc_status2app_elm = c.row_id
	and   a.bus_cust_belongs2branch = d.row_id
	and   d.row_id = @nLoginBranchRowId
	and   b.elm_ref = 'OTHER_VENDOR'
	and   c.elm_ref = 'ACTIVE'
	and   a.cust_name like @sUserSearchText
	order by a.cust_name;		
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
exec lgt_sp_SelectCommonSupervisor @nTopRows = 400, @sLoginBranchRowId = '', @sUserSearchText = '%pa%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/
GO


/* ===== lgt_sp_SelectCommonVehicleType ===== */
GO
if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectCommonVehicleType') and type = 'P')
	drop procedure lgt_sp_SelectCommonVehicleType;	
	
go	

create procedure [dbo].[lgt_sp_SelectCommonVehicleType] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	select top (@nTopRows)
		a.row_id as Code, a.type_id as Text, carry_capacity as Capacity
	from tbl_vehicle_type a, tbl_app_list_elm b
	where a.vehicle_status2app_elm = b.row_id
	and   b.elm_ref = 'ACTIVE'	
	and   a.type_id like @sUserSearchText
	order by a.type_id;
	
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
exec lgt_sp_SelectCommonVehicleType @nTopRows = 400, @sUserSearchText = '%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/
GO


/* ===== lgt_sp_SelectCommonVehicleVendor ===== */
GO
if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectCommonVehicleVendor') and type = 'P')
	drop procedure lgt_sp_SelectCommonVehicleVendor;	
	
go	

create procedure [dbo].[lgt_sp_SelectCommonVehicleVendor] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	select top (@nTopRows)
		a.row_id as Code, a.cust_name as Text, c.name as Account, isnull(a.is_gst_applicable,0) as IsGstApplicable,
		
		--isnull(a.tds2tds_mastr,0) as TdsPercentage
				isnull((select taxrate from tbl_tds_master tds where tds.row_id=a.tds2tds_mastr ),0) as TdsPercentage

	from tbl_bus_cust a, tbl_app_list_elm b, tbl_bus_acc c
	where a.bc_type2app_elm = b.row_id
	and   a.cust_belongs2bus_ac = c.row_id
	and   b.elm_ref = 'VEHICLE_AGENT'
	and   a.cust_name like @sUserSearchText
	order by a.cust_name;
	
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
exec lgt_sp_SelectCommonVehicleVendor @nTopRows = 400, @sUserSearchText = '%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/
GO


/* ===== lgt_sp_SelectGcListAvailableForGdm ===== */
GO
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectGcListAvailableForGdm' and type = 'P')
begin
   drop procedure lgt_sp_SelectGcListAvailableForGdm;
end

go 
  -- lgt_sp_SelectGcListAvailableForGdm 200,'%%','%%','','536872858','536872858','-1','FTL_GDM','',''
create procedure [dbo].[lgt_sp_SelectGcListAvailableForGdm](    
 --declare @nTopRows int =100,    
 --@sUserSearchText varchar(30)='15391628477',    
 --@sUmbrellaSearchText varchar(30),    
 --@sExcludeRowIds varchar(2000),    
 --@sLoginBranchRowId varchar(15)=268436333,    
 --@sGdmFromBranchRowId varchar(15)=268436333,    
 --@sGdmToBranchRowId varchar(15),    
 --@sGdmTypeRefText varchar(30)='REGULAR_GDM',    
 --@sScannedGcNos varchar(8000)='15391628477'    
 @nTopRows int,      
 @sUserSearchText varchar(30),      
 @sUmbrellaSearchText varchar(30),      
 @sExcludeRowIds varchar(2000),      
 @sLoginBranchRowId varchar(15),      
 @sGdmFromBranchRowId varchar(15),      
 @sGdmToBranchRowId varchar(15),      
 @sGdmTypeRefText varchar(30)='REGULAR_GDM',     
 @sScannedGcNos varchar(8000),
 @sReportingBranchRowIds varchar(max)
)     
as    
begin    
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int),     
  @nGdmFromBranchRowId int = cast(@sGdmFromBranchRowId as int), @nGdmToBranchRowId int     
  = cast(@sGdmToBranchRowId as int);    
 declare @oAllowedGcToBranches table (gc_to_branch_row_id int primary key);    
 declare @nIsUseToBranchFilter int = (     
SELECT ISNULL(
         TRY_CAST(def_value AS INT), 
         0
       ) AS IsAllowRouteFileConfiguration
FROM tbl_app_config_var
WHERE UPPER(var_name) = 'ISALLOWROUTEFILECONFIGURATION'
  );    
 declare @oAllowedGcTypes table (gc_type_row_id int);    
 declare @nLocalColTypeRowId int = 0, @nLocalColDoneRowId int = 0, @lCheckLocalColCondOnGc bit = 0;    
     
 /* Pradeep 22-05-2024 changes for GDM scanned GC no requirement 0 - regular combo or dialog call > 0 - scanner based call  */    
 declare @nScannedGcCount int = -1;    
 declare @aGcNos table (ScannedGcId varchar(100) primary key);     
     
 insert into @aGcNos (ScannedGcId)    
 select val from dbo.fn_String_To_Table(@sScannedGcNos,',',1);    
 select @nScannedGcCount = @@rowcount;     

 /* Pradeep 08-08-2024 changes for controlling branch filter on GC selection  */      
 declare @nReportingBranchCount int = -1;    
 insert into @oAllowedGcToBranches (gc_to_branch_row_id)    
 	select cast(val as int) from dbo.fn_String_To_Table(@sReportingBranchRowIds,',',1);    
 select @nReportingBranchCount = @@rowcount;
    
 /* Populate allowed gc to branches to use as join in main query for regular GDM only */
 if (@nReportingBranchCount > 0) begin
 	set @nIsUseToBranchFilter = 1;
 end else begin	 	
	set @nIsUseToBranchFilter = isnull(@nIsUseToBranchFilter,0);	
	if ((@sGdmTypeRefText = 'REGULAR_GDM') and (@nIsUseToBranchFilter > 0)) begin    
		insert into @oAllowedGcToBranches exec lgt_sp_getRouteConfigToBranchList @nGdmFromBranchRowId = @nGdmFromBranchRowId, @nGdmToBranchRowId = @nGdmToBranchRowId;    
		if (@@rowcount < 1) set @nIsUseToBranchFilter = 0;    
	end;    
  end;
     
 /* Populate GC types in temp table to use as in clause in main query */    
 if (@sGdmTypeRefText = 'FTL_GDM')     
  insert into @oAllowedGcTypes    
   select b.row_id    
   from tbl_app_list a, tbl_app_list_elm b    
   where b.list_elm2app_list = a.row_id    
   and   a.list_ref = 'LR_TYPES'    
   and   b.elm_ref = 'FTL'      
 else     
  insert into @oAllowedGcTypes    
   select b.row_id    
   from tbl_app_list a, tbl_app_list_elm b    
   where b.list_elm2app_list = a.row_id    
   and   a.list_ref = 'LR_TYPES'    
   and   b.elm_ref <> 'FTL';      
     
 /* Populate smart flag for LCM done condition for local collection GC by pass it for FTL */    
 set @nLocalColTypeRowId = (    
  select b.row_id    
  from tbl_app_list_elm b, TBL_APP_LIST a     
  where b.list_elm2app_list = a.row_id    
  and   a.list_ref = 'COLLECTION_TYPE'    
  and   b.elm_ref = 'LOCAL_COLLECTION'    
 );    
    
 set @nLocalColDoneRowId = (    
  select b.row_id    
  from tbl_app_list_elm b, TBL_APP_LIST a     
  where b.list_elm2app_list = a.row_id    
  and   a.list_ref = 'LR_COLLECTION_STATUS'    
  and   b.elm_ref = 'COLLECTION_DONE'    
 );     
     
 /* Except FTL GDM rest need to check local collection completed before GC can be added to GDM */    
 set @lCheckLocalColCondOnGc = (    
  select case    
   when (@sGdmTypeRefText = 'FTL_GDM') then 0    
   when (select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'ISCOLLDONE') > 0 then 1     
 else 0    
  end    
 );     
     
 /* main if FOR REGULAR COMBO AND DIALOG call */    
 if (@nScannedGcCount < 1) begin    
      
  if ((@sGdmTypeRefText = 'REGULAR_GDM') and (@nIsUseToBranchFilter > 0)) begin    
      
   --print 'using with route select GC list ..';    
   select top (@nTopRows)    
    a.lr_id as ScannedGcId, 1 as IsVerified,    
    a.row_id as Code, a.lr_id as Text, cast(a.creation_dt as varchar(10)) as LrCreatedDate, b.elm_ref as LrStatus,     
    d.branch_name as LrToBranch,
	isnull((select city_name from TBL_CITY c where c.row_id=a.lr_tocity),'') as LrToCity,
	isnull((select rto_no from TBL_VEHICLE_MASTER vm where vm.row_id=a.lr_vehicle2vehicle),'') as Lrvehicle,
		isnull((select branch_name from tbl_branch b where b.row_id=d.rep_branch2branch),'') as ReportingBranch,

	e.cust_name as LrConsignor, f.cust_name as LrConsignee,    
    a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,     
    a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,    
    (select name from tbl_area where a.lr_del_area2area = row_id) as LrDeliveryArea,    
    a.lr_payment_type2app_elm as LrPaymentType_Code,     
      (select name from tbl_app_list_elm where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,    
    (select name from tbl_app_list_elm where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,    
    (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrActualWeight,    
    (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrOrginalQuantity,    
    (select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrChargedWeight       
    ,(select  top 1 row_id from tbl_lr_details where lr_details2lr_head = a.row_id) as LrDetail       
   ,a.reference_no as Referenceid
   from tbl_lr_head a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_branch d, tbl_bus_cust e, tbl_bus_cust f, @oAllowedGcToBranches g    
   where a.lr_ops_status2app_elm = b.row_id    
   and   a.lr_payable2app_elm = c.row_id    
   and   a.lr_to2branch = d.row_id     
   and   a.lr_con2bc_cust = e.row_id    
   and   a.lr_cor2bc_cust = f.row_id    
   and   a.lr_to2branch = g.gc_to_branch_row_id    
   and   a.lr_current_br2site = @nLoginBranchRowId     
   and   isnull(a.is_pod_created,0) <> 1    

   and   b.elm_ref in ('CROSSING','BOOKING')     
   and    isnull( a.lr_type2app_elm,268435540) in (select gc_type_row_id from @oAllowedGcTypes)    
   and   1 = case     
      when @lCheckLocalColCondOnGc < 1 then 1    
      when (a.lr_coll_typ2coll_typ <> @nLocalColTypeRowId) then 1     
      when (a.lr_coll_typ2coll_typ = @nLocalColTypeRowId) and (a.lr_coll_status2app_elm <> @nLocalColDoneRowId) then 0     
      else 1     
     end     
   and   a.lr_to2branch <> @nLoginBranchRowId    
   and   1 = case    
      when @sUserSearchText = '%' then 1    
      when a.lr_id like @sUserSearchText then 1    
      else 0    
     end    
   order by a.lr_id;    
      
  end else begin    
      
   --print 'using with no route select GC list ..';    
   select top (@nTopRows)    
    a.lr_id as ScannedGcId, 1 as IsVerified,    
    a.row_id as Code, a.lr_id as Text, cast(a.creation_dt as varchar(10)) as LrCreatedDate, b.elm_ref as LrStatus,     
    d.branch_name as LrToBranch,
	isnull((select city_name from TBL_CITY c where c.row_id=a.lr_tocity),'') as LrToCity,
		isnull((select rto_no from TBL_VEHICLE_MASTER vm where vm.row_id=a.lr_vehicle2vehicle),'') as Lrvehicle,
			isnull((select branch_name from tbl_branch b where b.row_id=d.rep_branch2branch),'') as ReportingBranch,

	e.cust_name as LrConsignor, f.cust_name as LrConsignee,    
    a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,     
    a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,    
    (select name from tbl_area where a.lr_del_area2area = row_id) as LrDeliveryArea,    
    a.lr_payment_type2app_elm as LrPaymentType_Code,     
      (select name from tbl_app_list_elm where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,    
    (select name from tbl_app_list_elm where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,    
    (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrActualWeight,    
    (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrOrginalQuantity,  
	    (select  top 1 row_id from tbl_lr_details where lr_details2lr_head = a.row_id) as LrDetail       

    ,(select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrChargedWeight      
  ,a.reference_no as Referenceid
  from tbl_lr_head a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_branch d, tbl_bus_cust e, tbl_bus_cust f    
   where a.lr_ops_status2app_elm = b.row_id    
   and   a.lr_payable2app_elm = c.row_id    
   and   a.lr_to2branch = d.row_id     
   and   a.lr_con2bc_cust = e.row_id    
   and   a.lr_cor2bc_cust = f.row_id    
   and   a.lr_current_br2site = @nLoginBranchRowId     
   and  isnull( a.is_pod_created ,0) <> 1      
   and   b.elm_ref in ('CROSSING','BOOKING')     
   and  isnull( a.lr_type2app_elm,268435540) in (select gc_type_row_id from @oAllowedGcTypes)    
   and   1 = case     
      when @lCheckLocalColCondOnGc < 1 then 1    
      when (isnull(a.lr_coll_typ2coll_typ,0) <> @nLocalColTypeRowId) then 1     
      when (isnull(a.lr_coll_typ2coll_typ,0) = @nLocalColTypeRowId) and (isnull(a.lr_coll_status2app_elm,0) <> @nLocalColDoneRowId) then 0     
      else 1     
     end     
   and   a.lr_to2branch <> @nLoginBranchRowId  
   and A.lr_current_br2site<>A.lr_to2branch  
   and   1 = case    
      when @sUserSearchText = '%' then 1    
      when a.lr_id like @sUserSearchText then 1    
      else 0    
     end    
   order by a.lr_id;    
  end     
     
 /* else of [main if FOR REGULAR COMBO AND DIALOG call] else part is for scanned GCs */    
 end else begin    
  --select elm.elm_ref, * from @oAllowedGcTypes f , TBL_APP_LIST_ELM elm where elm.row_id = f.gc_type_row_id    
    
   select b.ScannedGcId, case when coreqry.Code is null then 0 else 1 end as IsVerified, coreqry.*    
   from (    
    select top (@nTopRows)    
     a.row_id as Code, a.lr_id as Text, cast(a.creation_dt as varchar(10)) as LrCreatedDate, b.elm_ref as LrStatus,     
     d.branch_name as LrToBranch, 
	 	isnull((select city_name from TBL_CITY c where c.row_id=a.lr_tocity),'') as LrToCity,
	 	isnull((select rto_no from TBL_VEHICLE_MASTER vm where vm.row_id=a.lr_vehicle2vehicle),'') as Lrvehicle,
			isnull((select branch_name from tbl_branch b where b.row_id=d.rep_branch2branch),'') as ReportingBranch,

 e.cust_name as LrConsignor, f.cust_name as LrConsignee,    
     a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,     
     a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,    
     (select name from tbl_area where a.lr_del_area2area = row_id) as LrDeliveryArea,    
     a.lr_payment_type2app_elm as LrPaymentType_Code,     
       (select name from tbl_app_list_elm where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,    
     (select name from tbl_app_list_elm where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,    
     (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrActualWeight,    
     (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrOrginalQuantity,   
	     (select  top 1 row_id from tbl_lr_details where lr_details2lr_head = a.row_id) as LrDetail ,      

     (select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrChargedWeight      
    ,a.reference_no as Referenceid
	from tbl_lr_head a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_branch d, tbl_bus_cust e, tbl_bus_cust f    
    where a.lr_ops_status2app_elm = b.row_id    
    and   a.lr_payable2app_elm = c.row_id    
    and   a.lr_to2branch = d.row_id     
    and   a.lr_con2bc_cust = e.row_id    
    and   a.lr_cor2bc_cust = f.row_id    
    and   a.lr_current_br2site = @nLoginBranchRowId  
	
    and isnull(  a.is_pod_created,0) <> 1      
    and   b.elm_ref in ('CROSSING','BOOKING')     
    and  isnull( a.lr_type2app_elm,268435540) in (select gc_type_row_id from @oAllowedGcTypes)    
    and   1 = case     
       when @lCheckLocalColCondOnGc < 1 then 1    
       when (a.lr_coll_typ2coll_typ <> @nLocalColTypeRowId) then 1     
       when (a.lr_coll_typ2coll_typ = @nLocalColTypeRowId) and     
       (a.lr_coll_status2app_elm <> @nLocalColDoneRowId) then 0     
       else 1     
      end     
    and   a.lr_to2branch <> @nLoginBranchRowId    
 and A.lr_current_br2site<>A.lr_to2branch  
    and   1 = case    
       when @sUserSearchText = '%' then 1    
       when a.lr_id like @sUserSearchText then 1    
       else 0    
      end    
   ) coreqry     
   right outer join @aGcNos b on coreqry.Text = b.ScannedGcId    
   order by coreqry.Text;    
    
 end;    
     
end;    

  go
GO


/* ===== lgt_sp_SelectGdmToCity ===== */
GO
if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectGdmToCity') and type = 'P')
	drop procedure lgt_sp_SelectGdmToCity;	
	
go	

create procedure [dbo].[lgt_sp_SelectGdmToCity] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	select top (@nTopRows)
		a.row_id as Code, a.city_name as Text, b.district_name as District
	from tbl_city a, tbl_district b
	where a.city2district= b.row_id
	and   a.city_name like @sUserSearchText	
	order by a.city_name;
	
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
exec lgt_sp_SelectGdmToCity @nTopRows = 100, @sUserSearchText = 'KO%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/
GO


/* ===== USP_CONSOLIDATEEWAYBILL_GENERATION ===== */
GO
   if exists(select 1 from sys.objects where lower(name) = 'USP_CONSOLIDATEEWAYBILL_GENERATION' and type = 'P')
begin
   drop procedure USP_CONSOLIDATEEWAYBILL_GENERATION;
end
    
 -- exec USP_CONSOLIDATEEWAYBILL_GENERATION @DOCTYPE='GDM', @ROW_ID='809472353',@BRANCH_ROW_ID='268435724'                                              
GO
CREATE PROCEDURE USP_CONSOLIDATEEWAYBILL_GENERATION                 
@DOCTYPE varchar(50),                                                                         
@ROW_ID  nvarchar(50),                                                                                            
@BRANCH_ROW_ID  nvarchar(50),                      
@COMPANY_ROW_ID varchar(50)=null,                    
@DEPT_ROW_ID varchar(50)=null                                                                                               
AS                                                                                             
BEGIN          
declare @BranchName varchar(50);    
select @BranchName = branch_name from TBL_BRANCH with (nolock) where row_id = @BRANCH_ROW_ID    
                                                                                      
  if (@DOCTYPE='GDM')                    
  begin                                             
  ;                                                                                   
 with lr_det as(                                                                                           
 SELECT distinct lre .eway_bill_no,TBL_VEHICLE_MASTER.rto_no,TBL_GDM_HEAD.gdm_id as doc_id,    
  convert(varchar(10),TBL_GDM_HEAD.create_date,103) as create_date,                                                                                          
  TBL_GDM_HEAD.row_id,s.State_code,s.state_name,gbf.branch_name   ,                                                
  su.id as staterowid   , l.row_id as LrRowID,l.lr_id as LrID,                
   l.lr_created_for2account,l.lr_created2bus_dept as DeptRowId,                    
   l.lr_id                                                                                         
 FROM TBL_GDM_DETAILS         with (nolock)                                        
INNER join tbl_lr_head l with (nolock) on l.row_id =TBL_GDM_DETAILS.lr_dispatched2lr_head                                                   
inner join tbl_lr_ewaybills  lre  with(nolock) on lre. lr_id2lr_head=l.row_id                                                
INNER join TBL_GDM_HEAD with (nolock) on TBL_GDM_HEAD.row_id =TBL_GDM_DETAILS.gdm_det2gdm_head                                                                                             
INNER JOIN TBL_BRANCH with (nolock) on TBL_BRANCH.row_id  =l.lr_created_at2branch                                                                      
INNER JOIN TBL_BRANCH gbf with (nolock) on gbf.row_id  =TBL_GDM_HEAD.gdm_create2branch                                                                      
                                                                    
                                                                                                      
INNER JOIN TBL_ADDRESS with (nolock) on TBL_BRANCH.br_primary_add2address   =TBL_ADDRESS.row_id                                                                                              
INNER JOIN TBL_STATE s with (nolock) on s.row_id  =TBL_ADDRESS.address2state                 
inner join TBL_STATEWISEUSERDATA su with (nolock) on  s.row_id =su.STATEROW_ID and l.lr_created2bus_dept=su.dept_row_id and  l.lr_created_for2account= su.company2bus_acc                                                                                      
  
INNER JOIN TBL_VEHICLE_MASTER with (nolock)  on TBL_VEHICLE_MASTER.row_id  =TBL_GDM_HEAD.gdm_vehicle2vehicle                                                                                            
WHERE    
len(lre.eway_bill_no)>10 and  
EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@ROW_ID,',',1) WHERE [val] = TBL_GDM_HEAD.row_id)                                                                                             
AND TBL_GDM_HEAD.gdm_create2branch =@BRANCH_ROW_ID               
 )                                               
                                              
 select * from lr_det                                   
 where  lr_det.lr_id not in (    select rtrim(ltrim(item)) from dbo.SplitString(                                                
 (select top 1 right(lr_nos, 1000) from TBL_EXEMPTED_PARTB_FOR_LR ) ,',')                                  
 )                                               
 end                    
 else if (@DOCTYPE='TEMPOSHEET')                    
 begin                    
 SELECT distinct lre.eway_bill_no,TBL_VEHICLE_MASTER.rto_no,TBL_TEMPOSHEET_HEAD.temposheet_no as  doc_id,convert(varchar(10),TBL_TEMPOSHEET_HEAD.tdate,103) as create_date,                                                              
 TBL_TEMPOSHEET_HEAD.row_id,s.State_code,s.state_name,@BranchName as branch_name , l.lr_created_for2account as lr_created_for2account,                     
 l.lr_created2bus_dept as DeptRowId,   l.row_id as LrRowID,l.lr_id as LrID,                        
  su.id as staterowid                      
                  
                                                                
 FROM TBL_TEMPOSHEET_DET                                                                
INNER join tbl_lr_head l with (nolock) on l.row_id =TBL_TEMPOSHEET_DET.ts_det2lr_head                     
inner join tbl_lr_ewaybills  lre  with(nolock) on lre. lr_id2lr_head=l.row_id                                                                  
INNER join TBL_TEMPOSHEET_HEAD with (nolock) on TBL_TEMPOSHEET_HEAD.row_id =TBL_TEMPOSHEET_DET.ts_det2ts_head                                                                 
INNER JOIN TBL_BRANCH with (nolock) on TBL_BRANCH.row_id  =l.lr_created_at2branch                                            
                                                                            
INNER JOIN TBL_ADDRESS with (nolock) on TBL_BRANCH.br_primary_add2address   =TBL_ADDRESS.row_id                                                                  
INNER JOIN TBL_STATE s with (nolock) on s.row_id  =TBL_ADDRESS.address2state                  
inner join TBL_STATEWISEUSERDATA su with (nolock) on  s.row_id =su.STATEROW_ID and l.lr_created2bus_dept=su.dept_row_id and  l.lr_created_for2account= su.company2bus_acc                                                                                     
   
   
                                                                
INNER JOIN TBL_VEHICLE_MASTER with (nolock)  on TBL_VEHICLE_MASTER.row_id  =TBL_TEMPOSHEET_HEAD.ts_vehicle2vehicle                                                                
WHERE                          
 len(lre.eway_bill_no)>10                                                                 
AND                          
 EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@ROW_ID,',',1) WHERE [val] = TBL_TEMPOSHEET_HEAD.row_id)                                                                 
AND TBL_TEMPOSHEET_HEAD.ts_from2branch =@BRANCH_ROW_ID                                                  
   and  l.lr_id not in (    select rtrim(ltrim(item)) from dbo.SplitString(                                                  
 (select top 1 right(lr_nos, 1000) from TBL_EXEMPTED_PARTB_FOR_LR ) ,',')                                    
 )                                                        
                                                 
                         
 end                      
                     
 else if (@DOCTYPE='STOCKTRANSFER')                    
 begin                    
 SELECT distinct eway .eway_bill_no,TBL_VEHICLE_MASTER.rto_no,TBL_TRANSFER_HEAD.transferno as doc_id,convert(varchar(10),TBL_TRANSFER_HEAD.transdate,103) as create_date,                                                            
 TBL_TRANSFER_HEAD.row_id,s.State_code,s.state_name,@BranchName as branch_name ,                  
  su.id as staterowid    ,l.lr_created_for2account ,l.lr_created2bus_dept as DeptRowId    , l.row_id as LrRowID,l.lr_id as LrID                                                         
 FROM TBL_TRANSFER_DETAILS                                                              
INNER join tbl_lr_head l with (nolock) on l.row_id =TBL_TRANSFER_DETAILS.transdet2lr_head                       
inner join tbl_lr_ewaybills eway with (nolock) on  eway.lr_id2lr_head =  l.row_id                                                              
INNER join TBL_TRANSFER_HEAD with (nolock) on TBL_TRANSFER_HEAD.row_id =TBL_TRANSFER_DETAILS.transdet2transfer_head                                                               
INNER JOIN TBL_BRANCH with (nolock) on TBL_BRANCH.row_id  =l.lr_created_at2branch                
                                                                        
INNER JOIN TBL_ADDRESS with (nolock) on TBL_BRANCH.br_primary_add2address   =TBL_ADDRESS.row_id                                                               
INNER JOIN TBL_STATE s with (nolock) on s.row_id  =TBL_ADDRESS.address2state                  
inner join TBL_STATEWISEUSERDATA su with (nolock) on  s.row_id =su.STATEROW_ID and l.lr_created2bus_dept=su.dept_row_id and  l.lr_created_for2account= su.company2bus_acc                                                                                  
                                                              
INNER JOIN TBL_VEHICLE_MASTER with (nolock)  on TBL_VEHICLE_MASTER.row_id  =TBL_TRANSFER_HEAD.trans_vehicle2vehicle                                                              
WHERE len(eway.eway_bill_no)>10                                                               
AND EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@ROW_ID,',',1) WHERE [val] = TBL_TRANSFER_HEAD.row_id)                                                               
AND TBL_TRANSFER_HEAD.trans_from_1br2branch =@BRANCH_ROW_ID                                                
 and   l.lr_id not in  (    select rtrim(ltrim(item)) from dbo.SplitString(                                                    
 (select top 1 right(lr_nos, 1000) from TBL_EXEMPTED_PARTB_FOR_LR ) ,',')  )                                                        
                                                
                                                       
                             
 end                      
                   
 else if(@DOCTYPE='BRANCHVASULI')                    
 begin                    
 SELECT distinct e .eway_bill_no,TBL_VEHICLE_MASTER.rto_no,TBL_BRANCH_VASULI.vasuli_no as doc_id,convert(varchar(10),TBL_BRANCH_VASULI.createdatetime,103) as create_date,                                                    
 TBL_BRANCH_VASULI.row_id,s.State_code,s.state_name,@BranchName as branch_name,l.lr_created_for2account ,l.lr_created2bus_dept as DeptRowId,                  
  su.id as staterowid    , l.row_id as LrRowID,l.lr_id as LrID                                                      
 FROM TBL_BRANCHVASULI_DET                                                      
INNER join tbl_lr_head l with (nolock) on l.row_id =TBL_BRANCHVASULI_DET.branchvas_det2lr_head                                                       
INNER join TBL_BRANCH_VASULI with (nolock) on TBL_BRANCH_VASULI.row_id =TBL_BRANCHVASULI_DET.branchvas_det2branchvasuli                                                       
INNER JOIN TBL_BRANCH with (nolock) on TBL_BRANCH.row_id  =l.lr_created_at2branch                                  
 inner join tbl_lr_ewaybills e with (nolock) on e.lr_id2lr_head=l.row_id                                                               
INNER JOIN TBL_ADDRESS with (nolock) on TBL_BRANCH.br_primary_add2address   =TBL_ADDRESS.row_id                                                        
INNER JOIN TBL_STATE s with (nolock) on s.row_id  =TBL_ADDRESS.address2state                
inner join TBL_STATEWISEUSERDATA su with (nolock) on  s.row_id =su.STATEROW_ID and l.lr_created2bus_dept=su.dept_row_id and  l.lr_created_for2account= su.company2bus_acc                                  
   
                                                        
INNER JOIN TBL_VEHICLE_MASTER with (nolock)  on TBL_VEHICLE_MASTER.row_id  =TBL_BRANCH_VASULI.branchvas_vehicle2vehicle                                                      
WHERE len(e.eway_bill_no)>10                                                       
AND EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@ROW_ID,',',1) WHERE [val] = TBL_BRANCH_VASULI.row_id)                                                       
AND TBL_BRANCH_VASULI.branchvas_from2branch =@BRANCH_ROW_ID                                        
     and  l.lr_id not in (    select rtrim(ltrim(item)) from dbo.SplitString(                                                
 (select top 1 right(lr_nos, 1000) from TBL_EXEMPTED_PARTB_FOR_LR ) ,',')                           
 )                                             
                                              
                            
 end                    
                      
  else if (@DOCTYPE='LDM')                    
  begin                    
                               
SELECT distinct e.eway_bill_no,TBL_VEHICLE_MASTER.rto_no,TBL_LDM_HEAD.ldm_no as doc_id,convert(varchar(10),TBL_LDM_HEAD.create_dt,103) as create_date,                                                    
 TBL_LDM_HEAD.row_id,s.State_code,s.state_name,@BranchName as branch_name ,l.lr_created_for2account ,l.lr_created2bus_dept as DeptRowId ,                   
 su.id as staterowid    , l.row_id as LrRowID,l.lr_id as LrID                                
 FROM TBL_LDM_DET                                                    
INNER join tbl_lr_head l with (nolock) on l.row_id =TBL_LDM_DET.ldm_delv2lr_head                                                       
INNER join TBL_LDM_HEAD with (nolock) on TBL_LDM_HEAD.row_id =TBL_LDM_DET.ldm_det2ldm_head                                                       
INNER JOIN TBL_BRANCH with (nolock) on TBL_BRANCH.row_id  =l.lr_created_at2branch                        
   inner join tbl_lr_ewaybills e with (nolock) on e.lr_id2lr_head=l.row_id                                                    
INNER JOIN TBL_ADDRESS with (nolock) on TBL_BRANCH.br_primary_add2address   =TBL_ADDRESS.row_id                                                        
INNER JOIN TBL_STATE s with (nolock) on s.row_id  =TBL_ADDRESS.address2state                
inner join TBL_STATEWISEUSERDATA su with (nolock) on  s.row_id =su.STATEROW_ID and l.lr_created2bus_dept=su.dept_row_id and  l.lr_created_for2account= su.company2bus_acc                                                                                     
   
   
                                                        
INNER JOIN TBL_VEHICLE_MASTER with (nolock)  on TBL_VEHICLE_MASTER.row_id  =TBL_LDM_HEAD.ldm_vehicle2vehicle_master                                                      
WHERE len(e.eway_bill_no)>10                                                       
AND EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@ROW_ID,',',1) WHERE [val] = TBL_LDM_HEAD.row_id)                                                       
AND TBL_LDM_HEAD.ldm_create_br2branch =@BRANCH_ROW_ID                                      
                                                
     and  l.lr_id not in (    select rtrim(ltrim(item)) from dbo.SplitString(                                                
 (select top 1 right(lr_nos, 1000) from TBL_EXEMPTED_PARTB_FOR_LR ) ,',')                                  
 )                                        
                   
  end                                      
                                            
END 
GO


/* ===== USP_VALID_UPTO_DATE_UPDATE_FROM_DLL ===== */
GO
   if exists(select 1 from sys.objects where lower(name) = 'USP_VALID_UPTO_DATE_UPDATE_FROM_DLL' and type = 'P')
begin
   drop procedure USP_VALID_UPTO_DATE_UPDATE_FROM_DLL;
end
GO

CREATE procedure USP_VALID_UPTO_DATE_UPDATE_FROM_DLL-- USP_VALID_UPTO_DATE_UPDATE_FROM_DLL 'UPDATE','301009278611','15/02/2024 11:59:00 PM'      
@Type varchar(100)=null,      
@EwayBillNo varchar(100)=null,      
@ValidUpto varchar(100)=null      
as      
if @Type='FETCH'      
begin   
declare @IsUpdatePartB bit=0;     
select @IsUpdatePartB=convert(bit,isnull(def_value,0))   from tbl_app_config_var where var_name='Con_DLL_IsUpdatePartB'  
select ISNULL (@IsUpdatePartB,0)    as def_value  
end      
if @Type='UPDATE'      
begin      
update tbl_EWAYBILLNOS set validUpto=CONVERT(datetime, @ValidUpto, 103),ValidUptoDate=CONVERT(datetime, @ValidUpto, 103) where ewaybillNo=@EwayBillNo      
end
GO
