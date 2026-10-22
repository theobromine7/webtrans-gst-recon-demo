

Alter Procedure Sp_CreateCntrFromPreCntr
 @PreCntrHeaderRowId INT   -- Example: specify your PreCntrHeaderRowId
 AS
Begin
 begin tran t1
 begin try

DECLARE @NewCntrHeadRowId BIGINT,@NewGeoScopeId BIGINT,@NewGeoScopeDtlRowId BIGINT,@NewChargeScopeRowId1 BIGINT,
@NewChargeScopeRowId2 BIGINT,@NewChargeScopeRowId3 BIGINT,@NewConsRowId BIGINT;


Declare @FromBranch bigint,@ToBranch bigint, @ItemsElm bigint, @PkgElm bigint, @FromKM float, @ToKM float,
 @FreightRate float, @DoorDeliveryRate float, @HamaliRate float, @UnitsElm bigint, @VehiTypeElm bigint,@ConsigneeCust bigint,@GenUnitsElm bigint;

-- Step 1: Insert into tbl_cntr_head

-- Generate new contract header row ID
EXEC [sp_CreateRowID_new] @site_id = 1, @tbl_id = 26, @row_id = @NewCntrHeadRowId OUT; -- cntr_head

-- Insert into tbl_cntr_head
INSERT INTO tbl_cntr_head (row_id, cntr_id, start_dt, end_dt, eff_dt, creation_dt, po_ref, 
                           note, submt_dt, new_dt, finalzed_dt, self_contract, contract_terms, 
                           invoice_contract, min_wt, freekg, isoda, createdate, updatedate, 
                           cntr_type2app_elm, cntr_status2app_elm, cntr_validstatus2app_elm, 
                           cntr_party2bus_cust, cntr_head2br, cntr_head2bus_acc, cntr_owner2contact, 
                           cntr_receiver2contact, cntr_created2user)
SELECT @NewCntrHeadRowId, pre_contract_no AS cntr_id, cntr_start_date AS start_dt, cntr_end_date AS end_dt, 
       cntr_effective_date AS eff_dt, GETDATE() AS creation_dt, NULL AS po_ref, cntr_Remark AS note, 
       GETDATE() AS submt_dt, NULL AS new_dt, GETDATE() AS finalzed_dt, 0 AS self_contract, 
       cntr_Remark AS contract_terms, 0 AS invoice_contract, 0 AS min_wt, NULL AS freekg, 
       0 AS isoda, GETDATE() AS createdate, GETDATE() AS updatedate, 268435573 AS ContractType_Code,  
       268435662 AS ContractStatus_Code, 268435547 AS ContractValidStatus_Code, customer_id AS ContractParty_Code, 
       cntr_created2branch AS CustBelongBranch_Code, cntr_created2bus_acc AS ContractBelongAccount_Code, 
       NULL AS ContactOwner_Code, NULL AS ContactReceiver_Code, approvedby AS UserCreated_Code
FROM tbl_pre_contract_head 
WHERE row_id = @PreCntrHeaderRowId;


-- Declare cursor to loop over tbl_Pre_contract_Details rows
DECLARE detail_cursor CURSOR FOR
SELECT  cntr_det2cntr_head, frmbr2branch, tobr2branch, items2app_elm, 
       pkg_type2app_elm, freight_rate, door_delivery_rate, hamali_rate, 
       FromKM, ToKM, units2app_elm, vehi_type2app_elm, cone2bus_cust,genunits2app_elm
FROM tbl_Pre_contract_Details
WHERE cntr_det2cntr_head = @PreCntrHeaderRowId;

OPEN detail_cursor;
FETCH NEXT FROM detail_cursor INTO  @PreCntrHeaderRowId, @FromBranch, @ToBranch, @ItemsElm, 
                                       @PkgElm, @FreightRate, @DoorDeliveryRate, @HamaliRate, 
                                       @FromKm, @ToKm, @UnitsElm, @VehiTypeElm, @ConsigneeCust,@GenUnitsElm;

-- Loop through all rows in tbl_Pre_contract_Details
WHILE @@FETCH_STATUS = 0
BEGIN 

    -- Step 2: Insert into tbl_cntr_geo_scope
    EXEC [sp_CreateRowID_new] @site_id = 1, @tbl_id = 27, @row_id = @NewGeoScopeId OUT; -- cntr_geo_scope
    INSERT INTO tbl_cntr_geo_scope 
    (row_id, cntr_geo2cntr_head, from_br2branch, cntr_geo_type2app_elm, mat_item2app_elm, 
     mat_pkg_type2app_elm, cntr_geo_coll_type2coll_type, cntr_geo_del_type2del_type, 
     from_km, to_km, createdate)
    Select @NewGeoScopeId, @NewCntrHeadRowId, @FromBranch, 268435585, @ItemsElm, @PkgElm, 
     268435782, 268435783, @FromKm, @ToKm, GETDATE() ;

    -- Step 3: Insert into tbl_cntr_geo_scope_details
    EXEC [sp_CreateRowID_new] @site_id = 1, @tbl_id = 117, @row_id = @NewGeoScopeDtlRowId OUT; -- cntr_geo_scope_details
    INSERT INTO tbl_cntr_geo_scope_details    (row_id, cntr_to_br2branch, cntr_geo_scp_det2cntr_geo_scp, createdate)
     Select @NewGeoScopeDtlRowId, @ToBranch, @NewGeoScopeId, GETDATE();

    -- Step 4: Insert into tbl_cntr_charge_scope_details (Freight Rate)
	if isnull(@FreightRate,0)!=0
	begin
    EXEC [sp_CreateRowID_new] @site_id = 1, @tbl_id = 118, @row_id = @NewChargeScopeRowId1 OUT; -- cntr_charge_scope_details
    INSERT INTO tbl_cntr_charge_scope_details 
    (row_id, input1, input2, amount, mat_item2app_elm, mat_pkg_type2app_elm, 
     chrge_scope2app_elm, chrge_unit2app_elm, chrg_apply2app_elm, chrg2chrg_head, 
     cntr_chrge_det2cntr_geo_scope, extra_chrg_units2app_elm, cntr_chrge_scope_det2cntr_head, 
     cntr_cd_vch_type2vehicl_type, createdate, updatedate, Applychrge_unit2app_elm)
    Select 
    @NewChargeScopeRowId1, @FromKm, @ToKm, @FreightRate, @ItemsElm, @PkgElm, 
     268435595, @GenUnitsElm, @UnitsElm, 268435583, @NewGeoScopeId, 268435600, 
     @NewCntrHeadRowId, @VehiTypeElm, GETDATE(), GETDATE(), 268435774;
	 end

    -- Step 5: Insert into tbl_cntr_charge_scope_details (Door Delivery Rate)
	if isnull(@DoorDeliveryRate,0)!=0
	begin
    EXEC [sp_CreateRowID_new] @site_id = 1, @tbl_id = 118, @row_id = @NewChargeScopeRowId2 OUT; -- cntr_charge_scope_details
    INSERT INTO tbl_cntr_charge_scope_details 
    (row_id, input1, input2, amount, mat_item2app_elm, mat_pkg_type2app_elm, 
     chrge_scope2app_elm, chrge_unit2app_elm, chrg_apply2app_elm, chrg2chrg_head, 
     cntr_chrge_det2cntr_geo_scope, extra_chrg_units2app_elm, cntr_chrge_scope_det2cntr_head, 
     cntr_cd_vch_type2vehicl_type, createdate, updatedate, Applychrge_unit2app_elm)
    Select 
    @NewChargeScopeRowId2, @FromKm, @ToKm, @DoorDeliveryRate, @ItemsElm, @PkgElm, 
     268435595,  @GenUnitsElm, @UnitsElm, 268435587, @NewGeoScopeId, 268435600, 
     @NewCntrHeadRowId, @VehiTypeElm, GETDATE(), GETDATE(), 268435774;
	 end

    -- Step 6: Insert into tbl_cntr_charge_scope_details (Hamali Rate)
	if isnull(@HamaliRate,0)!=0
	begin
    EXEC [sp_CreateRowID_new] @site_id = 1, @tbl_id = 118, @row_id = @NewChargeScopeRowId3 OUT; -- cntr_charge_scope_details
    INSERT INTO tbl_cntr_charge_scope_details 
    (row_id, input1, input2, amount, mat_item2app_elm, mat_pkg_type2app_elm, 
     chrge_scope2app_elm, chrge_unit2app_elm, chrg_apply2app_elm, chrg2chrg_head, 
     cntr_chrge_det2cntr_geo_scope, extra_chrg_units2app_elm, cntr_chrge_scope_det2cntr_head, 
     cntr_cd_vch_type2vehicl_type, createdate, updatedate, Applychrge_unit2app_elm)
    Select 
     @NewChargeScopeRowId3, @FromKm, @ToKm, @HamaliRate, @ItemsElm, @PkgElm, 
     268435595,  @GenUnitsElm, @UnitsElm, 268435612, @NewGeoScopeId, 268435600, 
     @NewCntrHeadRowId, @VehiTypeElm, GETDATE(), GETDATE(), 268435774;
	 end

    -- Step 7: Insert into tbl_cntr_consgnee_det
	if isnull(@ConsigneeCust,0)!=0
	begin
    EXEC [sp_CreateRowID_new] @site_id = 1, @tbl_id = 146, @row_id = @NewConsRowId OUT; -- cntr_consgnee_det
     INSERT INTO tbl_cntr_consgnee_det   (row_id, cntr_consignee2cntr_heads, cntr_cone2bus_cust, cntr_consgnee_det2cntr_chrge_det, createdate)
     Select @NewConsRowId, @NewCntrHeadRowId, @ConsigneeCust, @NewChargeScopeRowId1, GETDATE();
	 end

	
    -- Fetch the next row
    FETCH NEXT FROM detail_cursor INTO  @PreCntrHeaderRowId, @FromBranch, @ToBranch, @ItemsElm, 
                                          @PkgElm, @FreightRate, @DoorDeliveryRate, @HamaliRate, 
                                          @FromKm, @ToKm, @UnitsElm, @VehiTypeElm, @ConsigneeCust,@GenUnitsElm;
END;

CLOSE detail_cursor;
DEALLOCATE detail_cursor;

Commit tran t1
end try
begin catch
Rollback tran t1
Select ERROR_LINE(),ERROR_MESSAGE(),ERROR_PROCEDURE(),ERROR_NUMBER()
End Catch 
end