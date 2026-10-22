
      
    if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectBillingStateForAuxillarybill') and type = 'P')
begin
   drop procedure lgt_sp_SelectBillingStateForAuxillarybill;
end

go

CREATE PROCEDURE [dbo].[lgt_sp_SelectBillingStateForAuxillarybill]     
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
    DECLARE @tStatus INT, @LoginStateId INT,@LoginStateText VARCHAR(100);    
    
  
SELECT top 1 @LoginStateId = s.row_id,@LoginStateText=s.state_name
FROM TBL_BRANCH b
INNER JOIN TBL_ADDRESS a ON b.br_primary_add2address = a.row_id
INNER JOIN TBL_STATE s ON a.address2state = s.row_id
WHERE b.row_id = @sLoginBranchRowId;
SELECT TOP (@nTopRows) state_name AS Text, row_id AS Code,@LoginStateId AS LoginState_Code,@LoginStateText AS LoginState_Text FROM TBL_STATE WITH (NOLOCK)     
where   state_name like @sUserSearchText    
 order by state_name;      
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