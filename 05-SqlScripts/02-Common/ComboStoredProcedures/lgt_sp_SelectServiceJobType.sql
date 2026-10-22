
  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectServiceJobType' and type = 'P')
begin
   drop procedure lgt_sp_SelectServiceJobType;
end

go

  -- lgt_sp_SelectServiceJobType 500,'%','%%','',268436333
CREATE  PROCEDURE [dbo].[lgt_sp_SelectServiceJobType]   
(  
    @nTopRows INT = 10,                      
    @sUserSearchText VARCHAR(30) = '',                      
    @sUmbrellaSearchText VARCHAR(30) = '',                      
    @sExcludeRowIds VARCHAR(2000) = NULL,                 
    @sLoginBranchRowId INT = 0               
)                      
AS                          
BEGIN TRY      
    -- Declare error handling variables  
    DECLARE @sErrMsg NVARCHAR(1000),   
            @nErrServ SMALLINT,   
            @nErrState SMALLINT;  
  
    -- Validate input  
    IF @nTopRows <= 0  
    BEGIN  
       set @nTopRows =500  
    END;  
    -- Fetch the top rows  
    SELECT TOP (@nTopRows)                      
        TM.row_id AS Code,   
        TM.title AS Text,
		TM.row_id AS Hours_Code,
		TM.[hours] As Hours_Text,
		TM.row_id AS Cost_Code,
	TM.cost As Cost_Text
    FROM TBL_TASK_MASTER TM   
    
    WHERE TM.title LIKE '%' + @sUserSearchText + '%'  
         
    ORDER BY   
        TM.row_id;  
END TRY                          
BEGIN CATCH                           
    -- Handle errors  
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();  
    THROW @nErrServ, @sErrMsg, @nErrState;  
END CATCH;  