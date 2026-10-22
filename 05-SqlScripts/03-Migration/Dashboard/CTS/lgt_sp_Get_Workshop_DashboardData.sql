IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_Get_Workshop_DashboardData')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_Get_Workshop_DashboardData;
END
GO
--  lgt_sp_Get_Workshop_DashboardData 'PartsCount'  lgt_sp_getVehicleExpiryDetails 'FITNESS'
CREATE PROCEDURE [dbo].[lgt_sp_Get_Workshop_DashboardData]
    @opr VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF @opr = 'Job'
    BEGIN
        DECLARE @ApprovedStatusId BIGINT,
                @LowStock BIGINT,
                @OpenJobCards INT,
                @JobsInProgress INT,
                @PendingRequisitions INT,
                @LowStockParts INT;

        SELECT TOP 1 @ApprovedStatusId = row_id
        FROM TBL_APP_LIST_ELM WITH (NOLOCK)
        WHERE elm_ref = 'APPROVED'
          AND list_elm2app_list = (
              SELECT TOP 1 row_id
              FROM TBL_APP_LIST WITH (NOLOCK)
              WHERE list_ref = 'REQUISION_STATUS'
          );

        SELECT TOP 1 @LowStock = row_id
        FROM TBL_APP_LIST_ELM WITH (NOLOCK)
        WHERE list_elm2app_list = (
              SELECT TOP 1 row_id
              FROM TBL_APP_LIST WITH (NOLOCK)
              WHERE list_ref = 'REQUISITION_STOCK_STATUS'
          )
          AND LOWER(name) = 'low stock';

        SELECT @OpenJobCards = COUNT(*)
        FROM TBL_JOBCARD_HEAD WITH (NOLOCK)
        WHERE ISNULL(ops_status2app_elm, 0) NOT IN (
            SELECT row_id
            FROM TBL_APP_LIST_ELM WITH (NOLOCK)
            WHERE elm_ref = 'COMPLETE'
              AND list_elm2app_list = (
                  SELECT TOP 1 row_id
                  FROM TBL_APP_LIST WITH (NOLOCK)
                  WHERE list_ref = 'JOBCARD_OPSSTATUS'
              )
        );

        SELECT @JobsInProgress = COUNT(*)
        FROM TBL_JOBCARD_HEAD WITH (NOLOCK)
        WHERE ops_status2app_elm IN (
            SELECT row_id
            FROM TBL_APP_LIST_ELM WITH (NOLOCK)
            WHERE elm_ref IN ('INPROGRESS_START', 'INPROGRESS_PAUSE')
              AND list_elm2app_list = (
                  SELECT TOP 1 row_id
                  FROM TBL_APP_LIST WITH (NOLOCK)
                  WHERE list_ref = 'JOBCARD_OPSSTATUS'
              )
        );

        SELECT @PendingRequisitions = COUNT(*)
        FROM TBL_REQUISITION_HEAD WITH (NOLOCK)
        WHERE ISNULL(req_status2app_list_elm, 0) <> ISNULL(@ApprovedStatusId, 0);

        SELECT @LowStockParts = COUNT(*)
        FROM tbl_inventory_StockBalance WITH (NOLOCK)
        WHERE ISNULL(quantity, 0) <= 0
          AND ISNULL(status2app_elm, 0) = ISNULL(@LowStock, 0);

        SELECT
            ISNULL(@OpenJobCards, 0) AS OpenJobCards,
            ISNULL(@JobsInProgress, 0) AS JobsInProgress,
            ISNULL(@PendingRequisitions, 0) AS RequisitionsPending,
            ISNULL(@LowStockParts, 0) AS PartsLowStock;
    END
    ELSE IF @opr = 'Vehicle'
    BEGIN
        ;WITH LatestDocs AS (
            SELECT
                VD.*,
                ROW_NUMBER() OVER (
                    PARTITION BY VD.rowid2vehiclemstr, VD.doctype2applist
                    ORDER BY VD.validupto DESC, VD.row_id DESC
                ) AS rn
            FROM TBL_VEHICLE_DOCUMENTS VD WITH (NOLOCK)
        ),
       DocumentCards AS
(
    SELECT
        ISNULL(DT.name, DT.elm_ref) AS DocumentType,
        ISNULL(DT.name, DT.elm_ref) AS DocumentTypeName,
        ISNULL(DT.elm_ref, DT.name) AS DocumentTypeRef,
        ISNULL(DT.elm_ref, DT.name) AS FilterType,
        COUNT(DISTINCT VM.row_id) AS ExpiredCount
    FROM LatestDocs LD
    INNER JOIN TBL_VEHICLE_MASTER VM
        ON VM.row_id = LD.rowid2vehiclemstr
    INNER JOIN TBL_APP_LIST_ELM DT
        ON DT.row_id = LD.doctype2applist
       AND DT.list_elm2app_list =
       (
            SELECT TOP 1 row_id
            FROM TBL_APP_LIST
            WHERE list_ref = 'VEHICLE_DOCUMENT_TYPE'
       )
	   WHERE LD.rn = 1
	AND CAST(LD.validupto AS DATE) <= DATEADD(DAY, 30, CAST(GETDATE() AS DATE))
	AND DT.elm_ref <> 'WHITE BOOK'
    GROUP BY
        ISNULL(DT.name, DT.elm_ref),
        ISNULL(DT.elm_ref, DT.name)
),
        ServiceDueCards AS (
            SELECT
                'Service Due' AS DocumentType,
                'Service Due' AS DocumentTypeName,
                'Service' AS DocumentTypeRef,
                'Service' AS FilterType,
                COUNT(DISTINCT H.vehicle2vehicle) AS ExpiredCount
            FROM TBL_JOBCARD_HEAD H WITH (NOLOCK)
            WHERE H.next_service_datetime IS NOT NULL
              AND H.next_service_datetime <= GETDATE()
              AND H.vehicle2vehicle IS NOT NULL
            HAVING COUNT(DISTINCT H.vehicle2vehicle) > 0
        )
        SELECT
            DocumentType,
            DocumentTypeName,
            DocumentTypeRef,
            FilterType,
            ExpiredCount
        FROM DocumentCards
        UNION ALL
        SELECT
            DocumentType,
            DocumentTypeName,
            DocumentTypeRef,
            FilterType,
            ExpiredCount
        FROM ServiceDueCards
        ORDER BY ExpiredCount DESC, DocumentType;
    END
    ELSE IF @opr = 'PartsCount'
    BEGIN
        DECLARE
            @AllCards INT,
            @MechanicAssigned INT,
            @WaitingForParts INT,
            @ActiveInProgress INT,
            @OpenRequisitions INT,
            @OrderedRequisitions INT,
            @Close INT,
            @ApprovedStatusIdReq INT,
            @OrderedStatusIdReq INT,
			@StockOfPart INT;

        SET @Close = dbo.rwf_fn_getAppListElmRowId('REQUISION_STATUS', 'CLOSE');
        SET @ApprovedStatusIdReq = dbo.rwf_fn_getAppListElmRowId('REQUISION_STATUS', 'APPROVED');
        --SET @OrderedStatusIdReq = dbo.rwf_fn_getAppListElmRowId('PARTS_REQUIRED', 'ORDERED');
		   SET @OrderedStatusIdReq = dbo.rwf_fn_getAppListElmRowId('REQUISION_STATUS', 'REQUESTED');

        SELECT @AllCards = COUNT(*)
        FROM TBL_JOBCARD_HEAD H WITH (NOLOCK)
        WHERE ISNULL(H.ops_status2app_elm, 0) NOT IN (
            SELECT row_id
            FROM TBL_APP_LIST_ELM WITH (NOLOCK)
            WHERE elm_ref = 'COMPLETE'
              AND list_elm2app_list = (
                  SELECT TOP 1 row_id
                  FROM TBL_APP_LIST WITH (NOLOCK)
                  WHERE list_ref = 'JOBCARD_OPSSTATUS'
              )
        );
			;WITH StockBalance AS
	(
		SELECT
			SB.Item2Item_purchase AS PartRowId,
			SUM(ISNULL(SB.quantity, 0)) AS InStock
		FROM dbo.TBL_INVENTORY_STOCKBALANCE SB WITH (NOLOCK)

		-- Add branch filtering here after confirming its column.

		GROUP BY SB.Item2Item_purchase
	)
	SELECT @StockOfPart = COUNT(*)
	FROM dbo.TBL_ITEM_PURCHASE P WITH (NOLOCK)
	LEFT JOIN StockBalance S
		ON S.PartRowId = P.ROW_ID
	WHERE ISNULL(P.min_qty, 0) > 0
	  AND ISNULL(S.InStock, 0) <= ISNULL(P.min_qty, 0);
        SELECT @OrderedRequisitions = COUNT(*)
        FROM Tbl_Requisition_Details H WITH (NOLOCK)
		 INNER JOIN Tbl_REQUISITION_HEAD rh WITH (NOLOCK)
        ON rh.row_id = H.req_det2req_head
        WHERE 
		rh.req_status2app_list_elm = @OrderedStatusIdReq;
		--H.reqdet_status2app_list_elm = @OrderedStatusIdReq;

        SELECT @MechanicAssigned = COUNT(*)
        FROM TBL_JOBCARD_HEAD WITH (NOLOCK)
        WHERE assigned_to2user IS NOT NULL
          AND assigned_to2user <> '';

        SELECT @WaitingForParts = COUNT(*)
        FROM TBL_JOBCARD_HEAD WITH (NOLOCK)
        WHERE is_waiting_for_part = 1;

        SELECT @ActiveInProgress = COUNT(*)
        FROM TBL_JOBCARD_HEAD WITH (NOLOCK)
        WHERE ISNULL(ops_status2app_elm, 0) NOT IN (
            SELECT row_id
            FROM TBL_APP_LIST_ELM WITH (NOLOCK)
            WHERE elm_ref = 'INPROGRESS_START'
              AND list_elm2app_list = (
                  SELECT TOP 1 row_id
                  FROM TBL_APP_LIST WITH (NOLOCK)
                  WHERE list_ref = 'JOBCARD_OPSSTATUS'
              )
        );

        --SELECT @OpenRequisitions = COUNT(*)
        --FROM tbl_requisition_head H WITH (NOLOCK)
        --WHERE ISNULL(H.req_status2app_list_elm, 0) NOT IN (ISNULL(@Close, 0), ISNULL(@ApprovedStatusIdReq, 0));
		SELECT @OpenRequisitions = COUNT(*)
FROM
(
    SELECT DISTINCT H.row_id
    FROM tbl_requisition_head H WITH (NOLOCK)
        LEFT JOIN TBL_VEHICLE_MASTER V WITH (NOLOCK)
            ON H.vehicle2vehicle = V.row_id
        LEFT JOIN TBL_APP_LIST_ELM B WITH (NOLOCK)
            ON B.row_id = H.req_status2app_list_elm
        LEFT JOIN
        (
            SELECT
                X.req_det2req_head,
                STRING_AGG(X.po_number, ', ') AS PONumbers
            FROM
            (
                SELECT DISTINCT
                    RD.req_det2req_head,
                    POH.po_number
                FROM Tbl_Requisition_Details RD WITH (NOLOCK)
                INNER JOIN TBL_PURCHASE_ORDER_DETAILS POD WITH (NOLOCK)
                    ON POD.req_detailrow_id2purchase_det = RD.row_id
                INNER JOIN TBL_PURCHASE_ORDER_HEAD POH WITH (NOLOCK)
                    ON POH.row_id = POD.row_id2purchase_order_head
            ) X
            GROUP BY X.req_det2req_head
        ) PO
            ON PO.req_det2req_head = H.row_id
    WHERE H.req_status2app_list_elm NOT IN (@Close, @ApprovedStatusIdReq)
) X;

        SELECT
            ISNULL(@AllCards, 0) AS AllCards,
            ISNULL(@MechanicAssigned, 0) AS MechanicAssigned,
            ISNULL(@WaitingForParts, 0) AS WaitingForParts,
            ISNULL(@ActiveInProgress, 0) AS ActiveInProgress,
            ISNULL(@OpenRequisitions, 0) AS OpenRequisitions,
            ISNULL(@OrderedRequisitions, 0) AS PartsRequested,
			ISNULL(@StockOfPart, 0) AS StockOfPart;
    END
    ELSE IF @opr = 'Parts'
    BEGIN
        SELECT
            inv.stock_det2purchase_master,
            SUM(ISNULL(inv.quantity_out, 0)) AS TotalQuantity,
            ISNULL(ip.ITEM_NAME, '') AS ItemName
        FROM TBL_INVENTORY inv WITH (NOLOCK)
        LEFT JOIN TBL_ITEM_PURCHASE ip WITH (NOLOCK)
            ON ip.ROW_ID = inv.stock_det2purchase_master
        WHERE CAST(inv.create_date AS DATE) = CAST(GETDATE() AS DATE)
        GROUP BY
            inv.stock_det2purchase_master,
            ip.ITEM_NAME
        HAVING SUM(ISNULL(inv.quantity_out, 0)) > 0
        ORDER BY TotalQuantity DESC;
    END
END
GO
