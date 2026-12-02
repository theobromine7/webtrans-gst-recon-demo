IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_tracking_firstmile')
    AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_tracking_firstmile;
END
GO

--      lgt_sp_tracking_firstmile 'FM392600003'


CREATE PROCEDURE lgt_sp_tracking_firstmile
(
    @sFirstMileNo VARCHAR(50)
)
AS
BEGIN

    SET NOCOUNT ON;

    --------------------------------------------------
    -- FIRST MILE HEAD
    --------------------------------------------------

    SELECT
        ISNULL(FH.row_id, 0) AS firstmile_row_id,
        FH.fm_from2branch AS document_branch_row_id,
        ISNULL(BR.branch_name, '') AS document_branch_name,
        FH.fm_from2branch AS firstmile_branch_row_id,
        ISNULL(BR.branch_name, '') AS firstmile_branch_name,
        ISNULL(FH.firstmile_no, '') AS firstmile_no,
        ISNULL(CONVERT(VARCHAR(10), FH.fmdate, 105), '') AS fmdate,
        ISNULL(CONVERT(VARCHAR(8), FH.fmtime, 108), '') AS fmtime,
        ISNULL(FH.drivername, '') AS drivername,
        ISNULL(FH.contactno, '') AS contactno,
        ISNULL(FH.remarks, '') AS remarks,
        ISNULL(VM.rto_no, '') AS Vehicle,
        ISNULL(BC.cust_name, '') AS Vendor,
        ISNULL(BR.branch_name, '') AS FromBranch,
        ISNULL(ALEM.name, '') AS Status,
        ISNULL(CONVERT(VARCHAR(19), FH.createdatetime, 120), '') AS createdatetime

    FROM TBL_FIRSTMILE_HEAD FH WITH(NOLOCK)

    LEFT JOIN TBL_VEHICLE_MASTER VM
        ON VM.row_id = FH.fm_vehicle2vehicle

    LEFT JOIN TBL_BUS_CUST BC
        ON BC.row_id = FH.vendor2bus_Cust

    LEFT JOIN TBL_BRANCH BR
        ON BR.row_id = FH.fm_from2branch

    LEFT JOIN TBL_APP_LIST_ELM ALEM
        ON ALEM.row_id = FH.fm_status2app_elm

    WHERE FH.firstmile_no = @sFirstMileNo;


    --------------------------------------------------
    -- FIRST MILE LR DETAILS
    --------------------------------------------------

    SELECT
        ISNULL(D.fm_det2lr_head, 0) AS lr_row_id,
        LH.lr_frm2branch AS lr_branch_row_id,
        ISNULL(FB.branch_name, '') AS lr_branch_name,
        ISNULL(LH.lr_id, '') AS LRNo,
        ISNULL(CONVERT(VARCHAR(10), LH.creation_dt, 105), '') AS LRDate,
        ISNULL(FB.branch_name, '') AS FromBranch,
        ISNULL(TB.branch_name, '') AS ToBranch,
        ISNULL(LH.lr_total_qty, 0) AS Quantity,
        ISNULL(( SELECT SUM(ISNULL(item_act_wt,0)) FROM tbl_lr_details WITH(NOLOCK) WHERE lr_details2lr_head = LH.row_id ), 0 ) AS ActualWeight,
        ISNULL(( SELECT SUM(ISNULL(item_charged_wt,0)) FROM tbl_lr_details WITH(NOLOCK) WHERE lr_details2lr_head = LH.row_id), 0 ) AS ChargedWeight,
        ISNULL(COR.cust_name, '') AS Consignor,
        ISNULL(CONS.cust_name, '') AS Consignee,
        ISNULL(ALE.name, '') AS DocumentStatus

    FROM TBL_FIRSTMILE_DET D WITH(NOLOCK)

    INNER JOIN TBL_FIRSTMILE_HEAD FH
        ON FH.row_id = D.fm_det2fm_head

    INNER JOIN TBL_LR_HEAD LH
        ON LH.row_id = D.fm_det2lr_head

    LEFT JOIN TBL_BRANCH FB
        ON FB.row_id = LH.lr_frm2branch

    LEFT JOIN TBL_BRANCH TB
        ON TB.row_id = LH.lr_to2branch

    LEFT JOIN TBL_BUS_CUST COR
        ON COR.row_id = LH.lr_cor2bc_cust

    LEFT JOIN TBL_BUS_CUST CONS
        ON CONS.row_id = LH.lr_con2bc_cust

    LEFT JOIN TBL_APP_LIST_ELM ALE
        ON ALE.row_id = D.LR_OPS_STATUS2APP_ELM

    WHERE FH.firstmile_no = @sFirstMileNo

    ORDER BY LH.lr_id;

END
GO
