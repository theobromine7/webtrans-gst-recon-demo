  
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_CheckLrStatusBilled') and type = 'P')
begin
   drop procedure lgt_sp_CheckLrStatusBilled;
end

go







CREATE proc lgt_sp_CheckLrStatusBilled    
@LrJson varchar(max),    
@IsValid int output,        
@InvalidLrs varchar(500) output      
as    
begin    
set @IsValid=1;    
set @InvalidLrs='';    
 declare @BILL_CLOSED_Row_ID int  
 select @BILL_CLOSED_Row_ID =dbo.rwf_fn_getAppListElmRowId( 'LR_BILLING_STATUS','BILL_CLOSED')  
     
  
if exists (select top 1 row_id from TBL_LR_HEAD with(nolock) where row_id in (select cast( isnull(item,0) as int) as item from dbo.SplitString(@LrJson,',')) AND lr_ops_status2app_elm=@BILL_CLOSED_Row_ID)    
begin    
set @IsValid=0;    
    
select  @InvalidLrs=COALESCE(@InvalidLrs + ', ', '') + LH.lr_id from                               
     TBL_LR_HEAD LH with(nolock) where row_id in (select cast( isnull(item,0) as int) as item from dbo.SplitString(@LrJson,',')) AND lr_ops_status2app_elm=@BILL_CLOSED_Row_ID    
    
end    
end