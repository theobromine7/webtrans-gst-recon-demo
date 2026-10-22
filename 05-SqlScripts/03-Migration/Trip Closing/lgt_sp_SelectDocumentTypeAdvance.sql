IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectDocumentTypeAdvance') AND type = 'P')
BEGIN
   DROP PROCEDURE lgt_sp_SelectDocumentTypeAdvance;
END
GO

CREATE  PROCEDURE lgt_sp_SelectDocumentTypeAdvance      
    @DocType VARCHAR(20) = NULL, 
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

    SET @DocType = NULLIF(UPPER(LTRIM(RTRIM(ISNULL(@DocType, '')))), '');

    SELECT TOP (@nTopRows)
        Code,  
        DocNo,  
        DocType  
    FROM (  
        /* ---------------- First Mile ---------------- */
        SELECT     
            CAST(lr.row_id AS VARCHAR(50)) AS Code,  
           '' AS DocNo,    
            'FIRSTMILE' AS DocType    
        FROM TBL_FIRSTMILE_HEAD lr 
        WHERE 
            (@DocType IS NULL OR @DocType = 'FIRSTMILE')
           -- AND (@VehicleIdInt IS NULL OR lr.fm_vehicle2vehicle = @VehicleIdInt)

        UNION ALL    

        /* ---------------- LHS ---------------- */
        SELECT     
            CAST(lhs.row_id AS VARCHAR(50)) AS Code,  
            lhs.lhs_no AS DocNo,    
            'LHS' AS DocType    
        FROM tbl_lhs_head lhs    
        WHERE 
            (@DocType IS NULL OR @DocType = 'LHS')
            AND (@VehicleIdInt IS NULL OR lhs.veh_no2vehicle_master = @VehicleIdInt)

        UNION ALL

        /* ---------------- DRS ---------------- */
        SELECT
            CAST(ts.row_id AS VARCHAR(50)) AS Code,
            ts.temposheet_no AS DocNo,
            'DRS' AS DocType
        FROM TBL_TEMPOSHEET_HEAD ts
        WHERE
            (@DocType IS NULL OR @DocType = 'DRS')
            AND (@VehicleIdInt IS NULL OR ts.ts_vehicle2vehicle = @VehicleIdInt)

    ) X    
    ORDER BY DocNo DESC;    
END;
