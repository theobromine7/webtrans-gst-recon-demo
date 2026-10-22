if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_cash_statement_detail_grid' and type = 'P')
begin
   drop procedure lgt_sp_cash_statement_detail_grid
end

go   
-- lgt_sp_cash_statement_detail_grid '2025-06-01','2026-10-07','',268438581,''
Create PROCEDURE lgt_sp_cash_statement_detail_grid    
(    
    @sFromDate     DATE,    
    @sToDate       DATE,    
    @sFromBranches VARCHAR(MAX)='', 
	@loginuser int ,
    @sUseAllData   VARCHAR(1) = '0'    
)    
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    
DECLARE @cashrowid INT =dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');    
    
DECLARE @rcptroid INT =dbo.rwf_fn_getAppListElmRowId('BILL_TYPE','RECEIPT');    
    
    
DECLARE @creditrowid INT =dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');    
    
    
CREATE TABLE #Branches    
(    
    branch_row_id INT PRIMARY KEY    
);    
    
IF (@sFromBranches <> '')    
BEGIN    
    INSERT INTO #Branches (branch_row_id)    
    SELECT CAST(value AS INT)    
    FROM STRING_SPLIT(@sFromBranches, ',');    
END    
    
CREATE TABLE #chlnrowid    
(    
    chlnrowid INT PRIMARY KEY    
);    
    
CREATE TABLE #chlnrowid_sales    
(    
    chlnrowid  INT,    
    chlndate   DATE,    
    chlnbranch INT    
);    
    
CREATE TABLE #FinalOutput    
(    
    cs_row_id       INT,
    gc_row_id       INT,
    cs_no           VARCHAR(50),    
    cs_date         DATE,    
    cs_branch       VARCHAR(200),    
    
    bill_branch     VARCHAR(200),  
	bill_branch_row_id INT,
    bill_date       DATE,    
    bill_no         VARCHAR(50),    
    
    gc_no           VARCHAR(50),    
    gc_date         DATE,    
    
    pay_type        VARCHAR(100),    
    party_name      VARCHAR(200),    
    
    invoice_amount  DECIMAL(18,2) DEFAULT 0,    
    deduction       DECIMAL(18,2) DEFAULT 0,    
    tds             DECIMAL(18,2) DEFAULT 0,    
    excess_amount   DECIMAL(18,2) DEFAULT 0,    
    received_amount DECIMAL(18,2) DEFAULT 0,  
	settlement_no VARCHAR(100), 
	settlement_by INT,
 orderby VARCHAR(200)    
);    
 declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';    
 if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT')     
 set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT');    
    
INSERT INTO #chlnrowid (chlnrowid)    
SELECT DISTINCT chalh.row_id    
FROM TBL_BILL_RECEIPTS BILLRCPTHD WITH (NOLOCK)    
INNER JOIN TBL_BILL_CHALLANS_DET BILLCPTDT WITH (NOLOCK)    
    ON BILLRCPTHD.row_id = BILLCPTDT.bill_chal_det2bill_receipt    
INNER JOIN tbl_challen_head chalh WITH (NOLOCK)    
    ON BILLCPTDT.bill_chal2challan = chalh.row_id    
    
WHERE chalh.chal_type2app_elm IN    
      (    
          SELECT row_id    
          FROM dbo.TBL_APP_LIST_ELM WITH (NOLOCK)    
          WHERE elm_ref IN ('CREDITINVOICE','CASHINVOICE')    
      )   
   and   
   (exists (select 1 from  #Branches brnch    
    where  brnch.branch_row_id = BILLRCPTHD.bill_recfor2branch) or @sFromBranches='' )  
  AND BILLRCPTHD.receipt_type2app_elm = @cashrowid    
  AND BILLRCPTHD.bill_type2app_elm = @rcptroid    
  AND BILLRCPTHD.billdate >= @sFromDate    
  AND BILLRCPTHD.billdate < DATEADD(DAY,1,@sToDate)    
 ;    
    
    
    
INSERT INTO #chlnrowid_sales (chlnrowid, chlndate, chlnbranch)    
SELECT    
    chalh.row_id,    
    CAST(sh.create_dt AS DATE),    
    sh.set_createdby2branch    
FROM TBL_Settlement_Head sh WITH (NOLOCK)    
INNER JOIN TBL_settlement_detail sdt WITH (NOLOCK)    
    ON sh.row_id = sdt.set_for2st_head    
INNER JOIN tbl_challen_head_sales chalh WITH (NOLOCK)    
    ON sdt.challen2challen_head = chalh.row_id    
   
WHERE chalh.chal_type2app_elm IN    
      (SELECT row_id FROM TBL_APP_LIST_ELM WHERE elm_ref IN ('CREDITINVOICE','CASHINVOICE'))    
  AND chalh.isFinal = 1    
  AND chalh._f_obj_id = 269    
  AND sdt.payment_status2app_elm = @cashrowid    
  AND sh.create_dt >= @sFromDate    
  AND sh.create_dt < DATEADD(DAY,1,@sToDate)    
  and  (exists (select 1 from  #Branches brnch    
    where  brnch.branch_row_id = sh.set_createdby2branch) or @sFromBranches='' )  
    
    
INSERT INTO #chlnrowid_sales (chlnrowid, chlndate, chlnbranch)    
SELECT    
    chalh.row_id,    
    CAST(chalh.create_dt AS DATE),    
    chalh.chal_createdby2branch    
FROM tbl_challen_head_sales chalh WITH (NOLOCK)    
   
WHERE chalh.chal_type2app_elm IN    
      (SELECT row_id FROM TBL_APP_LIST_ELM WHERE elm_ref IN ('CREDITINVOICE','CASHINVOICE'))    
  AND chalh.receiptmode2AppElm = @cashrowid    
  AND chalh._f_obj_id NOT IN (20,269)    
  AND chalh.isFinal = 1    
  AND chalh.create_dt >= @sFromDate    
  AND chalh.create_dt < DATEADD(DAY,1,@sToDate)    
  and  (exists (select 1 from  #Branches brnch    
    where  brnch.branch_row_id = chalh.chal_createdby2branch ) or @sFromBranches='' )  
    
    
INSERT INTO #chlnrowid_sales (chlnrowid, chlndate, chlnbranch)    
SELECT    
    chalh.row_id,    
    CAST(chalh.create_dt AS DATE),    
    chalh.chal_createdby2branch    
FROM tbl_challen_head_sales chalh WITH (NOLOCK)    
    
WHERE chalh.chal_type2app_elm IN    
      (SELECT row_id FROM TBL_APP_LIST_ELM WHERE elm_ref IN ('CREDITINVOICE','CASHINVOICE'))    
  AND chalh._f_obj_id = 20    
  AND chalh.isFinal = 1    
  AND chalh.create_dt >= @sFromDate    
  AND chalh.create_dt < DATEADD(DAY,1,@sToDate)    
    and  (exists (select 1 from  #Branches brnch    
    where  brnch.branch_row_id = chalh.chal_createdby2branch ) or @sFromBranches='' )  
    
    
    
    
      
    
    INSERT INTO #FinalOutput    
(    
        cs_row_id,
    gc_row_id,cs_no, cs_date, cs_branch,    
    bill_branch,bill_branch_row_id, bill_date, bill_no,    
    gc_no, gc_date,    
    pay_type, party_name,    
    invoice_amount, deduction, tds, excess_amount,
	settlement_no, settlement_by
)    
SELECT   
chalH.row_id,
LRHD.row_id,
    chalH.challen_id,    
    ISNULL(chlndate, chalH.create_dt),    
    Br.branch_name,    
    
    BillingBr.branch_name,   
	chalH.chal_createdby2branch,
    ISNULL(chlndate, chalH.create_dt),    
    CASE    
        WHEN ISNULL(chalH.reserv2,'0') <> '0'    
             AND chalH.reserv2 <> ''    
        THEN chalH.reserv2    
        ELSE chalH.challen_id    
    END,    
    
    LRHD.lr_id,    
    LRHD.creation_dt,    
    
    paytype.name,    
    BusCust.cust_name,    
    
    ISNULL(chalH.total_amount,0) +ISNULL(chalH.CGST,0)+ISNULL(chalH.SGST,0)+ISNULL(chalH.IGST,0),    
    ISNULL(lrDedAmt.DedAmt,0),    
    ISNULL(chalH.tds,0),    
    0,
	SettlementData.settlement_no, 
	SettlementData.settlement_by
           
    FROM dbo.TBL_CHALLEN_HEAD_SALES chalH    
    INNER JOIN    
    (    
        SELECT chal_for2challr_head, chal_for2chal_head    
        FROM TBL_CHALLEN_CHARGES_SALES    
        GROUP BY chal_for2challr_head, chal_for2chal_head    
    ) LRCHLID    
        ON LRCHLID.chal_for2chal_head = chalH.row_id    
   
    LEFT JOIN    
    (    
        SELECT    
            SUM(charges_amount) AS DedAmt,    
            chal_for2challr_head,    
            chal_for2chal_head    
        FROM TBL_CHALLEN_CHARGES_SALES    
        WHERE chal_chrg_bp2app_elm = 268435654    
          AND charges_amount <> 0    
        GROUP BY chal_for2chal_head, chal_for2challr_head    
    
        UNION ALL    
    
        SELECT    
            ISNULL(Deduction,0),    
            lr2lr_head,    
            challen2challen_head    
        FROM TBL_settlement_detail    
        WHERE ISNULL(Deduction,0) <> 0    
    ) lrDedAmt    
        ON lrDedAmt.chal_for2challr_head = LRCHLID.chal_for2challr_head    
       AND lrDedAmt.chal_for2chal_head = chalH.row_id    
    LEFT JOIN TBL_LR_HEAD LRHD    
        ON LRHD.row_id = LRCHLID.chal_for2challr_head    
    INNER JOIN dbo.TBL_BRANCH BillingBr    
        ON BillingBr.row_id = chalH.chal_createdby2branch    
    INNER JOIN #chlnrowid_sales tchln    
        ON tchln.chlnrowid = chalH.row_id    
    INNER JOIN dbo.TBL_BRANCH Br    
        ON Br.row_id = ISNULL(chlnbranch, chal_createdby2branch)    
    LEFT JOIN TBL_APP_LIST_ELM paytype    
        ON paytype.row_id = lr_payment_type2app_elm    
    LEFT JOIN TBL_APP_LIST_ELM invtype    
        ON invtype.row_id = chalH.chal_type2app_elm    
    LEFT JOIN dbo.TBL_BUS_CUST BusCust    
        ON BusCust.row_id =    
           CASE    
               WHEN invtype.elm_ref = 'CASHINVOICE'    
               THEN LRHD.lr_con2bc_cust    
               ELSE chal_for2bus_cust    
           END    
    OUTER APPLY ( SELECT TOP 1 sh.settlement_no, CAST(sh.settlement_by AS VARCHAR(100)) AS settlement_by FROM TBL_settlement_detail sd WITH (NOLOCK) INNER JOIN TBL_Settlement_Head sh WITH (NOLOCK) ON sd.set_for2st_head = sh.row_id INNER JOIN TBL_CHALLEN_HEAD_SALES ch WITH (NOLOCK) ON sd.challen2challen_head = ch.row_id WHERE ch.row_id = chalH.row_id ORDER BY sh.row_id DESC ) SettlementData;
    
   INSERT INTO #FinalOutput    
(    
        cs_row_id,
    gc_row_id,cs_no, cs_date, cs_branch,    
    bill_branch,bill_branch_row_id, bill_date, bill_no,    
    gc_no, gc_date,    
    pay_type, party_name,    
    invoice_amount, deduction, tds, excess_amount,
	settlement_no, settlement_by
)    
SELECT  
chalH.row_id,
LRHD.row_id,
    CASE    
        WHEN invtype.elm_ref = 'CASHINVOICE'    
        THEN chalH.challen_id    
        ELSE BILLRCPTHD.bill_number    
    END,    
    
    BILLRCPTHD.billdate,    
    
    Br.branch_name,    
    
    BillingBr.branch_name,   
	chalH.chal_createdby2branch,
    chalH.create_dt,    
    
    CASE    
        WHEN ISNULL(chalH.reserv2,'0') <> '0'    
             AND chalH.reserv2 <> ''    
        THEN chalH.reserv2    
        ELSE chalH.challen_id    
    END,    
    
    LRHD.lr_id,    
    LRHD.creation_dt,    
    
    paytype.name,    
    BusCust.cust_name,    
    
    ISNULL(lrChargReceived.RecvdAmt,0),    
    ISNULL(lrDedAmt.DedAmt,0),    
    ISNULL(tds,0),    
    ISNULL(excess_amt,0),
	SettlementData.settlement_no, 
	SettlementData.settlement_by
FROM TBL_BILL_RECEIPTS BILLRCPTHD    
INNER JOIN TBL_BILL_CHALLANS_DET BILLCPTDT    
    ON BILLRCPTHD.row_id = BILLCPTDT.bill_chal_det2bill_receipt    
INNER JOIN dbo.TBL_CHALLEN_HEAD chalH    
    ON chalH.row_id = BILLCPTDT.bill_chal2challan    
INNER JOIN    
(    
    SELECT DISTINCT    
        lr_chrg_item2lr_head,    
        lr_chrg_challan2challen    
    FROM TBL_LR_CHARGES    
) LRCHLID    
    ON LRCHLID.lr_chrg_challan2challen = chalH.row_id    
LEFT JOIN    
(    
    SELECT    
        SUM(amount) AS RecvdAmt,    
        lr_chrg_item2lr_head,    
        lr_chrg_challan2challen    
    FROM TBL_LR_CHARGES    
    WHERE lr_chrg_bp2app_elm <> 268435654    
      AND amount <> 0    
    GROUP BY lr_chrg_challan2challen, lr_chrg_item2lr_head    
) lrChargReceived    
    ON lrChargReceived.lr_chrg_item2lr_head = LRCHLID.lr_chrg_item2lr_head    
   AND lrChargReceived.lr_chrg_challan2challen = chalH.row_id    
LEFT JOIN    
(    
    SELECT    
        SUM(amount) AS DedAmt,    
        lr_chrg_item2lr_head,    
        lr_chrg_challan2challen    
    FROM TBL_LR_CHARGES    
    WHERE lr_chrg_bp2app_elm = 268435654    
      AND amount <> 0    
    GROUP BY lr_chrg_challan2challen, lr_chrg_item2lr_head    
) lrDedAmt    
    ON lrDedAmt.lr_chrg_item2lr_head = LRCHLID.lr_chrg_item2lr_head    
   AND lrDedAmt.lr_chrg_challan2challen = chalH.row_id    
LEFT JOIN TBL_LR_HEAD LRHD    
    ON LRHD.row_id = LRCHLID.lr_chrg_item2lr_head    
INNER JOIN dbo.TBL_BRANCH Br    
    ON Br.row_id = BILLRCPTHD.bill_recfor2branch    
INNER JOIN dbo.TBL_BRANCH BillingBr    
    ON BillingBr.row_id = chalH.chal_createdby2branch    
INNER JOIN #chlnrowid tchln    
    ON tchln.chlnrowid = chalH.row_id    
LEFT JOIN TBL_APP_LIST_ELM paytype    
    ON paytype.row_id = lr_payment_type2app_elm    
LEFT JOIN TBL_APP_LIST_ELM invtype    
    ON invtype.row_id = chalH.chal_type2app_elm    
LEFT JOIN dbo.TBL_BUS_CUST BusCust    
    ON BusCust.row_id =    
       CASE    
           WHEN invtype.elm_ref = 'CASHINVOICE'    
           THEN LRHD.lr_con2bc_cust    
           ELSE BILLRCPTHD.bill_for2bus_cust    
       END    
    OUTER APPLY ( SELECT TOP 1 sh.settlement_no, CAST(sh.settlement_by AS VARCHAR(100)) AS settlement_by FROM TBL_settlement_detail sd WITH (NOLOCK) INNER JOIN TBL_Settlement_Head sh WITH (NOLOCK) ON sd.set_for2st_head = sh.row_id INNER JOIN TBL_CHALLEN_HEAD_SALES ch WITH (NOLOCK) ON sd.challen2challen_head = ch.row_id WHERE ch.row_id = chalH.row_id ORDER BY sh.row_id DESC ) SettlementData;
    
    
UPDATE #FinalOutput    
SET received_amount = invoice_amount - deduction - tds + excess_amount;    
    
	 

    SELECT  
	    cs_row_id,
        gc_row_id,
        cs_no,    
        format(cs_date,@sRwfDateFormat) AS cs_date,    
        cs_branch,    
    
        bill_no,    
         format(bill_date,@sRwfDateFormat)  AS bill_date,    
        bill_branch,    
    
       isnull( gc_no,'') as gc_no,    
       isnull(format(gc_date,@sRwfDateFormat),'')   AS gc_date,    
        isnull(pay_type,'') as pay_type,    
        isnull(party_name,'') as party_name,    
        received_amount,    
        tds,    
        deduction,    
        excess_amount,    
        invoice_amount,
		CASE WHEN settlement_by = 1 THEN ISNULL(settlement_no,'') ELSE '' END AS [drs_settlement_no],
		CASE WHEN settlement_by = 2 THEN ISNULL(settlement_no,'') ELSE '' END AS [gc_wise_settlement_no]
    FROM #FinalOutput fo
	INNER JOIN TBL_USER_BRANCH ON TBL_USER_BRANCH.usr_branch2branch=fo.bill_branch_row_id
    INNER JOIN TBL_USER ON TBL_USER.row_id= TBL_USER_BRANCH.branch2user AND TBL_USER.row_id=@loginuser 
       
ORDER BY cs_no    
    
END 