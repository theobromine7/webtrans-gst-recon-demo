  /* 
	Date		:  11-06-2024
	SP Name		: lgt_sp_getNewBillReceiptId
	Description	: Get new  id before saving new  document, if save failed counter is lost
*/
-- exec lgt_sp_getBillReceiptList 268436497, '%',1
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getBillReceiptList' and type = 'P')
begin
   drop procedure lgt_sp_getBillReceiptList;
end

go
create procedure lgt_sp_getBillReceiptList  
 @nLoginBranch int,  
 @sUmbrellaSearchText varchar(30),  
 @lIsShowOpenList bit   
as  
begin  
 select top 1000  
  a.row_id as RowId, a.bill_number as BillNumber, format(a.billdate, 'dd/MM/yyyy') as CreateDate, b.cust_name as Customer 
    
 from TBL_BILL_RECEIPTS a, tbl_bus_cust b 
 where 
 a.bill_for2bus_cust =b.row_id
  and  a.bill_recfor2branch = @nLoginBranch   
 
 and  1 = case  
   when @sUmbrellaSearchText ='%' then 1  
   when a.bill_number like @sUmbrellaSearchText then 1  
   when b.cust_name like @sUmbrellaSearchText then 1  
   else 0  
  end     
 order by a.billdate desc;  
end;  
  