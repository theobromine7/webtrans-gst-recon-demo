/*
	Webtrans migration: booking_register report meta data configurations
	Version: Initial data insert
	Date: 15-Dec-2025,23-12-2025		
*/

-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sReportId varchar(200) = 'booking_register';	 	
declare @nReportRowId int = 0;	
declare @sLogicalSqlId varchar(200) = 'rpt_booking_register';

declare @nReportColumnsRowId int = 0;
declare @sReportUniqueColumn varchar(200) = 'GcNo';	 	-- mostly unique column will be same across all columns variations
declare @sColumnDefinations varchar(8000) = '';

if not exists(select 1 from s_report_config where lower(report_id) = @sReportId) begin
	insert into s_report_config
		(report_id,	report_type, active,	title, logical_sql_id, pageload_method_name, comments, create_date, modify_date)
	values
		(@sReportId,0,1,'Booking Register',@sLogicalSqlId, 'getBookingRegisterPageData',
		'inserted',
		getdate(), getdate());
	print concat(@sReportId, ' configuration data inserted successfully');		
end else begin
	update s_report_config
		set comments = 'updated', modify_date = getdate()
	where lower(report_id) = @sReportId;
	print concat(@sReportId,' configuration data updated successfully');		
end; 

set @nReportRowId = (select row_id from s_report_config where lower(report_id) = @sReportId);	
	
/* version 0 column defination config management */
set @sColumnDefinations = '[
		{ "headerName":"LR NO", "field": "GcNo" },
		{ "headerName":"DATE", "field": "GcDate" },
		{ "headerName":"FROM BRANCH", "field": "FromBranch" },
		{ "headerName":"TO BRANCH", "field": "ToBranch" },
		{ "headerName":"CONSIGNER", "field": "Consignor" },
		{ "headerName":"CONSIGNEE", "field": "Consignee" },
		{ "headerName":"BILLING PARTY", "field": "BillingParty" },
		{ "headerName":"DELIVERY AT", "field": "DeliveryArea" },
		{ "headerName":"DELIVERY PINCODE", "field": "DeliveryPincode" },
		{ "headerName":"QTY", "field": "Quantity" },	 
		{ "headerName":"ACTUAL WT", "field": "Weight" },
		{ "headerName":"CHARGE WT", "field": "ChargedWeight" },	 
		{ "headerName":"INV NO", "field": "InvoiceNos" },
		{ "headerName":"INV VALUE", "field": "InvoiceValue" },
		{ "headerName":"PAY TYPE", "field": "PayType" },
		{ "headerName":"MODE", "field": "transport_mode" },
		{ "headerName":"STATUS", "field": "custom_status" },
		{ "headerName":"POD STATUS WITH DATE", "field": "pod_status" },
		{ "headerName":"LAST STATUS DATE", "field": "last_status_date" },	 
		{ "headerName":"SCHEDULE DATE", "field": "scheduled_date" },
		{ "headerName":"REMARK", "field": "remarks" },
		{ "headerName":"Ref No", "field": "reference_no" }        
	]';

if (select count(*) 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 0) < 1 
begin
	insert into s_report_column_config
		(column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date)
	values
		(@nReportRowId, 0, 1,@sColumnDefinations, @sReportUniqueColumn,
		'DNX orginated colmns made as std version 0', 
		getdate(), getdate());
	
	print 'inserted column definations with version 0 successfully';
end else begin
	set @nReportColumnsRowId = (
		select report_column_config.row_id 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 0);	
		
	update s_report_column_config
		set column_definations = @sColumnDefinations, report_unique_column = @sReportUniqueColumn, modify_date = getdate(), comments = concat(comments, ' updated') 
	where row_id = @nReportColumnsRowId;	
	
	print 'updated column definations with version 0 successfully';
end;	
	
/* version 1 column defination config management */
set @sColumnDefinations = '[
      { "headerName": "Gc Date", "field": "GcDate" },
      { "headerName": "GcNo", "field": "GcNo" }, 
      { "headerName": "Pay Type", "field": "PayType" },
      { "headerName": "Paid Cs", "field": "PaidCs" },
      { "headerName": "Cash Invoice", "field": "CashInvoice" },
      { "headerName": "Cash Invoice Date", "field": "CashInvoiceDate" },
      { "headerName": "From Controlling Branch", "field": "FromCntrBranchName" },
      { "headerName": "From Branch", "field": "FromBranch" },
      { "headerName": "To Controlling Branch", "field": "ToCntrBranchName" },    
      { "headerName": "To Branch", "field": "ToBranch" },
      { "headerName": "Delivery Type", "field": "DeliveryType" },
      { "headerName": "Consignor", "field": "Consignor" },
      { "headerName": "Consignee", "field": "Consignee" },
      { "headerName": "Billing Party", "field": "BillingParty" },
      { "headerName": "Rate", "field": "Rate" },
      { "headerName": "Quantity", "field": "Quantity" },
      { "headerName": "Actual Weight", "field": "ActualWeight" },
      { "headerName": "Charged Weight", "field": "ChargedWeight" },
      { "headerName": "Eway Bill No", "field": "EwayBillNo" },
      { "headerName": "User Name", "field": "UserName" },
      { "headerName": "Quotation No", "field": "QuotationNo" },
      { "headerName": "Invoice Nos", "field": "InvoiceNos" },
      { "headerName": "Item Descriptions", "field": "ItemDescriptions" },
      { "headerName": "Freight", "field": "Freight" },
      { "headerName": "BC", "field": "BC" },
      { "headerName": "Hamali", "field": "Hamali" },
      { "headerName": "Door Delivery", "field": "DoorDel" },
      { "headerName": "Handling", "field": "Handling" },
      { "headerName": "Cartaige", "field": "Cartaige" },
      { "headerName": "Bulky", "field": "Bulky" },
      { "headerName": "Covid", "field": "Covid" },
      { "headerName": "Others", "field": "Others" },
      { "headerName": "Grand Total", "field": "GrandTotal" } ,
	  { "headerName": "Item Desc", "field": "itemdesc" } ,
	  { "headerName": "GC Type", "field": "gctype" } 
	]';

if (select count(*) 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 1) < 1 
begin
	insert into s_report_column_config
		(column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date)
	values
		(@nReportRowId, 1, 0, @sColumnDefinations, @sReportUniqueColumn,
		'BATCO orginated columns made as version 1', 
		getdate(), getdate());
	
	print 'inserted column definations with version 1 successfully';
end else begin
	set @nReportColumnsRowId = (
		select report_column_config.row_id 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 1);	
		
	update s_report_column_config
		set column_definations = @sColumnDefinations, report_unique_column = @sReportUniqueColumn, modify_date = getdate(), comments = concat(comments, ' updated') 
	where row_id = @nReportColumnsRowId;	
	
	print 'updated column definations with version 1 successfully';
end;	
	
/* version 2 column defination config management */
set @sColumnDefinations = '[
		{ "headerName": "GC no","field":"lr_id" },
		{ "headerName": "GC Date","field":"lr_date" },
		{ "headerName": "Ref No","field":"reference_no" },
		{ "headerName": "From Branch","field":"from_branch_name" },
		{ "headerName": "To Branch","field":"to_branch_name" },
		{ "headerName": "Consigner","field":"consigner" },
		{ "headerName": "Consigner GST No","field":"consigner_gst_no" },
		{ "headerName": "Consignee","field":"consignee" },
		{ "headerName": "Consignee GST No","field":"consignee_gst_no" },
		{ "headerName": "Billling Party","field":"billing_party" },
		{ "headerName": "Billing Party GST No","field":"billing_party_gst_no" },
		{ "headerName": "Billing Station","field":"billing_station" },
		{ "headerName": "Sales Executive","field":"sales_executive" },
		{ "headerName": "Coll Type","field":"collection_type" },
		{ "headerName": "Del Type","field":"delivery_type" },
		{ "headerName": "Item Description","field":"item_descriptions" },
		{ "headerName": "Packing Type","field":"packing_type" },
		{ "headerName": "Quantity","field":"total_quantity" },
		{ "headerName": "Weight","field":"total_actual_weight" },
		{ "headerName": "Charged Weight","field":"total_charged_weight" },
		{ "headerName": "GC Amount","field":"gc_amount" },
		{ "headerName": "Deduction","field":"deduction_amount" },
		{ "headerName": "Net Amount","field":"net_amount" },
		{ "headerName": "CGST","field":"cgst_amount" },
		{ "headerName": "SGST","field":"sgst_amount" },
		{ "headerName": "IGST","field":"igst_amount" },
		{ "headerName": "Service Tax","field":"service_tax" },
		{ "headerName": "Invoice Nos","field":"invoice_nos" },
		{ "headerName": "Invoice Value","field":"invoice_value" },
		{ "headerName": "Pay Type","field":"pay_type" },
		{ "headerName": "Eway Bill No","field":"eway_bill_no" },
		{ "headerName": "DS No","field":"ds_id" },
		{ "headerName": "DS Date","field":"ds_date" },
		{ "headerName": "Del Date","field":"pod_upload_date" },
		{ "headerName": "Bill No","field":"bill_no" },
		{ "headerName": "Bill Date","field":"bill_date" },
		{ "headerName": "CS No","field":"cs_no" },
		{ "headerName": "MR No","field":"mr_no" },
		{ "headerName": "Delivery At","field":"delivery_area" },
		{ "headerName": "GC Type","field":"gc_type" },
		{ "headerName": "LCM No","field":"lcm_id" },
		{ "headerName": "LCM Date","field":"lcm_date" },
		{ "headerName": "Gdm Id","field":"gdm_id", "columnDrilldownSpec": { "navigateType": "newtab", "navigateTag": "GdmEntry", "entityRowIdField" : "gdm_row_id", "entityDocIdField": "gdm_id" } },				
		{ "headerName": "TCS No","field":"lhs_no", "columnDrilldownSpec": { "navigateType": "newtab", "navigateTag": "LhsEntry", "entityRowIdField" : "lhs_row_id", "entityDocIdField": "lhs_no" } },
		{ "headerName": "TUR No","field":"tur_no" },
		{ "headerName": "TUR Date","field":"tur_date" },
		{ "headerName": "DRS No","field":"drs_no" },
		{ "headerName": "DRS Date","field":"drs_date" },
		{ "headerName": "DRS Closed No","field":"settlement_no" },
		{ "headerName": "DRS Closed Date","field":"settlement_date" },
		{ "headerName": "User Name","field":"user_name" },
		{ "headerName": "Rec Date","field":"rec_date" },
		{ "headerName": "POD Upload","field":"pod_status" }
	]';

if (select count(*) 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 2) < 1 
begin
	insert into s_report_column_config
		(column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date)
	values
		(@nReportRowId, 2, 0, @sColumnDefinations, @sReportUniqueColumn,
		'CTS orginated columns made as version 2', 
		getdate(), getdate());
	
	print 'inserted column definations with version 2 successfully';
end else begin
	set @nReportColumnsRowId = (
		select report_column_config.row_id 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 2);	
		
	update s_report_column_config
		set column_definations = @sColumnDefinations, report_unique_column = @sReportUniqueColumn, modify_date = getdate(), comments = concat(comments, ' updated') 
	where row_id = @nReportColumnsRowId;	
	
	print 'updated column definations with version 2 successfully';
end;	
	
	/* version 3 column defination config management */
set @sColumnDefinations = '[
      { "headerName": "Gc Date", "field": "GcDate" },
      { "headerName": "Gc No", "field": "GcNo" },
      { "headerName": "From Branch", "field": "FromBranch" },
      { "headerName": "To Branch", "field": "ToBranch" },     
      { "headerName": "Consignor", "field": "Consignor" },
      { "headerName": "Consignee", "field": "Consignee" },
	   { "headerName": "Sales Executive", "field": "SalesExecutive" },
	     { "headerName": "Item Descriptions", "field": "ItemDescriptions" },
		  { "headerName": "Invoice Nos", "field": "InvoiceNos" },
      { "headerName": "Invoice Value", "field": "InvoiceValue" },
	  { "headerName": "User Name", "field": "UserName" },
	    { "headerName": "Quantity", "field": "Quantity" },
      { "headerName": "Actual Weight", "field": "ActualWeight" },
      { "headerName": "Charged Weight", "field": "ChargedWeight" },	  
	  { "headerName": "Pay Type", "field": "PayType" },
	  { "headerName": "Grand Total", "field": "GrandTotal" } ,
	     { "headerName": "From Controlling Branch", "field": "FromCntrBranchName" },
      { "headerName": "To Controlling Branch", "field": "ToCntrBranchName" },
	   { "headerName": "Delivery Type", "field": "DeliveryType" },
      { "headerName": "Billing Party", "field": "BillingParty" },
	  { "headerName": "Rate", "field": "Rate" },    
      { "headerName": "Eway Bill No", "field": "EwayBillNo" },      
      { "headerName": "Quotation No", "field": "QuotationNo" }, 
      { "headerName": "Freight", "field": "Freight" },
      { "headerName": "BC", "field": "BC" },
      { "headerName": "Hamali", "field": "Hamali" },
      { "headerName": "Door Delivery", "field": "DoorDel" },
      { "headerName": "Handling", "field": "Handling" },
      { "headerName": "Cartaige", "field": "Cartaige" },
      { "headerName": "Bulky", "field": "Bulky" },
      { "headerName": "Covid", "field": "Covid" },
      { "headerName": "Others", "field": "Others" },
	  { "headerName": "GC Type", "field": "gctype" } 
	 
	]';

if (select count(*) 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 3) < 1 
begin
	insert into s_report_column_config
		(column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date)
	values
		(@nReportRowId, 3, 0, @sColumnDefinations, @sReportUniqueColumn,
		'NWC orginated columns made as version 3', 
		getdate(), getdate());
	
	print 'inserted column definations with version 3 successfully';
end else begin
	set @nReportColumnsRowId = (
		select report_column_config.row_id 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 3);	
		
	update s_report_column_config
		set column_definations = @sColumnDefinations, report_unique_column = @sReportUniqueColumn, modify_date = getdate(), comments = concat(comments, ' updated') 
	where row_id = @nReportColumnsRowId;	
	
	print 'updated column definations with version 3 successfully';
end;

	
	 

	/* version 4 column defination config management */
set @sColumnDefinations = '[
  { "headerName": "GC Date", "field": "lr_date" },
  { "headerName": "GC No", "field": "lr_id" },
  { "headerName": "From Branch", "field": "from_branch_name" },
  { "headerName": "To Branch", "field": "to_branch_name" },
  { "headerName": "Consignor", "field": "consigner" },
  { "headerName": "Consignor GST No", "field": "consigner_gst_no" },
  { "headerName": "Consignee", "field": "consignee" },
  { "headerName": "Consignee GST No", "field": "consignee_gst_no" },
  { "headerName": "Billing Party", "field": "billing_party" },
  { "headerName": "Billing Party GST No", "field": "billing_party_gst_no" },
  { "headerName": "Delivery At", "field": "delivery_area" },
  
  { "headerName": "LR Type", "field": "gc_type" },
  { "headerName": "Booking State", "field": "booking_state" },
  { "headerName": "Invoice No", "field": "invoice_nos" },
  { "headerName": "Rate", "field": "item_rate" },
  { "headerName": "Quantity", "field": "total_quantity" },
  { "headerName": "Actual Weight", "field": "total_actual_weight" },
  { "headerName": "Charged Weight", "field": "total_charged_weight" },
  { "headerName": "Pay Type", "field": "pay_type" },
  { "headerName": "Freight", "field": "Freight" },
  { "headerName": "Loading Charges", "field": "Lod" },
  { "headerName": "LTD Co Charges", "field": "Ltd" },
  { "headerName": "Other Charges", "field": "Others" },
  { "headerName": "Detention", "field": "Det" },
  { "headerName": "Cross Topay", "field": "Ctp" },
  { "headerName": "Cartage LC", "field": "Car" },
  { "headerName": "Unloading Charges", "field": "Unl" },
  { "headerName": "FOV", "field": "Fov" },
  { "headerName": "COD Amount", "field": "Cod" },
  { "headerName": "LR Charges", "field": "Stt" },
  { "headerName": "Godown Collection", "field": "Gcc" },
  { "headerName": "Crane Charges", "field": "Crn" },
  { "headerName": "Fuel Charges", "field": "Fcg" },
  { "headerName": "Door Delivery", "field": "DoorDel" },
  { "headerName": "Collection Charges", "field": "Ccl" },
  { "headerName": "Sub Total", "field": "SubTotal" },
  { "headerName": "CGST", "field": "cgst_amount" },
  { "headerName": "SGST", "field": "sgst_amount" },
  { "headerName": "IGST", "field": "igst_amount" },
  { "headerName": "Grand Total", "field": "grand_total" },
  { "headerName": "Item Description", "field": "item_descriptions" },
  { "headerName": "Pack Type", "field": "packing_type" },
  { "headerName": "User Name", "field": "user_name" }
]';

if (select count(*) 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 4) < 1 
begin
	insert into s_report_column_config
		(column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date)
	values
		(@nReportRowId, 4, 0, @sColumnDefinations, @sReportUniqueColumn,
		'JTPL orginated columns made as version 4', 
		getdate(), getdate());
	
	print 'inserted column definations with version 4 successfully';
end else begin
	set @nReportColumnsRowId = (
		select report_column_config.row_id 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 4);	
		
	update s_report_column_config
		set column_definations = @sColumnDefinations, report_unique_column = @sReportUniqueColumn, modify_date = getdate(), comments = concat(comments, ' updated') 
	where row_id = @nReportColumnsRowId;	
	
	print 'updated JTPL column definations with version 4 successfully';
end;
go

