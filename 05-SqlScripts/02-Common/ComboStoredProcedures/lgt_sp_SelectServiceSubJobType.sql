  
  
  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectServiceSubJobType' and type = 'P')
begin
   drop procedure lgt_sp_SelectServiceSubJobType;
end

go
  
  -- lgt_sp_SelectServiceSubJobType 500,'%','%%','',268436333  
CREATE  PROCEDURE [dbo].[lgt_sp_SelectServiceSubJobType]     
(                         
    @nTopRows INT = 10,                          
    @sUserSearchText VARCHAR(30) = '',                          
    @sUmbrellaSearchText VARCHAR(30) = '',                          
    @sExcludeRowIds VARCHAR(2000) = NULL,                     
    @sLoginBranchRowId INT = 0 ,      
    @nJobTypeRowId INT                  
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
        TM.description AS Text    
      
    FROM TBL_SUB_TASK TM       
        
    WHERE TM.sub2taskMaster =@nJobTypeRowId    
 and TM.description LIKE '%' + @sUserSearchText + '%'      
             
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