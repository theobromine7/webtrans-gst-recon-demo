
IF EXISTS (    SELECT 1     FROM sys.objects     WHERE LOWER(name) = 'lgt_sp_SelectDocumentTypeForFuel'      AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectDocumentTypeForFuel;
END
GO
CREATE PROCEDURE lgt_sp_SelectDocumentTypeForFuel       
    @DocType VARCHAR(10) = NULL,    
    @nTopRows INT = 200,    
    @sUserSearchText VARCHAR(30) = '',    
    @sUmbrellaSearchText VARCHAR(30) = '',    
    @sExcludeRowIds VARCHAR(2000) = '' 
    ,@rtoNo VARCHAR(2000) = ''    
	
AS    
BEGIN    
    SET NOCOUNT ON;    
  
    -- FIX: handle empty or null filter  
    IF (@sUmbrellaSearchText IS NULL OR @sUmbrellaSearchText = '')  
        SET @sUmbrellaSearchText = '%';  
  
    SELECT TOP (100)  
        Code,  
        DocNo,  
        DocType  
    FROM (  
            SELECT     
                CAST(lr.row_id AS VARCHAR(50)) AS Code,  
                lr.firstmile_no AS DocNo,              
				'FirstMile' AS DocType          
				FROM TBL_FIRSTMILE_HEAD lr   ,TBL_VEHICLE_MASTER vm  
				WHERE (@DocType IS NULL OR @DocType = '' OR UPPER(@DocType) = 'FIRSTMILE')                 
            and lr.fm_vehicle2vehicle=vm.row_id
			and vm.rto_no=@rtoNo
            UNION ALL    
  
            SELECT     
                CAST(lhs.row_id AS VARCHAR(50)) AS Code,  
                lhs.lhs_no AS DocNo,    
                'LHS' AS DocType    
            FROM tbl_lhs_head lhs         ,TBL_VEHICLE_MASTER vm   
			WHERE (@DocType IS NULL OR @DocType = '' OR UPPER(@DocType) = 'LHS')  
			and lhs.veh_no2vehicle_master=vm.row_id
			and vm.rto_no=@rtoNo
        ) X    
    ORDER BY DocNo DESC;    
END  
   