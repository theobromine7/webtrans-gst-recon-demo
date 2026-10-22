if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getPartRequisitionList') and type = 'P') 
begin
 drop procedure lgt_sp_getPartRequisitionList;
end
go
CREATE PROCEDURE lgt_sp_getPartRequisitionList
(
    @nLoginUser INT = NULL,
    @sUmbrellaSearchText NVARCHAR(max) = NULL,  
    @dCreatedDate DATETIME2(7) = NULL, 
    @dToDate DATETIME2(7) = NULL,
    @nBranchRowId INT = NULL ,
    @TabChoice NVARCHAR(50) = NULL  
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Close INT = dbo.rwf_fn_getAppListElmRowId('REQUISION_STATUS','CLOSE');
    DECLARE @ApprovedStatusId INT = dbo.rwf_fn_getAppListElmRowId('REQUISION_STATUS','APPROVED');

    SELECT DISTINCT
        H.row_id,
        H.req_no AS RequisitionNo,
        FORMAT(H.create_date, 'dd/MM/yyyy') AS CreateDate,
        ISNULL(B.name, '') AS  Status,
        H.vehicle2vehicle,
        ISNULL(V.rto_no, '') AS VehicleNo,
        ISNULL((SELECT TOP 1 job_no FROM TBL_JOBCARD_HEAD WHERE row_id = H.requisition2jobcard), '-') AS JobCardNo,
        ISNULL(PO.PONumbers, '') AS PONumber,
        ISNULL(ITM.ItemNames, '') AS ItemName,
        ISNULL(usr1.login_id, '') AS CreatedUser,
        ISNULL(usr.login_id, '') AS ApproveUser
  
    FROM 
        tbl_requisition_head H
        LEFT JOIN TBL_VEHICLE_MASTER V ON H.vehicle2vehicle = V.row_id
        LEFT JOIN TBL_APP_LIST_ELM B ON B.row_id = H.req_status2app_list_elm
        LEFT JOIN TBL_USER usr WITH(NOLOCK) ON usr.row_id = H.approvedby_user
        LEFT JOIN TBL_USER usr1 WITH(NOLOCK) ON usr1.row_id = H.createdby_user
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
                FROM Tbl_Requisition_Details RD
                INNER JOIN TBL_PURCHASE_ORDER_DETAILS POD
                    ON POD.req_detailrow_id2purchase_det = RD.row_id
                INNER JOIN TBL_PURCHASE_ORDER_HEAD POH
                    ON POH.row_id = POD.row_id2purchase_order_head
            ) X
            GROUP BY X.req_det2req_head
        ) PO
        ON PO.req_det2req_head = H.row_id
        LEFT JOIN
        (
            SELECT
                RD.req_det2req_head,
                STRING_AGG(RD.item_desc, ', ') AS ItemNames
            FROM Tbl_Requisition_Details RD
            GROUP BY RD.req_det2req_head
        ) ITM
        ON ITM.req_det2req_head = H.row_id
    WHERE 
        (@nBranchRowId IS NULL OR H.req2created_branch = @nBranchRowId)
        AND (
            (@TabChoice IS NULL OR @TabChoice = 'Closed' 
                and  (H.req_status2app_list_elm IN ( @Close,@ApprovedStatusId ))
            )
            OR 
            (@TabChoice IS NULL OR @TabChoice = 'Open' 
               and  (H.req_status2app_list_elm   NOT IN (@Close,@ApprovedStatusId))
            )
        )
        AND ( ISNULL(NULLIF(@dCreatedDate, ''), '') = '' OR H.create_date >= CAST(@dCreatedDate AS DATE))
        AND (ISNULL(NULLIF(@dToDate, ''), '') = '' OR H.create_date < DATEADD(DAY, 1, CAST(@dToDate AS DATE)))
        --AND (
        --    @sUmbrellaSearchText IS NULL
        --    OR V.rto_no LIKE '%' + @sUmbrellaSearchText + '%'
        --    OR H.req_no LIKE '%' + @sUmbrellaSearchText + '%'
        --    OR EXISTS (
        --        SELECT 1
        --        FROM Tbl_Requisition_Details RD2
        --        CROSS APPLY STRING_SPLIT(@sUmbrellaSearchText, ',') s
        --        WHERE RD2.req_det2req_head = H.row_id
        --          AND RD2.item_desc LIKE '%' + LTRIM(RTRIM(s.value)) + '%'
        --    )
        --)
		AND (
    @sUmbrellaSearchText IS NULL
    OR V.rto_no LIKE '%' + @sUmbrellaSearchText + '%'
    OR H.req_no LIKE '%' + @sUmbrellaSearchText + '%'
    OR NOT EXISTS (
        SELECT 1
        FROM STRING_SPLIT(@sUmbrellaSearchText, ',') s
        WHERE NOT EXISTS (
            SELECT 1
            FROM Tbl_Requisition_Details RD2
            WHERE RD2.req_det2req_head = H.row_id
              AND RD2.item_desc LIKE '%' + LTRIM(RTRIM(s.value)) + '%'
        )
    )
)
    GROUP BY 
        H.row_id, H.req_no, H.create_date, H.vehicle2vehicle, V.rto_no, usr.login_id, usr1.login_id,
        B.name, H.requisition2jobcard, PO.PONumbers, ITM.ItemNames
    ORDER BY 
        H.row_id DESC;
END;
GO