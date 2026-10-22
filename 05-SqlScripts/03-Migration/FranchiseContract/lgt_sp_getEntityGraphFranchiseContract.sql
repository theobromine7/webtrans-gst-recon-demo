if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphFranchiseContract') and type = 'P')
begin
 drop procedure lgt_sp_getEntityGraphFranchiseContract;
end
go

-- lgt_sp_getEntityGraphFranchiseContract 8
CREATE PROCEDURE lgt_sp_getEntityGraphFranchiseContract
(
    @nEntityRowId INT 
)

AS
BEGIN
SET NOCOUNT ON;
   
    -- SalesContractHead Fetch  
    select 
	cntpf.row_id,
	cntpf.contract_id,
	cntpf.customer2bus_cust as Customer_Code,
	(Select cust_name from tbl_bus_cust where row_id = cntpf.customer2bus_cust) as Customer_Text,
	cntpf.description,
	cntpf.start_date,
	cntpf.end_date,
	cntpf.status2app_elm as Status_Code,
	(Select name from TBL_APP_LIST_ELM where row_id = cntpf.status2app_elm) as Status_Text,
	cntpf.create_date,
	cntpf.modify_date,
	cntpf.create_user,
	cntpf.modify_user,
	cntpf.isselfcontract,
	cntpf.ratetype2app_elm as FranchiseType_Code,
	(select name from TBL_APP_LIST_ELM where row_id = cntpf.ratetype2app_elm) as FranchiseType_Text,
	cntpf.branch2branch as Branch_Code,
	(Select branch_name from TBL_BRANCH where row_id = cntpf.branch2branch) as Branch_Text
	from tbl_contract_head_franchise cntpf
	where cntpf.row_id =  @nEntityRowId;

	-- Fetch SalesContract Detail 
	 select 
	 cntdf.row_id,
	 cntdf.contract_id2contract_head,
	 cntdf.geo_scope2app_elm as GeoScope_Code,
	 (Select name from TBL_APP_LIST_ELM where row_id = cntdf.geo_scope2app_elm) as GeoScope_Text,
	 --================ FROM LOCATION =================
	 cntdf.from_location as FromLocation_Code,
	 CASE 
    WHEN geo.name = 'State_To_State' THEN (SELECT state_name FROM TBL_STATE WHERE row_id = cntdf.from_location)
	When geo.name = 'Zone_To_Zone' Then (Select regionname from TBL_REGION where row_id = cntdf.from_location)
	When geo.name = 'City_Zone_To_City_Zone' Then (Select Title from tbl_city_zone_head where row_id = cntdf.from_location)
	WHEN geo.name = 'City_To_City_Zone' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntdf.from_location)
	WHEN geo.name = 'City_Zone_To_City' THEN (SELECT Title FROM tbl_city_zone_head WHERE row_id = cntdf.from_location)
    WHEN geo.name = 'City_To_City' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntdf.from_location)
    WHEN geo.name = 'City_to_Airport' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntdf.from_location)
    WHEN geo.name = 'Airport_To_Airport' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdf.from_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Pincode_to_Airport' THEN (SELECT pincode FROM TBL_AREA WHERE row_id = cntdf.from_location)
    WHEN geo.name = 'Airport_To_pincode' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdf.from_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Airport_to_City' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdf.from_location AND branch_type2app_elm = 168435525)
	WHEN geo.name = 'Area To Branches' THEN (SELECT name FROM TBL_AREA WHERE row_id = cntdf.from_location)
	WHEN geo.name = 'Branch To Areas' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdf.from_location)
	WHEN geo.name = 'Branch To Branches' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdf.from_location)
	WHEN geo.name = 'Branch To Regions' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdf.from_location)
	WHEN geo.name = 'Region To Branches' THEN (SELECT regionname FROM TBL_REGION WHERE row_id = cntdf.from_location)
            ELSE NULL
        END AS FromLocation_Text,

		--================ TO LOCATION =================
	 cntdf.to_location As ToLocation_Code,
	 CASE WHEN geo.name = 'State_To_State' THEN (SELECT state_name FROM TBL_STATE WHERE row_id = cntdf.to_location)
	 When geo.name = 'Zone_To_Zone' Then (Select regionname from TBL_REGION where row_id = cntdf.to_location)
	 When geo.name = 'City_Zone_To_City_Zone' Then (Select Title from tbl_city_zone_head where row_id = cntdf.to_location)
	WHEN geo.name = 'City_To_City_Zone' THEN (SELECT Title FROM tbl_city_zone_head WHERE row_id = cntdf.to_location)
    WHEN geo.name = 'City_To_City' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntdf.to_location)
    WHEN geo.name = 'City_to_Airport' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdf.to_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Airport_To_Airport' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdf.to_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Pincode_to_Airport' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdf.to_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Airport_To_pincode' THEN (SELECT pincode FROM TBL_AREA WHERE row_id = cntdf.to_location)
    WHEN geo.name = 'Airport_to_City' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntdf.to_location)
	WHEN geo.name = 'City_Zone_To_City' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntdf.to_location)
	WHEN geo.name = 'Area To Branches' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdf.to_location)
	WHEN geo.name = 'Branch To Areas' THEN (SELECT name FROM TBL_AREA WHERE row_id = cntdf.to_location)
	WHEN geo.name = 'Branch To Branches' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdf.to_location)
	WHEN geo.name = 'Branch To Regions' THEN (SELECT regionname FROM TBL_REGION WHERE row_id = cntdf.from_location)
	WHEN geo.name = 'Region To Branches' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdf.from_location)

        END AS ToLocation_Text,

		--================ TRANSPORT, CHARGES, ETC. =================
	 cntdf.transport_mode2app_elm as TransportMode_Code,
	 (Select name from TBL_APP_LIST_ELM where row_id = cntdf.transport_mode2app_elm) as TransportMode_Text,
	 cntdf.charge2charge_head as ChargeHead_Code,
	 (Select title from TBL_CHRG_HEAD where row_id = cntdf.charge2charge_head) as ChargeHead_Text,
	 cntdf.km_start,
	 cntdf.km_end,
     cntdf.weight_start,
	 cntdf.weight_end,
	 cntdf.charge_unit2app_elm as ChargeUnit_Code,
	 (Select name from TBL_APP_LIST_ELM where row_id = cntdf.charge_unit2app_elm) as ChargeUnit_Text,
	 cntdf.charge_apply_type2app_elm as ChargeType_Code,
	 (Select name from TBL_APP_LIST_ELM where row_id = cntdf.charge_apply_type2app_elm) as ChargeType_Text,
	 cntdf.rate_amount,
	 cntdf.minimum_weight,
	 cntdf.consignor2bus_cust as Consignor_Code,
	 (Select cust_name from TBL_BUS_CUST where row_id = cntdf.consignor2bus_cust) as Consignor_Text,
	 cntdf.consignee2bus_cust as Consignee_Code,
	 (Select cust_name from TBL_BUS_CUST where row_id = cntdf.consignee2bus_cust) as Consignee_Text
	 from tbl_contract_details_franchise cntdf
	 left join TBL_AREA area With (NoLock) On area.row_id = cntdf.from_location
	 left join TBL_APP_LIST_ELM geo On geo.row_id = cntdf.geo_scope2app_elm
	 where cntdf.contract_id2contract_head = @nEntityRowId;
	SET NOCOUNT OFF;
END;
GO
