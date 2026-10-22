if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphSalesContract') and type = 'P')
begin
 drop procedure lgt_sp_getEntityGraphSalesContract;
end
go

-- lgt_sp_getEntityGraphSalesContract 4225
CREATE PROCEDURE lgt_sp_getEntityGraphSalesContract
(
    @nEntityRowId INT 
)

AS
BEGIN
SET NOCOUNT ON;
   
    -- SalesContractHead Fetch  
    select 
	cntsh.row_id,
	cntsh.contract_id,
	cntsh.clone_rowid,
	cntsh.customer2bus_cust as Customer_Code,
	(
    select 
        bc.cust_name 
        + case 
            when bc.note is not null and ltrim(rtrim(bc.note)) <> ''
            then ' - ' + bc.note
            else ''
          end
    from tbl_bus_cust bc
    where bc.row_id = cntsh.customer2bus_cust
) as Customer_Text,
	cntsh.description,
	cntsh.start_date,
	cntsh.end_date,
	cntsh.status2app_elm as ContractStatus_Code,
	(Select name from TBL_APP_LIST_ELM where row_id = cntsh.status2app_elm) as ContractStatus_Text,
	cntsh.create_date,
	cntsh.modify_date,
	cntsh.create_user,
	cntsh.modify_user,
	cntsh.reference_no,
	cntsh.is_item,
	cntsh.is_lrtype,
	cntsh.is_pkgtype,
	cntsh.is_vehicletype,
	cntsh.is_consignor,
	cntsh.is_consignee,
	cntsh.km_slab,
	cntsh.isselfcontract,
	cntsh.uploadimg_cnt,
    cntsh.attachment_id,
	cntsh.c_status_2app_list_elm as Status_Code,
	(Select name from TBL_APP_LIST_ELM where row_id = cntsh.c_status_2app_list_elm) as Status_Text,
	cntsh.ContractType_2app_list_elm as ContractType_Code,
	(Select name from TBL_APP_LIST_ELM where row_id = cntsh.ContractType_2app_list_elm) as ContractType_Text


	from tbl_contract_head cntsh
	where cntsh.row_id =  @nEntityRowId;

	-- Fetch SalesContract Detail 
	 select 
	 cntds.row_id,
	 cntds.contract_id2contract_head,
	 cntds.geo_scope2app_elm as GeoScope_Code,
	 (Select name from TBL_APP_LIST_ELM where row_id = cntds.geo_scope2app_elm) as GeoScope_Text,
	 --================ FROM LOCATION =================
	 cntds.from_location as FromLocation_Code,
	 CASE 
    WHEN geo.name = 'State_To_State' THEN (SELECT state_name FROM TBL_STATE WHERE row_id = cntds.from_location)
	WHEN geo.name = 'Pincode_to_Pincode' THEN (SELECT pincode FROM TBL_AREA WHERE row_id = cntds.from_location)
	When geo.name = 'Zone_To_Zone' Then (Select Title from tbl_region_head where row_id = cntds.from_location)
	When geo.name = 'City_Zone_To_City_Zone' Then (Select Title from tbl_city_zone_head where row_id = cntds.from_location)
	WHEN geo.name = 'City_To_City_Zone' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntds.from_location)
	WHEN geo.name = 'City_Zone_To_City' THEN (SELECT Title FROM tbl_city_zone_head WHERE row_id = cntds.from_location)
    WHEN geo.name = 'City_To_City' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntds.from_location)
    WHEN geo.name = 'City_to_Airport' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntds.from_location)
    WHEN geo.name = 'Airport_To_Airport' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntds.from_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Pincode_to_Airport' THEN (SELECT pincode FROM TBL_AREA WHERE row_id = cntds.from_location)
    WHEN geo.name = 'Airport_To_pincode' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntds.from_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Airport_to_City' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntds.from_location AND branch_type2app_elm = 168435525)
	WHEN geo.name = 'Area_To_Branches' THEN (SELECT name FROM TBL_AREA WHERE row_id = cntds.from_location)
	WHEN geo.name = 'Branch_To_Areas' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntds.from_location)
	WHEN geo.name = 'Branch_To_Branches' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntds.from_location)
	WHEN geo.name = 'Branch_To_Regions' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntds.from_location)
	WHEN geo.name = 'Region_To_Branches' THEN (SELECT regionname FROM TBL_REGION WHERE row_id = cntds.from_location)
            ELSE NULL
        END AS FromLocation_Text,

		--================ TO LOCATION =================
	 cntds.to_location As ToLocation_Code,
	 CASE WHEN geo.name = 'State_To_State' THEN (SELECT state_name FROM TBL_STATE WHERE row_id = cntds.to_location)
	 WHEN geo.name = 'Pincode_to_Pincode' THEN (SELECT pincode FROM TBL_AREA WHERE row_id = cntds.from_location)
	 When geo.name = 'Zone_To_Zone' Then (Select Title from tbl_region_head where row_id = cntds.to_location)
	 When geo.name = 'City_Zone_To_City_Zone' Then (Select Title from tbl_city_zone_head where row_id = cntds.to_location)
	WHEN geo.name = 'City_To_City_Zone' THEN (SELECT Title FROM tbl_city_zone_head WHERE row_id = cntds.to_location)
    WHEN geo.name = 'City_To_City' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntds.to_location)
    WHEN geo.name = 'City_to_Airport' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntds.to_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Airport_To_Airport' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntds.to_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Pincode_to_Airport' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntds.to_location AND branch_type2app_elm = 168435525)
    WHEN geo.name = 'Airport_To_pincode' THEN (SELECT pincode FROM TBL_AREA WHERE row_id = cntds.to_location)
    WHEN geo.name = 'Airport_to_City' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntds.to_location)
	WHEN geo.name = 'City_Zone_To_City' THEN (SELECT city_name FROM TBL_CITY WHERE row_id = cntds.to_location)
	WHEN geo.name = 'Area_To_Branches' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntds.to_location)
	WHEN geo.name = 'Branch_To_Areas' THEN (SELECT name FROM TBL_AREA WHERE row_id = cntds.to_location)
	WHEN geo.name = 'Branch_To_Branches' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntds.to_location)
	WHEN geo.name = 'Branch_To_Regions' THEN (SELECT regionname FROM TBL_REGION WHERE row_id = cntds.from_location)
	WHEN geo.name = 'Region_To_Branches' THEN (SELECT branch_name FROM TBL_BRANCH WHERE row_id = cntds.from_location)

        END AS ToLocation_Text,

		--================ TRANSPORT, CHARGES, ETC. =================
	 cntds.transport_mode2app_elm as TransportMode_Code,
	 (Select name from TBL_APP_LIST_ELM where row_id = cntds.transport_mode2app_elm) as TransportMode_Text,
	 cntds.charge2charge_head as ChargeHead_Code,
	 (Select title from TBL_CHRG_HEAD where row_id = cntds.charge2charge_head) as ChargeHead_Text,
	 cntds.km_start,
	 cntds.km_end,
     cntds.weight_start,
	 cntds.weight_end,
	 cntds.minAmt,
	 cntds.is_club_charges,
	 cntds.charge_unit2app_elm as ChargeUnit_Code,
	 (Select name from TBL_APP_LIST_ELM where row_id = cntds.charge_unit2app_elm) as ChargeUnit_Text,
	 cntds.charge_apply_type2app_elm as ChargeType_Code,
	 (Select name from TBL_APP_LIST_ELM where row_id = cntds.charge_apply_type2app_elm) as ChargeType_Text,
	 cntds.rate_amount,
	 cntds.minimum_weight,
	 cntds.consignor2bus_cust as Consignor_Code,
	 (Select cust_name from TBL_BUS_CUST where row_id = cntds.consignor2bus_cust) as Consignor_Text,
	 cntds.consignee2bus_cust as Consignee_Code,
	 (Select cust_name from TBL_BUS_CUST where row_id = cntds.consignee2bus_cust) as Consignee_Text,
	 cntds.Pkg_type2app_elm as PkgType_Code,
	 (Select name from TBL_APP_LIST_ELM where row_id = cntds.Pkg_type2app_elm) as PkgType_Text,
	 cntds.item2item_master as Item_Code,
	 (Select itemname from TBL_ITEM_MASTER where row_id = cntds.item2item_master) as Item_Text,
	  cntds.vehicle_type2app_elm as VehicleType_Code,
	 (Select type_id from TBL_VEHICLE_TYPE where row_id = cntds.vehicle_type2app_elm) as VehicleType_Text,
	  cntds.lr_type2app_elm as LrType_Code,
	 (Select name from TBL_APP_LIST_ELM where row_id = cntds.lr_type2app_elm) as LrType_Text
	 from tbl_contract_details cntds
	 left join TBL_AREA area With (NoLock) On area.row_id = cntds.from_location
	 left join TBL_APP_LIST_ELM geo On geo.row_id = cntds.geo_scope2app_elm
	 where cntds.contract_id2contract_head = @nEntityRowId;



	 --charges 

	 select 
	 cntdc .row_id,
	 cntdc.contract_id2contract_head,
	 cntdc.charge2charge_head ChargeHeads_Code,
	 tce.title as ChargeHeads_Text,
	 cntdc.charge_apply2app_list_elm as ChargesApply_Code,
	 a.elm_ref as ChargesApply_Text,
	 cntdc.amount,
	 cntdc.min_amount
	 from tbl_contract_charges cntdc
	 left join TBL_CHRG_HEAD tce WITH (NOLOCK) ON tce.row_id=cntdc.charge2charge_head
	 left join TBL_APP_LIST_ELM a  WITH (NOLOCK) ON a.row_id=cntdc.charge_apply2app_list_elm
	 where  cntdc.contract_id2contract_head = @nEntityRowId;

	


	 -----for attachment details

	 select 
	   sc.row_id,
	   sc.scontract_attachment2scontract_head,
	   sc.img_name,
	   sc.attachmentid,
	   sc.img_extension,
	   sc.linked_dt
      from 
	   TBL_CONTRACT_ATTACHMENT sc  with (nolock)
	    where 
	          sc.scontract_attachment2scontract_head = @nEntityRowId;
    PRINT('Data fetched')

	SET NOCOUNT OFF;
END;
GO




