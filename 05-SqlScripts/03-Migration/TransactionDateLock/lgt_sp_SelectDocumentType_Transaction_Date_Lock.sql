

create procedure [dbo].[lgt_sp_SelectDocumentType_Transaction_Date_Lock]  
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
      declare @document_type2document_types2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, doc_type as Text from TBL_DOCUMENT_TYPES        
  where       
     doc_type like @sUserSearchText        
  order by doc_type      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;  


