IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'lgt_sp_update_wallet_payment_status' 
    AND type = 'P'
)
DROP PROCEDURE lgt_sp_update_wallet_payment_status
GO

CREATE PROCEDURE lgt_sp_update_wallet_payment_status --lgt_sp_update_wallet_payment_status 5730338,'pending'
(
    @TransactionId VARCHAR(100),
    @PaymentStatus VARCHAR(50)
)
AS
BEGIN

    SET NOCOUNT ON;

    -----------------------------------------
    -- Update Wallet Recharge Table
    -----------------------------------------
    UPDATE TBL_WALLET_RECHARGE
    SET status = @PaymentStatus
    WHERE transaction_id = @TransactionId


    -----------------------------------------
    -- Update Payment Status Table
    -----------------------------------------
    UPDATE tbl_payment_status
    SET payment_status = @PaymentStatus
    WHERE transaction_id = @TransactionId


    -----------------------------------------
    -- Return Response
    -----------------------------------------
    SELECT 
        @TransactionId AS TransactionId,
        @PaymentStatus AS UpdatedStatus

END
GO