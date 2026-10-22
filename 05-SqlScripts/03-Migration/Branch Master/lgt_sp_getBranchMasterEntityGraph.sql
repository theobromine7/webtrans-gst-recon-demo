if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getBranchMasterEntityGraph') and type = 'P')
begin
 drop procedure lgt_sp_getBranchMasterEntityGraph;
end
go

--          lgt_sp_getBranchMasterEntityGraph 805309387

CREATE PROCEDURE lgt_sp_getBranchMasterEntityGraph 
(
    @nEntityRowId INT
)
AS
BEGIN
    Select
	brn.row_id,
	brn.branch_id,
	brn.branch_name,
	brn.branch2bus_acc as CompanyName_Code,
	bac.[name] as CompanyName_Text,
	brn.branch_type2app_elm as Type_Code,
	ale.[name] as Type_Text,
	brn.rep_branch2branch as ControllingBranch_Code,
	brn.branch_name as ControllingBranch_Text,
	brn.agency2bus_cust as BookingAgent_Code,
	abc.cust_name as BookingAgent_Text,     ----------
	brn.delivery_agency2bus_cust as DeliveryAgent_Code,
	dbc.cust_name as DeliveryAgent_Text,
	brn.branch_region2region as BranchRegion_Code,
	reg.regionname as BranchRegion_Text,
	brn.branch_status2app_elm as BranchStatus_Code,
	ale2.[name] as BranchStatus_Text,
	brn.fm_branch2branch as FmMainBranch_Code,  
	fmbrn.branch_name as FmMainBranch_Text,
	brn.note,
	brn.odakm,
	brn.odaweigth,
	brn.saleodakm,
	brn.saleodaweight,
	brn.pos_id,
	brn.booking_agencyper,
	brn.delivery_agencyper,
	brn.branches2ledgers as LinkLedger_Code,
	led.sub_name as LinkLedger_Text,
	brn.branches2ledgersBank as LinkLedgerBank_Code,
	ledb.sub_name as LinkLedgerBank_Text,
	brn.hub_status,
	brn.is_online_print,
	brn.[offline],
	brn.franchiselock,
	brn.isfmbranch,
	brn.hubontime,
	brn.booking_phone_no,
	brn.delivery_phone_no,
	brn.email_id,
	brn.createdate,
	brn.updatedate,
	brn.br_primary_add2address as ParentRowId_Code,
	brn.created_by AS CreatedBy_Code,
(select usr1.login_id from TBL_USER usr1 WITH (NOLOCK) where usr1.row_id = brn.created_by) AS CreatedBy_Text,

brn.updated_by AS ModifyUser_Code,
(select usr.login_id from TBL_USER usr WITH (NOLOCK) where usr.row_id = brn.updated_by) AS ModifyUser_Text
	
	from TBL_BRANCH brn with (nolock)
	left join TBL_BUS_ACC bac with (nolock) on  bac.row_id = brn.branch2bus_acc
	left join TBL_APP_LIST_ELM ale with (nolock) on ale.row_id = brn.branch_type2app_elm
	left join TBL_REGION reg with (nolock) on reg.row_id = brn.branch_region2region
	left join TBL_APP_LIST_ELM ale2 with (nolock) on ale2.row_id = brn.branch_status2app_elm
	left join TBL_LEDGERS led with (nolock) on led.row_id = brn.branches2ledgers 
	left join TBL_LEDGERS ledb with (nolock) on ledb.row_id = brn.branches2ledgersBank 
	left join TBL_ADDRESS adr with (nolock) on adr.row_id = brn.br_primary_add2address
	left join TBL_BUS_CUST abc with (nolock) on abc.row_id = brn.agency2bus_cust
	left join TBL_BUS_CUST dbc with (nolock) on dbc.row_id = brn.delivery_agency2bus_cust
	left join TBL_BRANCH fmbrn with (nolock) on fmbrn.row_id = brn.fm_branch2branch

	where 
	brn.row_id = @nEntityRowId;

	-- for Address Details
	select 
	adr.row_id,
	adr.line1,
	adr.address2area as BranchArea_Code,
	ar.[name] as BranchArea_Text,
	adr.address2city as BranchCity_Code,
	ct.city_name as BranchCity_Text,
	adr.address2district as BranchDistrict_Code,
	ds.district_name as BranchDistrict_Text,
	adr.address2state as BranchState_Code,
	st.state_name as BranchState_Text,
    adr.address2country as BranchCountry_Code,
	ctry.country_name as BranchCountry_Text


	from TBL_ADDRESS adr with (nolock)
	left join TBL_AREA ar with (nolock) on ar.row_id = adr.address2area
	left join TBL_CITY ct with (nolock) on ct.row_id = adr.address2city
	left join TBL_DISTRICT ds with (nolock) on ds.row_id = adr.address2district
	left join TBL_STATE st with (nolock) on st.row_id = adr.address2state
	left join TBL_COUNTRY ctry with (nolock) on ctry.row_id = adr.address2country

	where 
	adr.row_id = ( select brn.br_primary_add2address from TBL_BRANCH brn with (nolock) where brn.row_id = @nEntityRowId );

	-- for Department Details
	select 
	bdpt.row_id,
	bdpt.branch2branch as ParentRowId,
	bdpt.dept2bus_dept as DeptToDept_Code,
	bdp.[name] as DeptToDept_Text
	from 
	tbl_branch_dept bdpt
	left join TBL_BUS_DEPT bdp with (nolock) on bdp.row_id = bdpt.dept2bus_dept
	Where 
    bdpt.branch2branch = (select br.row_id from TBL_BRANCH br with (nolock) where br.row_id = @nEntityRowId);

	-- for Booking agent Details
	select 
	bagent.row_id,
	bagent.branch2branch as ParentRowId,
	bagent.agent2bus_cust as PartyToBus_Code,
	bcust.[cust_name] as PartyToBus_Text
	from 
	tbl_Branch_Booking_Agent bagent
	left join TBL_BUS_CUST bcust with (nolock) on bcust.row_id = bagent.agent2bus_cust
	Where 
    bagent.branch2branch = (select br.row_id from TBL_BRANCH br with (nolock) where br.row_id = @nEntityRowId);

	-- for Delivery agent Details
	select 
	dagent.row_id,
	dagent.branch2branch as ParentRowId,
	dagent.agent2bus_cust as PartyToBus_Code,
	bcust.[cust_name] as PartyToBus_Text
	from 
	tbl_Branch_Delivery_Agent dagent
	left join TBL_BUS_CUST bcust with (nolock) on bcust.row_id = dagent.agent2bus_cust
	Where 
    dagent.branch2branch = (select br.row_id from TBL_BRANCH br with (nolock) where br.row_id = @nEntityRowId);

	-- for Area multi Details
	select 
	Marea.row_id,
	Marea.branch2branch as ParentRowId,
	--adr.address2area as BranchArea_Code,
	--ar.[name] as BranchArea_Text,
	Marea.area2area as AreaToArea_Code,
	ar.[name] as AreaToArea_Text
	from 
	tbl_Branch_Area_Mapping Marea
	left join TBL_AREA ar with (nolock) on ar.row_id = Marea.area2area
	Where 
    Marea.branch2branch = (select br.row_id from TBL_BRANCH br with (nolock) where br.row_id = @nEntityRowId);

	-- for Branch Target

	select 
	tr.row_id,
	tr.branch2branch ,
	isnull(tr.[month],0) as [month] ,
	isnull(tr.[year],0) as [year] ,
    CAST(ISNULL(tr.amount,0) AS FLOAT) AS amount
	from 
	tbl_branch_target tr 

	Where 
	tr.branch2branch = @nEntityRowId

	End;







