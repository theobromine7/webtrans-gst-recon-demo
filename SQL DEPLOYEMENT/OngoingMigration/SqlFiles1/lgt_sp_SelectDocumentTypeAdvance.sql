CREATE OR ALTER PROCEDURE lgt_sp_SelectDocumentTypeAdvance      
    @DocType VARCHAR(10) = NULL, 
    @VehicleId VARCHAR(50) = NULL,
    @nTopRows INT = 200,    
    @sUserSearchText VARCHAR(30) = '',    
    @sUmbrellaSearchText VARCHAR(30) = '',    
    @sExcludeRowIds VARCHAR(2000) = ''    
AS    
BEGIN    
    SET NOCOUNT ON;    

    DECLARE @VehicleIdInt INT = NULL;

    -- Safely convert once
    IF (@VehicleId IS NOT NULL AND @VehicleId <> '')
        SET @VehicleIdInt = TRY_CAST(@VehicleId AS INT);

    -- Handle empty search text
    IF (@sUmbrellaSearchText IS NULL OR @sUmbrellaSearchText = '')  
        SET @sUmbrellaSearchText = '%';  

    SELECT TOP (@nTopRows)
        Code,  
        DocNo,  
        DocType  
    FROM (  
        /* ---------------- First Mile ---------------- */
        SELECT     
            CAST(lr.row_id AS VARCHAR(50)) AS Code,  
            lr.temposheet_no AS DocNo,    
            'FirstMile' AS DocType    
        FROM TBL_FIRSTMILE_HEAD lr 
        WHERE 
            (@DocType IS NULL OR UPPER(@DocType) = 'FIRSTMILE')
            AND (@VehicleIdInt IS NULL OR lr.ts_vehicle2vehicle = @VehicleIdInt)

        UNION ALL    

        /* ---------------- LHS ---------------- */
        SELECT     
            CAST(lhs.row_id AS VARCHAR(50)) AS Code,  
            lhs.lhs_no AS DocNo,    
            'LHS' AS DocType    
        FROM tbl_lhs_head lhs    
        WHERE 
            (@DocType IS NULL OR UPPER(@DocType) = 'LHS')
            AND (@VehicleIdInt IS NULL OR lhs.veh_no2vehicle_master = @VehicleIdInt)

    ) X    
    ORDER BY DocNo DESC;    
END;
