
ALTER proc [dbo].[lgt_HDFCReport]   -- [lgt_HDFCReport] '2026-07-08','2026-07-08';      
@FromDate DATE,      
@ToDate DATE     
As    
Begin    
SELECT
    [Transaction type],
    [Beneficiary Code],
    [Beneficiary Account Number],
    [Transaction Amount],
    [Beneficiary Name],
    [Debit Statement Narration],
    [Chq / Trn date],
    [IFSC Code],
	 CONCAT(
        [Transaction type], ',',
        [Beneficiary Code], '',
        [Beneficiary Account Number], ',',
        CONVERT(VARCHAR(50), [Transaction Amount]), ',',
        [Beneficiary Name], ',,,,,,,',
        [Debit Statement Narration], ',,,,,,,',
        [Chq / Trn date], ',,,,,',
        [IFSC Code],',,,'
    ) AS [Copy From Here]
FROM
(       
select     
case when vendor.ifsc_code like 'HDFC%' then 'I' else 'N' end as 'Transaction type',
'' as 'Beneficiary Code',
cast(vendor.account_no as varchar) as 'Beneficiary Account Number',
SUM(ISNULL(ref.AMOUNT,0)) as 'Transaction Amount',
isnull(vendor.cust_name,'') as 'Beneficiary Name',
LH.lhs_no as 'Debit Statement Narration',
CONVERT(VARCHAR(10), LH.create_dt, 103) as 'Chq / Trn date',
case when vendor.ifsc_code like 'HDFC%' then '' else isnull(vendor.ifsc_code,'') end as  'IFSC Code',
LH.create_dt AS SortDate
   
from TBL_VMASTER vm     
inner join TBL_PAYMENT_RECEIPTS prec with (nolock) on prec.row_id=vm._f_row_id    
inner join TBL_bill_CHALLANS_DET bill_chal with (nolock) on bill_chal.bill_chal_det2bill_receipt=prec.row_id    
inner join [TBL_REFERENCE ] ref with (nolock) on ref._f_row_id= prec.row_id --AND ref_type2app_elm=268435683    
inner join TBL_LHS_HEAD LH with (nolock) on ref.referenceid=LH.lhs_no      
left join TBL_BUS_CUST vendor with (nolock) on vendor.row_id=LH.lhs_veh_vendor2bus_cust    
LEFT JOIN dbo.TBL_VEHICLE_MASTER veh WITH (NOLOCK) ON LH.veh_no2vehicle_master = veh.row_id       
left JOIN dbo.TBL_BRANCH AS LHSFrBR WITH (NOLOCK) ON LH.lhs_curr_br2branch = LHSFrBR.row_id       
LEFT JOIN dbo.TBL_BRANCH AS LHSToBrName WITH (NOLOCK)  ON LH.lhs_final_br2branch = LHSToBrName.row_id       
LEFT JOIN (      
        SELECT      
            lc.lhs_chrg_det2lhs_head,      
              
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
    
  (     SELECT TOP 1 c.city_name     FROM tbl_lr_head lr1     INNER JOIN tbl_gdm_details gd1 WITH (NOLOCK)         ON lr1.row_id = gd1.lr_dispatched2lr_head     INNER JOIN TBL_LHS_DET ld1 WITH (NOLOCK)         ON ld1.lhs_gdm2gdm_head = gd1.gdm_det2gdm_head     LEFT JOIN tbl_city c WITH (NOLOCK)         ON c.row_id = lr1.lr_tocity     WHERE ld1.lhs_det2lhs_head = lhsdet.lhs_det2lhs_head     ORDER BY lr1.row_id ) AS ToCity,  (     SELECT TOP 1 b.branch_name     FROM tbl_lr_head lr1     INNER JOIN tbl_gdm_details gd1 WITH (NOLOCK)         ON lr1.row_id = gd1.lr_dispatched2lr_head     INNER JOIN TBL_LHS_DET ld1 WITH (NOLOCK)         ON ld1.lhs_gdm2gdm_head = gd1.gdm_det2gdm_head     LEFT JOIN tbl_branch b WITH (NOLOCK)         ON b.row_id = lr1.lr_frm2branch 
  
    WHERE ld1.lhs_det2lhs_head = lhsdet.lhs_det2lhs_head     ORDER BY lr1.row_id ) AS FromBranch    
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
lhslrs.FromBranch,     
lhslrs.ToCity ,
prec.chq_no   
 
union all  
  
select     
case when vendor.ifsc_code like 'HDFC%' then 'I' else 'N' end as 'Transaction type',
'' as 'Beneficiary Code',
cast(vendor.account_no as varchar) as 'Beneficiary Account Number',
SUM(ISNULL(ref.AMOUNT,0)) as 'Transaction Amount',
isnull(vendor.cust_name,'') as 'Beneficiary Name',
LH.lhs_no as 'Debit Statement Narration',
CONVERT(VARCHAR(10), LH.create_dt, 103) as 'Chq / Trn date',
case when vendor.ifsc_code like 'HDFC%' then '' else isnull(vendor.ifsc_code,'') end as 'IFSC Code',
LH.create_dt AS SortDate
from TBL_LHS_HEAD LH inner join TBL_VMASTER vm with (nolock) on   
 vm._f_row_id=LH.row_id and vm.doc_num=lh.lhs_no and vmaster2vouchertype=268435457 and _f_obj_id=46  
left join TBL_VOUCHER_DETAIL vdet with (nolock) on vdet.voucherdetail2vmaster=vm.row_id  and vdet.vch_amt_type2app_elm=268435687 
left join tbl_reference ref with (nolock) on ref.ref_vch_no2voucherdetail=vdet.row_id    
left join TBL_BUS_CUST vendor with (nolock) on vendor.row_id=LH.lhs_veh_vendor2bus_cust    
LEFT JOIN dbo.TBL_VEHICLE_MASTER veh WITH (NOLOCK) ON LH.veh_no2vehicle_master = veh.row_id       
left JOIN dbo.TBL_BRANCH AS LHSFrBR WITH (NOLOCK) ON LH.lhs_curr_br2branch = LHSFrBR.row_id       
LEFT JOIN dbo.TBL_BRANCH AS LHSToBrName WITH (NOLOCK)  ON LH.lhs_final_br2branch = LHSToBrName.row_id       
LEFT JOIN (      
        SELECT      
            lc.lhs_chrg_det2lhs_head,  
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
    
  (     SELECT TOP 1 c.city_name     FROM tbl_lr_head lr1     
		INNER JOIN tbl_gdm_details gd1 WITH (NOLOCK) 
          ON lr1.row_id = gd1.lr_dispatched2lr_head
		       INNER JOIN TBL_LHS_DET ld1 WITH (NOLOCK)         
			   ON ld1.lhs_gdm2gdm_head = gd1.gdm_det2gdm_head     
			   LEFT JOIN tbl_city c WITH (NOLOCK)         
			   ON c.row_id = lr1.lr_tocity     
			   WHERE ld1.lhs_det2lhs_head = lhsdet.lhs_det2lhs_head     
			   ORDER BY lr1.row_id ) AS ToCity,  
			   (SELECT TOP 1 b.name as branch_name     
			   FROM tbl_lr_head lr1    
			    INNER JOIN tbl_gdm_details gd1 WITH (NOLOCK) 
				        ON lr1.row_id = gd1.lr_dispatched2lr_head  
						   INNER JOIN TBL_LHS_DET ld1 WITH (NOLOCK)    
						        ON ld1.lhs_gdm2gdm_head = gd1.gdm_det2gdm_head  
								   LEFT JOIN tbl_AREA b WITH (NOLOCK) 
								           ON b.row_id = lr1.lr_colled_at2area 
  WHERE ld1.lhs_det2lhs_head = lhsdet.lhs_det2lhs_head     
  ORDER BY lr1.row_id ) AS FromBranch    
FROM TBL_LHS_DET lhsdet WITH (NOLOCK)    
GROUP BY lhsdet.lhs_det2lhs_head) as lhslrs on lhslrs.lhsrow_id=LH.row_id     
WHERE     
CAST(LH.create_dt AS DATE) BETWEEN @FromDate AND @ToDate      
GROUP BY     
vm.series_id,      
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
ref.amount,    
lhslrs.FromBranch,     
lhslrs.ToCity    
  ) AS T
ORDER BY T.SortDate;
End  
GO

