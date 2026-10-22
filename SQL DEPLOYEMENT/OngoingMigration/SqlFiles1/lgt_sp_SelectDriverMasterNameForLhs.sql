IF EXISTS (SELECT 1 FROM sys.objects WHERE name = 'lgt_sp_SelectDriverMasterNameForLhs' AND type = 'P')
    DROP PROCEDURE lgt_sp_SelectDriverMasterNameForLhs;
GO

CREATE PROCEDURE [dbo].[lgt_sp_SelectDriverMasterNameForLhs]   -- lgt_sp_SelectDriverMasterNameForLhs 200,'%%','%%',1
(                    
    @nTopRows INT,                    
    @sUserSearchText VARCHAR(30),                    
    @sUmbrellaSearchText VARCHAR(30),                    
    @sExcludeRowIds VARCHAR(2000)                
)                    
AS                        
BEGIN TRY                        
    DECLARE @sErrMsg NVARCHAR(1000), 
            @nErrServ SMALLINT, 
            @nErrState SMALLINT, 
            @sCustomErrMsg VARCHAR(255) = '';                    
     
    SELECT TOP (@nTopRows)
	    c.salutation,
        c.row_id AS Code,
        (c.fname+' '+c.mname +' '+c.lname) AS Text,
		c.mname As MiddleName,
		c.lname AS LastName,
		c.cellno AS DriverCellNo,
		c.cellno AS VehicleCellNo,
		c.contact_role2app_elm as ContactRole,
		e.name as DriverRole
    FROM TBL_CONTACT c
    INNER JOIN TBL_APP_LIST_ELM e 
        ON c.contact_role2app_elm = e.row_id
    WHERE 
        c.fname LIKE @sUserSearchText
	 AND c.contact_role2app_elm = 268435530  -- ✅ Only show this role

    ORDER BY 
        c.fname;
       
    GOTO Normal_Exit;                    
                    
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
GO
