  
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectComponent') and type = 'P')
begin
 drop procedure lgt_sp_SelectComponent;
end
go

-- lgt_sp_SelectComponent 2,'%','','',0    
    
CREATE  procedure [dbo].[lgt_sp_SelectComponent]      
(                      
    @nTopRows INT = 10,                       
	@sUserSearchText VARCHAR(30) = '%',         
	@sUmbrellaSearchText VARCHAR(30) = '',         
	@sExcludeRowIds VARCHAR(2000) = NULL,          
	@sLoginBranchRowId INT = 0                  
)      
as                          
begin try                          
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
           
 select     
                       
  row_id as Code, name as Text , description from TBL_COMPONENT_MASTER          
  where           
     name like @sUserSearchText  
	         and (
            @sExcludeRowIds is null
            or @sExcludeRowIds = ''
            or row_id not in ( select value  from STRING_SPLIT(@sExcludeRowIds, ',')))
  order by name          
goto Normal_Exit;       
                    
Custom_Error_Exit:                      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;              
                       
Normal_Exit:            
                    
end try                          
begin catch                           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
end catch;    
    

	