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
    @QR_string NVARCHAR(max)=null  ,                  
 @Transaction_row_id int=null,                   
 @_f_obj_id int=null,                  
 @xml_dataforposting nvarchar(max) =null,                  
 @UTR_NO VARCHAR(MAX)=null,                  
 @REF_ID VARCHAR(MAX)=null,                
 @doc_id  VARCHAR(MAX)=null                
                       
AS                          
BEGIN                  
 DECLARE @ErrorMessage NVARCHAR(4000);                
    DECLARE @ErrorSeverity INT;                
    DECLARE @ErrorState INT;     
                
if @QR_string <> NULL    
begin       
 DECLARE @querystring NVARCHAR(MAX) = @QR_string            
             
DECLARE @amValue VARCHAR(20) = SUBSTRING(@querystring, CHARINDEX('&am=', @querystring) + 4, 20)            
SET @amValue = LEFT(@amValue, CHARINDEX('&', @amValue + '&') - 1)            
             
DECLARE @mamValue VARCHAR(20) = SUBSTRING(@querystring, CHARINDEX('&mam=', @querystring) + 5, 20)            
SET @mamValue = LEFT(@mamValue, CHARINDEX('&', @mamValue + '&') - 1)            
             
DECLARE @amFormatted VARCHAR(20) = LEFT(@amValue, LEN(@amValue) - 2) + '' + RIGHT(@amValue, 2)            
DECLARE @mamFormatted VARCHAR(20) = LEFT(@mamValue, LEN(@mamValue) - 2) + '' + RIGHT(@mamValue, 2)            
            
             
SET @querystring = REPLACE(@querystring, '&am=' + @amValue, '&am=' + @amFormatted)            
SET @querystring = REPLACE(@querystring, '&mam=' + @mamValue, '&mam=' + @mamFormatted)            
            
SET @QR_string=@querystring            
  end          
    -- Start the transaction                
    BEGIN TRY                
        BEGIN TRANSACTION;                
                     
 --table created to maintain log                
insert into tbl_sp_Phonepe_payment_log                
select  @transactionId,@amount,@paystatus, @payresponse, @order_id ,@QR_string,@Transaction_row_id,                
@_f_obj_id,@xml_dataforposting, @UTR_NO,@REF_ID,@doc_id,getdate()                
                
    -- Check if the transactionId already exists in the table                      
 declare @flag as int                      
  set @flag=(select count(transaction_id) from tbl_payment_status with(nolock) WHERE transaction_id = @transactionId)                        
    IF @flag=1                       
    BEGIN                   
      -- If the transactionId exists, update the existing record                          
    UPDATE tbl_payment_status                  
SET                  
    payment_status = @paystatus,                  
    QR_string = CASE WHEN @QR_string IS NOT NULL AND @QR_string <> '' THEN @QR_string ELSE QR_string END,                  
    amount = CASE WHEN @amount > 0 THEN @amount ELSE amount END,                  
    UTR_NO = CASE WHEN @UTR_NO IS NOT NULL AND @UTR_NO <> '' THEN @UTR_NO ELSE UTR_NO END,                  
    REF_ID = CASE WHEN @REF_ID IS NOT NULL AND @REF_ID <> '' THEN @REF_ID ELSE REF_ID END  ,                
 document_id= CASE WHEN @doc_id IS NOT NULL AND @doc_id <> '' THEN @doc_id ELSE document_id END,                
 modified_date=GETDATE()                
WHERE                  
    transaction_id = @transactionId;                  
                     
 if @paystatus='COMPLETED'                  
   BEGIN                  
   declare @Trans_row_id int,@_obj_id int;                  
                  
set @Trans_row_id=(select _f_row_id from tbl_payment_status  with(nolock)  WHERE transaction_id = @transactionId)                  
set @_obj_id=(select _f_obj_id from tbl_payment_status  with(nolock)  WHERE transaction_id = @transactionId)                  
                  
       exec dbo.LGT_USP_UPIPOSTING @transactionId ,@Trans_row_id ,@_obj_id                   
 END --   @paystatus='COMPLETED'                    
 --if payment failed then regenerate qr string                  
 if @paystatus='FAILED'                   
 BEGIN                  
   update tbl_payment_status set QR_string='' WHERE transaction_id = @transactionId                   
  END                  
 END                  
                  
    ELSE                          
    BEGIN                          
        -- If the transactionId does not exist, insert a new record                          
        INSERT INTO tbl_payment_status (transaction_id, amount, payment_status, payresponse_code, order_id, QR_string,created_date,_f_row_id,_f_obj_id,xml_dataforPosting)                          
        VALUES (@transactionId, @amount, @paystatus, @payresponse, @order_id, @QR_string,GETDATE(),@Transaction_row_id,@_f_obj_id,@xml_dataforposting)                      
    select * from tbl_payment_status  with(nolock) where transaction_id=@transactionId                  
    END                  
  COMMIT TRANSACTION;                
    END TRY                
    BEGIN CATCH                 
        SET @ErrorMessage = ERROR_MESSAGE();                
        SET @ErrorSeverity = ERROR_SEVERITY();                
        SET @ErrorState = ERROR_STATE();                
                 
        IF @@TRANCOUNT > 0                
        BEGIN                
            ROLLBACK TRANSACTION;                
        END                
                 
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);                
                   
    END CATCH                        
END 