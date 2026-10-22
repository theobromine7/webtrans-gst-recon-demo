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
	   '' as salutation,
        c.row_id AS Code,
       -- (c.fname+' '+c.mname +' '+c.lname) AS Text,
        (c.name) AS Text,
		'' As MiddleName,
		'' AS LastName,
		c.mobile AS DriverCellNo,
		c.mobile AS VehicleCellNo,
		c.type2app_elm as ContactRole,
		e.name as DriverRole
    FROM tbl_employee_master c
    INNER JOIN TBL_APP_LIST_ELM e 
        ON c.type2app_elm = e.row_id
    WHERE 
        c.name LIKE @sUserSearchText
	 AND c.type2app_elm = 999539116  -- ✅ Only show this role

    ORDER BY 
        c.name;
       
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
