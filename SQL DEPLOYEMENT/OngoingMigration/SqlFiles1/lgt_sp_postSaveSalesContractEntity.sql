IF EXISTS (SELECT 1 
           FROM sys.objects 
           WHERE LOWER(name) = 'lgt_sp_postsavesalescontractentity' 
           AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_postSaveSalesCOntractEntity;
END
GO

CREATE PROCEDURE lgt_sp_postSaveSalesCOntractEntity (
    @nSalesCOntractHeadRowId INT,
    @lIsNewEntry BIT,   
    @nLoginBranchRowId INT,  
    @sFinancialYear VARCHAR(4),   
    @sAddedRowIds VARCHAR(3000),  
    @sDeletedRowIds VARCHAR(3000),
    @sJsOnEntity VARCHAR(MAX)
)  
AS
BEGIN 

    DECLARE 
        @sCustomErrMsg VARCHAR(500) = '', 
        @sLhsSaveFailedMsg VARCHAR(500) = '',
        @sNewSalesCOntractNo VARCHAR(20) = '',
        @CustomerCode INT,
        @ContractStatusCode INT,
        @StartDate DATETIME,
        @EndDate DATETIME;

    ------------------------------------------------------------------
    -- 🔹 Extract values from JSON
    ------------------------------------------------------------------
    SELECT 
        @CustomerCode = TRY_CAST(JSON_VALUE(@sJsOnEntity, '$.salescontracthead.Customer.Code') AS INT),
        @ContractStatusCode = TRY_CAST(JSON_VALUE(@sJsOnEntity, '$.salescontracthead.ContractStatus.Code') AS INT),
        @StartDate = TRY_CAST(JSON_VALUE(@sJsOnEntity, '$.salescontracthead.StartDate') AS DATETIME),
        @EndDate = TRY_CAST(JSON_VALUE(@sJsOnEntity, '$.salescontracthead.EndDate') AS DATETIME);

    ------------------------------------------------------------------
    -- 🔹 Date Validation (Optional but Recommended)
    ------------------------------------------------------------------
    IF (@EndDate < @StartDate)
    BEGIN
        SET @sCustomErrMsg = 'Contract End Date should not be less than Contract Start Date.';
        GOTO Custom_Error_Exit;
    END

    ------------------------------------------------------------------
    -- 🔹 Duplicate Validation
    ------------------------------------------------------------------
    IF EXISTS (
    SELECT 1
    FROM tbl_contract_head H
    WHERE H.customer2bus_cust = @CustomerCode
        AND H.status2app_elm = @ContractStatusCode   -- Same Status Only
        AND H.row_id <> ISNULL(@nSalesCOntractHeadRowId, 0)  -- Ignore same row in edit
        AND (
                (@StartDate BETWEEN H.start_date AND H.end_date)
             OR (@EndDate BETWEEN H.start_date AND H.end_date)
             OR (H.start_date BETWEEN @StartDate AND @EndDate)
            )
)
BEGIN
    SET @sCustomErrMsg = 
    'Duplicate contract exists for same Customer, Date Range and Contract Status.';
    GOTO Custom_Error_Exit;
END





------------------------------------------------------------------
-- Duplicate validation for Contract Details
------------------------------------------------------------------

--IF EXISTS
--(
--    SELECT 1
--    FROM tbl_contract_details T1
--    JOIN tbl_contract_details T2
--        ON T1.contract_id2contract_head = T2.contract_id2contract_head
--        AND ISNULL(T1.geo_scope2app_elm,0) = ISNULL(T2.geo_scope2app_elm,0)
--        AND ISNULL(T1.from_location,0) = ISNULL(T2.from_location,0)
--        AND ISNULL(T1.to_location,0) = ISNULL(T2.to_location,0)
--        AND ISNULL(T1.transport_mode2app_elm,0) = ISNULL(T2.transport_mode2app_elm,0)
--        AND ISNULL(T1.charge2charge_head,0) = ISNULL(T2.charge2charge_head,0)
--        AND ISNULL(T1.consignor2bus_cust,0) = ISNULL(T2.consignor2bus_cust,0)
--        AND ISNULL(T1.consignee2bus_cust,0) = ISNULL(T2.consignee2bus_cust,0)
--        AND ISNULL(T1.Pkg_type2app_elm,0) = ISNULL(T2.Pkg_type2app_elm,0)
--        AND ISNULL(T1.item2item_master,0) = ISNULL(T2.item2item_master,0)
--        AND ISNULL(T1.vehicle_type2app_elm,0) = ISNULL(T2.vehicle_type2app_elm,0)
--        AND ISNULL(T1.lr_type2app_elm,0) = ISNULL(T2.lr_type2app_elm,0)
--        AND ISNULL(T1.weight_start,0) = ISNULL(T2.weight_start,0)
--        AND ISNULL(T1.weight_end,0) = ISNULL(T2.weight_end,0)
--        AND T1.row_id <> T2.row_id
--        AND T1.contract_id2contract_head = @nSalesCOntractHeadRowId
--)
--BEGIN
--    SET @sCustomErrMsg =
--    'Duplicate contract detail found. Same configuration with same KM range already exists.';
    
--    GOTO Custom_Error_Exit;
--END



-- CHECK FOR DUPLICATE / OVERLAPPING RANGE
IF EXISTS
(
    SELECT 1
    FROM tbl_contract_details T1
    JOIN tbl_contract_details T2
        ON T1.contract_id2contract_head = T2.contract_id2contract_head
        AND T1.row_id < T2.row_id

        -- SAME CONFIGURATION
        AND ISNULL(T1.geo_scope2app_elm,0) = ISNULL(T2.geo_scope2app_elm,0)
        AND ISNULL(T1.from_location,0) = ISNULL(T2.from_location,0)
        AND ISNULL(T1.to_location,0) = ISNULL(T2.to_location,0)
        AND ISNULL(T1.transport_mode2app_elm,0) = ISNULL(T2.transport_mode2app_elm,0)
        AND ISNULL(T1.charge2charge_head,0) = ISNULL(T2.charge2charge_head,0)
        AND ISNULL(T1.consignor2bus_cust,0) = ISNULL(T2.consignor2bus_cust,0)
        AND ISNULL(T1.consignee2bus_cust,0) = ISNULL(T2.consignee2bus_cust,0)
        AND ISNULL(T1.Pkg_type2app_elm,0) = ISNULL(T2.Pkg_type2app_elm,0)
        AND ISNULL(T1.item2item_master,0) = ISNULL(T2.item2item_master,0)
        AND ISNULL(T1.vehicle_type2app_elm,0) = ISNULL(T2.vehicle_type2app_elm,0)
        AND ISNULL(T1.lr_type2app_elm,0) = ISNULL(T2.lr_type2app_elm,0)

        -- RANGE OVERLAP CHECK
        AND NOT (
            T1.weight_end < T2.weight_start
            OR
            T1.weight_start > T2.weight_end
        )

    WHERE T1.contract_id2contract_head = @nSalesCOntractHeadRowId
)
BEGIN
    SET @sCustomErrMsg =
    'Duplicate configuration found. Unit range overlaps with existing range.';
    
    GOTO Custom_Error_Exit;
END
    ------------------------------------------------------------------
    -- Existing Logic
    ------------------------------------------------------------------
    SELECT row_id 
    FROM tbl_cOntract_head 
    WHERE row_id = @nSalesCOntractHeadRowId;

    GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 

Normal_Exit:    
    RETURN;    

END;
GO




