IF EXISTS (
    SELECT 1 FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_GetDataFrom_LhsNo_forheader') AND type = 'P'
)
DROP PROCEDURE lgt_sp_GetDataFrom_LhsNo_forheader;
GO
--lgt_sp_GetDataFrom_LhsNo '2539005758'
--select * from TBL_LHS_DET where lhs_det2lhs_head=268439346
--select * from TBL_LHS_HEAD  where row_id=268633814
 --lgt_sp_GetDataFrom_LhsNo_forheader 'LBNG0000000001'
CREATE PROCEDURE lgt_sp_GetDataFrom_LhsNo_forheader
(
    @LhsNo VARCHAR(50)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @lhsrowid INT;
    SELECT @lhsrowid = row_id FROM TBL_LHS_HEAD WHERE lhs_no = @LhsNo;
    /* ================= HEADER ================= */
    SELECT
        '9833771190'     AS userMobile,
       -- '601'                  AS branchCode,  
	      isnull(br.branch_id,'MUM')     AS branchCode,     
       lh.lhs_no                AS tripNumber,
        vm.rto_no                AS vehicleNumber,
       --'MH12NG4272'               AS vehicleNumber,
       lh.driver_contact        AS driverNo,
      -- '8767025381'       AS driverNo,
        lh.driver_name           AS driverName,
		'' as carries,
        'Get consent from driver' AS remarks
    FROM TBL_LHS_HEAD lh
    LEFT JOIN TBL_VEHICLE_MASTER vm 
        ON vm.row_id = lh.veh_no2vehicle_master
		 LEFT JOIN TBL_BRANCH br 
        ON br.row_id = lh.lhs_org_br2branch
    WHERE lh.lhs_no = @LhsNo;

    
END
GO
--select eway_bill_no,* from tbl_lr_head WHERE eway_bill_no IS NOT NULL
