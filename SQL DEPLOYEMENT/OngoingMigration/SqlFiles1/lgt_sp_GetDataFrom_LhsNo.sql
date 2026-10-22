IF EXISTS (
    SELECT 1 FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_GetDataFrom_LhsNo') AND type = 'P'
)
DROP PROCEDURE lgt_sp_GetDataFrom_LhsNo;
GO
--lgt_sp_GetDataFrom_LhsNo '2639005755'
--select * from TBL_LHS_DET where lhs_det2lhs_head=268678577
--select lhs_curr_br2branch,* from TBL_LHS_HEAD order by row_id desc where lhs_no='2539005748'
--select * from TBL_LHS_HEAD  where row_id=268678499
-- * from TBL_LHS_DET order by row_id  desc

CREATE PROCEDURE lgt_sp_GetDataFrom_LhsNo
(
    @LhsNo VARCHAR(50)
)
AS
BEGIN
    SET NOCOUNT ON;
	--select * from TBL_BRANCH
    DECLARE @lhsrowid INT;
    SELECT @lhsrowid = row_id FROM TBL_LHS_HEAD WHERE lhs_no = @LhsNo;
    /* ================= HEADER ================= */
    SELECT
      '9833771190'      AS userMobile,
      --  '601'                  AS branchCode,   
        isnull(br.branch_id,'')     AS branchCode,     
        lh.lhs_no                AS tripNumber,
       vm.rto_no                AS vehicleNumber,
      -- 'MH42AP6258'               AS vehicleNumber,
       lh.driver_contact        AS driverNo,
      -- '7378756457'       AS driverNo,
        lh.driver_name           AS driverName,
		'' as carries,
        'Get consent from driver' AS remarks
    FROM TBL_LHS_HEAD lh
    LEFT JOIN TBL_VEHICLE_MASTER vm 
        ON vm.row_id = lh.veh_no2vehicle_master

		  LEFT JOIN TBL_BRANCH br 
        ON br.row_id = lh.lhs_org_br2branch
    WHERE lh.lhs_no = @LhsNo;

    /* ================= CONSIGNMENT NOTES ================= */
    SELECT
        lr.lr_id                 AS noteNo,
        lr.creation_dt           AS noteDate,
       -- srcAddr.pincode          AS srcPincode,
	  '560001' AS srcPincode,
       -- destAddr.pincode         AS destPincode,
	   	  '560001' AS destPincode,

        consignor.cust_name      AS consignorName,
        consignee.cust_name      AS consigneeName,
        lr.eway_bill_no        AS ewayBillNumber,
		  -- ITEM DETAILS (STATIC / MAPPED)
        'Documents'                AS itemName,
        lr.lr_total_qty                           AS itemQty,
        1.0                         AS itemValue,
        'kgs'                       AS itemUnit,
        NULL                        AS skuCode,
        NULL                        AS serialCode
    FROM TBL_LHS_DET ld
	left join TBL_GDM_HEAD gh on gh.row_id=ld.lhs_gdm2gdm_head
	left join TBL_GDM_DETAILS gd on gd.gdm_det2gdm_head=gh.row_id
    LEFT JOIN tbl_lr_head lr 
        ON lr.row_id = gd.lr_dispatched2lr_head
    LEFT JOIN tbl_bus_cust consignor 
        ON consignor.row_id = lr.lr_cor2bc_cust
    LEFT JOIN tbl_bus_cust consignee 
        ON consignee.row_id = lr.lr_con2bc_cust
    LEFT JOIN TBL_ADDRESS srcAddr 
        ON srcAddr.row_id = lr.lr_coll_addr2adderss
    LEFT JOIN TBL_ADDRESS destAddr 
        ON destAddr.row_id = lr.lr_del_area2area
    WHERE ld.lhs_det2lhs_head = @lhsrowid;
END
GO
--select eway_bill_no,* from tbl_lr_head WHERE eway_bill_no IS NOT NULL
