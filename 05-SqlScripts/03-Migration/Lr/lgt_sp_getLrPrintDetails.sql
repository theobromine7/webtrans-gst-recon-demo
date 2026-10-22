IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getLrPrintDetails') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getLrPrintDetails;
END
GO

-- lgt_sp_getLrPrintDetails 2093936686
CREATE PROCEDURE lgt_sp_getLrPrintDetails
      @nEntityRowId INT

AS
BEGIN
    SET NOCOUNT ON;

	select
	isnull(lrh.row_id,'') as SrNo,
	isnull(bcst.bus_cust_id,'') as TransporterID,
	isnull(bacc.name,'') as TransporterName,
	isnull(addr.line1,'') 
        + (case 
              When addr.line1 IS NOT NULL AND addr.line2 IS NOT NULL then ' ' 
              Else '' 
           end)
        + isnull(addr.line2,'') as TransporterAddress,
	isnull(bacc.web_address,'') as Transporterweblink,
	isnull(bacc.phone_nos,'')  as TransporterPhoneNo,  
	isnull(bacc.gstin,'') as GSTIN,
	isnull(replace(replace(replace(replace(bacc.terms,
                    '<p>', ''), '</p>', '<br><br>'), '<strong>', ''), '</strong>', ''), '') AS TermsConditions,
	isnull(bacc.pan,'') as PAN,
	isnull(bacc.email_id,'') as EmailId,
	isnull(lrh.lr_id,'') as LRNumber,
	isnull(lrh.creation_dt,'') as Date,
	isnull(vm.rto_no,'') as VehicleNumber,
	isnull(vty.type_id,'') as VehicleType,
	isnull(lrh.reference_no,'') as CINNum,
	isnull(Ihd.lr_id,'') as IndentNumber,
	 isnull((
            select stuff((
                select ', ' + ltrim(rtrim(d.eway_bill_no))
                from TBL_LR_DETAILS d
                where d.lr_details2lr_head = lrh.row_id
                for xml path(''), type
            ).value('.', 'nvarchar(MAX)'), 1, 2, '')
        ), '') as EwayBillNumber,

        '' as LoadingReach,
        '' as UnloadingReach,
        isnull((select top 1 name from tbl_area  where row_id = cona.address2area),'') as DeliveryLocation,

	-- Consignor Details --
	isnull(cor.cust_name,'') as ConsignorName,
	isnull(cora.line1,'') as ConsignorLine1,
	isnull(cora.line2,'') as ConsignorLine2,
	isnull((select top 1 name from  tbl_area a where  a.row_id = cora.address2area),'') as ConsignorArea,
	isnull((Select top 1 state_name from tbl_state a  where a.row_id = cora.address2state),'')  as ConsignorState,
	isnull(cora.pincode,'') as ConsignorPincode,
	isnull(cor.phone_nos,'') as ConsignorPhone,
 	isnull(cor.billing_party_gst_no,'') as ConsignorGSTIN,

	-- Consignee Details -- 
	isnull(con.cust_name,'') as ConsigneeName,
	isnull(cona.line1,'') as ConsigneeLine1,
	isnull(cona.line2,'') as ConsigneeLine2,
	isnull((select top 1 name from  tbl_area a where  a.row_id = cona.address2area),'') as ConsigneeArea,
	isnull((Select top 1 state_name from tbl_state a  where a.row_id = cona.address2state),'')  as ConsigneeState,
	isnull(cona.pincode,'') as ConsigneePincode,
	isnull(con.phone_nos,'') as ConsigneePhone,
	isnull(con.billing_party_gst_no,'') as ConsigneeGSTIN,

	isnull(lrh.invoice_no,'') as InvoiceNo,
	isnull(lrh.remarks,'') as Description,
	 isnull((
            select sum(isnull(ld.item_qty, 0))
            from TBL_LR_DETAILS ld
            where ld.lr_details2lr_head = lrh.row_id
        ), 0) as NetQuantity,
	isnull((
		select sum(isnull(ld.invoice_amt, 0))
		from TBL_LR_DETAILS ld
		where ld.lr_details2lr_head = lrh.row_id
	), 0) as Value,
	0 as Shortage,
	0 as Detention,
	0 as CartonDamage,
	0 as Other,
	isnull(lrh.lr_total_qty,'') as Total,
	0 as Chartage,
	isnull((select sum(item_qty) from TBL_LR_DETAILS where lr_details2lr_head = @nEntityRowId),'') as TotalQuantity,
	isnull((select sum(invoice_amt) from TBL_LR_DETAILS where lr_details2lr_head = @nEntityRowId),'') as TotalInvoiceValue
	
	FROM TBL_LR_HEAD lrh
	left join TBL_INDENT_HEAD Ihd on lrh.indentid2Indent_Head = Ihd.row_id
	left join TBL_VEHICLE_MASTER vm on lrh.lr_vehicle2vehicle = vm.row_id
	left join TBL_VEHICLE_TYPE vty on lrh.lr_vehicle_type2app_elm = vty.row_id
	left join TBL_BUS_CUST bcst on lrh.customer2bus_cust = bcst.row_id
	left join TBL_BUS_CUST cor on lrh.lr_cor2bc_cust = cor.row_id
	left join TBL_ADDRESS cora on cora.party2bus_cust = cor.row_id
	left join TBL_BUS_CUST con On lrh.lr_con2bc_cust = con.row_id
	left join TBL_ADDRESS cona on cona.party2bus_cust = con.row_id
	left join TBL_BRANCH br on lrh.lr_frm2branch = br.row_id
	--left join TBL_BUS_CUST bcst_t on lrh.lr_created_for2account = bcst_t.row_id
	left join TBL_BUS_ACC bacc on lrh.lr_created_for2account = bacc.row_id
	left join TBL_ADDRESS addr on bacc.account2primary_addr = addr.row_id
	where lrh.row_id =  @nEntityRowId;

	-- LR Details
	select item_desc as ItemDescription, isnull(item_qty,'') as Quantity, isnull(invoice_no,'') as InvoiceNo, isnull(invoice_amt,'') as InvoiceValue, isnull(eway_bill_no,'') as EwaybillNo 
	from TBL_LR_DETAILS where lr_details2lr_head = @nEntityRowId
	end; 
	Go