if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_Get_Workshop_DashboardData') and type = 'P')
begin
   drop procedure lgt_sp_Get_Workshop_DashboardData;
end

go
create procedure [dbo].[lgt_sp_Get_Workshop_DashboardData]  --lgt_sp_Get_Workshop_DashboardData 'PartsCount'         
    @opr varchar(50)
as            
begin 
	if @opr = 'Job'
    begin
        DECLARE @ApprovedStatusId BIGINT,
                @LowStock BIGINT,
                @OpenJobCards INT,
                @JobsInProgress INT,
                @PendingRequisitions INT,
                @LowStockParts INT;

        -------------------------------------------------
        -- Get Approved Status Id
        -------------------------------------------------
        SELECT TOP 1 @ApprovedStatusId = row_id 
        FROM TBL_APP_LIST_ELM
        WHERE elm_ref = 'APPROVED' 
        AND list_elm2app_list = (
            SELECT TOP 1 row_id 
            FROM TBL_APP_LIST 
            WHERE list_ref = 'REQUISION_STATUS'
        );

        -------------------------------------------------
        -- Get Low Stock Status Id
        -------------------------------------------------
        SELECT TOP 1 @LowStock = row_id 
        FROM TBL_APP_LIST_ELM 
        WHERE list_elm2app_list = (
            SELECT TOP 1 row_id 
            FROM TBL_APP_LIST 
            WHERE list_ref = 'REQUISITION_STOCK_STATUS'
        ) 
        AND LOWER(name) = 'low stock';

        -------------------------------------------------
        -- Open Job Cards
        -------------------------------------------------
        SELECT @OpenJobCards = COUNT(*) 
        FROM TBL_JOBCARD_HEAD WITH (NOLOCK)
        WHERE ops_status2app_elm NOT IN (
            SELECT row_id 
            FROM TBL_APP_LIST_ELM 
            WHERE elm_ref = 'COMPLETE'
            AND list_elm2app_list = (
                SELECT TOP 1 row_id 
                FROM TBL_APP_LIST 
                WHERE list_ref = 'JOBCARD_OPSSTATUS'
            )
        );

        -------------------------------------------------
        -- Jobs In Progress
        -------------------------------------------------
        SELECT @JobsInProgress = COUNT(*) 
        FROM TBL_JOBCARD_HEAD WITH (NOLOCK)
        WHERE ops_status2app_elm IN (
            SELECT row_id 
            FROM TBL_APP_LIST_ELM 
            WHERE elm_ref IN ('INPROGRESS_START','INPROGRESS_PAUSE')
            AND list_elm2app_list = (
                SELECT TOP 1 row_id 
                FROM TBL_APP_LIST 
                WHERE list_ref = 'JOBCARD_OPSSTATUS'
            )
        );

        -------------------------------------------------
        -- Pending Requisitions
        -------------------------------------------------
        SELECT @PendingRequisitions = COUNT(*) 
        FROM TBL_REQUISITION_HEAD WITH (NOLOCK)
        WHERE req_status2app_list_elm <> @ApprovedStatusId;

        -------------------------------------------------
        -- Low Stock Parts
        -------------------------------------------------
        SELECT @LowStockParts = COUNT(*) 
        FROM tbl_inventory_StockBalance WITH (NOLOCK)
        WHERE ISNULL(quantity,0) <= 0
        AND ISNULL(status2app_elm,0) = @LowStock;

        -------------------------------------------------
        -- Final Output
        -------------------------------------------------
        SELECT 
            @OpenJobCards        AS OpenJobCards,
            @JobsInProgress      AS JobsInProgress,
            @PendingRequisitions AS RequisitionsPending,
            @LowStockParts       AS PartsLowStock;
    end
    -------------------------------------------------
    -- VEHICLE DASHBOARD
    -------------------------------------------------
    else if @opr = 'Vehicle'
    begin
        --select 
        --    4 as InsuranceExpiry,
        --    6 as FitnessExpiry,
        --    9 as ServiceDue
		DECLARE @InsuranceDocType BIGINT,
        @FitnessDocType BIGINT;

SET @InsuranceDocType =
    dbo.rwf_fn_getAppListElmRowId('VEHICLE_DOCUMENT_TYPE','INSURANCE');

SET @FitnessDocType =
    dbo.rwf_fn_getAppListElmRowId('VEHICLE_DOCUMENT_TYPE','FITNESS');
	;WITH LatestDocs AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY rowid2vehiclemstr, doctype2applist
               ORDER BY validupto DESC
           ) rn
    FROM TBL_VEHICLE_DOCUMENTS
)
SELECT 
    COUNT(DISTINCT CASE 
        WHEN INS.validupto < GETDATE() THEN V.row_id 
    END) AS InsuranceExpiry,

    COUNT(DISTINCT CASE 
        WHEN FIT.validupto < GETDATE() THEN V.row_id 
    END) AS FitnessExpiry,

    (SELECT COUNT(DISTINCT row_id)
     FROM TBL_VEHICLE_MASTER 
     WHERE next_service_due <= GETDATE()
    ) AS ServiceDue

FROM TBL_VEHICLE_MASTER V

LEFT JOIN LatestDocs INS 
    ON INS.rowid2vehiclemstr = V.row_id
    AND INS.rn = 1
    AND INS.doctype2applist = @InsuranceDocType

LEFT JOIN LatestDocs FIT 
    ON FIT.rowid2vehiclemstr = V.row_id
    AND FIT.rn = 1
    AND FIT.doctype2applist = @FitnessDocType;
    end
  else if @opr = 'PartsCount'
begin
    DECLARE 
        @AllCards INT,
        @MechanicAssigned INT,
        @WaitingForParts INT,
        @ActiveInProgress INT,
		@OpenRequisitions INT,
		@OrderedRequisitions INT,
        @Close INT,
        @ApprovedStatusIdReq INT;;
		SET @Close = dbo.rwf_fn_getAppListElmRowId('REQUISION_STATUS','CLOSE');
        SET @ApprovedStatusIdReq = dbo.rwf_fn_getAppListElmRowId('REQUISION_STATUS','APPROVED');
    -------------------------------------------------
    -- All Job Cards
    -------------------------------------------------
    --SELECT @AllCards = COUNT(*) 
    --FROM TBL_JOBCARD_HEAD WITH (NOLOCK);
	SELECT @AllCards = COUNT(*)
FROM TBL_JOBCARD_HEAD H WITH (NOLOCK)
WHERE 
    H.ops_status2app_elm NOT IN (
        SELECT row_id 
        FROM TBL_APP_LIST_ELM 
        WHERE elm_ref = 'COMPLETE'
        AND list_elm2app_list = (
            SELECT TOP 1 row_id 
            FROM TBL_APP_LIST 
            WHERE list_ref = 'JOBCARD_OPSSTATUS'
        )
    )

declare @OrderedStatusIdReq INT = dbo.rwf_fn_getAppListElmRowId('PARTS_REQUIRED','ORDERED');
SELECT @OrderedRequisitions = COUNT(*) 
FROM Tbl_Requisition_Details H WITH (NOLOCK)
WHERE H.reqdet_status2app_list_elm=@OrderedStatusIdReq
    -------------------------------------------------
    -- Mechanic Assigned (Correct NULL Condition)
    -------------------------------------------------
    SELECT @MechanicAssigned = COUNT(*) 
    FROM TBL_JOBCARD_HEAD WITH (NOLOCK)
    WHERE assigned_to2user IS NOT NULL 
      AND assigned_to2user <> '';

    -------------------------------------------------
    -- Waiting For Parts
    -------------------------------------------------
    SELECT @WaitingForParts = COUNT(*) 
    FROM TBL_JOBCARD_HEAD WITH (NOLOCK)
    WHERE is_waiting_for_part = 1;

    -------------------------------------------------
    -- Active In Progress
    -------------------------------------------------
    SELECT @ActiveInProgress = COUNT(*) 
    FROM TBL_JOBCARD_HEAD WITH (NOLOCK)
    WHERE ops_status2app_elm NOT IN (
        SELECT row_id 
        FROM TBL_APP_LIST_ELM 
        WHERE elm_ref = 'INPROGRESS_START'
        AND list_elm2app_list = (
            SELECT TOP 1 row_id 
            FROM TBL_APP_LIST 
            WHERE list_ref = 'JOBCARD_OPSSTATUS'
        )
    );
	SELECT @OpenRequisitions = COUNT(*) 
FROM tbl_requisition_head H WITH (NOLOCK)
WHERE H.req_status2app_list_elm NOT IN (@Close, @ApprovedStatusIdReq);
    -------------------------------------------------
    -- Final Output
    -------------------------------------------------
    SELECT 
        @AllCards          AS AllCards,
        @MechanicAssigned  AS MechanicAssigned,
        @WaitingForParts   AS WaitingForParts,
        @ActiveInProgress  AS ActiveInProgress,
		@OpenRequisitions  AS OpenRequisitions,
		@OrderedRequisitions AS PartsRequested;
end
	else if @opr = 'Parts'
begin
    SELECT  
        inv.stock_det2purchase_master,
        SUM(ISNULL(inv.quantity_out,0)) AS TotalQuantity,
        ip.ITEM_NAME AS ItemName
    FROM TBL_INVENTORY inv WITH (NOLOCK)
    LEFT JOIN TBL_ITEM_PURCHASE ip WITH (NOLOCK)
        ON ip.ROW_ID = inv.stock_det2purchase_master
    WHERE 
	--inv.create_date < GETDATE()
	CAST(inv.create_date AS DATE) = CAST(GETDATE() AS DATE)
    GROUP BY 
        inv.stock_det2purchase_master,
        ip.ITEM_NAME
		HAVING SUM(ISNULL(inv.quantity_out,0)) > 0
    ORDER BY TotalQuantity DESC
end


end
go
