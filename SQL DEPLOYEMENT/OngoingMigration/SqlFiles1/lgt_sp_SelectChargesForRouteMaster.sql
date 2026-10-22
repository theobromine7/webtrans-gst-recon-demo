if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectChargesForRouteMaster') and type = 'P')
begin
   drop procedure lgt_sp_SelectChargesForRouteMaster;
end
go


create procedure [dbo].lgt_sp_SelectChargesForRouteMaster  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)             
 -- @sLoginBranchRowId int              
)
             
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';              
       
 select top (@nTopRows)                  
  row_id as Code, title as Text from TBL_CHRG_HEAD      
  where       
     title like @sUserSearchText        
  order by title      
goto Normal_Exit;   
                
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;          
                   
Normal_Exit:        
                
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;


