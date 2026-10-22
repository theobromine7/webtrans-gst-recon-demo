
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectComponent') AND type = 'P')
BEGIN
    DROP PROCEDURE dbo.lgt_sp_SelectComponent ;
END
GO

-- lgt_sp_SelectComponent 5,'%','','',0

Create procedure [dbo].[lgt_sp_SelectComponent]  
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
 top (@nTopRows)                  
  row_id as Code, name as Text , description from TBL_COMPONENT_MASTER      
  where       
     name like @sUserSearchText        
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


