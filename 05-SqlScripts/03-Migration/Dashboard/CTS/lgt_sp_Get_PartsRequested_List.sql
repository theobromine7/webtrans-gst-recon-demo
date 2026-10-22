IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_Get_PartsRequested_List')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_Get_PartsRequested_List;
END
GO

CREATE PROCEDURE lgt_sp_Get_PartsRequested_List
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @OrderedStatusId INT;

   -- SET @OrderedStatusId = dbo.rwf_fn_getAppListElmRowId('PARTS_REQUIRED', 'ORDERED');
   SET @OrderedStatusId = dbo.rwf_fn_getAppListElmRowId('REQUISION_STATUS', 'REQUESTED');

    SELECT TOP 200
        rd.row_id,
        rh.row_id AS RequisitionRowId,
        ISNULL(rh.req_no, '') AS ReqNumber,
        ISNULL(rd.item_desc, '') AS Item,
        ISNULL(itm.Part_no, '') AS PartNo,
        ISNULL(rd.quantity, 0) AS RequestedQty,
        ISNULL(rd.issue_quantity, 0) AS IssuedQty,
        ISNULL(inve.AvailableQty, 0) AS AvailableQty,
        ISNULL(detsts.[name], '') AS [Status],
        ISNULL(rhsts.[name], '') AS RequisitionStatus,
        ISNULL(BC.cust_name, '') AS Supplier
    FROM Tbl_REQUISITION_DETAILS rd WITH (NOLOCK)
    INNER JOIN Tbl_REQUISITION_HEAD rh WITH (NOLOCK)
        ON rh.row_id = rd.req_det2req_head
    LEFT JOIN TBL_ITEM_PURCHASE itm WITH (NOLOCK)
        ON itm.row_id = rd.req_det2partno
    LEFT JOIN (
        SELECT
            Item2Item_purchase,
            SUM(ISNULL(quantity, 0)) AS AvailableQty
        FROM tbl_inventory_StockBalance WITH (NOLOCK)
        GROUP BY Item2Item_purchase
    ) inve
        ON inve.Item2Item_purchase = rd.req_det2partno
    LEFT JOIN TBL_APP_LIST_ELM detsts WITH (NOLOCK)
        ON detsts.row_id = rd.reqdet_status2app_list_elm
    LEFT JOIN TBL_APP_LIST_ELM rhsts WITH (NOLOCK)
        ON rhsts.row_id = rh.req_status2app_list_elm
    LEFT JOIN TBL_PURCHASE_ORDER_DETAILS pod WITH (NOLOCK)
        ON pod.req_detailrow_id2purchase_det = rd.row_id
    LEFT JOIN TBL_PURCHASE_ORDER_HEAD ph WITH (NOLOCK)
        ON ph.row_id = pod.row_id2purchase_order_head
    LEFT JOIN TBL_BUS_CUST BC WITH (NOLOCK)
        ON BC.row_id = ph.row_id2supplier
    WHERE 
	--rd.reqdet_status2app_list_elm = @OrderedStatusId
	rh.req_status2app_list_elm = @OrderedStatusId
    ORDER BY rd.row_id DESC;
END
GO
