SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_postSaveAuxiliaryBillEntity
(
    @ChHDID            int,
    @LoginBranchID     int,
    @LoginAccountID    int,
    @LoginUserID       int,
    @LoginDeptID       int,
    @isNew             int,
    @sLRLastStatusIDs  varchar(max),
    @sDeletedGcRowIds  varchar(max),
    @sAddedGCRowIds    varchar(max),
    @JsonData          varchar(max),
    @finYearID         int
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @own_tran bit = 0;

    IF @@TRANCOUNT = 0
    BEGIN
        BEGIN TRANSACTION;
        SET @own_tran = 1;
    END;

    BEGIN TRY
        UPDATE dbo.TBL_CHALLEN_HEAD_SALES
        SET chal_sale_sub_type = 'JU'
        WHERE row_id = @ChHDID;

        IF @@ROWCOUNT = 0
            THROW 51320, 'Auxiliary bill not found.', 1;

        IF @isNew = 1
        BEGIN
            DECLARE
                @AUXILIARYBILL int,
                @getAuxiliaryNumber varchar(150),
                @nBillingState int;

            SELECT TOP (1) @AUXILIARYBILL = e.row_id
            FROM dbo.TBL_APP_LIST_ELM e
            INNER JOIN dbo.TBL_APP_LIST l
                ON l.row_id = e.list_elm2app_list
            WHERE l.list_ref = 'CHALLEN_TYPE'
              AND e.elm_ref = 'AUXILIARYBILL';

            IF ISNULL(@AUXILIARYBILL, 0) = 0
                THROW 51321, 'AUXILIARYBILL is not configured in the CHALLEN_TYPE app list.', 1;

            SELECT @nBillingState = chal_for2billingState
            FROM dbo.TBL_CHALLEN_HEAD_SALES
            WHERE row_id = @ChHDID;

            EXEC dbo.lgt_sp_GetCreditInvoiceNumber
                 @LoginBranchID,
                 @getAuxiliaryNumber OUTPUT,
                 @nBillingState;

            IF NULLIF(LTRIM(RTRIM(@getAuxiliaryNumber)), '') IS NULL
                THROW 51322, 'Auxiliary bill number generation failed.', 1;

            UPDATE dbo.TBL_CHALLEN_HEAD_SALES
            SET challen_id = @getAuxiliaryNumber,
                chal_type2app_elm = @AUXILIARYBILL
            WHERE row_id = @ChHDID;
        END;

        EXEC dbo.lgt_sp_account_posting_auxiliary_bill
             @ChHDID         = @ChHDID,
             @LoginBranchID  = @LoginBranchID,
             @LoginAccountID = @LoginAccountID,
             @LoginUserID    = @LoginUserID,
             @LoginDeptID    = @LoginDeptID,
             @isNew          = @isNew,
             @finYearID      = @finYearID;

        IF @own_tran = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_tran = 1 AND @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
