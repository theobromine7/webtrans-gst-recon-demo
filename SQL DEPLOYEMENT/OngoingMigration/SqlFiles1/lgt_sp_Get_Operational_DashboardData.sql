IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_Get_Operational_DashboardData') AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_Get_Operational_DashboardData;
END
GO

CREATE PROCEDURE [dbo].[lgt_sp_Get_Operational_DashboardData] --lgt_sp_Get_Operational_DashboardData 'OprCountNew',0
(
    @opr VARCHAR(50),
	 @iLoginBranchRowId int

)
AS
BEGIN

---------------------------------------------------
---- OPERATIONAL COUNT
---------------------------------------------------
--IF @opr = 'OprCount'
--BEGIN
--    SELECT 'Shipments Booked Today'      AS Description, 'Shipment' AS Value, 12 AS Count
--    UNION ALL
--    SELECT 'Pending Connected To Hub',   'Shipment', 28
--    UNION ALL
--    SELECT 'Pending Last Mile',          'Shipment', 6
--    UNION ALL
--    SELECT 'Out For Delivery',           'Shipment', 19
--    UNION ALL
--    SELECT 'Expected Arrival',           'Shipment', 4
--    UNION ALL
--    SELECT 'Delivered Today',            'Shipment', 52
--    UNION ALL
--    SELECT 'Pending POD',                'Shipment', 3
--END

---------------------------------------------------
---- SHIPMENT TREND
---------------------------------------------------
--ELSE IF @opr = 'ShipmentTrend'
--BEGIN
--    SELECT 'Jan' AS Month, 'Shipment' AS Value, 120 AS Count
--    UNION ALL SELECT 'Feb','Shipment',150
--    UNION ALL SELECT 'Mar','Shipment',180
--    UNION ALL SELECT 'Apr','Shipment',140
--    UNION ALL SELECT 'May','Shipment',210
--    UNION ALL SELECT 'Jun','Shipment',190
--END

---------------------------------------------------
---- GODOWN STOCK
---------------------------------------------------
--ELSE IF @opr = 'GodownStock'
--BEGIN
--    SELECT 'Engine Oil' AS ItemName, 250 AS Quantity, 'Liters' AS Unit, GETDATE() AS LastUpdated
--    UNION ALL
--    SELECT 'Brake Pads',180,'Pieces',GETDATE()
--    UNION ALL
--    SELECT 'Air Filter',95,'Pieces',GETDATE()
--    UNION ALL
--    SELECT 'Fuel Filter',120,'Pieces',GETDATE()
--END

--END
--GO
-------------------------------------------------
-- OPERATIONAL COUNT
-------------------------------------------------
DECLARE @nUnloadedStatusId INT;
DECLARE @nDeliveredStatusId INT;
DECLARE @nDeliveredTodayId INT;
DECLARE @nOutForDelivereId INT;
DECLARE @nExpectedArrivalId INT;
DECLARE @nPendingConnectedtohubId INT;

-------------------------------------------------
-- GET STATUS ROW IDS
-------------------------------------------------

--Pending Last Mile
SELECT @nUnloadedStatusId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND name = 'UNLOADED';

--Pending Connected To Hub
SELECT @nPendingConnectedtohubId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND name IN ('BOOKING','CROSSING');
-- Out For Delivery
SELECT @nOutForDelivereId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND name = 'DELIVERY_PLANNED';

-- Expected Arrival
SELECT @nExpectedArrivalId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND name = 'DISPATCHED';

--Pending Pod 
SELECT @nDeliveredStatusId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND name = 'DELIVERED';

-- Delivered today
SELECT @nDeliveredTodayId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND name = 'DELIVERED';
-------------------------------------------------
-- OPERATIONAL COUNT
-------------------------------------------------
IF @opr = 'OprCountNew'
BEGIN

SELECT 
Description,
Value,
Count
FROM Tbl_Static_OperationalCount
ORDER BY Description
 --    -- Delivered Today
 --   SELECT 
 --       'Delivered Today' AS Description,
 --       'Shipment' AS Value,
 --       COUNT(*) AS Count
 --   FROM TBL_LR_HEAD lr WITH (NOLOCK)
 --   WHERE lr.lr_ops_status2app_elm = @nDeliveredTodayId
 --   --AND lr.creation_dt >= '2024-05-01'
 --   --AND lr.creation_dt < '2025-11-01'
	----AND CAST(lr.creation_dt AS DATE) = CAST(GETDATE() AS DATE)
	--AND lr.creation_dt >= '2026-01-01'


 --   UNION ALL

	-- -- Expected Arrival
 --   SELECT 
 --       'Expected Arrival' AS Description,
 --       'Shipment' AS Value,
 --       COUNT(*) AS Count
 --   FROM TBL_LR_HEAD lr WITH (NOLOCK)
 --   WHERE lr.lr_ops_status2app_elm = @nExpectedArrivalId
	--AND lr.lr_to2branch = @iLoginBranchRowId
 --   --AND lr.creation_dt >= '2020-05-01'
 --   --AND lr.creation_dt < '2025-11-01'
 --   --AND CAST(lr.creation_dt AS DATE) = CAST(GETDATE() AS DATE)
	--AND lr.creation_dt >= '2026-01-01'


 --   UNION ALL

 --   -- Out For Delivery
 --   SELECT 
 --       'Out For Delivery' AS Description,
 --       'Shipment' AS Value,
 --       COUNT(*) AS Count
 --   FROM TBL_LR_HEAD lr WITH (NOLOCK)
 --   WHERE lr.lr_ops_status2app_elm = @nOutForDelivereId
 --   --AND lr.creation_dt >= '2024-05-01'
 --   --AND lr.creation_dt < '2025-11-01'
	----AND CAST(lr.creation_dt AS DATE) = CAST(GETDATE() AS DATE)
	--AND lr.creation_dt >= '2026-01-01'

	-- UNION ALL

 --   -- Pending Connected To Hub
 --   SELECT 
 --       'Pending Connected To Hub' AS Description,
 --       'Shipment' AS Value,
 --       COUNT(*) AS Count
 --   FROM TBL_LR_HEAD lr WITH (NOLOCK)
 --   WHERE lr.lr_ops_status2app_elm = @nPendingConnectedtohubId
 --   --AND lr.creation_dt >= '2024-05-01'
 --   --AND lr.creation_dt < '2025-11-01'
	----AND CAST(lr.creation_dt AS DATE) = CAST(GETDATE() AS DATE)
	--AND lr.creation_dt >= '2026-01-01'


 --   UNION ALL

 --   -- Pending Last Mile
 --   SELECT 
 --       'Pending Last Mile' AS Description,
 --       'Shipment' AS Value,
 --       COUNT(*) AS Count
 --   FROM TBL_LR_HEAD lr WITH (NOLOCK)
 --   WHERE lr.lr_ops_status2app_elm = @nUnloadedStatusId
 --   --AND lr.creation_dt >= '2024-05-01'
 --   --AND lr.creation_dt < '2025-11-01'
	----AND CAST(lr.creation_dt AS DATE) = CAST(GETDATE() AS DATE)
	--	AND lr.creation_dt >= '2026-01-01'

 --   UNION ALL

 --   -- Pending POD
 --   SELECT 
 --       'Pending POD' AS Description,
 --       'Shipment' AS Value,
 --       COUNT(*) AS Count
 --   FROM TBL_LR_HEAD lr WITH (NOLOCK)
 --   WHERE lr.lr_ops_status2app_elm = @nDeliveredStatusId
 --   AND NOT EXISTS
 --   (
 --       SELECT 1
 --       FROM TBL_POD_DETAILS p WITH (NOLOCK)
 --       WHERE p.pod_lr2lr_head = lr.row_id
 --   )
 --   --AND lr.creation_dt >= '2024-05-01'
 --   --AND lr.creation_dt < '2025-11-01'
	----AND CAST(lr.creation_dt AS DATE) = CAST(GETDATE() AS DATE)
	--	AND lr.creation_dt >= '2026-01-01'

 --   UNION ALL

 --   -- Shipments Booked Today
 --   SELECT 
 --       'Shipments Booked Today' AS Description,
 --       'Shipment' AS Value,
 --       COUNT(*) AS Count
 --   FROM TBL_LR_HEAD lr WITH (NOLOCK)
 --   WHERE 
	----lr.creation_dt >= '2024-05-01'
 ----  AND lr.creation_dt < '2025-11-01'
 --	 --CAST(lr.creation_dt AS DATE) = CAST(GETDATE() AS DATE)
	-- 	 lr.creation_dt >= '2026-01-01'



END
IF @opr = 'OprCount'
BEGIN

    SELECT 
        Description,
        Value,
        Count
    FROM Tbl_Static_OperationalCount
    ORDER BY Description

END

-------------------------------------------------
-- SHIPMENT TREND
-------------------------------------------------
--ELSE IF @opr = 'ShipmentTrend'
--BEGIN

--    SELECT 
--        Month,
--        Value,
--        Count
--    FROM Tbl_Static_ShipmentTrend
--    ORDER BY Month

--END
ELSE IF @opr = 'ShipmentTrend'
BEGIN

-------------------------------------------------
-- GET CANCELLED STATUS ID
-------------------------------------------------
DECLARE @CancelledStatusId INT

SELECT @CancelledStatusId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id
    FROM tbl_app_list
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND name = 'CANCELLED'

-------------------------------------------------
-- TEMP TABLE FOR CURRENT YEAR MONTH DATA
-------------------------------------------------
IF OBJECT_ID('tempdb..#MonthData') IS NOT NULL
DROP TABLE #MonthData

SELECT 
    LEFT(DATENAME(MONTH, lr.creation_dt),3) AS Month,
    COUNT(*) AS Count
INTO #MonthData
FROM TBL_LR_HEAD lr WITH (NOLOCK)
WHERE YEAR(lr.creation_dt) = YEAR(GETDATE())
AND MONTH(lr.creation_dt) <= MONTH(GETDATE())
AND lr.lr_ops_status2app_elm <> @CancelledStatusId
GROUP BY 
    YEAR(lr.creation_dt),
    MONTH(lr.creation_dt),
    DATENAME(MONTH, lr.creation_dt)

-------------------------------------------------
-- DELETE OLD MONTHS
-------------------------------------------------
DELETE FROM Tbl_Static_ShipmentTrend
WHERE Month NOT IN (SELECT Month FROM #MonthData)

-------------------------------------------------
-- UPDATE EXISTING MONTH DATA
-------------------------------------------------
UPDATE T
SET T.Count = M.Count
FROM Tbl_Static_ShipmentTrend T
JOIN #MonthData M
ON T.Month = M.Month

-------------------------------------------------
-- INSERT NEW MONTHS
-------------------------------------------------
INSERT INTO Tbl_Static_ShipmentTrend (Month,Value,Count)
SELECT 
    M.Month,
    'Shipment',
    M.Count
FROM #MonthData M
WHERE NOT EXISTS
(
    SELECT 1 
    FROM Tbl_Static_ShipmentTrend T
    WHERE T.Month = M.Month
)

-------------------------------------------------
-- RETURN DATA
-------------------------------------------------
SELECT 
    Month,
    Value,
    Count
FROM Tbl_Static_ShipmentTrend
ORDER BY 
CASE Month
    WHEN 'Jan' THEN 1
    WHEN 'Feb' THEN 2
    WHEN 'Mar' THEN 3
    WHEN 'Apr' THEN 4
    WHEN 'May' THEN 5
    WHEN 'Jun' THEN 6
    WHEN 'Jul' THEN 7
    WHEN 'Aug' THEN 8
    WHEN 'Sep' THEN 9
    WHEN 'Oct' THEN 10
    WHEN 'Nov' THEN 11
    WHEN 'Dec' THEN 12
END

END
-------------------------------------------------
-- GODOWN STOCK
-------------------------------------------------
ELSE IF @opr = 'GodownStock'
BEGIN

      SELECT 
        row_id,
        ItemName,
        Quantity
    FROM Tbl_Static_GodownStock
    ORDER BY ItemName
--	SELECT 
--    lr_sts.row_id AS _id,
--    lr_sts.name AS ItemName,
--    COUNT(l.row_id) AS Quantity
--FROM tbl_LR_head l WITH (NOLOCK)

--LEFT JOIN tbl_app_list_elm lr_sts WITH (NOLOCK)
--    ON lr_sts.row_id = l.lr_ops_status2app_elm

--WHERE 
--    l.lr_ops_status2app_elm NOT IN (
--        dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED'),
--        dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CANCELLED'),
--        dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED'),
--        dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CLOSED')
--    )

--GROUP BY 
--    lr_sts.row_id,
--    lr_sts.name

--ORDER BY 
--    lr_sts.name
--	DECLARE @Delivered INT
--DECLARE @Cancelled INT
--DECLARE @Returned INT
--DECLARE @Closed INT

--SELECT @Delivered = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED')
--SELECT @Cancelled = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CANCELLED')
--SELECT @Returned = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED')
--SELECT @Closed = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CLOSED')


--SELECT 
--    lr_sts.row_id,
--    lr_sts.name AS ItemName,
--    COUNT(*) AS Quantity
--FROM tbl_LR_head l WITH (NOLOCK)

--JOIN tbl_app_list_elm lr_sts WITH (NOLOCK)
--    ON lr_sts.row_id = l.lr_ops_status2app_elm

--WHERE 
--    l.creation_dt >= '2026-01-01'
--AND l.lr_ops_status2app_elm NOT IN
--(
--    @Delivered,
--    @Cancelled,
--    @Returned,
--    @Closed
--)

--GROUP BY 
--    lr_sts.row_id,
--    lr_sts.name

--ORDER BY 
--    lr_sts.name


END
-------------------------------------------------
-- VEHICLE DATA
-------------------------------------------------
--ELSE IF @opr = 'Vehicle'
--BEGIN
--    SELECT 
--        rto_no,
--        veh_status2app_list_elm,
--        veh_cond_status2app_elm
--    FROM TBL_VEHICLE_MASTER WITH (NOLOCK)
--    WHERE veh_status2app_list_elm = 999539046
--END
--ELSE IF @opr = 'Vehicle'
--BEGIN
--    SELECT 
--        VM.rto_no,
--        VM.veh_status2app_list_elm,
--        VM.veh_cond_status2app_elm,
--        GH.gdm_id,
--		GH.gdm_head2fleet_lhs_head 
--    FROM TBL_VEHICLE_MASTER VM WITH (NOLOCK)
--    OUTER APPLY (
--        SELECT TOP 1 gdm_id,
--		GH.gdm_head2fleet_lhs_head
--        FROM tbl_gdm_head GH WITH (NOLOCK)
--        WHERE GH.vehile_no = VM.rto_no
--        ORDER BY GH.create_date DESC
--    ) GH
--    WHERE VM.veh_status2app_list_elm = 999539046
--END
ELSE IF @opr = 'Vehicle'
BEGIN
    SELECT 
        VM.rto_no,
        VM.veh_status2app_list_elm,
        VM.veh_cond_status2app_elm,
        GH.gdm_id,
       -- GH.gdm_head2fleet_lhs_head
	    LHS.lhs_det2lhs_head as gdm_head2fleet_lhs_head
    FROM TBL_VEHICLE_MASTER VM WITH (NOLOCK)

    OUTER APPLY (
        SELECT TOP 1 
            GH.gdm_id,
			GH.row_id,
            GH.gdm_head2fleet_lhs_head
        FROM tbl_gdm_head GH WITH (NOLOCK)
       -- WHERE GH.vehile_no = VM.rto_no
	           WHERE GH.gdm_vehicle2vehicle = VM.row_id
        AND GH.gdm_head2fleet_lhs_head IS NOT NULL
        ORDER BY GH.create_date DESC
    ) GH
	LEFT JOIN TBL_LHS_DET LHS WITH (NOLOCK)
    ON LHS.lhs_gdm2gdm_head = GH.row_id
	LEFT JOIN TBL_APP_LIST_ELM ALE WITH (NOLOCK)
    ON ALE.row_id = VM.veh_status2app_list_elm
    WHERE ALE.name = 'PARKED'
	--VM.veh_status2app_list_elm = 999539046
    AND GH.gdm_id IS NOT NULL
END
END
GO