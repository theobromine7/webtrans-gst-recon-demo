
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_GetLHS_GDM_Details_For_Mathadi' and type = 'P')
begin
   drop procedure lgt_sp_GetLHS_GDM_Details_For_Mathadi;
end

go

--      EXEC lgt_sp_GetLHS_GDM_Details_For_Mathadi   @DocDate = '2026-03-24', @nLoginBranchRowId =268436333
 

CREATE PROCEDURE lgt_sp_GetLHS_GDM_Details_For_Mathadi 
(
    @DocDate DATE,
    @nLoginBranchRowId INT
)
AS
BEGIN

DECLARE @amount INT;

SELECT TOP 1 

       @amount = det.amount
FROM TBL_MATHADICNTRHEAD head
LEFT JOIN TBL_MATHADICNTRDETAIL det 
       ON det.mathadicntrdtl2mathadihead = head.row_id
LEFT JOIN TBL_CHRG_HEAD ch 
       ON det.mathadichrghead2chrg_head = ch.row_id
WHERE ch.chrg_code = '@LOD'  
and head.mathadidelbranch2branch = @nLoginBranchRowId
AND det.amount IS NOT NULL;



SELECT  
    isnull(lr.row_id, 0) AS lr_row_id,
    isnull(lr.lr_id,'') AS lr_id,           -- Docket No    1  
    'LHS-GDM' AS DocType,      
    isnull(v.rto_no,'') AS rto_no,
	isnull(lh.veh_no2vehicle_master, 0) as veh_no2vehicle_master,
    isnull(gh.row_id, 0) AS doc_row_id,
    concat(isnull(lh.lhs_no,''), '-', isnull(gh.gdm_id,'')) AS DocNo,
    isnull(gh.create_date, '') AS DocDate,
    isnull(lr.lr_total_weight, 0) AS lr_weight,
   (isnull(lr.lr_total_weight,0) * isnull(@amount,0)) AS amount,
   isnull(@amount,0) as rate


FROM tbl_lhs_head lh
JOIN TBL_VEHICLE_MASTER v ON lh.veh_no2vehicle_master = v.row_id
JOIN TBL_LHS_DET ld ON ld.lhs_det2lhs_head = lh.row_id
JOIN tbl_gdm_head gh ON gh.row_id = ld.lhs_gdm2gdm_head
JOIN TBL_GDM_DETAILS gd ON gd.gdm_det2gdm_head = gh.row_id
JOIN tbl_lr_head lr ON gd.lr_dispatched2lr_head = lr.row_id  

WHERE 
    CAST(gh.create_date AS DATE) = @DocDate

END










