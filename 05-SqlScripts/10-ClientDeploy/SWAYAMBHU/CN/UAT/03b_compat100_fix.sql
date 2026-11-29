/* SWAYAMBHUUAT re-run file. 03_sps.sql already contains these versions; run this one if 03 was
   executed before 2026-10-15 15:10.
   - lgt_sp_ResolveEwayBillEntities: the database is at compatibility level 100 (SQL 2008), so OPENJSON
     (needs 130) and TRY_CONVERT (needs 110) are replaced by JSON_VALUE / JSON_QUERY and an ISDATE guard.
   - lgt_sp_SelectVehicleNumber: STRING_SPLIT (needs 130) replaced by a LIKE test; THROW with a severity
     as its error number replaced by RAISERROR.
   - lgt_sp_lr_getSearchBrowseResult: the fixed 2023-01-01 floor now applies only when no From date is
     passed, so the CN list's date range can reach older CNs (Chakan's last CN is from 2020). */
-- ===== lgt_sp_ResolveEwayBillEntities  (05-SqlScripts)
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_ResolveEwayBillEntities') and type = 'P')
begin
   drop procedure lgt_sp_ResolveEwayBillEntities;
end

go

/*
	lgt_sp_ResolveEwayBillEntities

	Takes the Data node of an /api/ExternalAPI/GetEwayBill response and turns the
	free-text party names the portal returns into the Code + Text object
	references the CN Entry screen binds to. Item product names are returned as
	PartNo values and are deliberately not inserted into an item master.

	Consignor and consignee are matched on GSTIN first (that is the only value the
	portal guarantees is stable), then on trimmed name. A party that matches
	nothing is created in tbl_bus_cust with its address in tbl_address, both
	stamped IsAutoCreatedFromEway = 1 so these rows stay separable from the ones a
	human keyed in.

	Returns two result sets:
	  1. one head row
	  2. one row per ItemList entry

	@json is serialized PascalCase, matching EwayBillUtility.Core's EwayBillDetails.

	-- exec lgt_sp_ResolveEwayBillEntities '{"EwayBillNo":"242212276606"}', 268435457, 268436362, 1
*/
create procedure lgt_sp_ResolveEwayBillEntities
(
	@json nvarchar(max),
	@nBusAccRowId int,
	@nLoginBranchRowId int = 0,
	@lCreateMissingParties bit = 1
)
as
set nocount on;
begin try

	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint;

	declare @nActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');
	declare @dNow datetime2 = sysdatetime();

	/* A party arriving from an eway bill is a walk-in until someone reviews it, so
	   it is created as WALK-IN_ENQ.

	   bc_type2app_elm has to hold a real tbl_app_list_elm row:
	   lgt_sp_Select_ConsignorParty and its consignee twin INNER JOIN that table,
	   so a party created with a null type is stored correctly and is still
	   invisible in every consignor / consignee combo - which looks exactly like
	   the insert never happened.

	   The elm_ref is looked up directly as well as through the CUSTOMER_TYPES
	   list, because the list that owns this element is not named CUSTOMER_TYPES in
	   every deployment. */
	declare @nAutoPartyTypeRowId int = dbo.rwf_fn_getAppListElmRowId('CUSTOMER_TYPES','WALK-IN_ENQ.');

	if @nAutoPartyTypeRowId <= 0
	begin
		select top (1) @nAutoPartyTypeRowId = e.row_id
		from tbl_app_list_elm e
		where ltrim(rtrim(isnull(e.elm_ref,''))) = 'WALK-IN_ENQ.'
		order by e.row_id;
	end;

	/* Last resort: whatever the parties already on this account use, which is by
	   definition a value the combos accept. */
	if isnull(@nAutoPartyTypeRowId, 0) <= 0
	begin
		select top (1) @nAutoPartyTypeRowId = bc.bc_type2app_elm
		from tbl_bus_cust bc
		inner join tbl_app_list_elm e on bc.bc_type2app_elm = e.row_id
		where bc.cust_belongs2bus_ac = @nBusAccRowId
		group by bc.bc_type2app_elm
		order by count(*) desc;
	end;

	if isnull(@nAutoPartyTypeRowId, 0) <= 0 set @nAutoPartyTypeRowId = null;

	----------------------------------------------------------------------------
	-- 1. Shred the head
	----------------------------------------------------------------------------
	declare
		@sEwayBillNo varchar(30), @sEwayBillDate varchar(40), @sValidUpto varchar(40),
		@sDocNo varchar(50), @sDocDate varchar(40),
		@nTotInvValue float,
		@sFromGstin varchar(50), @sFromTrdName varchar(200),
		@sFromAddr1 varchar(500), @sFromAddr2 varchar(500),
		@sFromPlace varchar(200), @sFromPincode varchar(10),
		@sToGstin varchar(50), @sToTrdName varchar(200),
		@sToAddr1 varchar(500), @sToAddr2 varchar(500),
		@sToPlace varchar(200), @sToPincode varchar(10),
		@sTransporterId varchar(50), @sTransporterName varchar(200),
		@sVehicleNo varchar(50), @sStatus varchar(50);

	/* json_value, not openjson ... with: openjson needs database compatibility
	   level 130, and older client databases (WEBTRANS_SWAYAMBHUUAT is 100) reject
	   the whole procedure. json_value works at any level. */
	select
		@sEwayBillNo = ltrim(rtrim(isnull(json_value(@json, '$.EwayBillNo'),''))),
		@sEwayBillDate = json_value(@json, '$.EwayBillDate'),
		@sValidUpto = json_value(@json, '$.ValidUpto'),
		@sDocNo = ltrim(rtrim(isnull(json_value(@json, '$.DocNo'),''))),
		@sDocDate = json_value(@json, '$.DocDate'),
		@nTotInvValue = cast(json_value(@json, '$.TotInvValue') as float),
		@sFromGstin = upper(ltrim(rtrim(isnull(json_value(@json, '$.FromGstin'),'')))),
		@sFromTrdName = ltrim(rtrim(isnull(json_value(@json, '$.FromTrdName'),''))),
		@sFromAddr1 = ltrim(rtrim(isnull(json_value(@json, '$.FromAddr1'),''))),
		@sFromAddr2 = ltrim(rtrim(isnull(json_value(@json, '$.FromAddr2'),''))),
		@sFromPlace = ltrim(rtrim(isnull(json_value(@json, '$.FromPlace'),''))),
		@sFromPincode = ltrim(rtrim(isnull(json_value(@json, '$.FromPincode'),''))),
		@sToGstin = upper(ltrim(rtrim(isnull(json_value(@json, '$.ToGstin'),'')))),
		@sToTrdName = ltrim(rtrim(isnull(json_value(@json, '$.ToTrdName'),''))),
		@sToAddr1 = ltrim(rtrim(isnull(json_value(@json, '$.ToAddr1'),''))),
		@sToAddr2 = ltrim(rtrim(isnull(json_value(@json, '$.ToAddr2'),''))),
		@sToPlace = ltrim(rtrim(isnull(json_value(@json, '$.ToPlace'),''))),
		@sToPincode = ltrim(rtrim(isnull(json_value(@json, '$.ToPincode'),''))),
		@sTransporterId = ltrim(rtrim(isnull(json_value(@json, '$.TransporterId'),''))),
		@sTransporterName = ltrim(rtrim(isnull(json_value(@json, '$.TransporterName'),''))),
		@sVehicleNo = ltrim(rtrim(isnull(json_value(@json, '$.VehicleNo'),''))),
		@sStatus = ltrim(rtrim(isnull(json_value(@json, '$.Status'),'')));

	if isnull(@sEwayBillNo,'') = ''
	begin
		raiserror('Eway bill payload carries no EwayBillNo.', 16, 1) with nowait;
		return;
	end;

	/* The portal writes 'URP' (unregistered person) where a party has no GST
	   registration. That is a marker, not a number: matching on it would tie
	   every unregistered consignee in the system to the same party record, and
	   storing it would put 'URP' in billing_party_gst_no. Anything that is not
	   15 characters is treated the same way. */
	if @sFromGstin = 'URP' or len(@sFromGstin) <> 15 set @sFromGstin = '';
	if @sToGstin = 'URP' or len(@sToGstin) <> 15 set @sToGstin = '';

	----------------------------------------------------------------------------
	-- 2. Resolve (and if asked, create) the two parties
	--    Both sides go through one table so the match/create rules cannot drift
	--    apart between consignor and consignee.
	----------------------------------------------------------------------------
	create table #aParties
	(
		Side varchar(3) primary key,      -- COR = consignor, CON = consignee
		Gstin varchar(50),
		TrdName varchar(200),
		Addr1 varchar(500),
		Addr2 varchar(500),
		Place varchar(200),
		Pincode varchar(10),
		PartyCode int null,
		PartyText varchar(200) null,
		AddressCode int null,
		AreaCode int null,
		AreaText varchar(100) null,
		IsNewParty bit not null default(0)
	);

	insert into #aParties (Side, Gstin, TrdName, Addr1, Addr2, Place, Pincode)
	values
		('COR', @sFromGstin, @sFromTrdName, @sFromAddr1, @sFromAddr2, @sFromPlace, @sFromPincode),
		('CON', @sToGstin,  @sToTrdName,  @sToAddr1,  @sToAddr2,  @sToPlace,  @sToPincode);

	/* Match on GSTIN. nchar(160) is a non-breaking space; the portal and some
	   legacy imports both leave them inside stored GST numbers. */
	update p
		set p.PartyCode = bc.row_id,
			p.PartyText = bc.cust_name,
			p.AddressCode = bc.bc2primary_addr
	from #aParties p
	cross apply
	(
		select top (1) bc.row_id, bc.cust_name, bc.bc2primary_addr
		from tbl_bus_cust bc
		where bc.cust_belongs2bus_ac = @nBusAccRowId
		  and isnull(bc.bc_status2app_elm, @nActiveRowId) = @nActiveRowId
		  and p.Gstin <> ''
		  and upper(replace(ltrim(rtrim(isnull(bc.billing_party_gst_no,''))), nchar(160), '')) = p.Gstin
		order by bc.row_id
	) bc;

	/* Fall back to an exact name match for parties recorded before GST capture. */
	update p
		set p.PartyCode = bc.row_id,
			p.PartyText = bc.cust_name,
			p.AddressCode = bc.bc2primary_addr
	from #aParties p
	cross apply
	(
		select top (1) bc.row_id, bc.cust_name, bc.bc2primary_addr
		from tbl_bus_cust bc
		where bc.cust_belongs2bus_ac = @nBusAccRowId
		  and isnull(bc.bc_status2app_elm, @nActiveRowId) = @nActiveRowId
		  and p.TrdName <> ''
		  and ltrim(rtrim(isnull(bc.cust_name,''))) = p.TrdName
		order by bc.row_id
	) bc
	where p.PartyCode is null;

	----------------------------------------------------------------------------
	-- 2b. Create whatever is still unmatched
	----------------------------------------------------------------------------
	if @lCreateMissingParties = 1
	   and exists (select 1 from #aParties where PartyCode is null and (TrdName <> '' or Gstin <> ''))
	begin
		/* Refuse to write a party the combos would then hide, rather than leave a
		   row that looks stored but never appears. */
		if @nAutoPartyTypeRowId is null
		begin
			raiserror('Cannot create a party from this eway bill: no usable customer type exists. Populate the CUSTOMER_TYPES app list.', 16, 1) with nowait;
			return;
		end;

		declare @sSide varchar(3), @nNewPartyRowId int, @nNewAddressRowId int;
		declare @sName varchar(200), @sGst varchar(50), @sL1 varchar(500), @sL2 varchar(500), @sPin varchar(10);
		declare @nAreaRowId int, @nCityRowId int, @nDistrictRowId int, @nStateRowId int, @nCountryRowId int;

		declare oPartyCursor cursor local fast_forward for
			select Side, TrdName, Gstin, Addr1, Addr2, Pincode
			from #aParties
			where PartyCode is null
			  and (TrdName <> '' or Gstin <> '');

		open oPartyCursor;
		fetch next from oPartyCursor into @sSide, @sName, @sGst, @sL1, @sL2, @sPin;

		while @@fetch_status = 0
		begin
			if @sName = '' set @sName = @sGst;

			select
				@nAreaRowId = null, @nCityRowId = null,
				@nDistrictRowId = null, @nStateRowId = null, @nCountryRowId = null;

			select top (1)
				@nAreaRowId = area.row_id,
				@nCityRowId = city.row_id,
				@nDistrictRowId = district.row_id,
				@nStateRowId = state.row_id,
				@nCountryRowId = country.row_id
			from TBL_AREA area
			left join TBL_CITY city on area.area_belongs2city = city.row_id
			left join TBL_DISTRICT district on city.city2district = district.row_id
			left join TBL_STATE state on district.district2state = state.row_id
			left join TBL_COUNTRY country on state.state2country = country.row_id
			where @sPin <> '' and area.pincode = @sPin
			order by area.row_id;

			exec rwf_sp_getNewRowId @sSeqObjectName = 'seq_bus_cust', @nNewRowId = @nNewPartyRowId output;
			exec rwf_sp_getNewRowId @sSeqObjectName = 'seq_address',  @nNewRowId = @nNewAddressRowId output;

			/* address2bus_cust is what the consignee combo joins on, bc2primary_addr
			   what the consignor combo joins on, so both are set and point at each
			   other. */
			insert into tbl_address
			(
				row_id, line1, line2, pincode,
				address2area, address2city, address2district, address2state, address2country,
				address2bus_cust, party2bus_cust,
				isprimary, isbilling, active, gst_cust_wise,
				IsAutoCreatedFromEway, createdate, updatedate
			)
			values
			(
				@nNewAddressRowId, nullif(@sL1,''), nullif(@sL2,''), nullif(@sPin,''),
				@nAreaRowId, @nCityRowId, @nDistrictRowId, @nStateRowId, @nCountryRowId,
				@nNewPartyRowId, @nNewPartyRowId,
				1, 1, 'ACTIVE', nullif(@sGst,''),
				1, @dNow, @dNow
			);

			/* is_sbp must be 0, not null: the consignee combo filters on
			   isnull(is_sbp,0) < 1 and the flags below are read by the combos and
			   the billing logic, so they are set explicitly rather than left null
			   for something downstream to interpret. An eway-bill walk-in gets no
			   credit until a human reviews it.

			   tbl_bus_cust.gst_cust_wise is an int flag (0 on existing parties), not
			   the GST number - writing the GSTIN there failed with "Conversion failed
			   when converting the varchar value ... to data type int". The GSTIN goes
			   to billing_party_gst_no and to tbl_address.gst_cust_wise (varchar). */
			insert into tbl_bus_cust
			(
				row_id, cust_name, cust_name_lgl,
				bc2primary_addr, bc_billing2address,
				bc_type2app_elm, bc_status2app_elm,
				cust_belongs2bus_ac, bus_cust_belongs2branch,
				billing_party_gst_no, gst_cust_wise, is_gst_applicable,
				is_sbp, iscreditallowed, is_contract, cash_on_sale,
				stax_app_to2app_elm, credit_period, credit_amount,
				IsAutoCreatedFromEway, createdate, updatedate
			)
			values
			(
				@nNewPartyRowId, @sName, @sName,
				@nNewAddressRowId, @nNewAddressRowId,
				@nAutoPartyTypeRowId, @nActiveRowId,
				@nBusAccRowId, nullif(@nLoginBranchRowId,0),
				nullif(@sGst,''), 0, case when @sGst <> '' then 1 else 0 end,
				0, 0, 0, 0,
				0, 0, 0,
				1, @dNow, @dNow
			);

			update #aParties
				set PartyCode = @nNewPartyRowId,
					PartyText = @sName,
					AddressCode = @nNewAddressRowId,
					IsNewParty = 1
			where Side = @sSide;

			fetch next from oPartyCursor into @sSide, @sName, @sGst, @sL1, @sL2, @sPin;
		end;

		close oPartyCursor;
		deallocate oPartyCursor;
	end;

	/* Collection / delivery area comes off the pincode regardless of whether the
	   party was matched or created, so an existing party still drives the route. */
	/* From Location comes from the consignor's pincode, To Location from the
	   consignee's - FromPincode / ToPincode on the eway bill, matched against
	   TBL_AREA.pincode.

	   Several areas commonly share one pincode, so the portal's FromPlace /
	   ToPlace breaks the tie: an exact area-name match wins, then a name that
	   starts with the place, and only then the lowest row_id for that pincode.
	   Without this, 440023 silently resolved to whichever Nagpur area happened to
	   have the smallest row_id. */
	update p
		set p.AreaCode = area.row_id,
			p.AreaText = ltrim(rtrim(isnull(area.name,'')))
	from #aParties p
	cross apply
	(
		select top (1) area.row_id, area.name
		from TBL_AREA area
		where p.Pincode <> '' and area.pincode = p.Pincode
		order by
			case
				when p.Place <> '' and ltrim(rtrim(isnull(area.name,''))) = p.Place then 0
				when p.Place <> '' and ltrim(rtrim(isnull(area.name,''))) like p.Place + '%' then 1
				when p.Place <> '' and p.Place like ltrim(rtrim(isnull(area.name,''))) + '%' then 2
				else 3
			end,
			area.row_id
	) area;

	----------------------------------------------------------------------------
	-- 3. Head result set
	----------------------------------------------------------------------------
	select
		@sEwayBillNo                                     as EwayBillNo,
		case when isdate(@sEwayBillDate) = 1 then convert(datetime2, @sEwayBillDate) end           as EwayBillDate,
		case when isdate(@sValidUpto) = 1 then convert(datetime2, @sValidUpto) end              as EwayBillValidupto,
		@sDocNo                                          as DocNo,
		case when isdate(@sDocDate) = 1 then convert(datetime2, @sDocDate) end                as DocDate,
		isnull(@nTotInvValue, 0)                         as TotalInvoiceValue,
		@sTransporterId                                  as TransporterId,
		@sTransporterName                                as TransporterName,
		@sVehicleNo                                      as VehicleNo,
		@sStatus                                         as EwayBillStatus,

		cor.PartyCode                                    as ConsignorCode,
		cor.PartyText                                    as ConsignorText,
		cor.Gstin                                        as ConsignorGstNo,
		cor.IsNewParty                                   as ConsignorIsNew,
		cor.AddressCode                                  as ConsignorAddressCode,
		ltrim(rtrim(cor.Addr1 + ' ' + cor.Addr2))        as ConsignorAddress,
		cor.AreaCode                                     as CollectionAreaCode,
		cor.AreaText                                     as CollectionAreaText,
		cor.Pincode                                      as ConsignorPincode,
		cor.Place                                        as ConsignorPlace,

		con.PartyCode                                    as ConsigneeCode,
		con.PartyText                                    as ConsigneeText,
		con.Gstin                                        as ConsigneeGstNo,
		con.IsNewParty                                   as ConsigneeIsNew,
		con.AddressCode                                  as ConsigneeAddressCode,
		ltrim(rtrim(con.Addr1 + ' ' + con.Addr2))        as ConsigneeAddress,
		con.AreaCode                                     as DeliveryAreaCode,
		con.AreaText                                     as DeliveryAreaText,
		con.Pincode                                      as ConsigneePincode,
		con.Place                                        as ConsigneePlace
	from (select * from #aParties where Side = 'COR') cor
	cross join (select * from #aParties where Side = 'CON') con;

	----------------------------------------------------------------------------
	-- 4. Items. ProductName is the CN detail PartNo. No item master/list rows are
	-- created from external E-Way Bill data.
	----------------------------------------------------------------------------
	create table #aItems
	(
		ItemNo int,
		ProductName varchar(500),
		ProductDesc varchar(500),
		HsnCode varchar(30),
		Quantity float,
		QtyUnit varchar(30),
		TaxableAmount float
	);

	-- One json_query per array element instead of openjson (compatibility level 130).
	declare @nItem int = 0, @sItem nvarchar(max);
	while 1 = 1
	begin
		set @sItem = json_query(@json, '$.ItemList[' + cast(@nItem as varchar(10)) + ']');
		if @sItem is null break;

		insert into #aItems (ItemNo, ProductName, ProductDesc, HsnCode, Quantity, QtyUnit, TaxableAmount)
		values
		(
			cast(json_value(@sItem, '$.ItemNo') as int),
			json_value(@sItem, '$.ProductName'),
			json_value(@sItem, '$.ProductDesc'),
			json_value(@sItem, '$.HsnCode'),
			cast(json_value(@sItem, '$.Quantity') as float),
			json_value(@sItem, '$.QtyUnit'),
			cast(json_value(@sItem, '$.TaxableAmount') as float)
		);

		set @nItem = @nItem + 1;
	end;

	select
		@sEwayBillNo                                  as EwayBillNo,
		t.ItemNo                                      as ItemNo,
		ltrim(rtrim(isnull(nullif(ltrim(rtrim(isnull(t.ProductName,''))),''), isnull(t.ProductDesc,'')))) as PartNo,
		ltrim(rtrim(isnull(nullif(ltrim(rtrim(isnull(t.ProductDesc,''))),''), isnull(t.ProductName,'')))) as ItemDescription,
		t.HsnCode                                     as HsnCode,
		isnull(t.Quantity, 0)                         as ItemQty,
		@sDocNo                                       as InvoiceNo,
		isnull(t.TaxableAmount, 0)                    as InvoiceAmount
	from #aItems t
	order by t.ItemNo;

	drop table #aItems;
	drop table #aParties;

end try
begin catch
	if cursor_status('local','oPartyCursor') >= 0
	begin
		close oPartyCursor;
		deallocate oPartyCursor;
	end;
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;
go

-- ===== lgt_sp_SelectVehicleNumber  (WEBTRANS_ONKARTEST)
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectVehicleNumber') and type in ('P'))
begin
   drop procedure lgt_sp_SelectVehicleNumber;
end
go
-- lgt_sp_SelectVehicleNumber 500,'%','%%','',268436333
CREATE PROCEDURE [dbo].[lgt_sp_SelectVehicleNumber]   
(  
    @nTopRows INT = 10,                      
    @sUserSearchText VARCHAR(30) = '',                      
    @sUmbrellaSearchText VARCHAR(30) = '',                      
    @sExcludeRowIds VARCHAR(2000) = NULL,                 
    @sLoginBranchRowId INT = 0               
)                      
AS                          
BEGIN TRY      
    -- Declare error handling variables  
    DECLARE @sErrMsg NVARCHAR(1000),   
            @nErrServ SMALLINT,   
            @nErrState SMALLINT;  
  
    -- Validate input  
    IF @nTopRows <= 0  
    BEGIN  
       set @nTopRows =500  
    END;  
    -- Fetch the top rows with vehicle details  
    SELECT TOP (@nTopRows)                      
        vm.row_id AS Code,   
        vm.rto_no AS Text,   
        vt.type_id AS VehicleType_Text,  
          vt.row_id AS VehicleType_Code,  
  
        bt.cust_name AS VehicleVendor_Text,  
          bt.row_id AS VehicleVendor_Code  
  
    FROM   
        TBL_VEHICLE_MASTER vm  
    LEFT JOIN   
        TBL_VEHICLE_TYPE vt   
        ON vm.vehicle2vehicle_type = vt.row_id  
    LEFT JOIN   
        TBL_BUS_CUST bt   
        ON vm.veh_vendor2account = bt.row_id  
    WHERE           
        vm.rto_no LIKE '%' + @sUserSearchText + '%'  
        --AND   
        --(bt.bc_type2app_elm = 268435514 OR bt.bc_type2app_elm IS NULL)  
        AND   
        (@sExcludeRowIds IS NULL OR ',' + REPLACE(@sExcludeRowIds, ' ', '') + ',' NOT LIKE '%,' + CAST(vm.row_id AS VARCHAR(20)) + ',%') /* no STRING_SPLIT: compatibility level 100 */  
    ORDER BY   
        vm.rto_no;  
END TRY                          
BEGIN CATCH                           
    -- Handle errors  
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();  
    RAISERROR(@sErrMsg, @nErrServ, @nErrState);  
END CATCH;
go

-- ===== lgt_sp_lr_getSearchBrowseResult  (05-SqlScripts)
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_lr_getSearchBrowseResult') and type = 'P')
begin
   drop procedure lgt_sp_lr_getSearchBrowseResult;
end

go
         
-- exec lgt_sp_lr_getSearchBrowseResult null,null,null,-1,-1,null,268436231,'Open',268436373,'','',1
CREATE PROCEDURE [dbo].[lgt_sp_lr_getSearchBrowseResult](                  
 @sLrId varchar(50) = null,    
 @reference_no varchar(50) = null,     
 @dCreatedDate Datetime2(7) = null,                  
 @sConsignor int = -1, 
 @sConsignee int = -1,
 @sLrOpsStatus varchar(50) = null ,   
 @nLoginUser int = null  ,
 @TabChoice varchar(50) ,
 --@sVehicleNo VARCHAR(50) = null
 @nUserLoginBranch int = null,
 @dFromDate date,
 @dToDate date
 --@bIsFromApp bit=null 
)                   
as                  
begin            
    
  
declare  @sBillingParty varchar(50) = null,   
 @sToCity varchar(50) = null,                  
 @sFromBranch varchar(50) = null,   
 @dCreatedDateTo varchar(50) = null ,                
 @sFromSiteId varchar(50) = null  ,               
 @sToSiteId varchar(50) = null,     
 @dCollectionDate Datetime2(7) = null    
  
             
declare @sLrIdSniffed varchar(50) = isnull(@sLrId, '%');                  
declare @sBillingPartySniffed varchar(50) = isnull(@sBillingParty, '%');            
declare @dCreatedDateSniffed  Datetime2(7) = isnull(@dCreatedDate, '2013-01-01');           
declare @dCollectionDateSniffed  Datetime2(7) = @dCollectionDate;           
          
declare @sToCitySniffed varchar(50) = isnull(@sToCity, '%');            
declare @sFromBranchSniffed varchar(50) = isnull(@sFromBranch, '%');                 
--declare @sConsignorSniffed varchar(200) = isnull(@sConsignor, -1);                  
--declare @sConsigneeSniffed varchar(200) = isnull(@sConsignee, -1);                  
--declare @sLrOpsStatusSniffed varchar(50) = isnull(@sLrOpsStatus, -1);              
declare @dCreatedDateToSniffed  varchar(50)= isnull(@dCreatedDateTo, '9999-01-01');            
--declare @sFromSiteIdSniffed  varchar(50)= isnull(@sFromSiteId, '%');                  
--declare @sToSiteIdSniffed  varchar(50)= isnull(@sToSiteId, '%');                  
declare @nLoginUserRowIdSniffed int=@nLoginUser;          
          
  ---Fetch logged in user access class            
 declare @access_class_row_id int, @sAccessClass varchar(100);               
 
 select @access_class_row_id = user_role_map2user_role from TBL_USER_ROLE_MAPPING WITH (NOLOCK)  where user_role_map2user=@nLoginUserRowIdSniffed                                  
 select @sAccessClass = upper(role) from TBL_USER_ROLE WITH (NOLOCK)  where row_id = @access_class_row_id           
             
 --Fetch party row_id associated with loggedin user            
 Declare @nLoginBusCust int=null, @nFM3PLBusCust int;          
 select @nLoginBusCust = contact_primary2bus_cust from tbl_contact WITH (NOLOCK) where contact_user2user=@nLoginUser            
            
         
            
--declare @nPageSizeSniffed int=@nPageSize;          
  IF OBJECT_ID('tempdb..#T_LR_ID') IS NOT NULL                                           
BEGIN                                           
  DROP TABLE #T_LR_ID                          
END                            
create table #T_LR_ID(row_id int);          
          
          
INSERT INTO #T_LR_ID          
select            
 a.row_id           
from           
 tbl_lr_head a WITH (NOLOCK)   
 left join  tbl_bus_cust cor WITH (NOLOCK)  on  a.lr_cor2bc_cust  = cor.row_id             
 left join  tbl_bus_cust con WITH (NOLOCK)  on  a.lr_con2bc_cust  = con.row_id             
 left join tbl_app_list_elm j WITH (NOLOCK)   on a.lr_ops_status2app_elm = j.row_id              
 left join tbl_branch fb WITH (NOLOCK)  on a.lr_created_at2branch  = fb.row_id 
 LEFT OUTER JOIN TBL_VEHICLE_MASTER vm WITH (NOLOCK) ON a.lr_vehicle2vehicle = vm.row_id

          
 where               
  (
        (@TabChoice = 'Closed' 
            and  (a.lr_ops_status2app_elm IN ( 268435478, 268435477 ))
        )
        OR 
        (@TabChoice = 'Open' 
           and  (a.lr_ops_status2app_elm  NOT IN ( 268435478,268435477 ))
        )
	 )
	 --And (
  --      (@dFromDate is null And @dToDate is null)
  --  or  (@dFromDate is NOT null And @dToDate is null  And a.creation_dt >= @dFromDate)
  --  or  (@dFromDate is null And @dToDate is not null  And a.creation_dt <= @dToDate)
  --  or  (a.creation_dt between @dFromDate And @dToDate)
  --  )
  And (
    (@dFromDate is null And @dToDate is null)
    or  (@dFromDate is NOT null And @dToDate is null  And a.creation_dt >= @dFromDate)
    or  (@dFromDate is null And @dToDate is not null  And a.creation_dt < DATEADD(DAY, 1, @dToDate))
    or  (a.creation_dt >= @dFromDate And a.creation_dt < DATEADD(DAY, 1, @dToDate))
)
	and	(@dFromDate is not null or a.creation_dt >= '2023-01-01')   -- floor only when no From date; an explicit range can reach older CNs
  
  --AND  CAST(a.lr_id AS VARCHAR) = @sLrIdSniffed OR a.reference_no LIKE '%' + @sLrIdSniffed + '%'
 AND (@sLrIdSniffed = '%' OR CAST(a.lr_id AS VARCHAR) LIKE @sLrIdSniffed OR a.reference_no LIKE '%' + @sLrIdSniffed + '%' OR vm.rto_no LIKE '%' + @sLrIdSniffed + '%')

  --and ( @sConsignor =-1 or cor.row_id = @sConsignor)
  --and ( @sConsignee =-1 or con.row_id = @sConsignee)
  --and (a.lr_ops_status2app_elm = @sLrOpsStatus or -1= @sLrOpsStatus ) 
  and (@sConsignor = -1 or cor.row_id = @sConsignor)
and (@sConsignee = -1 or con.row_id = @sConsignee)
and (@sLrOpsStatus = -1 or a.lr_ops_status2app_elm = @sLrOpsStatus)

 -- and   a.creation_dt >= ISNULL(@dCreatedDate, '2023-01-01')

 and   a.creation_dt >= case when @dCreatedDatesniffed='1900-01-01 00:00:00.0000000' then '2025-01-01' else @dCreatedDatesniffed end                 
 and   a.creation_dt <= @dCreatedDateTosniffed   
 and   a.lr_created_at2branch = @nUserLoginBranch
 --and (@bIsFromApp is null or a.IsFromApp = @bIsFromApp)

   order by a.row_id desc          
CREATE CLUSTERED INDEX ix_TBL_INDENT_ROW_ID ON #T_LR_ID (row_id);          
             
 
SELECT TOP 200--(@nPageSizeSniffed)                
    a.row_id AS RowId, 
    a.lr_id AS [CN ID],    
	ISNULL(a.reference_no, '') AS [Manual CN ID	],
    '' AS [Indent Id], /* indent removed for this client */ 
    ISNULL(vm.rto_no, '') AS VehicleNo,    
	ISNULL(a.creation_dt, '') AS [Date],       
	ISNULL(a.expected_collection_date, '') AS ExpectedCollectionDate,  
	ISNULL(loc.[location], '') AS [Location],   
	ISNULL(bu.[business_unit], '') AS BusinessUnit,   
	ISNULL(cor.cust_name, '') AS Consignor,              
    ISNULL(con.cust_name, '') AS Consignee,            
    ISNULL(trans.cust_name, '') AS Transporter,
    ISNULL(a.location_source, 'None') AS [Status Source],
	ISNULL(a.gps_datetime, '') AS [Status Date Time], 
	Isnull(area.name,'') as CollectionAddress,
	Isnull(area1.name,'') as DeliveryAddress,
    ISNULL(j.[name], '') AS [Status], /* indent removed for this client */          
	 cast('' as datetime) AS [Actual Collection Date],        
     cast('' as datetime) AS [Actual Delivery Date] ,
	 '' AS [Action], 
	'' AS [Show POD],
   '' AS [url]           
 
 from #T_LR_ID lrrow join          
 tbl_lr_head a WITH (NOLOCK)  on lrrow.row_id=a.row_id          
 /* indent removed for this client */
 --inner join Carrier_data i WITH (NOLOCK)  on  a.indentid2Indent_Head = i.indent_rowid2indent_head           
 left join  tbl_bus_cust cor WITH (NOLOCK)  on  a.lr_cor2bc_cust  = cor.row_id           
  left join  tbl_bus_cust con WITH (NOLOCK)  on con.row_id = a.lr_con2bc_cust           
   inner join tbl_app_list_elm j WITH (NOLOCK)   on a.lr_ops_status2app_elm = j.row_id              
 inner join tbl_branch fb WITH (NOLOCK)  on a.lr_created_at2branch  = fb.row_id       
 left outer join TBL_VEHICLE_MASTER vm with(nolock) on a.lr_vehicle2vehicle  = vm.row_id     
  left outer join tbl_bus_cust trans WITH (NOLOCK)  on trans.row_id = a.transporter2bus_cust           
 left outer join tbl_business_unit bu WITH (NOLOCK)  on bu.row_id  =a.business_unit2business_unit           
 left outer join tbl_location loc WITH (NOLOCK)  on loc.row_id  =a.location2location           
           left join tbl_area area With (nolock) On area.row_id = a.lr_colled_at2area
		   left join tbl_area area1 with (nolock) On area1.row_id =a.lr_del_area2area
  /* indent removed for this client */
     left join TBL_APP_LIST_ELM ale WITH (NOLOCK)  on ale.row_id=a.tarriftype_trans2app_elm and  ale.list_elm2app_list=998435570  
	 --left join TBL_LHS_DET lhd with (nolock) on lhd.row_id2lr_head = a.row_id
	 --left join TBL_LAR_DETAILS lrd with (nolock) on lrd.lar_details2lR_head = a.row_id
 order by lrrow.row_id desc     
  
  

end;
go

