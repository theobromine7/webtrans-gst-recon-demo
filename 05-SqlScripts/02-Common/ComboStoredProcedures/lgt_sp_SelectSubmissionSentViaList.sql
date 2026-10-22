 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectSubmissionSentViaList') and type = 'P')
begin
   drop procedure lgt_sp_SelectSubmissionSentViaList;
end

go
 
  
CREATE PROCEDURE [dbo].[lgt_sp_SelectSubmissionSentViaList]   
(  
    @nTopRows INT,  
    @sUserSearchText VARCHAR(30),  
    @sUmbrellaSearchText VARCHAR(30),  
    @sExcludeRowIds VARCHAR(2000),  
    @sLoginBranchRowId INT  
)                    
AS                        
BEGIN TRY  
    DECLARE @sErrMsg AS NVARCHAR(1000),   
            @nErrServ AS SMALLINT,   
            @nErrState AS SMALLINT,   
            @sCustomErrMsg VARCHAR(255) = '';                    
    DECLARE @tStatus INT;  
  
  
SELECT TOP (@nTopRows) b.row_id as Code, b.name as Text, b.elm_ref as Elm_Ref_Text FROM tbl_app_list a with(nolock) JOIN tbl_app_list_elm b with(nolock) ON b.list_elm2app_list = a.row_id  
 WHERE a.list_ref = 'BILL_SENT_THROUGH'  
and b.name like @sUserSearchText                      
goto Normal_Exit;           
  
Custom_Error_Exit:                    
    RAISERROR (@sCustomErrMsg, 0, 0) WITH NOWAIT;                    
  
Normal_Exit:                    
                    
END TRY                        
BEGIN CATCH                         
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();                    
    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;                    
END CATCH;   