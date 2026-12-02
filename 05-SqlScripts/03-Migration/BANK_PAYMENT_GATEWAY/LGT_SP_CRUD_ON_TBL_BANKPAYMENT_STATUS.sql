   if exists(select 1 from sys.objects where lower(name) = lower('LGT_SP_CRUD_ON_TBL_BANKPAYMENT_STATUS') and type = 'P')
begin
   drop procedure LGT_SP_CRUD_ON_TBL_BANKPAYMENT_STATUS;
end

go 
CREATE proc LGT_SP_CRUD_ON_TBL_BANKPAYMENT_STATUS                      
                      
@transaction_id nvarchar(100),                      
@_f_row_id varchar(100)=null,                      
@_f_obj_id varchar(100)=null,                      
@document_id nvarchar(100)=null,                      
@amount float=0,                      
@otp_reacived int=0,                      
@payment_status nvarchar(500)='Initiated',                      
@payresponse_code nvarchar(500)='Initiated',                      
@created_date datetime2=null,                      
@utr_no nvarchar(500)=null,                      
@REF_ID nvarchar(500)=null,                      
@Modified_date datetime2=null,                      
@Remark nvarchar(1000)=null,                      
@MESSAGE nvarchar(100)=null,                      
@Final_Trans_Status nvarchar(500) =null                      
as                      
begin                      
declare @DocAuthorizeStatus int = dbo.rwf_fn_getAppListElmRowId('DOC_AUTHORIZE_STATUS','DOC_AUTHORIZED');             
 declare @BillReceiptCredit int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');   --268435634          
          
--   insert start                      
if  not exists (select 1 from tbl_bankpayment_status where (_f_row_id=@_f_row_id and _f_obj_id=@_f_obj_id ) or  transaction_id =@transaction_id)                      
begin                      
if @_f_obj_id= 472                      
begin                      
if isnull(@amount,0) = 0                      
begin                      
select @amount=adv.amount,@document_id=lhsh.lhs_no                      
from TBL_LHS_HEAD lhsh join TBL_LHS_CHARGES lhsc on lhsh.row_id=lhsc.lhs_chrg_det2lhs_head                                                                                                                                   
 and lhsc.lhs_chrg_hd2chrg_hd=(select top 1 row_id from TBL_CHRG_HEAD where chrg_code='@ADL') and lhsc.amount > 0         
 inner join tbl_ICICI_DIESEL_ADV adv on adv.lhs_row_id=lhsh.row_id                     
 where adv.row_id=@_f_row_id and   isnull(lhsh.doc_approval_status2app_elm,0) =@DocAuthorizeStatus       
 and isnull(adv.amount,0) > 0                      
 end       
  if isnull(@amount,0) > 0      
 begin                     
insert into tbl_bankpayment_status (transaction_id,document_id,_f_row_id,_f_obj_id,Amount,otp_reacived,payment_status,payresponse_code,created_date,UTR_NO,REF_ID,Modified_date,Remark,MESSAGE,Final_Trans_Status)                      
values (@transaction_id,@document_id,@_f_row_id,@_f_obj_id,@amount,@otp_reacived,@payment_status,@payresponse_code,getdate(),@utr_no,@REF_ID,getdate(),@Remark,@MESSAGE,@Final_Trans_Status)                      
end      
end            
else if @_f_obj_id= 46                      
begin                      
if isnull(@amount,0) = 0                      
begin                      
select @amount=lhsc.amount,@document_id=lhsh.lhs_no                      
from TBL_LHS_HEAD lhsh join TBL_LHS_CHARGES lhsc on lhsh.row_id=lhsc.lhs_chrg_det2lhs_head                                                                                                                                   
 and lhsc.lhs_chrg_hd2chrg_hd=(select top 1 row_id from TBL_CHRG_HEAD where chrg_code='@BAD') and lhsc.amount > 0                      
 where lhsh.row_id=@_f_row_id and   isnull(lhsh.doc_approval_status2app_elm,0) =@DocAuthorizeStatus        
 and    isnull(lhsc.amount,0) > 0                  
 end          
   if isnull(@amount,0) > 0      
 begin                  
insert into tbl_bankpayment_status (transaction_id,document_id,_f_row_id,_f_obj_id,Amount,otp_reacived,payment_status,payresponse_code,created_date,UTR_NO,REF_ID,Modified_date,Remark,MESSAGE,Final_Trans_Status)                      
values (@transaction_id,@document_id,@_f_row_id,@_f_obj_id,@amount,@otp_reacived,@payment_status,@payresponse_code,getdate(),@utr_no,@REF_ID,getdate(),@Remark,@MESSAGE,@Final_Trans_Status)                      
  end       
end                    
else if @_f_obj_id= 131                      
begin                      
if isnull(@amount,0) = 0                     
begin                      
                      
select @amount=  vd.amount ,@document_id=br.bill_number                                                                                                                       
                                                                            
  FROM TBL_BILL_RECEIPTS br                                                                                                             
                                            
  join tbl_vmaster v on  isnull(v._f_obj_id,131)=131 and v. _f_row_id=br.row_id                            
  join tbl_voucher_detail vd on vd.voucherdetail2vmaster=v.row_id                                                                               
  and voucherdetail2ledgers=367200969  and vch_amt_type2app_elm=@BillReceiptCredit                      
   WHERE  br.row_id = @_f_row_id                                                                 
  and isnull(br.doc_approval_status2app_elm,0) =@DocAuthorizeStatus       
  and isnull(vd.amount,0) > 0                      
 end        
 if isnull(@amount,0) > 0      
 begin                    
insert into tbl_bankpayment_status (transaction_id,document_id,_f_row_id,_f_obj_id,Amount,otp_reacived,payment_status,payresponse_code,created_date,UTR_NO,REF_ID,Modified_date,Remark,MESSAGE,Final_Trans_Status)                      
values (@transaction_id,@document_id,@_f_row_id,@_f_obj_id,@amount,@otp_reacived,@payment_status,@payresponse_code,getdate(),@utr_no,@REF_ID,getdate(),@Remark,@MESSAGE,@Final_Trans_Status)                      
end      
end                      
end                       
--   insert end                      
                      
else                      
--  update block start                    
                    
begin                      
                    
UPDATE tbl_bankpayment_status                    
SET  payment_status      = CASE WHEN payment_status   IS NULL OR payment_status  = 'Initiated' or
  payment_status = 'PENDING FOR APPROVAL' THEN case when @utr_no <> '' then 'SUCCESS' else @payment_status end   ELSE payment_status END,                   
  payresponse_code    = CASE WHEN payresponse_code   IS NULL OR payresponse_code   = 'Initiated' or payresponse_code   = 'PENDING FOR APPROVAL' THEN case when @utr_no <> '' then 'SUCCESS' else @payresponse_code end   ELSE payresponse_code END,          
   UTR_NO    = CASE WHEN UTR_NO           IS NULL OR UTR_NO  = '' THEN @utr_no           ELSE utr_no END,                    
    REF_ID   = CASE WHEN REF_ID           IS NULL OR REF_ID           = '' THEN @REF_ID           ELSE REF_ID END,                    
    Modified_date    = GETDATE(),     Remark    = CASE WHEN Remark  IS NULL OR Remark  = '' THEN @Remark  ELSE Remark END,                    
MESSAGE = CASE WHEN MESSAGE   IS NULL OR MESSAGE  = '' THEN @MESSAGE   ELSE MESSAGE END                    
                      
WHERE transaction_id = @transaction_id  and isnull(@transaction_id,'0')<>'0' ;                      
        
 if not exists( select 1 from tbl_bankpayment_status  b     
inner join tbl_bank_api_call_log l with(nolock) on b.transaction_id=l.document_row_id    
where b.transaction_id=@transaction_id )    
begin    
UPDATE tbl_bankpayment_status                    
SET  payment_status = 'API Initilisation failed',payresponse_code = 'API Initilisation failed'                      
WHERE transaction_id = @transaction_id  and isnull(@transaction_id,'0')<>'0' and payment_status='UNKNOWN' ;    
end    
                    
end                      
                    
--  update block end                    
end 