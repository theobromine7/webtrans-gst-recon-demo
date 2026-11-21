

  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectPartyForPayableoutstandingbd' and type = 'P')
begin
   drop procedure lgt_sp_SelectPartyForPayableoutstandingbd;
end

go

  -- lgt_sp_SelectPartyForPayableoutstandingbd 1000 ,'%','%',''
CREATE  PROCEDURE lgt_sp_SelectPartyForPayableoutstandingbd   
(  
    @nTopRows INT ,                      
    @sUserSearchText VARCHAR(30) = '',                      
    @sUmbrellaSearchText VARCHAR(30) = '',                      
    @sExcludeRowIds VARCHAR(2000) = NULL                              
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
    SELECT distinct TOP (@nTopRows)                      
           
       h.row_id AS Code
		,h.cust_name Text
    FROM   
         tbl_bus_cust h 
    WHERE  h.cust_name LIKE '%' + @sUserSearchText + '%';  
       
END TRY                          
BEGIN CATCH                           
    -- Handle errors  
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();  
    THROW @nErrServ, @sErrMsg, @nErrState;  
END CATCH;  