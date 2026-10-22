
  if exists(select 1 from sys.objects where LOWER(name) = LOWER('lgt_sp_postSavePartyMasterEntity') and type = 'P')
  BEGIN
      DROP PROCEDURE lgt_sp_postSavePartyMasterEntity;
  END
  GO
  
  CREATE PROCEDURE lgt_sp_postSavePartyMasterEntity
  (
      @nRowId INT,
      @lIsNewEntry BIT,
      @nLoginBranchRowId INT,
      @sFinancialYear VARCHAR(4),
      @sAddedRowIds VARCHAR(3000),
      @sDeletedRowIds VARCHAR(3000),
      @sJsonEntity VARCHAR(MAX)
  )
  AS
  BEGIN
      SET NOCOUNT ON;
  
      DECLARE @sCustomErrMsg VARCHAR(500) = '', @sLhsSaveFailedMsg VARCHAR(500) = '';
      DECLARE @sNewLhsNo VARCHAR(20) = '';  

     select row_id from TBL_BUS_CUST where row_id = @nRowId;
     

DECLARE 
    @PartyName NVARCHAR(300),
	@PartyTypeId INT,
    @NewLedgerRowId INT,
    @DefaultMainGroupId INT,
    @DefaultMainGroupName NVARCHAR(200),
	@DefaultStatusId Int = 268435547,
	@DefaultDepartmentId Int = 268435502,
	@WalkInPartyTypeId INT = 268435516,
	@ContractInnerQty FLOAT;
	

IF ISJSON(@sJsonEntity) = 1
BEGIN
    SELECT 
        @PartyName = JSON_VALUE(@sJsonEntity, '$.partyMaster.CustName'),
		@PartyTypeId = CAST(JSON_VALUE(@sJsonEntity, '$.partyMaster.BcType.Code') AS INT),
		@ContractInnerQty =
            CASE
                WHEN JSON_VALUE(@sJsonEntity, '$.partyMaster.IsApplyContractInner') = 'true' THEN 1
                WHEN JSON_VALUE(@sJsonEntity, '$.partyMaster.IsApplyContractInner') = 'false' THEN 0
                ELSE NULL
            END;
		 
END

UPDATE TBL_BUS_CUST
SET cntr_rate_inner_qty = @ContractInnerQty
WHERE row_id = @nRowId;

IF (@lIsNewEntry = 1 
    AND ISNULL(@PartyName,'') <> ''
    AND @PartyTypeId <> @WalkInPartyTypeId)
BEGIN

    IF (@PartyTypeId = 268435515)  
    BEGIN
        SET @DefaultMainGroupId = 268435493; 
        SET @DefaultMainGroupName = 'Sundry Debtors';
    END
    ELSE
    BEGIN
        SET @DefaultMainGroupId = 268435489; 
        SET @DefaultMainGroupName = 'Sundry Creditors';
    END
   
    SELECT @NewLedgerRowId = row_id 
    FROM TBL_LEDGERS 
    WHERE sub_name = @PartyName;

    IF @NewLedgerRowId IS NULL
    BEGIN
       
        SELECT @NewLedgerRowId = NEXT VALUE FOR seq_TBL_LEDGERS;

        INSERT INTO TBL_LEDGERS
        (
            row_id,
            sub_name,
            ledgers2maingroup,
            groupname,
            create_date,
			obj_status2app_elm
        )
        VALUES
        (
            @NewLedgerRowId,
            @PartyName,
            @DefaultMainGroupId,     -- IMPORTANT FIX
            @DefaultMainGroupName,   -- For display
            GETDATE(),
			@DefaultStatusId
        );
    END

	       IF NOT EXISTS (
    SELECT 1 
    FROM TBL_LEDGERS_DEPT
    WHERE ledger2ledgers = @NewLedgerRowId
      AND dept2bus_dept = @DefaultDepartmentId
)
BEGIN
    DECLARE @NewLedgerDeptRowId INT;

    SELECT @NewLedgerDeptRowId = NEXT VALUE FOR seq_LEDGERS_DEPT;

    INSERT INTO TBL_LEDGERS_DEPT
    (
        row_id,
        ledger2ledgers,
        dept2bus_dept
    )
    VALUES
    (
        @NewLedgerDeptRowId,
        @NewLedgerRowId,
        @DefaultDepartmentId
    );
END

    
    UPDATE TBL_BUS_CUST
    SET bus_cust_ledger2ledgers = @NewLedgerRowId
    WHERE row_id = @nRowId;

	IF @NewLedgerRowId IS NOT NULL
BEGIN

    IF NOT EXISTS (
        SELECT 1 
        FROM TBL_M2M_M2M_LEDGERS2COST_CATEGORY
        WHERE row_id_137 = @NewLedgerRowId
    )
    BEGIN
        INSERT INTO TBL_M2M_M2M_LEDGERS2COST_CATEGORY
        (
            row_id_137,
            row_id_179
        )
        VALUES
        (
            @NewLedgerRowId,
            -1
        );
    END

END

END

DECLARE @BillingGstNo NVARCHAR(50);

IF ISJSON(@sJsonEntity) = 1
BEGIN
    
    SELECT TOP 1 
        @BillingGstNo = JSON_VALUE(value, '$.GstCustWise')
    FROM OPENJSON(@sJsonEntity, '$.partyAddress')
    WHERE ISNULL(JSON_VALUE(value, '$.GstCustWise'), '') <> '';
END

IF ISNULL(@BillingGstNo, '') <> ''
BEGIN
    UPDATE TBL_BUS_CUST
    SET billing_party_gst_no = @BillingGstNo
    WHERE row_id = @nRowId;

	UPDATE tbl_bus_cust_gst_status
    SET gstcust_no = @BillingGstNo
    WHERE gst_no2buscust = @nRowId;
END
    --  DECLARE @PartyAddresses TABLE (
    --      party_address_row_id INT,
    --      address_line1 NVARCHAR(255),
    --      address_line2 NVARCHAR(255),
    --      pincode NVARCHAR(20),
    --      state_id INT,
    --      country_id INT,
    --      area_id INT,
    --      district_id INT,
		  --active INT,
    --      region_id INT,
    --      city_id INT
    --  );  
     
    --  IF ISJSON(@sJsonEntity) > 0 and EXISTS(select 1 from OPENJSON(@sJsonEntity, '$.partyAddress'))
    --  BEGIN

    --      INSERT INTO @PartyAddresses (party_address_row_id, address_line1, address_line2, pincode, state_id,
		  --country_id, area_id, district_id, active, region_id, city_id)

    --      select
    --          JSON_VALUE(value, '$.RowId'),
    --          JSON_VALUE(value, '$.Line1'),
    --          JSON_VALUE(value, '$.Line2'),
    --          JSON_VALUE(value, '$.Pincode'),
    --          CAST(JSON_VALUE(value, '$.AddressStateId.Code')AS INT),
    --          CAST(JSON_VALUE(value, '$.AddressCountryId.Code') AS INT),
    --          CAST(JSON_VALUE(value, '$.AddressAreaId.Code') AS INT),
    --          CAST(JSON_VALUE(value, '$.AddressDistrictId.Code') AS INT),
    --          JSON_VALUE(value, '$.Active'),
    --          CAST(JSON_VALUE(value, '$.RegionId.Code') AS INT),
    --          CAST(JSON_VALUE(value, '$.CityId.Code') AS INT)

    --      from
    --          OPENJSON(@sJsonEntity, '$.partyAddress');
    --  END  

	 -- Declare @multi_row_id int;
    
  --    UPDATE ma
  --    SET        
  --        ma.line1 = pa.address_line1,
  --        ma.line2 = pa.address_line2,
		--  ma.pincode = pa.pincode,
		--  ma.address2state = pa.state_id,
		--  ma.address2country = pa.country_id,
		--  ma.address2area = pa.area_id,
		--  ma.address2district = pa.district_id,
		--  ma.updatedate = GETDATE(),
		--  ma.active = pa.active,
		--  ma.address2bus_cust = @nRowId,
		--  ma.new_master_row_id = pa.party_address_row_id

  --    from
  --        TBL_MULTI_ADDRESS AS ma	

  --    INNER JOIN
  --        @PartyAddresses AS pa ON ma.new_master_row_id = pa.party_address_row_id;  
    
  --    INSERT INTO TBL_MULTI_ADDRESS (line1, line2, pincode,address2state, address2country, address2area,
	 --address2district, createdate, active, address2bus_cust, new_master_row_id)
  --    select	      
  --        pa.address_line1,
  --        pa.address_line2,
  --        pa.pincode,
  --        pa.state_id,
		--  pa.country_id,
		--  pa.area_id,
		--  pa.district_id,
		--  getdate(),
		--  pa.active,
		--  @nRowId,
		--  pa.party_address_row_id
		  
		--  from
  --        @PartyAddresses AS pa
  --    LEFT JOIN
  --        TBL_MULTI_ADDRESS AS ma ON ma.new_master_row_id = pa.party_address_row_id
  --    where
  --        ma.new_master_row_id IS NULL;
  
  Normal_Exit:
      RETURN;
  END;
  GO









  