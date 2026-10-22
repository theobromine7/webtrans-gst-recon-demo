IF EXISTS (SELECT 1 FROM sys.objects WHERE name = 'lgt_sp_Refresh_GodownStock_Static' AND type = 'P')
DROP PROCEDURE lgt_sp_Refresh_GodownStock_Static
GO

CREATE PROCEDURE dbo.lgt_sp_Refresh_GodownStock_Static   -- EXEC lgt_sp_Refresh_GodownStock_Static
AS
BEGIN

SET NOCOUNT ON

------------------------------------------------
-- GET STATUS IDs ONCE (Performance Improvement)
------------------------------------------------
DECLARE @Delivered INT
DECLARE @Cancelled INT
DECLARE @Returned INT
DECLARE @Closed INT

SELECT @Delivered = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED')
SELECT @Cancelled = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CANCELLED')
SELECT @Returned  = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED')
SELECT @Closed    = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CLOSED')

------------------------------------------------
-- CLEAR OLD DATA
------------------------------------------------
TRUNCATE TABLE Tbl_Static_GodownStock

------------------------------------------------
-- INSERT LATEST COUNT
------------------------------------------------
INSERT INTO Tbl_Static_GodownStock
(
    ItemName,
    Quantity,
    Unit,
    LastUpdated
)
SELECT 
    lr_sts.name AS ItemName,
    COUNT(*) AS Quantity,
    'Shipment' AS Unit,
    GETDATE()
FROM tbl_LR_head l WITH (NOLOCK)

JOIN tbl_app_list_elm lr_sts WITH (NOLOCK)
ON lr_sts.row_id = l.lr_ops_status2app_elm

WHERE 
    l.creation_dt >= '2026-01-01'
AND l.lr_ops_status2app_elm NOT IN
(
    @Delivered,
    @Cancelled,
    @Returned,
    @Closed
)

GROUP BY 
    lr_sts.name

END
GO