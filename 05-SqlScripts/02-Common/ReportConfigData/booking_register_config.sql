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
        { "headerName":"Cn Status", "field": "Cn_Status" },
		{ "headerName":"Cn No", "field": "CNNo" },
		{ "headerName":"Cn Date", "field": "CNDate" }, 
		{ "headerName":"Loading Point", "field": "Loading_Point" },
		{ "headerName":"Destination", "field": "Destination" },
		{ "headerName":"Distance", "field": "Distance" },
		
		{ "headerName":"Vehical Horse Number", "field": "vehicle_horse_number" },
		{ "headerName":"Trailer Number", "field": "trailer_number" },
		{ "headerName":"Vehical Capacity", "field": "vehical_capacity" },
		{ "headerName":"Driver Name", "field": "driver_name" },
		{ "headerName":"Driver Passport", "field": "driver_passport" },
		{ "headerName":"Driver License", "field": "Driving_Liscense" },
		{ "headerName":"Driver Number", "field": "driver_contact" },
		{ "headerName":"Product Name", "field": "Product_name" },
		{ "headerName":" Weight", "field": "offload_wt" },
		{ "headerName":" Quantity", "field": "offload_qty" },
		{ "headerName":" Unit", "field": "Unit" }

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
		(@nReportRowId, 0, 0,@sColumnDefinations, @sReportUniqueColumn,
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
		{ "headerName": "POD Upload","field":"pod_status" },
		{ "headerName": "Booking Type","field":"Booking_type" },
		
		{ "headerName": "Short Qty","field":"Short_Qty" },
		{ "headerName": "Extra Qty","field":"Extra_Qty" }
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


	/* version 5 column defination config management */
set @sColumnDefinations =  '[
  { "headerName": "GC No", "field": "lr_id" },
  { "headerName": "Date", "field": "lr_date" },
  { "headerName": "Booking Time", "field": "booking_time" },

  { "headerName": "From Branch", "field": "from_branch_name" },
  { "headerName": "To Branch", "field": "to_branch_name" },

  { "headerName": "Consigner", "field": "consigner" },
  { "headerName": "Consigner GST No", "field": "consigner_gst_no" },

  { "headerName": "Consignee", "field": "consignee" },
  { "headerName": "Consignee GST No", "field": "consignee_gst_no" },

  { "headerName": "Billing Party", "field": "billing_party" },
  { "headerName": "Billing Party GST No", "field": "billing_party_gst_no" },

  { "headerName": "LR Type", "field": "gc_type" },
  { "headerName": "Collection Type", "field": "collection_type" },
  { "headerName": "Delivery Type", "field": "delivery_type" },

  { "headerName": "Collection At", "field": "collection_at" },
  { "headerName": "Delivery At", "field": "delivery_area" },
  { "headerName": "Delivery Date", "field": "delivery_date" },

  { "headerName": "DRS Number", "field": "drs_no" },
  { "headerName": "Vehicle Number", "field": "vehicle_number" },

  { "headerName": "Invoice No", "field": "invoice_nos" },
  { "headerName": "Invoice Date", "field": "invoicedate" },
  { "headerName": "Invoice Value", "field": "invoice_value" },

  { "headerName": "Rate", "field": "item_rate" },
  { "headerName": "Quantity", "field": "total_quantity" },
  { "headerName": "Actual Weight", "field": "total_actual_weight" },
  { "headerName": "Chargeable Weight", "field": "total_charged_weight" },

  { "headerName": "Pay Type", "field": "pay_type" },

  { "headerName": "Freight", "field": "Freight" },
  { "headerName": "Handling Charges", "field": "Handling_chg" },
  { "headerName": "Loading Charges", "field": "Loading_Chg" },
  { "headerName": "Doc Charges", "field": "Doc_Chg" },
  { "headerName": "Unloading Charges", "field": "Unloading_Chg" },
  { "headerName": "Service Charges", "field": "Service_chg" },
  { "headerName": "Other Charges", "field": "Others_Chg" },

  { "headerName": "Door Delivery", "field": "Door_Del" },
  { "headerName": "Door Collection", "field": "Door_Coll" },
  { "headerName": "Eway Bill Charges", "field": "Eway_Bill_Chg" },
  { "headerName": "FOV", "field": "FOV" },
  { "headerName": "CGST", "field": "CGST" },
  { "headerName": "SGST", "field": "SGST" },
  { "headerName": "IGST", "field": "IGST" },
  { "headerName": "Grand Total", "field": "grand_total" },

  { "headerName": "Item Description", "field": "item_descriptions" },
  { "headerName": "Pack Type", "field": "packing_type" },
  { "headerName": "User Name", "field": "user_name" },

  { "headerName": "Expected Delivery Days", "field": "expecteddeldays" },
  { "headerName": "Arrived At Destination Date", "field": "arratdestdate" },
  { "headerName": "Expected Delivery Date", "field": "expecteddeldate" },
  { "headerName": "Delay Days", "field": "delaydays" },

  { "headerName": "Delivery MR No", "field": "mr_no" },
  { "headerName": "Delivery MR Date", "field": "delmrdate" },

  { "headerName": "Gatepass No", "field": "gatepassno" },
  { "headerName": "Gatepass Date", "field": "gatepassdate" },

  { "headerName": "Bill No", "field": "bill_no" },
  { "headerName": "Bill Date", "field": "bill_date" },

  { "headerName": "Indent Agent", "field": "indent_agent" }
]';
set @nReportRowId = (select row_id from s_report_config where lower(report_id) = @sReportId);
if (select count(*) 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 5) < 1 
begin
	insert into s_report_column_config
		(column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date)
	values
		(@nReportRowId, 5, 0, @sColumnDefinations, @sReportUniqueColumn,
		'Rajkamal orginated columns made as version 5', 
		getdate(), getdate());
	
	print 'inserted column definations with version 4 successfully';
end else begin
	set @nReportColumnsRowId = (
		select report_column_config.row_id 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 5);	
		
	update s_report_column_config
		set column_definations = @sColumnDefinations, report_unique_column = @sReportUniqueColumn, modify_date = getdate(), comments = concat(comments, ' updated') 
	where row_id = @nReportColumnsRowId;	
	
	print 'updated Rajkamal column definations with version 5 successfully';
end;

/* version 6 column defination config management */
set @sColumnDefinations = '[
  { "headerName": "Sr No", "field": "gc_row_id" },
  { "headerName": "GC No", "field": "lr_id" },
  { "headerName": "Date", "field": "lr_date" },

  { "headerName": "Arrival Date", "field": "arrival_date" },
  { "headerName": "Delivery Date", "field": "pod_upload_date" },

  { "headerName": "Transport Mode", "field": "gc_type" },
  { "headerName": "State", "field": "booking_state" },

  { "headerName": "From Branch", "field": "from_branch_name" },
  { "headerName": "Consignor Pincode", "field": "consignor_pincode" },

  { "headerName": "To Branch", "field": "to_branch_name" },
  { "headerName": "Delivery City", "field": "delivery_city" },
  { "headerName": "Consignee Pincode", "field": "consignee_pincode" },
  { "headerName": "City", "field": "city" },

  { "headerName": "Consignor", "field": "consigner" },
  { "headerName": "Consignor GST No", "field": "consigner_gst_no" },

  { "headerName": "Consignee", "field": "consignee" },
  { "headerName": "Consignee GST No", "field": "consignee_gst_no" },

  { "headerName": "Billing Party", "field": "billing_party" },
  { "headerName": "Billing Party GST No", "field": "billing_party_gst_no" },

  { "headerName": "Sales Executive", "field": "sales_executive" },

  { "headerName": "LR Type", "field": "gc_type" },
  { "headerName": "Collection Type", "field": "collection_type" },
  { "headerName": "Delivery Type", "field": "delivery_type" },

  { "headerName": "Provider", "field": "provider" },

  { "headerName": "Invoice No", "field": "invoice_nos" },
  { "headerName": "Invoice Date", "field": "invoice_date" },
  { "headerName": "Invoice Value", "field": "invoice_value" },

  { "headerName": "Rate", "field": "item_rate" },
  { "headerName": "Qty", "field": "total_quantity" },
  { "headerName": "Weight", "field": "total_actual_weight" },
  { "headerName": "Actual Weight", "field": "total_actual_weight" },
  { "headerName": "Chargeable Weight", "field": "total_charged_weight" },

  { "headerName": "Pay Type", "field": "pay_type" },

  { "headerName": "Freight", "field": "Freight" },
  { "headerName": "Door Collection", "field": "Door_Coll" },
  { "headerName": "Door Delivery", "field": "Door_Del" },
  { "headerName": "Others Charges", "field": "Others_Chg" },

  { "headerName": "Tax Amount", "field": "tax_amount" },
  { "headerName": "CGST", "field": "CGST" },
  { "headerName": "SGST", "field": "SGST" },
  { "headerName": "IGST", "field": "IGST" },

  { "headerName": "Grand Total", "field": "grand_total" },

  { "headerName": "Item Description", "field": "item_descriptions" },
  { "headerName": "Pack Type", "field": "packing_type" },
  { "headerName": "User Name", "field": "user_name" },

  { "headerName": "Grand Total (Again)", "field": "grand_total" },
  { "headerName": "Sale Amount", "field": "sale_amount" },
  { "headerName": "Unbilled Amount", "field": "unbilled_amount" },
  { "headerName": "Deduction", "field": "deduction_amount" },
  { "headerName": "Booking Amount", "field": "gc_amount" },

  { "headerName": "Gatepass No", "field": "gatepassno" },
  { "headerName": "Gatepass Date", "field": "gatepassdate" },

  { "headerName": "Bill No", "field": "bill_no" },
  { "headerName": "Bill Date", "field": "bill_date" },

  { "headerName": "DRS No", "field": "drs_no" },

  { "headerName": "POD Upload", "field": "pod_status" },
  { "headerName": "POD Upload Date", "field": "pod_upload_date" },

  { "headerName": "Settlement No", "field": "settlement_no" },
  { "headerName": "Settlement Date", "field": "settlement_date" },

  { "headerName": "Mode Of Payment", "field": "payment_mode" },
  { "headerName": "Bank Name", "field": "bank_name" },

  { "headerName": "Special Remarks", "field": "remarks" }
]';

if (select count(*) 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 6) < 1 
begin
	insert into s_report_column_config
		(column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date)
	values
		(@nReportRowId, 6, 0, @sColumnDefinations, @sReportUniqueColumn,
		'Pragati orginated columns made as version 6', 
		getdate(), getdate());
	
	print 'inserted column definations with version 6 successfully';
end else begin
	set @nReportColumnsRowId = (
		select report_column_config.row_id 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 6);	
		
	update s_report_column_config
		set column_definations = @sColumnDefinations, report_unique_column = @sReportUniqueColumn, modify_date = getdate(), comments = concat(comments, ' updated') 
	where row_id = @nReportColumnsRowId;	
	
	print 'updated Pragati column definations with version 6 successfully';
end;


/* version 7 column defination config management */
set @sColumnDefinations =  '[
  { "headerName": "GC Date", "field": "lr_date" },
  { "headerName": "GC No", "field": "lr_id" },
  { "headerName": "GDM No", "field": "gdm_id" },
  { "headerName": "GDM Date", "field": "ds_date" },

  { "headerName": "Cash Invoice", "field": "cs_no" },
  { "headerName": "Cash Invoice Date", "field": "bill_date" },

  { "headerName": "From Dept", "field": "from_dept" },
  { "headerName": "From Branch", "field": "from_branch_name" },
  { "headerName": "To Dept", "field": "to_dept" },
  { "headerName": "To Branch", "field": "to_branch_name" },

  { "headerName": "Delivery Type", "field": "delivery_type" },

  { "headerName": "Consignor", "field": "consigner" },
  { "headerName": "Consignee", "field": "consignee" },
  { "headerName": "Billing Party", "field": "billing_party" },

  { "headerName": "Invoice No", "field": "invoice_nos" },
  { "headerName": "Rate", "field": "item_rate" },

  { "headerName": "Quantity", "field": "total_quantity" },
  { "headerName": "Weight", "field": "total_actual_weight" },

  { "headerName": "Pay Type", "field": "pay_type" },

  { "headerName": "Freight", "field": "Freight" },
  { "headerName": "BC", "field": "Loading_Chg" },
  { "headerName": "Hamali", "field": "Hamali" },
  { "headerName": "Door Delivery", "field": "Door_Del" },
  { "headerName": "Handling", "field": "Handling_chg" },
  { "headerName": "Cartage", "field": "Unloading_Chg" },

  { "headerName": "Online Charges", "field": "Service_chg" },
  { "headerName": "Door Collection", "field": "Door_Coll" },
  { "headerName": "Article Charges", "field": "Doc_Chg" },
  { "headerName": "Value Sur Charges", "field": "FOV" },
  { "headerName": "Crossing Charges", "field": "SubTotal" },
  { "headerName": "ReBooking Charges", "field": "RBC_Chg" },
  { "headerName": "POD Charges", "field": "POD_Chg" },
  { "headerName": "Eway Charges", "field": "Eway_Bill_Chg" },

  { "headerName": "CGST", "field": "CGST" },
  { "headerName": "SGST", "field": "SGST" },
  { "headerName": "IGST", "field": "IGST" },

  { "headerName": "Others", "field": "Others_Chg" },
  { "headerName": "Grand Total", "field": "grand_total" },

  { "headerName": "Item Description", "field": "item_descriptions" },
  { "headerName": "User Name", "field": "user_name" }
]';

if (select count(*) 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 7) < 1 
begin
	insert into s_report_column_config
		(column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date)
	values
		(@nReportRowId, 7, 0, @sColumnDefinations, @sReportUniqueColumn,
		'Jaypee orginated columns made as version 7', 
		getdate(), getdate());
	
	print 'inserted column definations with version 7 successfully';
end else begin
	set @nReportColumnsRowId = (
		select report_column_config.row_id 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 7);	
		
	update s_report_column_config
		set column_definations = @sColumnDefinations, report_unique_column = @sReportUniqueColumn, modify_date = getdate(), comments = concat(comments, ' updated') 
	where row_id = @nReportColumnsRowId;	
	
	print 'updated jaypee column definations with version 7 successfully';
end;
/* version 8 column defination config management */
set @sColumnDefinations =  '[
  { "headerName": "GC Date", "field": "lr_date" },
  { "headerName": "GC Time", "field": "booking_time" },
  { "headerName": "API Entry Date", "field": "lr_date_api" },

  { "headerName": "GC No", "field": "lr_id" },
  { "headerName": "FR Reference No", "field": "reference_no" },

  { "headerName": "From CB", "field": "from_cntr_branch_name" },
  { "headerName": "From Branch", "field": "from_branch_name" },
  { "headerName": "To CB", "field": "to_cntr_branch_name" },
  { "headerName": "To Branch", "field": "to_branch_name" },

  { "headerName": "Consignor", "field": "consigner" },
  { "headerName": "Consignee", "field": "consignee" },

  { "headerName": "Area", "field": "collection_at" },
  { "headerName": "Delivery City", "field": "delivery_city" },
  { "headerName": "Delivery District", "field": "delivery_district" },

  { "headerName": "Consignee Contact", "field": "consignee_con" },

  { "headerName": "Billing Party", "field": "billing_party" },

  { "headerName": "Invoice No", "field": "invoice_nos" },
  { "headerName": "Invoice Value", "field": "invoice_value" },
  { "headerName": "Gross Value", "field": "gross_total" },

  { "headerName": "Rate", "field": "item_rate" },
  { "headerName": "Quantity", "field": "total_quantity" },
  { "headerName": "Weight", "field": "total_actual_weight" },
  { "headerName": "Charge Weight", "field": "total_charged_weight" },

  { "headerName": "Pay Type", "field": "pay_type" },

  { "headerName": "Freight", "field": "Freight" },
  { "headerName": "BC", "field": "BC_Chg" },
  { "headerName": "Hamali", "field": "Hamali" },
  { "headerName": "Door Delivery", "field": "Door_Del" },
  

  { "headerName": "Others", "field": "Others_Chg" },

  { "headerName": "Grand Total", "field": "grand_total" },

  { "headerName": "Item Description", "field": "item_descriptions" },
  { "headerName": "GC Type", "field": "gc_type" },
 

  { "headerName": "Eway Bill No", "field": "eway_bill_no" },

  { "headerName": "User ID", "field": "user_name" },

  { "headerName": "Consignor Address", "field": "consigner_addr" },
  { "headerName": "Consignee Address", "field": "consignee_addr" },
  { "headerName": "Billing Party Address", "field": "billing_party_addr" },

  { "headerName": "Delivery Type", "field": "delivery_type" },

  { "headerName": "Status", "field": "status" },
  { "headerName": "Special Remarks", "field": "remarks" },

  { "headerName": "POD Uploaded", "field": "pod_status" },
  { "headerName": "POD Upload Date", "field": "pod_upload_date" },


  { "headerName": "To Pay Amount", "field": "net_amount" },
  { "headerName": "Paid Amount", "field": "gc_amount" },

  { "headerName": "DRS No", "field": "drs_no" },

  { "headerName": "Settlement No", "field": "settlement_no" },
  { "headerName": "Settlement Date", "field": "settlement_date" },
  { "headerName": "Settlement Status", "field": "payment_mode" },

  { "headerName": "Reason", "field": "reason" },
  { "headerName": "LR Approve User", "field": "approval_user_name" }
]';

if (select count(*) 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and lower(report_config.report_id) = @sReportId
		and report_column_config.version = 8) < 1 
begin
	insert into s_report_column_config
		(column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date)
	values
		(@nReportRowId, 8, 0, @sColumnDefinations, @sReportUniqueColumn,
		'SVL booking register as version 8', 
		getdate(), getdate());
	
	print 'inserted SVL column definations with version 8 successfully';
end 
else 
begin
	set @nReportColumnsRowId = (
		select report_column_config.row_id 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and lower(report_config.report_id) = @sReportId
		and report_column_config.version = 8);	
		
	update s_report_column_config
		set column_definations = @sColumnDefinations, 
			report_unique_column = @sReportUniqueColumn, 
			modify_date = getdate(), 
			comments = concat(comments, ' updated') 
	where row_id = @nReportColumnsRowId;	
	
	print 'updated SVL column definations with version 8 successfully';
end;
/* version 9 column defination config management */
set @sColumnDefinations =  '[
  { "headerName": "GC No", "field": "lr_id" },
  { "headerName": "Date", "field": "lr_date" },
  { "headerName": "Booking Time", "field": "booking_time" },

  { "headerName": "From Branch", "field": "from_branch_name" },
  { "headerName": "To Branch", "field": "to_branch_name" },

  { "headerName": "Consigner", "field": "consigner" },
  { "headerName": "Consigner GST No", "field": "consigner_gst_no" },

  { "headerName": "Consignee", "field": "consignee" },
  { "headerName": "Consignee GST No", "field": "consignee_gst_no" },

  { "headerName": "Billing Party", "field": "billing_party" },
  { "headerName": "Billing Party GST No", "field": "billing_party_gst_no" },

  { "headerName": "LR Type", "field": "gc_type" },
  { "headerName": "Collection Type", "field": "collection_type" },
  { "headerName": "Delivery Type", "field": "delivery_type" },

  { "headerName": "Invoice No", "field": "invoice_nos" },
  { "headerName": "Invoice Date", "field": "invoicedate" },
  { "headerName": "Invoice Value", "field": "invoice_value" },

  { "headerName": "Rate", "field": "item_rate" },
  { "headerName": "Qty", "field": "total_quantity" },
  { "headerName": "Weight", "field": "total_actual_weight" },

  { "headerName": "Pay Type", "field": "pay_type" },

  { "headerName": "Freight", "field": "Freight" },
  { "headerName": "Loading Charges", "field": "Loading_Chg" },
  { "headerName": "Doc Charges", "field": "Doc_Chg" },
  { "headerName": "Unloading Charges", "field": "Unloading_Chg" },
  { "headerName": "Service Charges", "field": "Service_chg" },
  { "headerName": "Other Charges", "field": "Others_Chg" },

  { "headerName": "Door Delivery", "field": "Door_Del" },
  { "headerName": "Door Collection", "field": "Door_Coll" },
  { "headerName": "Eway Bill Charges", "field": "Eway_Bill_Chg" },
  { "headerName": "FOV", "field": "FOV" },

  { "headerName": "CGST", "field": "CGST" },
  { "headerName": "SGST", "field": "SGST" },
  { "headerName": "IGST", "field": "IGST" },

  { "headerName": "Grand Total", "field": "grand_total" },

  { "headerName": "Item Description", "field": "item_descriptions" },
  { "headerName": "Pack Type", "field": "packing_type" },
  { "headerName": "User Name", "field": "user_name" },

  { "headerName": "Grand Total (Again)", "field": "grand_total" },
  { "headerName": "Sale Amount", "field": "sale_amount" },
  { "headerName": "Unbilled Amount", "field": "unbilled_amount" },
  { "headerName": "Deduction", "field": "deduction_amount" },
  { "headerName": "Booking Amount", "field": "gc_amount" },

  { "headerName": "Expected Delivery Days", "field": "expecteddeldays" },
  { "headerName": "Expected Delivery Date", "field": "expecteddeldate" },
  { "headerName": "Arrived At Destination Date", "field": "arratdestdate" },
  { "headerName": "Delay Days", "field": "delaydays" },

  { "headerName": "Delivery MR No", "field": "mr_no" },
  { "headerName": "Delivery MR Date", "field": "delmrdate" },

  { "headerName": "Bill No", "field": "bill_no" },
  { "headerName": "Bill Date", "field": "bill_date" }
]';

if (select count(*) 
    from s_report_config report_config, s_report_column_config report_column_config
    where report_column_config.column_config2report = report_config.row_id
    and lower(report_config.report_id) = @sReportId
    and report_column_config.version = 9) < 1 
begin
    insert into s_report_column_config
        (column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date)
    values
        (@nReportRowId, 9, 0, @sColumnDefinations, @sReportUniqueColumn,
        'Bhavna version 9', 
        getdate(), getdate());

    print 'inserted Bhavna column definations with version 9 successfully';
end 
else 
begin
    set @nReportColumnsRowId = (
        select report_column_config.row_id 
        from s_report_config report_config, s_report_column_config report_column_config
        where report_column_config.column_config2report = report_config.row_id
        and lower(report_config.report_id) = @sReportId
        and report_column_config.version = 9);    

    update s_report_column_config
    set column_definations = @sColumnDefinations,
        report_unique_column = @sReportUniqueColumn,
        modify_date = getdate(),
        comments = concat(comments, ' updated')
    where row_id = @nReportColumnsRowId;

    print 'updated Bhavna column definations with version 9 successfully';
end;

/* version 10 column defination config management */

set @nReportRowId = (select row_id from s_report_config where lower(report_id) = @sReportId);	

set @sColumnDefinations =  '[      
{ "headerName": "Date", "field": "date" },    
{ "headerName": "Vehicle No", "field": "vehicle_no" },
{ "headerName": "Driver No.", "field": "driver_no" },        
{ "headerName": "Type Vehicle", "field": "type_vehicle" },
{ "headerName": "From", "field": "collection_at" },    
{ "headerName": "Destination", "field": "delivery_area" }, 
{ "headerName": "Container No", "field": "container_no" }, 
{ "headerName": "Lr No", "field": "lr_no", "columnDrilldownSpec": { "navigateType": "newtab", "navigateTag": "LrEntry", "entityRowIdField" : "gc_row_id", "entityDocIdField": "lr_no" } },       
{ "headerName": "Po No", "field": "po_no" }, 
{ "headerName": "Scn No.", "field": "scn_no" },  
{ "headerName": "Rrl No", "field": "rrl_no" }, 
{ "headerName": "Tcn No", "field": "tcn_no" }, 
{ "headerName": "Indent No.", "field": "indent_no" }, 
{ "headerName": "JOB NO /IC NO", "field": "job_no" }, 
{ "headerName": "Item Qty", "field": "total_quantity" },    
{ "headerName": "Weight", "field": "total_actual_weight" },   
{ "headerName": "Boe No", "field": "boe_no" }, 
{ "headerName": "Boe Date", "field": "be_date" },
{ "headerName": "Consignor", "field": "consigner" },    
{ "headerName": "Consignee", "field": "consignee" },  
{ "headerName": "Ewaybill", "field": "eway_bill_no" },  
{ "headerName": "Cntr Validity Date", "field": "cntr_validy_dt" },            
{ "headerName": "User", "field": "user_name" }    ]';


--select * from s_report_config
if (select count(*) 
    from s_report_config report_config, s_report_column_config report_column_config
    where report_column_config.column_config2report = report_config.row_id
    and lower(report_config.report_id) = @sReportId
    and report_column_config.version = 10) < 1 

begin
--select* from  s_report_column_config where comments='BD Transport version 10'
--update  s_report_column_config set row_id=77 where comments='BD Transport version 10'
--set @nReportRowId = (select row_id from s_report_column_config where lower(report_id) = @sReportId);
print 'BD TESTING'
declare @row_id int
set @row_id=(select max(row_id)+1 from s_report_column_config)
print @row_id
print @nReportRowId
    insert into s_report_column_config
        (column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date)
    values
        (@nReportRowId, 10, 0, @sColumnDefinations, @sReportUniqueColumn,
        'BD Transport version 10', 
        getdate(), getdate());

    print 'inserted BD Transport column definations with version 10 successfully';
end 
else 
begin

    set @nReportColumnsRowId = (
        select report_column_config.row_id 
        from s_report_config report_config, s_report_column_config report_column_config
        where report_column_config.column_config2report = report_config.row_id
        and lower(report_config.report_id) = @sReportId
        and report_column_config.version = 10);    

    update s_report_column_config
    set column_definations = @sColumnDefinations,
        report_unique_column = @sReportUniqueColumn,
        modify_date = getdate(),
        comments = concat(comments, ' updated')
    where row_id = @nReportColumnsRowId;

    print 'updated BD Transport column definations with version 10 successfully';
end;
go

