IF OBJECT_ID('dbo.lgt_sp_postSaveTripExpense', 'P') IS NOT NULL
    DROP PROCEDURE dbo.lgt_sp_postSaveTripExpense;
GO

CREATE PROCEDURE dbo.lgt_sp_postSaveTripExpense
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

    DECLARE @sCustomErrMsg VARCHAR(500) = '';

    BEGIN TRY
        -------------------------------------------------------------------
        -- Extract required values from JSON
        -------------------------------------------------------------------
        DECLARE @VehicleRowId INT,
		        @sNewExpenseId VARCHAR(20),
                @TripHeadRowId INT,
                @ChargeHeadRowId INT,
                @Amount FLOAT,
                @PaymentMode INT,
                @TransactionDate DATE,
                @TransactionId VARCHAR(100),
                @Remarks VARCHAR(500);
             
        --SET @VehicleRowId     = JSON_VALUE(@sJsonEntity, '$.expenseHead.Vehicle.Code');
        --SET @TripHeadRowId    = JSON_VALUE(@sJsonEntity, '$.expenseHead.TripHead.Code');
        --SET @ChargeHeadRowId  = JSON_VALUE(@sJsonEntity, '$.expenseHead.ChargeHead.Code');
        --SET @Amount           = JSON_VALUE(@sJsonEntity, '$.expenseHead.Amount');
        --SET @PaymentMode      = JSON_VALUE(@sJsonEntity, '$.expenseHead.PaymentMode.Code');
        --SET @TransactionDate  = JSON_VALUE(@sJsonEntity, '$.expenseHead.TransactionDate');
        --SET @TransactionId    = JSON_VALUE(@sJsonEntity, '$.expenseHead.TransactionId');
        --SET @Remarks          = JSON_VALUE(@sJsonEntity, '$.expenseHead.Remarks');

        -------------------------------------------------------------------
        -- Example: Update Head table (optional - usually done in save SP)
        -------------------------------------------------------------------
        --UPDATE TBL_TRIP_EXPENSE_HEAD
        --SET 
        --    expense_head2vehicle_master = @VehicleRowId,
        --    expense_head2trip_head      = @TripHeadRowId,
        --    charge2charge_head          = @ChargeHeadRowId,
        --    amount                      = @Amount,
        --    payment_mode2app_elm        = @PaymentMode,
        --    transaction_date            = @TransactionDate,
        --    transaction_id              = @TransactionId,
        --    remarks                     = @Remarks,
        --    modify_date                 = GETDATE()
        --WHERE row_id = @nRowId;

        -------------------------------------------------------------------
        -- Handle Deleted Details
        -------------------------------------------------------------------
        IF ISNULL(@sDeletedRowIds, '') <> ''
        BEGIN
            DELETE FROM TBL_TRIP_EXPENSE_DETAILS
            WHERE row_id IN (SELECT value FROM STRING_SPLIT(@sDeletedRowIds, ','));
        END

        -------------------------------------------------------------------
        -- Handle Added Details (if detail JSON array is present)
        -------------------------------------------------------------------
        IF @lIsNewEntry = 1
        BEGIN
           exec lgt_sp_getNewExpenseId @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear, @sNewExpenseId=@sNewExpenseId output;				
	    update TBL_TRIP_EXPENSE_DETAILS set expense_id=@sNewExpenseId where row_id=@nRowId
        END

        -------------------------------------------------------------------
        -- Return Head Row Id
        -------------------------------------------------------------------
        SELECT row_id FROM TBL_TRIP_EXPENSE_DETAILS WHERE row_id = @nRowId;

    END TRY
    BEGIN CATCH
        SET @sCustomErrMsg = ERROR_MESSAGE();
        GOTO Custom_Error_Exit;
    END CATCH

    GOTO Normal_Exit;

    -------------------------------------------------------------------
    -- Error / Normal Exit
    -------------------------------------------------------------------
    Custom_Error_Exit:
        THROW 50001, @sCustomErrMsg, 0;

    Normal_Exit:
        RETURN;
END;