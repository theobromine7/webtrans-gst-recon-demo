  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectCurrencyForJobCard' and type = 'P')
begin
   drop procedure lgt_sp_SelectCurrencyForJobCard;
end

go



  -- lgt_sp_SelectCurrencyForJobCard 500,'%','%%','',268436333
CREATE  PROCEDURE [dbo].[lgt_sp_SelectCurrencyForJobCard]   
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
        c.row_id AS Code,   
        c.currency_name AS Text
    FROM   
        TBL_CURRENCY c  
    
    WHERE  c.currency_name LIKE '%' + @sUserSearchText + '%'  
         
    ORDER BY   
        c.row_id;  
END TRY                          
BEGIN CATCH                           
    -- Handle errors  
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();  
    THROW @nErrServ, @sErrMsg, @nErrState;  
END CATCH;  