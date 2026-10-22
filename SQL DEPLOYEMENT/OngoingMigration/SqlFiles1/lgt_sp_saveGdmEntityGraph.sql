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
