
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns 
    WHERE Name = N'req_detailrow_id2purchase_det'
      AND Object_ID = Object_ID(N'dbo.TBL_PURCHASE_ORDER_DETAILS')
)
BEGIN
    ALTER TABLE dbo.TBL_PURCHASE_ORDER_DETAILS
    ADD req_detailrow_id2purchase_det INT NULL;
END
GO


IF NOT EXISTS (
    SELECT 1
    FROM sys.columns 
    WHERE Name = N'req_statusid'
      AND Object_ID = Object_ID(N'dbo.tbl_requisition_head')
)
BEGIN
    ALTER TABLE dbo.tbl_requisition_head
    ADD req_statusid INT NULL;
END
GO