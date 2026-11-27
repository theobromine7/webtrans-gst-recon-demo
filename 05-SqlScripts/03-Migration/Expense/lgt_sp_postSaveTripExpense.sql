IF OBJECT_ID('dbo.lgt_sp_postSaveTripExpense', 'P') IS NOT NULL
    DROP PROCEDURE dbo.lgt_sp_postSaveTripExpense;
GO


create    PROCEDURE [dbo].[lgt_sp_postSaveTripExpense]    
(     @nRowId INT,         @lIsNewEntry BIT,         @nLoginBranchRowId INT,    @nLoginAccount INT,    
    @nLoginUser INT,    
    @LoginDeptID INT,    
    @finYearID INT,     @sFinancialYear VARCHAR(4),         @sAddedRowIds VARCHAR(3000),         @sDeletedRowIds VARCHAR(3000),         @sJsonEntity VARCHAR(MAX),
    @PostTripExpenseOnSave BIT = 1) AS BEGIN    
    SET NOCOUNT ON;    
    
    DECLARE @sCustomErrMsg VARCHAR(500) = '';    
    
    BEGIN TRY    
        -------------------------------------------------------------------    
        -- Extract required values from JSON    
        -------------------------------------------------------------------    
        DECLARE @VehicleRowId INT,    
          @sNewExpenseId VARCHAR(20),    
                @TripHeadRowId INT,
                @LhsHeadRowId INT,
                @ChargeHeadRowId INT,    
                @Amount FLOAT,    
                @PaymentMode INT,    
                @TransactionDate DATE,    
                @TransactionId VARCHAR(100),    
                @Remarks VARCHAR(500);    
                 
           
    
     SELECT @TripHeadRowId = trip_id2trip_head,
            @LhsHeadRowId = COALESCE(NULLIF(lhs_id2lhs_head, 0),
                CASE WHEN Doc_Type2app_list = dbo.rwf_fn_getAppListElmRowId('CHALLAN_DOC_TYPE', 'LHS')
                     THEN Doc_Id END)
     FROM TBL_TRIP_EXPENSE_DETAILS
     WHERE row_id = @nRowId;

     IF @TripHeadRowId IS NULL
     BEGIN
         SET @TripHeadRowId = TRY_CONVERT(INT, JSON_VALUE(@sJsonEntity, '$.expenseHead.TripHead.Code'));
     END;

     IF ISNULL(@LhsHeadRowId, 0) <= 0
         SET @LhsHeadRowId = TRY_CONVERT(INT, JSON_VALUE(@sJsonEntity, '$.expenseHead.LhsHead.Code'));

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
           --exec lgt_sp_getNewExpenseId @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear, @sNewExpenseId=@sNewExpenseId output;        
      
  EXEC lgt_sp_generate_doc_SeriesNumber    
                @DepartmentRowId = NULL,    
                @BranchRowId = @nLoginBranchRowId,    
                @State = NULL,    
                @TripCategory = NULL,    
                @ComponentName = 'TRIPEXPENSE',    
                @GeneratedSeriesNumber = @sNewExpenseId OUTPUT;    
 update TBL_TRIP_EXPENSE_DETAILS set expense_id=@sNewExpenseId where row_id=@nRowId    
        END    

       IF ISNULL(@PostTripExpenseOnSave, 1) = 1
          AND (ISNULL(@TripHeadRowId, 0) > 0 OR ISNULL(@LhsHeadRowId, 0) > 0)
       BEGIN
           EXEC dbo.lgt_sp_posting_exp_trip_closing
               @nRowId = @TripHeadRowId,
               @nLhsHeadRowId = @LhsHeadRowId,
               @nLoginBranch = @nLoginBranchRowId,
               @nLoginAccount = @nLoginAccount,
               @nLoginUser = @nLoginUser,
               @LoginDeptID = @LoginDeptID,
               @finYearID = @finYearID;
       END;
    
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