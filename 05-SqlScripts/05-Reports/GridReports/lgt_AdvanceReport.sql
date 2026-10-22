alter proc lgt_AdvanceReport   -- lgt_AdvanceReport '2026-06-01','2026-06-04';  
@FromDate DATE,  
@ToDate DATE 
As
Begin

select 
isnull(prec.bill_number,'')  as 'Voucher No',
vm.vch_date as Date,
isnull(vendor.cust_name,'') AS  'Account Head Debit',
CONCAT(
    CASE 
        WHEN ISNULL(LHSCharge.MUNSHIYANA, 0) > 0 
        THEN 'M-' + CAST(LHSCharge.MUNSHIYANA AS VARCHAR(20))
        ELSE ''
    END,
    CASE 
        WHEN ISNULL(LHSCharge.MUNSHIYANA, 0) > 0 
             AND ISNULL(LHSCharge.BILTYCHARGE, 0) > 0
        THEN ' '
        ELSE ''
    END,
    CASE 
        WHEN ISNULL(LHSCharge.BILTYCHARGE, 0) > 0 
        THEN 'T-' + CAST(LHSCharge.BILTYCHARGE AS VARCHAR(20))
        ELSE ''
    END
) AS Note,
isnull(veh.rto_no ,'')  'Vehicle No',
LH.lhs_no as 'Bill No',
LH.create_dt as 'Bill Date',
ISNULL(LHSCharge.TotalAmt, 0) as 'Bill Amount',
lhslrs.lr_ids as 'Bill Reference No',
isnull(lhslrs.FromBranch,'')  AS 'From',   
isnull(lhslrs.ToCity,'')  AS 'To',
isnull(adv.adv,0)+SUM(ISNULL(ref.AMOUNT,0)) as 'Debit Amount',
isnull(vendor.account_no,'') as 'Account No',
isnull(vendor.ifsc_code,'') as 'IFSC Code'
from TBL_VMASTER vm 
inner join TBL_PAYMENT_RECEIPTS prec with (nolock) on prec.row_id=vm._f_row_id
inner join TBL_bill_CHALLANS_DET bill_chal with (nolock) on bill_chal.bill_chal_det2bill_receipt=prec.row_id
inner join [TBL_REFERENCE ] ref with (nolock) on ref._f_row_id= prec.row_id --AND ref_type2app_elm=268435683
inner join TBL_LHS_HEAD LH with (nolock) on ref.referenceid=LH.lhs_no 
left join (select sum(amount) as adv,lhs_chrg_det2lhs_head from TBL_LHS_CHARGES 
where lhs_chrg_hd2chrg_hd=(select row_id from tbl_chrg_HEAD where chrg_code='@ADV')
group by lhs_chrg_det2lhs_head) as adv on adv.lhs_chrg_det2lhs_head=lh.row_id
left join TBL_BUS_CUST vendor with (nolock) on vendor.row_id=LH.lhs_veh_vendor2bus_cust
LEFT JOIN dbo.TBL_VEHICLE_MASTER veh WITH (NOLOCK) ON LH.veh_no2vehicle_master = veh.row_id   
left JOIN dbo.TBL_BRANCH AS LHSFrBR WITH (NOLOCK) ON LH.lhs_curr_br2branch = LHSFrBR.row_id   
LEFT JOIN dbo.TBL_BRANCH AS LHSToBrName WITH (NOLOCK)  ON LH.lhs_final_br2branch = LHSToBrName.row_id   
LEFT JOIN (  
        SELECT  
            lc.lhs_chrg_det2lhs_head,  
            SUM(CASE WHEN ch.chrg_code = '@FRT'                     THEN lc.amount ELSE 0 END) AS Freight,  
            -- @DDR and @DED combined as DOORDEL  
            SUM(CASE WHEN ch.chrg_code IN ('@DDR','@DED')           THEN lc.amount ELSE 0 END) AS DOORDEL,  
            -- @CCL and @DEC combined as DOORCOLL  
            SUM(CASE WHEN ch.chrg_code IN ('@CCL','@DEC')           THEN lc.amount ELSE 0 END) AS DOORCOLL,  
            SUM(CASE WHEN ch.chrg_code = 'E01'                      THEN lc.amount ELSE 0 END) AS E01_LoadingDetention,  
            SUM(CASE WHEN ch.chrg_code = 'E02'                      THEN lc.amount ELSE 0 END) AS E02_UnloadingDetention,  
            SUM(CASE WHEN ch.chrg_code = 'E03'                      THEN lc.amount ELSE 0 END) AS E03_LoadingCharges,  
            SUM(CASE WHEN ch.chrg_code = 'E04'                      THEN lc.amount ELSE 0 END) AS E04_UnloadingCharges,  
            SUM(CASE WHEN ch.chrg_code = 'E05'                      THEN lc.amount ELSE 0 END) AS E05_MH_RTO,  
            SUM(CASE WHEN ch.chrg_code = 'E06'                      THEN lc.amount ELSE 0 END) AS E06_GJ_RTO,  
            SUM(CASE WHEN ch.chrg_code = 'E07'                      THEN lc.amount ELSE 0 END) AS E07_RTO,  
            SUM(CASE WHEN ch.chrg_code = 'E08'                      THEN lc.amount ELSE 0 END) AS E08_Warai,  
            SUM(CASE WHEN ch.chrg_code = 'E09'                      THEN lc.amount ELSE 0 END) AS E09_TempoUnion,  
            SUM(CASE WHEN ch.chrg_code = 'E10'                      THEN lc.amount ELSE 0 END) AS E10_ExtraTenLength,  
            SUM(CASE WHEN ch.chrg_code = 'E11'                      THEN lc.amount ELSE 0 END) AS E11_EmptyLoading,  
            SUM(CASE WHEN ch.chrg_code = 'E15'                      THEN lc.amount ELSE 0 END) AS E15_ExtraFiftWidth,  
            SUM(CASE WHEN ch.chrg_code = 'E16'                      THEN lc.amount ELSE 0 END) AS E16_ExtraPickup,  
            SUM(CASE WHEN ch.chrg_code = 'E17'                      THEN lc.amount ELSE 0 END) AS E17_DriverReward,  
            SUM(CASE WHEN ch.chrg_code = 'E18'                      THEN lc.amount ELSE 0 END) AS E18_DoubleDriver,  
            SUM(CASE WHEN ch.chrg_code = 'E19'                      THEN lc.amount ELSE 0 END) AS E19_Weightment,  
            SUM(CASE WHEN ch.chrg_code = 'E20'                      THEN lc.amount ELSE 0 END) AS E20_Parking,  
            SUM(CASE WHEN ch.chrg_code = 'E21'                      THEN lc.amount ELSE 0 END) AS E21_Labour,  
            SUM(CASE WHEN ch.chrg_code = 'E22'                      THEN lc.amount ELSE 0 END) AS E22_EmptyReturn,  
            SUM(CASE WHEN ch.chrg_code = 'E24'                      THEN lc.amount ELSE 0 END) AS E24_ExtraKM,  
            SUM(CASE WHEN ch.chrg_code = 'E25'                      THEN lc.amount ELSE 0 END) AS E25_Port,  
            SUM(CASE WHEN ch.chrg_code = 'E26'                      THEN lc.amount ELSE 0 END) AS E26_DirectPort,  
            SUM(CASE WHEN ch.chrg_code = 'E27'                      THEN lc.amount ELSE 0 END) AS E27_ContDamage,  
            SUM(CASE WHEN ch.chrg_code = 'E28'                      THEN lc.amount ELSE 0 END) AS E28_Escort,  
            SUM(CASE WHEN ch.chrg_code = 'E29'                      THEN lc.amount ELSE 0 END) AS E29_RouteSurvey,  
            SUM(CASE WHEN ch.chrg_code = 'E30'                      THEN lc.amount ELSE 0 END) AS E30_ExtraDelivery,  
            SUM(CASE WHEN ch.chrg_code = 'E31'                      THEN lc.amount ELSE 0 END) AS E31_ContOffLoading,  
            SUM(CASE WHEN ch.chrg_code = '@TOL'                     THEN lc.amount ELSE 0 END) AS TollCharges,  
    SUM(CASE WHEN ch.chrg_code = '@BAL'                     THEN lc.amount ELSE 0 END) AS Balance,  
    SUM(CASE WHEN ch.chrg_code = '@ADV'  THEN lc.amount ELSE 0 END) AS Advance,  
            -- Everything else not explicitly listed goes to OtherAmt  
            SUM(CASE WHEN ch.chrg_code NOT IN (  
                '@FRT','@DDR','@DED','@CCL','@DEC','@TOL',  
                'E01','E02','E03','E04','E05','E06','E07','E08','E09','E10',  
                'E11','E15','E16','E17','E18','E19','E20','E21',  
                'E22','E24','E25','E26','E27','E28','E29','E30','E31','@BAL','@ADV'  
            ) THEN lc.amount ELSE 0 END) AS OtherAmt  
   ,  
   SUM(CASE WHEN ch.chrg_code IN (  
                '@FRT','@DDR','@DED','@CCL','@DEC','@TOL',  
                'E01','E02','E03','E04','E05','E06','E07','E08','E09','E10',  
                'E11','E15','E16','E17','E18','E19','E20','E21',  
                'E22','E24','E25','E26','E27','E28','E29','E30','E31'  
            ) THEN lc.amount ELSE 0 END) AS TotalAmt,
		SUM(CASE WHEN ch.chrg_code = '@MUN'  THEN lc.amount ELSE 0 END) AS MUNSHIYANA,  
		SUM(CASE WHEN ch.chrg_code = '@BILTY'  THEN lc.amount ELSE 0 END) AS BILTYCHARGE   
        FROM dbo.TBL_LHS_CHARGES lc WITH (NOLOCK)  
        LEFT JOIN dbo.TBL_CHRG_HEAD ch WITH (NOLOCK)  
            ON ch.row_id = lc.lhs_chrg_hd2chrg_hd  
        GROUP BY lc.lhs_chrg_det2lhs_head  
    ) LHSCharge ON LHSCharge.lhs_chrg_det2lhs_head = LH.row_id 
	left outer join 
	(SELECT 
    lhsdet.lhs_det2lhs_head AS lhsrow_id,
    STUFF((
        SELECT DISTINCT ', ' + lr1.lr_id
        FROM tbl_lr_head lr1
        INNER JOIN tbl_gdm_details gd1 WITH (NOLOCK)
            ON lr1.row_id = gd1.lr_dispatched2lr_head
        INNER JOIN TBL_LHS_DET ld1 WITH (NOLOCK)
            ON ld1.lhs_gdm2gdm_head = gd1.gdm_det2gdm_head
        WHERE ld1.lhs_det2lhs_head = lhsdet.lhs_det2lhs_head
        FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 2, '') AS lr_ids,

		(
    SELECT TOP 1 c.city_name
    FROM tbl_lr_head lr1
    INNER JOIN tbl_gdm_details gd1 WITH (NOLOCK)
        ON lr1.row_id = gd1.lr_dispatched2lr_head
    INNER JOIN TBL_LHS_DET ld1 WITH (NOLOCK)
        ON ld1.lhs_gdm2gdm_head = gd1.gdm_det2gdm_head
    LEFT JOIN tbl_city c WITH (NOLOCK)
        ON c.row_id = lr1.lr_tocity
    WHERE ld1.lhs_det2lhs_head = lhsdet.lhs_det2lhs_head
    ORDER BY lr1.row_id
) AS ToCity,

(
    SELECT TOP 1 b.branch_name
    FROM tbl_lr_head lr1
    INNER JOIN tbl_gdm_details gd1 WITH (NOLOCK)
        ON lr1.row_id = gd1.lr_dispatched2lr_head
    INNER JOIN TBL_LHS_DET ld1 WITH (NOLOCK)
        ON ld1.lhs_gdm2gdm_head = gd1.gdm_det2gdm_head
    LEFT JOIN tbl_branch b WITH (NOLOCK)
        ON b.row_id = lr1.lr_frm2branch
    WHERE ld1.lhs_det2lhs_head = lhsdet.lhs_det2lhs_head
    ORDER BY lr1.row_id
) AS FromBranch
FROM TBL_LHS_DET lhsdet WITH (NOLOCK)
GROUP BY lhsdet.lhs_det2lhs_head) as lhslrs on lhslrs.lhsrow_id=LH.row_id 
WHERE 
CAST(prec.billdate AS DATE) BETWEEN @FromDate AND @ToDate  
GROUP BY 
vm.series_id,
prec.bill_number,
vm.vch_date,
vendor.cust_name,
veh.rto_no,
LHSCharge.TotalAmt,
LHSFrBR.branch_name,   
LHSToBrName.branch_name,
vendor.account_no,
vendor.ifsc_code,
LHSCharge.MUNSHIYANA,
LHSCharge.BILTYCHARGE,
LH.lhs_no,
LH.create_dt,lhslrs.lr_ids,
adv.adv,
lhslrs.FromBranch, 
lhslrs.ToCity


End