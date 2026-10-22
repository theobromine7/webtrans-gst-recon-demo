
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveVendorMasterEntity') and type = 'P')
begin
 drop procedure lgt_sp_postSaveVendorMasterEntity;
end
go

create proc lgt_sp_postSaveVendorMasterEntity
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
    DECLARE @sCustomErrMsg VARCHAR(500) = '', @sLhsSaveFailedMsg VARCHAR(500) = '';    
    DECLARE @sNewLhsNo VARCHAR(20) = '';   

select row_id from TBL_BUS_CUST where row_id = @nRowId;

DECLARE 
    @PartyName NVARCHAR(300),
    @NewLedgerRowId INT,
    @DefaultMainGroupId INT = 268435493, -- Sundry Debtors ID
    @DefaultMainGroupName NVARCHAR(200) = 'Sundry Debtors',
	@DefaultStatusId Int = 268435547,
	@DefaultDepartmentId Int = 268435457;

IF ISJSON(@sJsonEntity) = 1
BEGIN
    SELECT 
        @PartyName = JSON_VALUE(@sJsonEntity, '$.partyMaster.CustName');
END

IF (@lIsNewEntry = 1 AND ISNULL(@PartyName,'') <> '')
BEGIN

   
    SELECT @NewLedgerRowId = row_id 
    FROM TBL_LEDGERS 
    WHERE sub_name = @PartyName;

    IF @NewLedgerRowId IS NULL
    BEGIN
       
        SELECT @NewLedgerRowId = ISNULL(MAX(row_id),0) + 1 
        FROM TBL_LEDGERS;

        INSERT INTO TBL_LEDGERS
        (
            row_id,
            sub_name,
            ledgers2maingroup,
            groupname,
            create_date,
			obj_status2app_elm,
			ledger2bus_acc
        )
        VALUES
        (
            @NewLedgerRowId,
            @PartyName,
            @DefaultMainGroupId,     -- IMPORTANT FIX
            @DefaultMainGroupName,   -- For display
            GETDATE(),
			@DefaultStatusId,
			@DefaultDepartmentId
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
End

GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 
Normal_Exit:    
    RETURN;    
END; 
GO