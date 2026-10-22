

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphLar') and type = 'P')
begin
 drop procedure lgt_sp_getEntityGraphLar;
end
go
              --      lgt_sp_getEntityGraphLar -1, 268728470      LHS
			   --     lgt_sp_getEntityGraphLar 268806459, -1      LAR
			   --select * from tbl_lar_head where row_id=268806461
			   --select * from TBL_GDM_DETAILS where gdm_det2gdm_head=271798287

			  /*
			    update TBL_LAR_DETAILS set donumber='ABC1' where row_id in(276106559,276106560)
			  update TBL_LAR_DETAILS set donumber='ABC2' where row_id in(276106561)

			  select * from TBL_LAR_DETAILS 

			  
			  */
			
			
	
	--select * from tbl_lr_head where lr_id='1318274'
	--select  partno,* from TBL_LR_DETAILS where lr_details2lr_head=810285361 --1805AS200441N

	--select * from tbl_lr_head where lr_id='1318275'
	--select  partno,* from TBL_LR_DETAILS where lr_details2lr_head=810285360 --1805AS200441N



	-- lgt_sp_getEntityGraphLar 268806521 ,-1

CREATE PROCEDURE [dbo].[lgt_sp_getEntityGraphLar]
(
    @nLarEntityRowId INT,
    @nLhsEntityRowId INT
)

AS
BEGIN
    -- Fetch the LAR Entity Row ID
    SELECT @nLarEntityRowId = row_id 
    FROM tbl_lar_head 
    WHERE lar_lhs2lhs_head = @nLhsEntityRowId;

    SET @nLarEntityRowId = ISNULL(@nLarEntityRowId, 0);

    IF @nLarEntityRowId > 0 
    BEGIN
        -- Fetch LAR Head details
        SELECT
            lh.row_id,
            lh.create_dt,
			lh.isfinal,
			  CASE 
        WHEN lh.isfinal = 1 THEN CAST(1 AS BIT)
        ELSE CAST(0 AS BIT)
    END AS IsDisable,
            lh.lar_created2user AS CreatedUser_Code,
            u.login_id AS CreatedUser_Text,
            lh.lar_created2bus_acc AS CreatedAcc_Code,
            bac.name AS CreatedAcc_Text,
            lh.lar_created2bus_dept AS CreatedDept_Code,
            bdept.name AS CreatedDept_Text,
            lh.lar_lhs2lhs_head AS LarLhsHead_Code,
            lhs.lhs_no AS LarLhsHead_Text,
            lh.lar_created2branch AS CreatedBranch_Code,
            cbr.branch_name AS CreatedBranch_Text,
            lh.lar_state2app_elm AS LarState_Code,
            alstat.name AS LarState_Text,
            lh.lar_status2app_elm AS LarStatus_Code,
            isnull(alstas.name,'')  AS LarStatus_Text,
            lh.lar_unloaded2branch AS UnloadedBranch_Code,
            Unbr.branch_name AS UnloadedBranch_Text,
           lhs.LHS_AIRWAYBILLNO as AirWayBillNo,
		   lh.lar_lhs2lhs_head as LhsNo_Code,
		   (select lhs_no from TBL_LHS_HEAD where row_id= lh.lar_lhs2lhs_head) as LhsNo_Text,

            lh.lar_numer
	
        FROM tbl_lar_head lh WITH (NOLOCK)
        LEFT JOIN tbl_user u WITH (NOLOCK) ON u.row_id = lh.lar_created2user
        LEFT JOIN TBL_BUS_ACC bac WITH (NOLOCK) ON bac.row_id = lh.lar_created2bus_acc
        LEFT JOIN TBL_BUS_DEPT bdept WITH (NOLOCK) ON bdept.row_id = lh.lar_created2bus_dept
        LEFT JOIN TBL_lhs_head lhs WITH (NOLOCK) ON lhs.row_id = lh.lar_lhs2lhs_head
        LEFT JOIN TBL_BRANCH cbr WITH (NOLOCK) ON cbr.row_id = lh.lar_created2branch
        LEFT JOIN TBL_APP_LIST_ELM alstat WITH (NOLOCK) ON alstat.row_id = lh.lar_state2app_elm
        LEFT JOIN TBL_APP_LIST_ELM alstas WITH (NOLOCK) ON alstas.row_id = lh.lar_status2app_elm
        LEFT JOIN TBL_BRANCH Unbr WITH (NOLOCK) ON Unbr.row_id = lh.lar_unloaded2branch
      
       
        WHERE lh.row_id = @nLarEntityRowId;
   

        SELECT 
            lard.row_id,
            lard.lar_details2lar_head,
            lard.qty_disp,
            lard.wt_disp,
            lard.good_qty_rec,
            lard.good_wt_rec,
            lard.bad_qty_rec,
			lard.sequenceno,
            lard.bad_wt_rec,
			lard.ShortQty,
			lr.partno as PartNo,
            lard.remarks,
			lard.donumber,
		lrh.lr_billingparty2bc_cust as BillingParty_Code
	     ,bc.cust_name as BillingParty_Text,
		 lrh.lr_id as LRNO,
	 
			--(lard.qty_disp-lard.good_qty_rec) as BalanceQty,
			lard.balance_qty ,
         -- ABS(lard.balance_qty - lard.good_qty_rec) AS balance_qty,
			 (lard.balance_qty-lard.good_qty_rec) as BalanceQtyoriginal,

            lrh.lr_id AS LrNumber_Text,
			lard.datetime,
			lard.receivername,
			gdmd.row_id as lar_details2gdm_details,
			gdmh.row_id as lar_details2gdm_head
          
			
     FROM TBL_LAR_DETAILS lard WITH (NOLOCK)
        LEFT JOIN TBL_BRANCH br WITH (NOLOCK) ON br.row_id = lard.lar_gowdownbranch2branch
       LEFT JOIN tbl_gdm_details gdmd ON gdmd.row_id = lard.lar_details2gdm_details
       LEFT JOIN tbl_gdm_details gdmh ON gdmd.gdm_det2gdm_head = gdmh.row_id
    LEFT JOIN TBL_LR_DETAILS lr ON gdmd.gdm_ref2lr_details = lr.row_id
      --  JOIN TBL_LR_HEAD lrh WITH (NOLOCK) ON lrh.row_id = lard.lar_details2lar_head
	  LEFT JOIN TBL_LR_HEAD lrh WITH (NOLOCK) ON lrh.row_id = lr.lr_details2lr_head
	  left join TBL_BUS_CUST bc on bc.row_id =lrh.lr_billingparty2bc_cust
        -- LEFT JOIN TBL_BUS_CUST bcust_cor WITH (NOLOCK) ON bcust_cor.row_id = lrh.lr_cor2bc_cust
        --LEFT JOIN TBL_BUS_CUST bcust_con WITH (NOLOCK) ON bcust_con.row_id = lrh.lr_con2bc_cust
       -- LEFT JOIN tbl_lar_head larh WITH (NOLOCK) ON larh.row_id = lard.lar_details2lar_head
     --LEFT   JOIN tbl_lhs_head lhsh WITH (NOLOCK) ON lhsh.row_id = larh.lar_lhs2lhs_head
      
        WHERE lard.lar_details2lar_head = @nLarEntityRowId 	
		

    END

	else if @nLhsEntityRowId > 0
	begin
	SELECT
	-1 AS RowId,
	0 as IsDisable,
	'' AS CreateDate,
	 GETDATE() AS ArrivalDate,

	0 AS CreatedUser_Code,  
    ''  AS CreatedUser_Text, 
	lhsh.lhs_created2bus_acc AS CreatedAcc_Code,
	(SELECT bac.name FROM TBL_BUS_ACC bac WITH (NOLOCK) WHERE bac.row_id = lhsh.lhs_created2bus_acc) AS CreatedAcc_Text,
	lhsh.lhs_created2bus_dept AS CreatedDept_Code,
	(SELECT bdept.name FROM TBL_BUS_DEPT bdept WITH (NOLOCK) WHERE bdept.row_id = lhsh.lhs_created2bus_dept) AS CreatedDept_Text,
	lhsh.row_id AS LhsNo_Code,   
	(SELECT lhs.lhs_no FROM TBL_lhs_head lhs WITH (NOLOCK) WHERE lhs.row_id = lhsh.row_id) AS LhsNo_Text,
	0 AS CreatedBranch_Code,
	'' AS CreatedBranch_Text,
	lhsh.lhs_state2app_elm as LarState_Code,  
	(SELECT alstat.name FROM TBL_APP_LIST_ELM alstat WITH (NOLOCK) WHERE alstat.row_id = lhsh.lhs_state2app_elm) AS LarState_Text,
	'268435504'  AS LarStatus_Code,
	'Unloading Started' AS LarStatus_Text,
	0 AS UnloadedBranch_Code,
	'' AS UnloadedBranch_Text, 	
	lhsh.lhs_city2city as LarCity_Code,
	(SELECT cit.city_name FROM TBL_city cit WITH (NOLOCK) WHERE cit.row_id = lhsh.lhs_city2city) AS LarCity_Text,
	'' AS VehicleArrivalDate,
	'' AS GateInDate,
	'' AS MainArrivalDate, 
	0 AS ModifyBy,
	'' AS ModifyDate,
	-1 AS LarNumber ,
		lhsh.row_id as LhsNo_Text,
	lhsh.lhs_no as LhsNo_Text,
	lhsh.LHS_AIRWAYBILLNO as AirWayBillNo
	          
    FROM
        tbl_lhs_head lhsh WITH (NOLOCK)
	WHERE
        lhsh.row_id = @nLhsEntityRowId;


	 
  SELECT 
 -- lr.*
        -1 AS RowId,
        lr.item_qty AS qty_disp,
		0 as sequenceno,
	
		'' as DoNumber,
		'' as DoDateTime,
		'' as ReceiverName,
		0 as BadQty,
		gdmh.row_id  as lar_details2gdm_head,
		gdmd.row_id as lar_details2gdm_details,
	 --  0 as LarStatus_Code,
		--'' as LarStatus_Text,
		-1 as ParentRowId,
		--0 as LardetailsDelType2App_Code,
		--'' as LardetailsDelType2App_Text,
		'' as UploadPath,
		0 as ShortQuantity,
		0 as IsImageUPLOAD,
	0 as GoodQtyrec,
	0 as IsPodUPLOAD
	--, lr.item_qty as BalanceQty
	, lr.item_qty as balance_qty
	,lrh.lr_billingparty2bc_cust as BillingParty_Code
	,bc.cust_name as BillingParty_Text
	,lrh.lr_id as LRNO
	,lr.partno as PartNo
	,lhs.LHS_DEPARTUREDATE as LHSDEPARTUREDATE
FROM tbl_lhs_head lhs
INNER JOIN tbl_lhs_det lhsd ON lhs.row_id = lhsd.lhs_det2lhs_head
INNER JOIN tbl_gdm_head gdmh ON lhsd.lhs_gdm2gdm_head = gdmh.row_id
INNER JOIN tbl_gdm_details gdmd ON gdmh.row_id = gdmd.gdm_det2gdm_head
INNER JOIN TBL_LR_DETAILS lr ON gdmd.gdm_ref2lr_details = lr.row_id
inner join tbl_lr_head lrh on lrh.row_id=lr.lr_details2lr_head 
left join TBL_BUS_CUST bc on bc.row_id =lrh.lr_billingparty2bc_cust


WHERE lhs.row_id = @nLhsEntityRowId;
	end

    PRINT('Data fetched')
END




