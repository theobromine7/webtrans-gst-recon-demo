IF EXISTS
(
SELECT 1
FROM sys.objects
WHERE LOWER(name) = LOWER('lgt_sp_DRS_Tracking')
AND type = 'P'
)
BEGIN
DROP PROCEDURE lgt_sp_DRS_Tracking;
END
GO

--     lgt_sp_DRS_Tracking '78000015412'

CREATE PROCEDURE dbo.lgt_sp_DRS_Tracking
(
@sDrsNo NVARCHAR(100)
)
AS
BEGIN


SET NOCOUNT ON;

DECLARE @nDrsHeadId BIGINT;

SELECT
    @nDrsHeadId = row_id
FROM TBL_TEMPOSHEET_HEAD WITH(NOLOCK)
WHERE temposheet_no = @sDrsNo;

---------------------------------------------------
-- DRS HEAD
---------------------------------------------------

SELECT
    TH.row_id AS drs_row_id,
    TH.ts_from2branch AS document_branch_row_id,
    ISNULL(BR.branch_name,'') AS document_branch_name,
    TH.ts_from2branch AS drs_branch_row_id,
    ISNULL(BR.branch_name,'') AS drs_branch_name,
    ISNULL(TH.temposheet_no,'') AS temposheet_no,
    ISNULL(CONVERT(VARCHAR(10),TH.tdate,103),'') AS DRSDate,
    ISNULL(CONVERT(VARCHAR(10),TH.createdatetime,103),'') AS EntryDate,
    ISNULL(TH.drivername,'') AS DriverName,
    ISNULL(TH.contactno,'') AS DriverMobile,
    ISNULL(TH.remarks,'') AS Remarks,
    ISNULL(VM.rto_no,'') AS VehicleNo,
    ISNULL(BR.branch_name,'') AS FromBranch,
    ISNULL(TH.ConsolidateEwayBills,'') AS ConsolidateEwayBills

FROM TBL_TEMPOSHEET_HEAD TH WITH(NOLOCK)
LEFT JOIN TBL_VEHICLE_MASTER VM
    ON VM.row_id = TH.ts_vehicle2vehicle
LEFT JOIN TBL_BRANCH BR
    ON BR.row_id = TH.ts_from2branch
WHERE TH.row_id = @nDrsHeadId;

---------------------------------------------------
-- DRS DETAILS
---------------------------------------------------

SELECT

    LR.row_id AS LRRowId,
    LR.lr_frm2branch AS lr_branch_row_id,
    ISNULL(FB.branch_name,'') AS lr_branch_name,
    ISNULL(LR.lr_id,'') AS LRNo,
    CONVERT(VARCHAR(10),LR.creation_dt,103) AS LRDate,
    ISNULL(
    (
        SELECT cust_name
        FROM TBL_BUS_CUST
        WHERE row_id = LR.lr_cor2bc_cust
    ),'') AS Consignor,

    ISNULL(
    (
        SELECT cust_name
        FROM TBL_BUS_CUST
        WHERE row_id = LR.lr_con2bc_cust
    ),'') AS Consignee,

    FB.branch_name AS FromBranch,
    TB.branch_name AS ToBranch,

    ISNULL(LR.lr_total_qty,0) AS Quantity,

    ISNULL(
    (
        SELECT SUM(item_act_wt)
        FROM TBL_LR_DETAILS
        WHERE lr_details2lr_head = LR.row_id
    ),0) AS ActualWeight,

    ISNULL(
    (
        SELECT SUM(item_charged_wt)
        FROM TBL_LR_DETAILS
        WHERE lr_details2lr_head = LR.row_id
    ),0) AS ChargedWeight,

    ISNULL(TD.walkin_partyname,'') AS Receiver,

    ISNULL(
    (
        SELECT name
        FROM TBL_APP_LIST_ELM
        WHERE row_id = TD.LR_OPS_STATUS2APP_ELM
    ),'') AS DocumentStatus

FROM TBL_TEMPOSHEET_DET TD WITH(NOLOCK)

INNER JOIN TBL_LR_HEAD LR WITH(NOLOCK)
    ON LR.row_id = TD.ts_det2lr_head

LEFT JOIN TBL_BRANCH FB
    ON FB.row_id = LR.lr_frm2branch

LEFT JOIN TBL_BRANCH TB
    ON TB.row_id = LR.lr_to2branch

WHERE TD.ts_det2ts_head = @nDrsHeadId;


END
GO
