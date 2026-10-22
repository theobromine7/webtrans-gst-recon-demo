if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_showqrstringWallet' and type = 'P')
begin
   drop procedure lgt_sp_showqrstringWallet;
end

go
 CREATE proc lgt_sp_showqrstringWallet     --lgt_sp_showqrstringWallet 12345           
@transctionid varchar(max)                
as                
BEGIN

   -- SELECT top 1
   --     transaction_id,
   --     amount,
   --    -- 'upi://pay?pa=RKTPLANAKAPALLI@ybl&pn=RKTPL%20ANAKAPALLI&am=6.00&mam=6.00&tr=7562471&tn=Payment%20for%207562471&mc=4789&mode=15&purpose=00' as QR_string,
   --   QR_string,
	  --status AS payment_status,
   --     created_on
   -- FROM TBL_WALLET_RECHARGE WITH (NOLOCK)
   -- WHERE transaction_id = @transctionid
                     
select case when document_id IS NOT NULL then document_id       
else transaction_id end as transaction_id      
,amount,QR_string ,payment_status ,created_date ,_f_row_id ,_f_obj_id  
from tbl_payment_status                
where (transaction_id=@transctionid  OR document_id=@transctionid)   

END