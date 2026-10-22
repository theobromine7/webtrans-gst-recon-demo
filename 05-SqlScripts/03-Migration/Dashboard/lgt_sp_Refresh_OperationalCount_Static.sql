IF EXISTS (SELECT 1 FROM sys.objects WHERE name = 'lgt_sp_Refresh_OperationalCount_Static'AND type = 'P')
DROP PROCEDURE lgt_sp_Refresh_OperationalCount_Static
GO

CREATE PROCEDURE dbo.lgt_sp_Refresh_OperationalCount_Static  --lgt_sp_Refresh_OperationalCount_Static 0       268436359
(
    @iLoginBranchRowId INT = null
)
AS
BEGIN

SET NOCOUNT ON

-------------------------------------------------
-- STATUS IDS (SAME AS OLD SP)
-------------------------------------------------
DECLARE @nUnloadedStatusId INT
DECLARE @nDeliveredStatusId INT
DECLARE @nDeliveredTodayId INT
DECLARE @nOutForDelivereId INT
DECLARE @nExpectedArrivalId INT
DECLARE @nPendingConnectedtohubId INT

-------------------------------------------------
-- GET STATUS ROW IDS
-------------------------------------------------

-- Pending Last Mile
SELECT @nUnloadedStatusId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND elm_ref = 'UNLOADED'

-- Pending Connected To Hub
SELECT @nPendingConnectedtohubId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND elm_ref IN ('BOOKING','CROSSING')

-- Out For Delivery
SELECT @nOutForDelivereId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND elm_ref = 'DELIVERY_PLANNED'

-- Expected Arrival
SELECT @nExpectedArrivalId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND elm_ref = 'DISPATCHED'

-- Delivered
SELECT @nDeliveredStatusId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND elm_ref = 'DELIVERED'

-- Delivered Today
SELECT @nDeliveredTodayId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND elm_ref = 'DELIVERED'

-------------------------------------------------
-- CLEAR OLD STATIC DATA
-------------------------------------------------
TRUNCATE TABLE Tbl_Static_OperationalCount

-------------------------------------------------
-- INSERT DATA (SAME QUERIES AS OLD SP)
-------------------------------------------------

INSERT INTO Tbl_Static_OperationalCount (Description,Value,Count)

-- Delivered Today
SELECT 
'Delivered Today',
'Shipment',
COUNT(*)
FROM TBL_LR_HEAD lr WITH (NOLOCK)
WHERE lr.lr_ops_status2app_elm = @nDeliveredTodayId
--AND lr.creation_dt >= '2026-01-01'
--AND CAST(lr.creation_dt AS DATE) = CAST(GETDATE() AS DATE)
AND EXISTS
(
    --SELECT 1
    --FROM TBL_POD_DETAILS p WITH (NOLOCK)
    --WHERE p.pod_lr2lr_head = lr.row_id
    --AND CAST(p.del_date AS DATE) = CAST(GETDATE() AS DATE)
	select 1 from tbl_challen_details_sales CDT WITH (NOLOCK) INNER JOIN 
	TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CDT.chal_for2chal_head
	WHERE LR.LR_FRM2BRANCH <> CHS.chal_createdby2branch  AND   CDT.chal_for2challr_head= lr.row_id
	  AND CAST(CHS.CREATE_DT AS DATE) = CAST(GETDATE() AS DATE)

)
UNION ALL

-- Expected Arrival
SELECT 
'Expected Arrival',
'Shipment',
COUNT(*)
FROM TBL_LR_HEAD lr WITH (NOLOCK)
WHERE lr.lr_ops_status2app_elm = @nExpectedArrivalId
AND lr.lr_to2branch = @iLoginBranchRowId
AND lr.creation_dt >= '2026-01-01'

UNION ALL

-- Out For Delivery
SELECT 
'Out For Delivery',
'Shipment',
COUNT(*)
FROM TBL_LR_HEAD lr WITH (NOLOCK)
WHERE lr.lr_ops_status2app_elm = @nOutForDelivereId
AND lr.creation_dt >= '2026-01-01'

UNION ALL

-- Pending Connected To Hub
SELECT 
'Pending Connected To Hub',
'Shipment',
COUNT(*)
FROM TBL_LR_HEAD lr WITH (NOLOCK)
WHERE lr.lr_ops_status2app_elm = @nPendingConnectedtohubId
AND lr.creation_dt >= '2026-01-01'

UNION ALL

-- Pending Last Mile
SELECT 
'Pending Last Mile',
'Shipment',
COUNT(*)
FROM TBL_LR_HEAD lr WITH (NOLOCK)
WHERE lr.lr_ops_status2app_elm = @nUnloadedStatusId
AND lr.creation_dt >= '2026-01-01'

UNION ALL

-- Pending POD
SELECT 
'Pending POD',
'Shipment',
COUNT(*)
FROM TBL_LR_HEAD lr WITH (NOLOCK)
WHERE lr.lr_ops_status2app_elm = @nDeliveredStatusId
AND NOT EXISTS
(
SELECT 1
FROM TBL_POD_DETAILS p WITH (NOLOCK)
WHERE p.pod_lr2lr_head = lr.row_id
)
AND lr.creation_dt >= '2026-01-01'

UNION ALL

-- Shipments Booked Today
SELECT 
'Shipments Booked Today',
'Shipment',
COUNT(*)
FROM TBL_LR_HEAD lr WITH (NOLOCK)
WHERE 
--lr.creation_dt >= '2026-01-01'
 CAST(lr.creation_dt AS DATE) = CAST(GETDATE() AS DATE)
END
GO