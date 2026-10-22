if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetUnSettledDRSCount') and type = 'P')
begin
   drop procedure lgt_sp_GetUnSettledDRSCount;
end

go
-- lgt_sp_GetUnSettledDRSCount '268436333'
 
--select * from tbl_branch where branch_name ='beed'  
---- lgt_sp_GetUnSettledDRSCount '268436333'  
CREATE procedure [dbo].[lgt_sp_GetUnSettledDRSCount]          
   @nLoginBranch int --=268436480  
 As     
 begin  
 declare @nSettled int,@PaymentType int, @nDrsCount int=0, @nSettlementCount int=0 ;  
 select @nSettled = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS','SETTLED')  
 select @PaymentType = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH')
 select @nDrsCount=count(1)   from TBL_TEMPOSHEET_HEAD a   
 where   
 ts_status2app_elm<>@nSettled and  
  a.ts_from2branch= @nLoginBranch  
 and a.createdatetime < cast(getdate() as date)  
 and a.createdatetime >   '2025/04/25' 
  and not exists (select set_for2ts_head from TBL_Settlement_Head with (nolock) where set_for2ts_head = a.row_id )      
 and not exists (select ts_set_det2ts_head from TBL_TS_SETTLEMENT_DET with (nolock) where ts_set_det2ts_head = a.row_id )      
   AND isnull(Savethrangularpage,0)=1  --and 1=2;        
 
 --and 1=2;  
  
 select @nSettlementCount=count(1) from TBL_Settlement_Head a  
 where set_createdby2branch=@nLoginBranch and a.isFinal <> 1 
 and  payment_status2app_elm=@PaymentType 
 and a.create_dt < cast(getdate() as date)  
 and a.create_dt > '2025/04/25'  AND isnull(Savethrangularpage,0)=1    
 --return final result.   
 select @nDrsCount as drs_count, @nSettlementCount as settlement_count ;  
end  

--select payment_status2app_elm, * from TBL_Settlement_Head  where payment_status2app_elm=268435632   order by row_id desc
--select * from TBL_APP_LIST_ELM where name like '%cash%'
--select * from TBL_APP_LIST where row_id=268435503
 