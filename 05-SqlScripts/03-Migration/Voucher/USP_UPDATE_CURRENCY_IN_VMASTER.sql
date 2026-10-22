  
   
alter proc USP_UPDATE_CURRENCY_IN_VMASTER  
@voucher_no varchar(100),  
@contra_to_branch int,
@rate int=1,  
@flag varchar(20)  
as  
begin  
if @flag ='UPDATE'   
begin  
  UPDATE TBL_VMASTER   
  SET vmaster2currency=@contra_to_branch,
  exchange_rate=@rate  
  where series_id  =@voucher_no  
  
   select isnull(vmaster2currency,0) as  vmaster2currency,isnull(exchange_rate,1) as rate from TBL_VMASTER  where series_id  =@voucher_no  
update TBL_VOUCHER_DETAIL 
set amount= actual_amount * @rate 
where voucherdetail2vmaster=(select row_id from tbl_vmaster where series_id=@voucher_no)

end  
else if @flag ='GET'  
begin  
  select isnull(vmaster2currency,0) as  vmaster2currency,isnull(exchange_rate,1) as rate from TBL_VMASTER  where series_id  =@voucher_no  
end  
end