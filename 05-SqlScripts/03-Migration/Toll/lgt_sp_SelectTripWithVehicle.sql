ALTER PROCEDURE [dbo].[lgt_sp_SelectLR]  
    @nTopRows INT = 200,                   -- default to 200 rows    
    @sUserSearchText VARCHAR(30) = '%',    -- default: match all    
    @sUmbrellaSearchText VARCHAR(30) = NULL,    
    @sExcludeRowIds VARCHAR(2000) = NULL   
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    SELECT   
        t.row_id as TripId,                                -- used as Code  
        CAST(t.trip_id AS VARCHAR(20)) AS TripCodeText, -- optional Trip label  
        v.row_id,                              -- FK to VehicleMaster  
                                  -- Vehicle number  
       v.rto_no AS Text, -- ?? required for combo display  
        CAST(t.trip_id AS VARCHAR(20)) AS Code     -- ?? required for combo Code  
    FROM tbl_trip t  
    INNER JOIN TBL_VEHICLE_MASTER v   
        ON v.row_id = t.vehicle_no  
      
    ORDER BY t.trip_id DESC;  
END
