if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_showqrstring' and type = 'P')
begin
   drop procedure lgt_sp_showqrstring;
end

go
 CREATE proc lgt_sp_showqrstring                
@transctionid varchar(max)                
as                
begin              
                   
select case when document_id IS NOT NULL then document_id       
else transaction_id end as transaction_id      
,amount,QR_string ,payment_status ,created_date ,_f_row_id ,_f_obj_id  
from tbl_payment_status                
where (transaction_id=@transctionid  OR document_id=@transctionid)          
             
            
end