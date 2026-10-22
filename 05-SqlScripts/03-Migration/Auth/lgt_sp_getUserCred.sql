if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getUserCred') and type = 'P')
begin
   drop procedure lgt_sp_getUserCred;
end

go 
-- lgt_sp_getUserCred  'RCPL'  
CREATE procedure lgt_sp_getUserCred(                                  
 @nUserId nvarchar(500) = null                                
)                                  
as                                  
begin try     
declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';      
select * 
from TBL_USER 
where login_id = @nUserId;  

     

end try                                  
begin catch                                   
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;             
end catch;
