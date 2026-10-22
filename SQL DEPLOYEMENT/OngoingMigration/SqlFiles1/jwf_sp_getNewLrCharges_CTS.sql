 
   
ALTER procedure [dbo].[jwf_sp_getNewLrCharges]    
(    
 @nLoginBusAccRowId int,    
 @sChargeTemp varchar(50)='LR'    
)      
as      
begin    
 select cast(row_id * -1 as int) as row_id, null as lr_chrg_item2lr_head, null as amount,    
  ChargeHead_Code, ChargeHead_Text, createdate, updatedate, ChargeCode    
 from (    
  select *, row_number() over (order by rownumqry.ChargeHead_Text) as row_id     
  from (    
   select c.row_id as ChargeHead_Code, c.title as ChargeHead_Text,     
    null as amount, null as cntr_consgmt_chrg2cntr_head, null as createdate, null as updatedate,    
    right(chrg_code,3) as ChargeCode, a.rank    
   from tbl_chrg_tmpl_det a, tbl_chrg_tmpl_def b, tbl_chrg_head c, tbl_bus_acc d    
   where a.chrg_tmpl_det2chrg_tmpl_def = b.row_id    
   and   a.chrg_tmpl_det2chrg_head = c.row_id    
   --and   d.row_id = @nLoginBusAccRowId and   d.lr_charges2chrg_tmpl = b.row_id    
   and b.tml_id=@sChargeTemp    
       
   ) rownumqry    
 ) LrCharges    
 order by LrCharges.rank    
end    