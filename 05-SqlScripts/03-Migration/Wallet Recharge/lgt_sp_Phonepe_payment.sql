if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_Phonepe_payment' and type = 'P')
begin
   drop procedure lgt_sp_Phonepe_payment;
end
go

CREATE proc lgt_sp_Phonepe_payment                        
@transactionId nvarchar(50),                          
@amount float,                          
@paystatus NVARCHAR(50)=null,                          
@payresponse NVARCHAR(50)=null,                          
@order_id NVARCHAR(50),                          
@QR_string NVARCHAR(max)=null,                  
@Transaction_row_id int=null,                   
@_f_obj_id int=null,                  
@xml_dataforposting nvarchar(max)=null,                  
@UTR_NO VARCHAR(MAX)=null,                  
@REF_ID VARCHAR(MAX)=null,                
@doc_id  VARCHAR(MAX)=null                

AS                          
BEGIN                  

BEGIN TRY                
BEGIN TRANSACTION;                

------------------------------------------------
-- LOG ENTRY
------------------------------------------------
insert into tbl_sp_Phonepe_payment_log                
select  
@transactionId,@amount,@paystatus,@payresponse,@order_id,
@QR_string,@Transaction_row_id,@_f_obj_id,@xml_dataforposting,
@UTR_NO,@REF_ID,@doc_id,getdate()                

------------------------------------------------
-- CHECK PAYMENT STATUS TABLE
------------------------------------------------
IF EXISTS (SELECT 1 FROM tbl_payment_status WHERE transaction_id=@transactionId)
BEGIN

UPDATE tbl_payment_status
SET
payment_status=@paystatus,
amount=CASE WHEN @amount>0 THEN @amount ELSE amount END,
QR_string=CASE WHEN @QR_string IS NOT NULL AND @QR_string<>'' THEN @QR_string ELSE QR_string END,
UTR_NO=CASE WHEN @UTR_NO IS NOT NULL AND @UTR_NO<>'' THEN @UTR_NO ELSE UTR_NO END,
REF_ID=CASE WHEN @REF_ID IS NOT NULL AND @REF_ID<>'' THEN @REF_ID ELSE REF_ID END,
document_id=CASE WHEN @doc_id IS NOT NULL AND @doc_id<>'' THEN @doc_id ELSE document_id END,
modified_date=GETDATE()
WHERE transaction_id=@transactionId

END
ELSE
BEGIN

INSERT INTO tbl_payment_status
(
transaction_id,
amount,
payment_status,
payresponse_code,
order_id,
QR_string,
created_date,
_f_row_id,
_f_obj_id,
xml_dataforPosting
)
VALUES
(
@transactionId,
@amount,
@paystatus,
@payresponse,
@order_id,
@QR_string,
GETDATE(),
@Transaction_row_id,
@_f_obj_id,
@xml_dataforposting
)

END

------------------------------------------------
-- WALLET RECHARGE TABLE UPDATE / INSERT
------------------------------------------------

IF EXISTS (SELECT 1 FROM TBL_WALLET_RECHARGE WHERE transaction_id=@transactionId)
BEGIN

UPDATE TBL_WALLET_RECHARGE
SET
status=@paystatus,
UTR_NO=CASE WHEN @UTR_NO IS NOT NULL AND @UTR_NO<>'' THEN @UTR_NO ELSE UTR_NO END,
reference_no=CASE WHEN @REF_ID IS NOT NULL AND @REF_ID<>'' THEN @REF_ID ELSE reference_no END,
QR_string=CASE WHEN @QR_string IS NOT NULL AND @QR_string<>'' THEN @QR_string ELSE QR_string END,
order_id=@order_id,
modified_date=GETDATE()
WHERE transaction_id=@transactionId

END
ELSE
BEGIN

INSERT INTO TBL_WALLET_RECHARGE
(
row_id,
transaction_id,
amount,
QR_string,
status,
created_on,
UTR_NO,
order_id,
_f_row_id,
_f_obj_id,
xml_dataforPosting
)
VALUES
(
NEXT VALUE FOR dbo.row_id_sequence, -- or your row generator
@transactionId,
@amount,
@QR_string,
@paystatus,
GETDATE(),
@UTR_NO,
@order_id,
@Transaction_row_id,
@_f_obj_id,
@xml_dataforposting
)

END

------------------------------------------------
-- POSTING WHEN PAYMENT SUCCESS
------------------------------------------------

IF @paystatus='COMPLETED'
BEGIN

DECLARE @Trans_row_id int,@_obj_id int

SELECT 
@Trans_row_id=_f_row_id,
@_obj_id=_f_obj_id
FROM tbl_payment_status
WHERE transaction_id=@transactionId

exec dbo.LGT_USP_UPIPOSTING
@transactionId,
@Trans_row_id,
@_obj_id

END

------------------------------------------------

COMMIT TRANSACTION                

END TRY                
BEGIN CATCH                

IF @@TRANCOUNT>0
ROLLBACK TRANSACTION

DECLARE @ErrorMessage NVARCHAR(4000)
SET @ErrorMessage=ERROR_MESSAGE()

RAISERROR(@ErrorMessage,16,1)

END CATCH                

END