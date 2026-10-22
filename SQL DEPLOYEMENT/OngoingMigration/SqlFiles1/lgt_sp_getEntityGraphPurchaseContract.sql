if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphPurchaseContract') and type = 'P')
begin
 drop procedure lgt_sp_getEntityGraphPurchaseContract;
end
go

-- lgt_sp_getEntityGraphPurchaseContract 2007
CREATE PROCEDURE lgt_sp_getEntityGraphPurchaseContract
(
    @nEntityRowId INT 
)

AS
BEGIN
SET NOCOUNT ON;
   
    -- SalesContractHead Fetch  
    select 
	cntph.row_id,
	cntph.contract_id,
	cntph.customer2bus_cust as Customer_Code,
	(Select cust_name from tbl_bus_cust where row_id = cntph.customer2bus_cust) as Customer_Text,
	cntph.description,
	cntph.start_date,
	cntph.end_date,
	cntph.status2app_elm as Status_Code,
	(Select name from TBL_APP_LIST_ELM where row_id = cntph.status2app_elm) as Status_Text,
	cntph.create_date,
	cntph.modify_date,
	cntph.create_user,
	cntph.modify_user,
	cntph.isselfcontract,
	cntph.branch2branch as Branch_Code,
	(Select branch_name from TBL_BRANCH where row_id = cntph.branch2branch) as Branch_Text
	from tbl_contract_head_purchase cntph
	where cntph.row_id =  @nEntityRowId;

	-- Fetch SalesContract Detail 
	 select 
	 cntdp.row_id,
	 cntdp.contract_id2contract_head,
	 cntdp.geo_scope2app_elm as GeoScope_Code,
	 (Select name from TBL_APP_LIST_ELM where row_id = cntdp.geo_scope2app_elm) as GeoScope_Text,
	 --================ FROM LOCATION =================
	 cntdp.from_location as FromLocation_Code,
	 CASE 
    WHEN geo.name = 'State_To_State' THEN (SELECT state_name FROM TBL_STATE WHERE row_id = cntdp.from_location)
	When geo.name = 'Zone_To_Zone' Then (Select regionname from TBL_REGION where row_id = cntdp.from_location)
	When geo.name = 'City_Zone_To_City_Zone' Then (Select Title from tbl_city_zone_head where row_id = cntdp.from_location)
	WHEN geo.name = 'City_To_City_Zone' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntdp.from_location)
	WHEN geo.name = 'City_Zone_To_City' THEN (SELECT Title FROM tbl_city_zone_head WHERE row_id = cntdp.from_location)
    WHEN geo.name = 'City_To_City' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntdp.from_location)
    WHEN geo.name = 'City_to_Airport' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntdp.from_location)
    WHEN geo.name = 'Airport_To_Airport' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdp.from_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Pincode_to_Airport' THEN (SELECT pincode FROM TBL_AREA WHERE row_id = cntdp.from_location)
    WHEN geo.name = 'Airport_To_pincode' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdp.from_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Airport_to_City' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdp.from_location AND branch_type2app_elm = 168435525)
	WHEN geo.name = 'Area To Branches' THEN (SELECT name FROM TBL_AREA WHERE row_id = cntdp.from_location)
	WHEN geo.name = 'Branch To Areas' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdp.from_location)
	WHEN geo.name = 'Branch To Branches' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdp.from_location)
	WHEN geo.name = 'Branch To Regions' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdp.from_location)
	WHEN geo.name = 'Region_To_Branches' THEN (SELECT regionname FROM TBL_REGION WHERE row_id = cntdp.from_location)
	WHEN geo.name = 'Region_To_City' THEN (SELECT regionname FROM TBL_REGION WHERE row_id = cntdp.from_location)
	WHEN geo.name = 'Branch_To_City' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdp.from_location)
            ELSE NULL
        END AS FromLocation_Text,

		--================ TO LOCATION =================
	 cntdp.to_location As ToLocation_Code,
	 CASE WHEN geo.name = 'State_To_State' THEN (SELECT state_name FROM TBL_STATE WHERE row_id = cntdp.to_location)
	 When geo.name = 'Zone_To_Zone' Then (Select regionname from TBL_REGION where row_id = cntdp.to_location)
	 When geo.name = 'City_Zone_To_City_Zone' Then (Select Title from tbl_city_zone_head where row_id = cntdp.to_location)
	WHEN geo.name = 'City_To_City_Zone' THEN (SELECT Title FROM tbl_city_zone_head WHERE row_id = cntdp.to_location)
    WHEN geo.name = 'City_To_City' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntdp.to_location)
    WHEN geo.name = 'City_to_Airport' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdp.to_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Airport_To_Airport' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdp.to_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Pincode_to_Airport' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdp.to_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Airport_To_pincode' THEN (SELECT pincode FROM TBL_AREA WHERE row_id = cntdp.to_location)
    WHEN geo.name = 'Airport_to_City' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntdp.to_location)
	WHEN geo.name = 'City_Zone_To_City' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntdp.to_location)
	WHEN geo.name = 'Area To Branches' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdp.to_location)
	WHEN geo.name = 'Branch To Areas' THEN (SELECT name FROM TBL_AREA WHERE row_id = cntdp.to_location)
	WHEN geo.name = 'Branch To Branches' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdp.to_location)
	WHEN geo.name = 'Branch To Regions' THEN (SELECT regionname FROM TBL_REGION WHERE row_id = cntdp.to_location)
	WHEN geo.name = 'Region_To_Branches' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntdp.to_location)
	WHEN geo.name = 'Region_To_City' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntdp.to_location)
	WHEN geo.name = 'Branch_To_City' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntdp.to_location)

        END AS ToLocation_Text,

		--================ TRANSPORT, CHARGES, ETC. =================
	 cntdp.transport_mode2app_elm as TransportMode_Code,
	 (Select name from TBL_APP_LIST_ELM where row_id = cntdp.transport_mode2app_elm) as TransportMode_Text,
	 cntdp.charge2charge_head as ChargeHead_Code,
	 (Select title from TBL_CHRG_HEAD where row_id = cntdp.charge2charge_head) as ChargeHead_Text,
	 cntdp.km_start,
	 cntdp.km_end,
     cntdp.weight_start,
	 cntdp.weight_end,
	 cntdp.charge_unit2app_elm as ChargeUnit_Code,
	 (Select name from TBL_APP_LIST_ELM where row_id = cntdp.charge_unit2app_elm) as ChargeUnit_Text,
	 cntdp.charge_apply_type2app_elm as ChargeType_Code,
	 (Select name from TBL_APP_LIST_ELM where row_id = cntdp.charge_apply_type2app_elm) as ChargeType_Text,
	 cntdp.rate_amount,
	 cntdp.minimum_weight,
	 cntdp.consignor2bus_cust as Consignor_Code,
	 (Select cust_name from TBL_BUS_CUST where row_id = cntdp.consignor2bus_cust) as Consignor_Text,
	 cntdp.consignee2bus_cust as Consignee_Code,
	 (Select cust_name from TBL_BUS_CUST where row_id = cntdp.consignee2bus_cust) as Consignee_Text
	 from tbl_contract_details_purchase cntdp
	 left join TBL_AREA area With (NoLock) On area.row_id = cntdp.from_location
	 left join TBL_APP_LIST_ELM geo On geo.row_id = cntdp.geo_scope2app_elm
	 where cntdp.contract_id2contract_head = @nEntityRowId;
	SET NOCOUNT OFF;
END;
GO
