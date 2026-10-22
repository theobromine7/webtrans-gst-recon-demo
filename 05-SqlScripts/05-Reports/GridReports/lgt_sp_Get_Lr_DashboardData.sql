IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_Get_Lr_DashboardData') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_Get_Lr_DashboardData;  
END
GO
CREATE PROCEDURE [dbo].[lgt_sp_Get_Lr_DashboardData] --lgt_sp_Get_Lr_DashboardData 'Shipments Booked Today',268435552
(
    @sLrOpsStatus VARCHAR(MAX) = '0',
    @iLoginBranchRowId int
)
AS
BEGIN
SET NOCOUNT ON;


DECLARE @aStatusRowIds TABLE (status_row_id INT PRIMARY KEY);

DECLARE @nUnloadedStatusId INT;
DECLARE @nDeliveredStatusId INT;
DECLARE @nDeliveredTodayId INT;
DECLARE @nOutForDelivereId INT;
DECLARE @nExpectedArrivalId INT;
DECLARE @nPendingConnectedtohubId INT;

declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';

	if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT') 
	set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT');	
-- UNLOADED
SELECT @nUnloadedStatusId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND elm_ref = 'UNLOADED';

--Pending Connected To Hub
SELECT @nPendingConnectedtohubId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND elm_ref  IN ('BOOKING','CROSSING');

-- Expected Arrival
SELECT @nExpectedArrivalId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND elm_ref = 'DISPATCHED';

-- Out For Delivery
SELECT @nOutForDelivereId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND elm_ref = 'DELIVERY_PLANNED';
-- Pending Pod
SELECT @nDeliveredStatusId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND elm_ref = 'DELIVERED';

-- Delivered today
SELECT @nDeliveredTodayId = row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id 
    FROM tbl_app_list 
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND elm_ref = 'DELIVERED';

-- Convert normal statuses
IF @sLrOpsStatus <> '0'
AND @sLrOpsStatus NOT IN ('Pending Last Mile','Pending POD','Delivered Today','Out For Delivery','Shipments Booked Today','Expected Arrival','Pending Connected To Hub')
BEGIN

INSERT INTO @aStatusRowIds(status_row_id)
SELECT row_id
FROM TBL_APP_LIST_ELM
WHERE list_elm2app_list =
(
    SELECT TOP 1 row_id
    FROM tbl_app_list
    WHERE list_ref = 'LR_OPS_STATUS'
)
AND name IN
(
    SELECT value FROM STRING_SPLIT(@sLrOpsStatus, ',')
)

END


	SELECT 
	a.row_id,
	a.lr_id,
	a.creation_dt AS creation_date,
	format(a.creation_dt,@sRwfDateFormat) as creation_date,
	ISNULL(cor.cust_name,'') AS Consignor,
	ISNULL(con.cust_name,'') AS Consignee,
	ISNULL(j.name,'') AS Status

	FROM TBL_LR_HEAD a WITH (NOLOCK)

	LEFT JOIN TBL_BUS_CUST cor WITH (NOLOCK)
	ON a.lr_cor2bc_cust = cor.row_id

	LEFT JOIN TBL_BUS_CUST con WITH (NOLOCK)
	ON a.lr_con2bc_cust = con.row_id

	LEFT JOIN TBL_APP_LIST_ELM j WITH (NOLOCK)
	ON a.lr_ops_status2app_elm = j.row_id

	WHERE
	(
		@sLrOpsStatus = '0'

		OR (@sLrOpsStatus = 'Shipments Booked Today'
			--AND a.creation_dt >= '2024-05-01'
			--AND a.creation_dt < '2025-11-01'
			AND CAST(a.creation_dt AS DATE) = CAST(GETDATE() AS DATE)
              and a.lr_frm2branch =@iLoginBranchRowId
			--AND a.creation_dt >= '2026-01-01'
			)

		OR (@sLrOpsStatus = 'Pending Last Mile'
			AND a.lr_ops_status2app_elm = @nUnloadedStatusId)

		OR (@sLrOpsStatus = 'Pending Connected To Hub'
			AND a.lr_ops_status2app_elm = @nPendingConnectedtohubId)

		OR (@sLrOpsStatus = 'Delivered Today'
			AND a.lr_ops_status2app_elm = @nDeliveredTodayId
			--AND CAST(a.creation_dt AS DATE) = CAST(GETDATE() AS DATE)
			 AND EXISTS
    (
        --SELECT 1
        --FROM TBL_POD_DETAILS p WITH (NOLOCK)
        --WHERE p.pod_lr2lr_head = a.row_id
        --AND CAST(p.del_date AS DATE) = CAST(GETDATE() AS DATE)
		select 1 from tbl_challen_details_sales CDT WITH (NOLOCK) INNER JOIN 
	TBL_CHALLEN_HEAD_SALES CHS WITH (NOLOCK) ON CHS.ROW_ID = CDT.chal_for2chal_head
	WHERE A.LR_FRM2BRANCH <> CHS.chal_createdby2branch  AND   CDT.chal_for2challr_head= A.row_id
	  AND CAST(CHS.CREATE_DT AS DATE) = CAST(GETDATE() AS DATE)
    ))

		OR (@sLrOpsStatus = 'Out For Delivery'
			AND a.lr_ops_status2app_elm = @nOutForDelivereId)

		OR (@sLrOpsStatus = 'Pending POD'
			AND a.lr_ops_status2app_elm = @nDeliveredStatusId
			AND NOT EXISTS
			(
				SELECT 1
				FROM TBL_POD_DETAILS p WITH (NOLOCK)
				WHERE p.pod_lr2lr_head = a.row_id
			))

		OR (@sLrOpsStatus = 'Expected Arrival'
			AND a.lr_ops_status2app_elm = @nExpectedArrivalId
			AND a.lr_to2branch = @iLoginBranchRowId
			--AND a.creation_dt >= '2020-05-01'
			--AND a.creation_dt < '2025-07-01'
			--AND CAST(a.creation_dt AS DATE) = CAST(GETDATE() AS DATE)
			AND a.creation_dt >= '2026-01-01'
			)

		OR a.lr_ops_status2app_elm IN
		   (SELECT status_row_id FROM @aStatusRowIds)
	)

	-- Default date filter for all except Expected Arrival
	AND
	(
		@sLrOpsStatus = 'Expected Arrival'
	--	OR (a.creation_dt >= '2024-05-01'
		--	AND a.creation_dt < '2025-11-01')
		-- OR CAST(a.creation_dt AS DATE) = CAST(GETDATE() AS DATE)
		OR a.creation_dt >= '2026-01-01'
			
	)

ORDER BY a.row_id DESC

END
GO