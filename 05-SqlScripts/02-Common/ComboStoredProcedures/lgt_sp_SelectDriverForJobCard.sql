
  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectDriverForJobCard' and type = 'P')
begin
   drop procedure lgt_sp_SelectDriverForJobCard;
end

go
  -- lgt_sp_SelectDriverForJobCard 500,'%','%%','',268436333
CREATE  PROCEDURE [dbo].[lgt_sp_SelectDriverForJobCard]   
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
	DECLARE @DRIVER INT=dbo.rwf_fn_getAppListElmRowId('EMPLOYEE_TYPE','DRIVER');
    -- Fetch the top rows  
    SELECT TOP (@nTopRows)                      
        vm.row_id AS Code,   
        vm.name AS Text
    FROM   
        tbl_employee_mAster vm  
     JOIN TBL_APP_LIST_ELM vt    ON vm.type2app_elm= vt.row_id  
	
    WHERE   
	    vm.type2app_elm=@DRIVER
       AND vm.name LIKE '%' + @sUserSearchText + '%'  
         
        --AND   
        --(vm.row_id NOT IN (SELECT value FROM STRING_SPLIT(@sExcludeRowIds, ',')) OR @sExcludeRowIds IS NULL)  
    ORDER BY   
        vm.row_id;  
END TRY                          
BEGIN CATCH                           
    -- Handle errors  
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();  
    THROW @nErrServ, @sErrMsg, @nErrState;  
END CATCH;  