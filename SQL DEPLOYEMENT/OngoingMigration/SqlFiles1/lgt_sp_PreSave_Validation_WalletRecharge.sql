
IF EXISTS ( SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_PreSave_Validation_WalletRecharge') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_PreSave_Validation_WalletRecharge;
END
GO

CREATE PROCEDURE lgt_sp_PreSave_Validation_WalletRecharge
(
    @JsonData NVARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RowId INT,
        @TransactionId VARCHAR(200);

    -- Get values from JSON
   SELECT
    @RowId        = JSON_VALUE(@JsonData, '$.walletRechargeHead.RowId'),
    @TransactionId = JSON_VALUE(@JsonData, '$.walletRechargeHead.TransactionId');

    IF (@RowId IS NULL OR @RowId = '' OR @RowId = -1)
        SET @RowId = NULL;

    -------------------------------------------------
    -- TRANSACTION ID DUPLICATE VALIDATION
    -------------------------------------------------

    -- Edit Mode
    IF @RowId IS NOT NULL
    BEGIN
        IF EXISTS (
            SELECT 1 
            FROM TBL_WALLET_RECHARGE 
            WHERE transaction_id = @TransactionId
            AND row_id <> @RowId
        )
        BEGIN
            SELECT 0 AS IsValid, 'Transaction ID already exists.' AS [Message];
            RETURN;
        END
    END
    ELSE
    BEGIN
        -- New Mode
        IF EXISTS (
            SELECT 1 
            FROM TBL_WALLET_RECHARGE 
            WHERE transaction_id = @TransactionId
        )
        BEGIN
            SELECT 0 AS IsValid, 'Transaction ID already exists.' AS [Message];
            RETURN;
        END
    END

    -------------------------------------------------
    -- VALIDATION PASSED
    -------------------------------------------------
    SELECT 1 AS IsValid, 'Validation passed.' AS [Message];

END
GO