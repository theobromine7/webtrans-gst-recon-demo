if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetUnSettledFirstmileCount') and type = 'P')
begin
   drop procedure lgt_sp_GetUnSettledFirstmileCount;
end

go
-- lgt_sp_GetUnSettledFirstmileCount '268436333'  
 
--select * from tbl_branch where branch_name ='beed'  
---- lgt_sp_GetUnSettledFirstmileCount '268436333'  
CREATE procedure [dbo].[lgt_sp_GetUnSettledFirstmileCount]          
   @nLoginBranch int --=268436480  
 As     
 begin  
 declare @nSettled int,@PaymentType int, @nFmileCount int=0, @nSettlementCount int=0 ;  
 select @nSettled = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS','SETTLED')  
 select @PaymentType = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH')
 select @nFmileCount=count(1)   from TBL_FIRSTMILE_HEAD a   
 where   
 fm_status2app_elm<>@nSettled and  
  a.fm_from2branch= @nLoginBranch  
 and a.createdatetime < cast(getdate() as date)  
 and a.createdatetime >  '2025/01/01'  
 --and 1=2;  
  
 select @nSettlementCount=count(1) from TBL_Settlement_Head a  
 where set_createdby2branch=@nLoginBranch and a.isFinal <> 1  and  payment_status2app_elm=@PaymentType 
 and a.create_dt < cast(getdate() as date)  
 and a.create_dt > '2025/01/01'  
 --return final result.   
 select @nFmileCount as fmile_count, @nSettlementCount as settlement_count ;  
end  

--select payment_status2app_elm, * from TBL_Settlement_Head  where payment_status2app_elm=268435632   order by row_id desc
--select * from TBL_APP_LIST_ELM where name like '%cash%'
--select * from TBL_APP_LIST where row_id=268435503
 