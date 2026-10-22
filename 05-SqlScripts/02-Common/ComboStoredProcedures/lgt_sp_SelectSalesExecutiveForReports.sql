

  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectSalesExecutiveForReports' and type = 'P')
begin
   drop procedure lgt_sp_SelectSalesExecutiveForReports;
end

go

  
CREATE  PROCEDURE [dbo].[lgt_sp_SelectSalesExecutiveForReports]   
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
    SELECT distinct TOP 200                      
           
      c.row_id as Code,
	  (isnull(c.fname,'')+' '+ isnull(C.mname,'') + ' ' +  isnull(c.lname,'')) as Text 
	   from tbl_bus_cust cust 
	   inner join tbl_contact c on c.row_id=cust.bus_cust_sales_exe2contact
    WHERE  c.fname LIKE '%' + @sUserSearchText + '%';  
       
END TRY                          
BEGIN CATCH                           
    -- Handle errors  
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();  
    THROW @nErrServ, @sErrMsg, @nErrState;  
END CATCH;  