
 if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectBankName' and type = 'P')
begin
   drop procedure lgt_sp_SelectBankName;
end

go   
    
create procedure lgt_sp_SelectBankName     --- lgt_sp_SelectBankName 30,'%','%',''  
(                      
 @nTopRows int,                      
 @sUserSearchText varchar(30)='%',                      
 @sUmbrellaSearchText varchar(30)='%',                      
 @sExcludeRowIds varchar(2000)                 
 --@sRowId int                  
)    
                 
as                          
begin try                          
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  

 select top (@nTopRows)                   
  ldg.row_id as Code,
  ldg.sub_name as Text
  from TBL_LEDGERS ldg
 where (ldg.sub_name LIKE @sUserSearchText OR @sUserSearchText = '')  
 And ldg.groupname = 'Bank Accounts'
  order by sub_name          
goto Normal_Exit;       
                    
Custom_Error_Exit:                      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;              
                       
Normal_Exit:            
                    
end try                          
begin catch                           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
end catch;    


