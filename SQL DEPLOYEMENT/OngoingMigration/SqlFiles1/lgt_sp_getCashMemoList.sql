if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getCashMemoList') and type = 'P')
begin
   drop procedure lgt_sp_getCashMemoList;
end
  -- lgt_sp_getCashMemoList 268436368,'%%',1,0
go
  

create procedure  [dbo].[lgt_sp_getCashMemoList]                  
 @nLoginBranch int,                  
 @sUmbrellaSearchText varchar(30),                  
 @lIsShowOpenCashMemoList bit                   
as                  
begin                  
 select top 200                  
  a.row_id as RowId, a.challen_id as InvoiceNo, format(a.create_dt, 'dd/MM/yyyy') as CreateDate,                  
  a.total_amount as TotalAmount,               
  case               
  when a.chal_for2bus_cust is not null then (select cust_name from TBL_BUS_CUST with(nolock) where row_id=a.chal_for2bus_cust)              
  else ''              
  End as CustomerName,              
  a.chal_note as Remark,    
  a.isFinal,
  b.name as ModeofReceipt,  
  c.name as Status,  
  isnull(th.temposheet_no,'') as DrsNo,
  c.elm_ref as StatusRef
 from TBL_CHALLEN_HEAD_SALES a with(nolock) left outer join tbl_app_list_elm b with(nolock)--, TBL_BUS_CUST c 

on isnull(a.receiptmode2AppElm,0) = b.row_id  
 left join TBL_TEMPOSHEET_HEAD th on a._f_row_id=th.row_id   AND a._f_obj_id = 269
left outer join tbl_app_list_elm c with(nolock) on isnull(a.chal_status,0) = c.row_id   
 where   
-- isnull(_F_obj_id,0) <> 269 and
   a.chal_createdby2branch = @nLoginBranch and a.chal_sale_sub_type ='CS'                 
  
  and   1 = case                   
   when (@lIsShowOpenCashMemoList > 0) and (a.isFinal = 0) then 1                  
   when (@lIsShowOpenCashMemoList < 1) and (a.isFinal  = 1) then 1                  
   else 0                  
  end  
 and  1 = case                  
   when @sUmbrellaSearchText ='%' then 1                  
   when a.challen_id like @sUmbrellaSearchText then 1                  
   when a.total_amount like @sUmbrellaSearchText then 1                 
   else 0                  
  end                     
 -- and _f_row_id is null and _f_obj_id is null    
 and convert(date,create_dt ) >'01/25/2025'
 order by  convert(date,create_dt ), a.challen_id desc--- -  a.row_id desc;          
         
end;       
go
