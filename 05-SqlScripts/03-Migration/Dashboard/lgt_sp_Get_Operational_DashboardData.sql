IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_Get_Operational_DashboardData') AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_Get_Operational_DashboardData;
END
GO

CREATE PROCEDURE [dbo].[lgt_sp_Get_Operational_DashboardData] --lgt_sp_Get_Operational_DashboardData 'Vehicle',268436521
(
    @opr VARCHAR(50),
	 @iLoginBranchRowId int

)
AS
BEGIN
-------------------------------------------------
-- OPERATIONAL COUNT
-------------------------------------------------
DECLARE @nUnloadedStatusId INT;
DECLARE @nDeliveredStatusId INT;
DECLARE @nDeliveredTodayId INT;
DECLARE @nOutForDelivereId INT;
DECLARE @nExpectedArrivalId INT;
DECLARE @nPendingConnectedtohubId INT;

declare @ParkedStatusId int = dbo.rwf_fn_getAppListElmRowId('LHS_STATUS','PARKED');
DECLARE @GDM_OPS_STATUS_CLOSED INT = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','GDM_STATUS_CLOSED');
DECLARE @GDM_OPS_UNLOADING INT = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','UNLOADING');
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


END
-------------------------------------------------
-- VEHICLE DATA
-------------------------------------------------

ELSE IF @opr = 'Vehicle'
BEGIN
    select  distinct      
v.rto_no + ' - ' + c.gdm_id as rto_no,
c.gdm_id as gdm_id,
a.row_id as gdm_head2fleet_lhs_head
FROM 
tbl_lhs_head a  with(nolock) 
join TBL_LHS_DET b  with(nolock) on a.row_id = b.lhs_det2lhs_head
inner join TBL_GDM_HEAD c with(nolock) on b.lhs_gdm2gdm_head=c.row_id   
join TBL_VEHICLE_MASTER v on a.veh_no2vehicle_master = v.row_id
WHERE 
a.lhs_status2app_elm=@ParkedStatusId 
and c.gdm_to_br2branch=@iLoginBranchRowId
and a.lhs_curr_br2branch=@iLoginBranchRowId
and (c.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED AND c.gdm_status2app_elm <> @GDM_OPS_UNLOADING)

END
END
GO