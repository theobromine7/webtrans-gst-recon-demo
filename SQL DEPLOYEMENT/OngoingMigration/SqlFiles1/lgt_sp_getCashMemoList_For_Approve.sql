if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getCashMemoList_For_Approve') and type = 'P')
begin
   drop procedure lgt_sp_getCashMemoList_For_Approve;
end
go
  -- lgt_sp_getCashMemoList_For_Approve '','',268436491,268436404,'%%',false

create procedure  [dbo].[lgt_sp_getCashMemoList_For_Approve]   
 @FromDate DATE ,                                                                                                                      
    @ToDate DATE, 
 @nLoginBranch INT = 0, 
 @nLoginUser INT = 0, 
 @sUmbrellaSearchText VARCHAR(30),  
 @lIsShowOpenCashMemoList BIT                  
as                  
begin       
 declare @ApprovechallenRowId int = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS','APPROVE');           
 declare @InitiatedchallenRowId int = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS','INITIATE'); 
--select * from TBL_APP_LIST_ELM where list_elm2app_list=268435503   --Cash
--select * from TBL_APP_LIST where row_id=268435503   --BILL_RECEIPT_TYPES
 declare @ModeofPaymentCredit int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','Credit'); 
 


 select top 200                  
  a.row_id as RowId, a.challen_id as InvoiceNo,
     
  isnull((
      STUFF((
        SELECT ',' + lr.lr_id
        FROM TBL_CHALLEN_DETAILS_SALES d with(nolock)
        INNER JOIN TBL_LR_HEAD lr with(nolock) 
            ON lr.row_id = d.chal_for2challr_head
        WHERE d.chal_for2chal_head = a.row_id
        FOR XML PATH(''), TYPE
      ).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
  ), '') as LRIDs,
  format(a.create_dt, 'dd/MM/yyyy') as CreateDate,                  
  a.total_amount as TotalAmount,               
  case               
  when a.chal_for2bus_cust is not null then (select cust_name from TBL_BUS_CUST with(nolock) where row_id=a.chal_for2bus_cust)              
  else ''              
  End as CustomerName,              
  isnull(a.chal_note,'') as Remark,    
 -- a.isFinal,
  isnull(b.name,'') as ModeofReceipt,  
  isnull((select name from TBL_APP_LIST_ELM where row_id=a.approvestatus2applist),'') as [Approve Status],
  isnull(c.name,'') as Status,  
  isnull(c.elm_ref,'')  as StatusRef

 from TBL_CHALLEN_HEAD_SALES a with(nolock) left outer join tbl_app_list_elm b with(nolock)--, TBL_BUS_CUST c                
on isnull(a.receiptmode2AppElm,0) = b.row_id     
left outer join tbl_app_list_elm c with(nolock) on isnull(a.chal_status,0) = c.row_id   
 where   
 --isnull(_F_obj_id,0) <> 269 and
 --and   a.chal_for2bus_cust = c.row_id                  
   a.chal_createdby2branch = @nLoginBranch and a.chal_sale_sub_type ='CS'                 
 --and   1 = case                   
 --  when (@lIsShowOpenCashMemoList > 0) and (c.elm_ref <> 'GDM_STATUS_CLOSED') then 1                  
 --  when (@lIsShowOpenCashMemoList < 1) and (c.elm_ref = 'GDM_STATUS_CLOSED') then 1                  
 --  else 0                  
 -- end   
  and   1 = case                   
   when (@lIsShowOpenCashMemoList > 0) and (a.isFinal  = 1 and (a.approvestatus2applist = @InitiatedchallenRowId   )) then 1                  
   when (@lIsShowOpenCashMemoList < 1) and (a.isFinal  = 1 and (a.approvestatus2applist = @ApprovechallenRowId   )) then 1                  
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
 and a.receiptmode2AppElm !=@ModeofPaymentCredit
   AND (@FromDate IS NULL OR CAST(a.create_dt AS DATE) >= CAST(@FromDate AS DATE))
      AND (@ToDate IS NULL OR CAST(a.create_dt AS DATE) <= CAST(@ToDate AS DATE))  
 order by  a.row_id desc--- -  a.row_id desc;          
         
end;       
go

