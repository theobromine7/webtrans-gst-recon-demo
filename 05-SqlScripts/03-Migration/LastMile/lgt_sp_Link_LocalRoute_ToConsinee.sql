CREATE OR ALTER PROCEDURE [dbo].[lgt_sp_Link_LocalRoute_ToConsinee]      
(      
     @nRowId VARCHAR(MAX), 
     @nLoginBranch INT = 0,         
     @nLoginUser INT = 0,
     @localRoute VARCHAR(100)
)      
AS      
BEGIN      
    SET NOCOUNT ON;      

    DECLARE @nRouteId INT = CAST(@localRoute AS INT);

 
    DECLARE @SelectedLrs TABLE (LrIdCode VARCHAR(50) INDEX idx_trim_lr CLUSTERED);
    
    INSERT INTO @SelectedLrs (LrIdCode)
    SELECT DISTINCT RTRIM(LTRIM(item)) 
    FROM dbo.SplitString(@nRowId, ',');

    -- 1. Update Route relation IDs
    UPDATE bc 
    SET bc.party2local_route = @nRouteId
    FROM tbl_lr_head lr
    INNER JOIN tbl_bus_cust bc ON bc.row_id = lr.lr_con2bc_cust
    INNER JOIN @SelectedLrs s ON lr.lr_id = s.LrIdCode; 

   
    UPDATE bc 
    SET bc.route_name = lcr.local_route_name
    FROM tbl_lr_head lr
    INNER JOIN tbl_bus_cust bc ON bc.row_id = lr.lr_con2bc_cust
    INNER JOIN tbl_local_route lcr ON lcr.row_id = bc.party2local_route
    INNER JOIN @SelectedLrs s ON lr.lr_id = s.LrIdCode;

    SELECT 1 AS Result;
END