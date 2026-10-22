if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectCommonBank') and type = 'P')
begin
   drop procedure lgt_sp_SelectCommonBank;
end

go
create procedure [dbo].[lgt_sp_SelectCommonBank]    -- lgt_sp_SelectCommonBank 200,'%','%','','536872858',''
(    
 @nTopRows int,            
 @sUserSearchText varchar(30),            
 @sUmbrellaSearchText varchar(30),            
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId varchar(15) 
 ,@LoggedinBusAcc  varchar(15) = null
  ,@paymode  varchar(15) = null  
)    
as         
begin try                
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';            
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);        
            set @paymode=CAST (@paymode as int)
declare @IsCheckPaymodeWiseLedgers int=0;
select @IsCheckPaymodeWiseLedgers=isnull(def_value,0) from TBL_APP_CONFIG_VAR where var_name='LGT_IS_PAYMODE_WISE_LEDGERS';

  select coreqry.* from      
(      
  select        
 top (@nTopRows)           
        
  row_id  as Code, sub_name as Text       
  from tbl_ledgers where ledgers2maingroup in (      
select row_id from TBL_MAINGROUP       
 where groupname like 'bank%')  
 AND (@IsCheckPaymodeWiseLedgers=0 OR(@IsCheckPaymodeWiseLedgers=1 AND  paymode2applist=@paymode ))
 and   1 = case                
     when @sUserSearchText = '%' then 1                
     when sub_name like @sUserSearchText then 1      
   when row_id like @sUserSearchText then 1      
     else 0                
    end           
 ) coreqry      
 order by coreqry.Text        
       
goto Normal_Exit;            
            
Custom_Error_Exit:            
 raiserror (@sCustomErrMsg, 0, 0) with nowait;            
            
Normal_Exit:            
            
end try                
begin catch                 
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();            
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;            
end catch;     
go


