
  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectTechnicianForJobCard' and type = 'P')
begin
   drop procedure lgt_sp_SelectTechnicianForJobCard;
end

go
  -- lgt_sp_SelectTechnicianForJobCard 500,'%','%%','',268436333
CREATE  PROCEDURE [dbo].[lgt_sp_SelectTechnicianForJobCard]   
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
        em.row_id AS Code,   
        em.name AS Text
    FROM   
        tbl_employee_mAster em  
    
    WHERE  em.name LIKE '%' + @sUserSearchText + '%'  
         
    ORDER BY   
        em.row_id;  
END TRY                          
BEGIN CATCH                           
    -- Handle errors  
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();  
    THROW @nErrServ, @sErrMsg, @nErrState;  
END CATCH;  