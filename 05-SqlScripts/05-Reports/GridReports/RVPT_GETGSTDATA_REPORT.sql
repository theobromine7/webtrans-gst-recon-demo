CREATE PROC [dbo].[RVPT_GETGSTDATA_REPORT]  --  RVPT_GETGSTDATA_REPORT 268437244,'11/16/2022','11/16/2025'                                     
@frombranchId varchar(max),                                          
@FromDate datetime,                                          
@ToDate datetime                                          
as                                          
begin                                          
with temp as (select ch.challen_id as bill_no, ch.create_dt as bill_date,                                      
--chalbadst.state_name as billfromstate,                                          
                                       
 buscustState.state_name  AS  billfromstate,          
chalbadst.state_name  AS  billfromCompstate,         
chlb.branch_name as billbranch,         
-- chlb.note as branchgstno,           
 --'07AAAFO1437F3ZL' AS  branchgstno,                
 stg.GSTIN  as branchgstno,                            
                                    
 chalpt.cust_name as billingparty,                                          
'REGISTER' as prtytype,billing_party_gst_no AS partygst_no,lrc.billamt,                      
                      
--'996511' as sac1,                                          
                      
case when ch.sertax_pay2app_elm =268435546 THEN  '996601'  ELSE '996511' END                      
as sac,                      
                      
0 as gstrateone ,'Yes' as rcm,                                   
CASE WHEN  ISNULL(DELUGST,0) <> 0 THEN                                  
12                                  
ELSE                                  
12                                  
END AS  gstrate,                                  
 ISNULL(DELCGST,0) AS CGST ,                                                  
 ISNULL(DELSGST,0) AS SGST ,                                                  
 ISNULL(DELIGST,0) AS IGST ,                                                 
 ISNULL(DELUGST,0) AS UGST      ,                              
                              
 CASE WHEN ISNULL(lrc.billamt,0)=0 and chal_createdfor2bus_acc=0 and chal_createdfor2bus_dept=0 and  chal_type2app_elm =0   THEN                              
 --CASE WHEN ISNULL(lrc.billamt,0)=0   THEN                              
 'CANCELLED'        
 END AS BILLSTATUS  ,               
                    
 ch.chal_sale_sub_type   ,                          
 VchDtls.series_id     as VchNo,                          
 VchDtls.vch_date     as VchDate    ,                    
 AUX.auxi_no                        
 ,isnull(lrcDed.Discountamt,0) as Discountamt     
from                                           
dbo.TBL_CHALLEN_HEAD ch  WITH (NOLOCK)  inner join                                          
dbo.TBL_BRANCH chlb WITH (NOLOCK)  on chlb.row_id=ch.chal_createdby2branch inner join                                          
dbo.TBL_ADDRESS chlbad  WITH (NOLOCK) on chlbad.row_id=chlb.br_primary_add2address inner join                                          
dbo.TBL_STATE chalbadst  WITH (NOLOCK) on chalbadst.row_id=chlbad.address2state LEFT OUTER join              
TBL_STATEWISEUSERDATA stg with (nolock) on stg.STATEROW_ID  =   chalbadst.row_id    LEFT OUTER join                                     
dbo.TBL_BUS_CUST chalpt  WITH (NOLOCK) on chalpt.row_id =ch.chal_for2bus_cust  left outer join                                              
dbo.TBL_ADDRESS buscustadd  WITH (NOLOCK) on buscustadd.row_id=chalpt.bc2primary_addr LEFT OUTER join                                                    
dbo.TBL_STATE buscustState  WITH (NOLOCK) on buscustState.row_id=buscustadd.address2state left outer join                                      
dbo.TBL_app_list_elm ptyp  WITH (NOLOCK) on ptyp.row_id=chalpt.bc_type2app_elm   left outer join                        
 DBO.TBL_AUXILIARY_HEAD  AUX WITH (NOLOCK) ON AUX.auxi_no = CH.CHALLEN_ID   left outer join                     
(                          
select ch.row_id , vm.series_id , vm.vch_date from tbl_challen_head CH INNER JOIN                           
TBL_VMASTER VM WITH (NOLOCK) ON VM._F_ROW_ID = CH.ROW_ID AND VM._F_OBJ_ID =122     and chal_note <> 'challen created from crossing challen'                           
UNION ALL                          
SELECT ch.row_id , CVM.series_id , CVM.vch_date  FROM TBL_CHALLEN_HEAD CH INNER JOIN                           
TBL_CS_POSTING_DETAIL CP WITH (NOLOCK) ON CP.challen_head_row_id = CH.row_id LEFT OUTER JOIN                          
TBL_CS_POSTING_HEAD CPH WITH (NOLOCK) ON CPH.row_id = CP.cs_posting_row_id LEFT OUTER JOIN                          
TBL_VMASTER CVM WITH (NOLOCK) ON CVM._f_row_id = CPH.row_id AND CVM._f_obj_id =322                             
 UNION ALL                           
select DISTINCT CH.row_id  , V.series_id , V.VCH_DATE  from TBL_CHALLEN_HEAD   ch with (nolock) inner join                          
TBL_LR_CHARGES LC WITH (NOLOCK ) ON LC.lr_chrg_challan2challen = CH.row_id  INNER JOIN                          
TBL_BRANCHVASULI_DET  BVD WITH (NOLOCK) ON LC.lr_chrg_item2lr_head = BVD.branchvas_det2lr_head INNER JOIN                          
TBL_VMASTER V WITH (NOLOCK) ON V._f_row_id = BVD.branchvas_det2branchvasuli AND V._f_obj_id =330                           
WHERE chal_note='challen created from crossing challen'  AND V.vmaster2vouchertype =268435462                          
)  VchDtls on VchDtls.row_id = ch.row_id                           
                          
                               
 LEFT OUTER JOIN                                                           
(SELECT SUM(AMOUNT) AS DELCGST, lr_chrg_challan2challen FROM  tbl_lr_charges WITH (NOLOCK)       INNER JOIN                                                         
TBL_CHALLEN_HEAD CDD WITH (NOLOCK) ON CDD.row_id = lr_chrg_challan2challen    INNER JOIN                                                  
TBL_APP_LIST_ELM AP WITH (NOLOCK) ON AP.ROW_ID = TBL_LR_CHARGES.lr_chrg_bp2app_elm    INNER JOIN                                                  
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = TBL_LR_CHARGES.lr_chrg_hd2chrg_hd                                                      
WHERE  elm_ref IN ('BOOKING_BP','BILLING_BP') AND CHD.CHRG_CODE='@CGS'                                                     
GROUP BY  lr_chrg_challan2challen) CSCGST ON CSCGST.lr_chrg_challan2challen = CH.ROW_ID                                                   
                                                  
                                                  
LEFT OUTER JOIN                                                           
(SELECT SUM(AMOUNT) AS DELSGST, lr_chrg_challan2challen FROM  tbl_lr_charges WITH (NOLOCK)       INNER JOIN                                                         
TBL_CHALLEN_HEAD CDD WITH (NOLOCK) ON CDD.row_id = lr_chrg_challan2challen    INNER JOIN                                                  
TBL_APP_LIST_ELM AP WITH (NOLOCK) ON AP.ROW_ID = TBL_LR_CHARGES.lr_chrg_bp2app_elm    INNER JOIN                                                  
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = TBL_LR_CHARGES.lr_chrg_hd2chrg_hd                                                      
WHERE  elm_ref IN ('BOOKING_BP','BILLING_BP')  AND CHD.CHRG_CODE='@SGS'                                                    
GROUP BY  lr_chrg_challan2challen) CSSGST ON CSSGST.lr_chrg_challan2challen = CH.ROW_ID                                                   
                                                  
LEFT OUTER JOIN                                                           
(SELECT SUM(AMOUNT) AS DELIGST, lr_chrg_challan2challen FROM  tbl_lr_charges WITH (NOLOCK)       INNER JOIN                                                         
TBL_CHALLEN_HEAD CDD WITH (NOLOCK) ON CDD.row_id = lr_chrg_challan2challen    INNER JOIN                                                  
TBL_APP_LIST_ELM AP WITH (NOLOCK) ON AP.ROW_ID = TBL_LR_CHARGES.lr_chrg_bp2app_elm INNER JOIN                                                  
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = TBL_LR_CHARGES.lr_chrg_hd2chrg_hd                                                      
WHERE  elm_ref IN ('BOOKING_BP','BILLING_BP') AND CHD.CHRG_CODE='@IGS'                    
GROUP BY  lr_chrg_challan2challen) CSIGST ON CSIGST.lr_chrg_challan2challen = CH.ROW_ID                                                   
            
                                              
LEFT OUTER JOIN                                                           
(SELECT SUM(AMOUNT) AS DELUGST, lr_chrg_challan2challen FROM  tbl_lr_charges WITH (NOLOCK) INNER JOIN                                              
TBL_CHALLEN_HEAD CDD WITH (NOLOCK) ON CDD.row_id = lr_chrg_challan2challen    INNER JOIN                                                  
TBL_APP_LIST_ELM AP WITH (NOLOCK) ON AP.ROW_ID = TBL_LR_CHARGES.lr_chrg_bp2app_elm    INNER JOIN                                                  
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = TBL_LR_CHARGES.lr_chrg_hd2chrg_hd                                                      
WHERE  elm_ref IN ('BOOKING_BP','BILLING_BP') AND CHD.CHRG_CODE='@UGS'                                                   
GROUP BY  lr_chrg_challan2challen) CSUGST ON CSUGST.lr_chrg_challan2challen = CH.ROW_ID                                        
                                      
 LEFT OUTER JOIN                                        
                                  
(                            select sum(lc.amount) as billamt,lr_chrg_challan2challen                                           
from tbl_lr_charges lc WITH (NOLOCK)  inner join                                          
TBL_app_list_elm ap  WITH (NOLOCK) on ap.row_id =lc.lr_chrg_bp2app_elm                                   
 INNER JOIN                                                  
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = lc.lr_chrg_hd2chrg_hd                                        
 INNER JOIN TBL_CHALLEN_HEAD CH  WITH (NOLOCK) ON CH.row_id = LC.lr_chrg_challan2challen                     
 --LEFT OUTER JOIN TBL_AUXILIARY_HEAD AX  WITH (NOLOCK) ON AX.auxi_no = CH.challen_id                                           
where ap.elm_ref in ('BOOKING_BP','BILLING_BP')  --AND AX.auxi_no IS NULL                     
AND CHD.CHRG_CODE NOT IN ('@UGS'     ,'@CGS'   ,'@SGS'   ,'@IGS'   )                     
--AND CH.challen_id  NOT IN (SELECT auxi_no FROM TBL_AUXILIARY_HEAD WITH (NOLOCK))                    
group by lr_chrg_challan2challen                                           
)lrc on lrc.lr_chrg_challan2challen=ch.row_id     
LEFT OUTER JOIN     
    
(  select sum(lc.amount) as Discountamt,lr_chrg_challan2challen                                           
from tbl_lr_charges lc WITH (NOLOCK)  inner join                                          
TBL_app_list_elm ap  WITH (NOLOCK) on ap.row_id =lc.lr_chrg_bp2app_elm                                   
 INNER JOIN                                                  
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = lc.lr_chrg_hd2chrg_hd                                        
 INNER JOIN TBL_CHALLEN_HEAD CH  WITH (NOLOCK) ON CH.row_id = LC.lr_chrg_challan2challen                     
 --LEFT OUTER JOIN TBL_AUXILIARY_HEAD AX  WITH (NOLOCK) ON AX.auxi_no = CH.challen_id                                           
where ap.elm_ref in ('DEDUCTION')  --AND AX.auxi_no IS NULL                     
AND CHD.CHRG_CODE NOT IN ('@UGS' ,'@CGS'   ,'@SGS'   ,'@IGS'   )                     
--AND CH.challen_id  NOT IN (SELECT auxi_no FROM TBL_AUXILIARY_HEAD WITH (NOLOCK))                    
group by lr_chrg_challan2challen                                           
)lrcDed on lrcDed.lr_chrg_challan2challen=ch.row_id     
    
                                         
where  ch.chal_sale_sub_type IN ('CS','CR')                         
AND auxi_no IS NULL                                     
and  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@frombranchId,',',1) where [val] =ch.chal_createdby2branch  )            
  AND ISNULL(CH._F_ROW_ID,0)=0    --and  chal_note <>'CASH BILL CREATE FROM TEMPOSHEET'                                        
        and (convert(date,ch.create_dt) between @FromDate and @ToDate)                       
                           
                          
union all                        
                        
 select                                  
AH.auxi_no AS   bill_no ,AH.bill_dt as bill_date,                                   
                                
CustState.state_name  as billtostate,             BRANCHSTATE.state_name    as billfromstate,                                            
br.branch_name as billbranch, stg.GSTIN  AS branchgstno, b.cust_name as billingparty,                                                                
'REGISTER' as prtytype,                            
--billing_party_gst_no AS partygst_no,                            
                             
 B.billing_party_gst_no   AS partygst_no,                             
                            
                            
sum(AHC.amount)  as billamt,'996511' as sac,                             
0 AS gstrateone,                                        
                                                    
--round(((ISNULL(cgsamt,0) + ISNULL(sgutamt,0)) * 100) / (ISNULL(lrc.billamt,0) - (ISNULL(cgsamt,0) + ISNULL(sgutamt,0))),0) as gstrate,                                       
'Yes' as rcm,                        
CAST(AHC.narration AS varchar(50)) AS gstrate,                                
isnull(sum(cgst),0)  CGST, isnull(sum(sgst),0) as SGST,                        
isnull(sum(igst),0)  as IGST,                                                    
isnull(sum(ugst),0) as UGST ,NULL AS BILLSTATUS, 'Auxiliary Bill' AS chal_sale_sub_type,                        
V.series_id AS VchNo, V.VCH_dATE AS VChDate  ,                    
 AH.auxi_no                                              
 ,0 as Discountamt                                
                                 
 from TBL_AUXILIARY_HEAD AH  with (nolock)  INNER JOIN                                
  TBL_AUXILIARY_CHARGES AHC  with (nolock) ON AH.row_id = AHC.auxi_chrg_det2auxi_head inner join                                
  tbl_bus_cust B with (nolock) on b.row_id =ah.auxi_billingparty2bc_cust INNER JOIN                                
  TBL_aDDRESS CUSTADD WITH (NOLOCK) ON CUSTADD.row_id= B.bc_billing2address INNER JOIN                                
  TBL_STATE CUSTSTATE WITH (NOLOCK) ON CUSTSTATE.row_id = CUSTADD.address2state INNER JOIN                                
  TBL_BRANCH BR WITH (NOLOCK) ON BR.row_id = AH.auxi_branch2branch INNER JOIN                                
  TBL_ADDRESS BRANCHADD WITH (NOLOCK) ON BRANCHADD.row_id= BR.br_primary_add2address INNER JOIN                                
  TBL_STATE BRANCHSTATE WITH (NOLOCK) ON BRANCHSTATE.row_id = BRANCHADD.address2state  LEFT OUTER JOIN             
  TBL_STATEWISEUSERDATA stg with (nolock) on stg.STATEROW_ID  =   BRANCHSTATE.row_id   -- LEFT OUTER join                                                      
  --TBL_BUS_CUST_GST_STATUS BUSGST    WITH (NOLOCK) ON BUSGST.gst_no2buscust = B.row_id AND BUSGST.gst_no2state=CUSTSTATE.row_id                               
   INNER JOIN TBL_VMASTER V WITH (NOLOCK) ON V._f_row_id = AH.row_id  AND V._f_obj_id =364                        
                              
  where (isnull(cgst,0) + isnull(igst,0) + isnull(sgst,0)+isnull(ugst,0)) >0                                  
                                
  and  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@frombranchId,',',1) where [val] =AH.auxi_branch2branch  )                                      
                                                                                 
and (convert(date,ah.bill_dt) between @FromDate and @ToDate)                      
                
group by                 
AH.auxi_no   ,AH.bill_dt ,                                   
                                
CustState.state_name   ,             BRANCHSTATE.state_name   ,                                            
br.branch_name ,    b.cust_name  ,                                                                
                          
                        
                             
 B.billing_party_gst_no , stg.GSTIN,                            
                       
AHC.narration ,                               
                     V.series_id  , V.VCH_dATE   ,                    
 AH.auxi_no                        
                      
                        
union all                  
                  
                  
 select distinct                   
                                
 --vm.series_id as bill_no ,       
 legNm.referenceid as bill_no ,       
      
 vm.vch_date as bill_date,                  
 chalbadst.state_name as billfromstate,                              
  chalbadst.state_name as billfromCompstate,                           
   chlb.branch_name as billbranch,            
               
    stg.GSTIN  AS branchgstno,                     
                     
                   
                        
   CASE WHEN  BC.cust_name IS NULL THEN                                
                                
                                
   legNm.sub_name                                
   ELSE                                 
   BC.CUST_NAME END as billingparty,      -- BC.cust_name as billingparty,                                                          
   'REGISTER' as prtytype,                              
   CASE WHEN BC.CUST_NAME IS NULL THEN                              
   legNm.billing_party_gst_no                              
   ELSE                              
    BC.billing_party_gst_no                              
   END AS partygst_no,                              
 --  BC.billing_party_gst_no AS partygst_no,                              
   BillAmt.amount as billamt,'996511' as sac,                       
   0 as gstrateone,                  
      'Yes' as rcm ,                  
     0 as gstrate  ,                  
           ISNULL(CGstAmt.amount ,0) as CGSt,                       
        ISNULL(sGstAmt.amount,0) as SGST ,                              
         ISNULL(IGstAmt.amount,0) as  IGST,                                   
                   
                                
   ISNULL(UGstAmt.amount,0)  as UGST ,NULL AS BILLSTATUS, 'CREDIT_NOTE' AS chal_sale_sub_type,                        
vm.series_id AS VchNo, vm.VCH_dATE AS VChDate  ,                    
vm.series_id   as auxi_no     
,0 as Discountamt                                             
from                                          
                                           
    TBL_VMASTER vm                                         
   inner join tbl_voucher_detail vd  WITH (NOLOCK)on  vd.voucherdetail2vmaster = vm.row_id       and    vch_amt_type2app_elm =268435687  AND VD.AMOUNT <> 0                                  
   left outer join tbl_ledgers leg  WITH (NOLOCK) on leg.row_id = vd.voucherdetail2ledgers       
   --and                                 
   --leg.SUB_NAME in ('CGST','SGST','IGST')                   
                   
                                         
  -- left outer join TBL_BUS_CUST BC ON BC.bus_cust_ledger2ledgers = leg.row_id                                      
  inner join TBL_VOUCHERTYPE vtp with (nolock) on vtp.row_id = vm.vmaster2vouchertype                                     
   LEFT OUTER JOIN (                                  
   SELECT voucherdetail2ledgers , voucherdetail2vmaster                                   
                                     
    FROM  tbl_voucher_detail  WITH (NOLOCK) where vch_amt_type2app_elm =268435634                                   
 ) AS LedName on  LedName.voucherdetail2vmaster = vd.voucherdetail2vmaster                                   
                                    
   --left outer join TBL_BUS_CUST BC ON BC.bus_cust_ledger2ledgers = LedName.voucherdetail2ledgers   and len(billing_party_gst_no) > 10                                     
                                  
    left outer join                                  
 (                                  
  select ch.chal_for2bus_cust , vd.voucherdetail2vmaster, vd.row_id  from [TBL_REFERENCE ]  R  WITH (NOLOCK)  INNER JOIN                                  
 TBL_VOUCHER_DETAIL VD WITH (NOLOCK) ON VD.row_id = R.ref_vch_no2voucherdetail INNER JOIN                                  
 TBL_CHALLEN_HEAD CH WITH (NOLOCK) ON CH.CHALLEN_ID = R.referenceid  ) buct on buct.voucherdetail2vmaster = vd.voucherdetail2vmaster                                  
                                    
   left outer join TBL_BUS_CUST BC  WITH (NOLOCK)ON BC.row_id = buct.chal_for2bus_cust                                       
                                  
                                  
                                  
   left outer join TBL_Branch chlb  WITH (NOLOCK)ON chlb.row_id = vm.vmaster2branch                                        
   left outer join dbo.TBL_ADDRESS chlbad  WITH (NOLOCK)on chlbad.row_id=chlb.br_primary_add2address                                         
   left outer join dbo.TBL_STATE chalbadst  WITH (NOLOCK)on chalbadst.row_id=chlbad.address2state                 
    left outer join TBL_STATEWISEUSERDATA stg with (nolock) on stg.STATEROW_ID  =   chalbadst.row_id                                     
   left outer join dbo.tbl_app_list_elm el  WITH (NOLOCK)on el.row_id = BC.bc_type2app_elm                                         
--    left outer join tbl_ledgers legNm  WITH (NOLOCK)on legNm.row_id = vd.voucherdetail2ledgers and  vch_amt_type2app_elm =268435634                                   
 left outer  join                                
(                                
select  DISTINCT R.referenceid,  sub_name , voucherdetail2vmaster , billing_party_gst_no  from tbl_ledgers with (nolock)  LEFT OUTER JOIN                              
TBL_BUS_CUST BSG WITH (NOLOCK) ON BSG.bus_cust_ledger2ledgers = tbl_ledgers.ROW_ID  inner join                                  
 tbl_voucher_detail vdLedName_Credit  WITH (NOLOCK) on  vdLedName_Credit.voucherdetail2ledgers = tbl_ledgers.row_id                                 
and  vdLedName_Credit.vch_amt_type2app_elm =268435634  AND vdLedName_Credit.AMOUNT <> 0                                  
AND tbl_ledgers.SUB_NAME  NOT LIKE  '%TDS%'                 
left outer join  [TBL_REFERENCE ] R ON R.ref_vch_no2voucherdetail = vdLedName_Credit.row_id                     
 --Left outer join tbl_ledgers legNm  WITH (NOLOCK)on legNm.row_id = vdLedName_Credit.voucherdetail2ledgers and  vdLedName_Credit.vch_amt_type2app_elm =268435634   and legNm.sub_name not like '%TDS%'                                
 ) AS legNm  ON legNm.voucherdetail2vmaster = VM.row_id                                
                                
                                      
                                     
   LEFT OUTER JOIN (                                  
   SELECT  AMOUNT , voucherdetail2vmaster  FROM  tbl_voucher_detail VD WITH (NOLOCK) , TBL_LEDGERS LD     WITH (NOLOCK)                  
    WHERE  VD.voucherdetail2ledgers=LD.row_id  AND LD.sub_name in ('CGST')                                     
    ) AS CGstAmt on  CGSTAmt.voucherdetail2vmaster = vd.voucherdetail2vmaster                                   
                                  
      LEFT OUTER JOIN (                                  
  SELECT  AMOUNT , voucherdetail2vmaster  FROM  tbl_voucher_detail VD WITH (NOLOCK) , TBL_LEDGERS LD     WITH (NOLOCK)                  
    WHERE  VD.voucherdetail2ledgers=LD.row_id  AND LD.sub_name in ('SGST')                                     
  ) AS sGstAmt on  sGSTAmt.voucherdetail2vmaster = vd.voucherdetail2vmaster                                   
                                  
    LEFT OUTER JOIN (                                  
  SELECT  AMOUNT , voucherdetail2vmaster  FROM  tbl_voucher_detail VD WITH (NOLOCK) , TBL_LEDGERS LD     WITH (NOLOCK)                  
    WHERE  VD.voucherdetail2ledgers=LD.row_id  AND LD.sub_name in ('IGST')                                 
  ) AS iGstAmt on  iGSTAmt.voucherdetail2vmaster = vd.voucherdetail2vmaster                                   
                                  
    LEFT OUTER JOIN (                                  
     SELECT  AMOUNT , voucherdetail2vmaster  FROM  tbl_voucher_detail VD WITH (NOLOCK) , TBL_LEDGERS LD     WITH (NOLOCK)                  
    WHERE  VD.voucherdetail2ledgers=LD.row_id  AND LD.sub_name in ('UGST')                                     
  ) AS uGstAmt on  uGSTAmt.voucherdetail2vmaster = vd.voucherdetail2vmaster                                   
                                  
                                  
  LEFT OUTER JOIN (                                  
   SELECT  sum(AMOUNT) as Amount , voucherdetail2vmaster  FROM  tbl_voucher_detail WITH (NOLOCK) where voucherdetail2ledgers not in (268444766,268444767,268444768,268444769)  and   vch_amt_type2app_elm =268435687                                     
 group by voucherdetail2vmaster ) AS BillAmt on  BillAmt.voucherdetail2vmaster = vd.voucherdetail2vmaster                                  
                                        
                                        
   where     isnull(vm._f_row_id,0) = 0    AND vmaster2vouchertype =268435458                  
   --and  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@frombranchId,',',1) where [val] =                                                                                  
   --       ch.chal_createdby2branch                                                          
                                              
   --        )                                           
   -- and                                  
                                     
   -- 1 = (                          
   --case                                             
   --when @frombranchId='' Or @frombranchId='All' then 1                                              
   --when 1=1 and exists( SELECT Data FROM  dbo.Split(@frombranchId, ',') where Data= vm.vmaster2branch  ) then 1        else 1 end)                                                                                                                   
   and (convert(date,vm.VCH_DATE) between @FromDate and @ToDate)                                          
   --and  vm.VCH_DATE  between @FromDate and @ToDate                                          
  --and   ( ISNULL(cGstAmt.amount,0) <> 0      or   ISNULL(sGstAmt.amount,0) <> 0 or   ISNULL(uGstAmt.amount,0) <> 0  OR   ISNULL(iGstAmt.amount,0) <> 0 )                                  
   group by vm.series_id , vm.vch_date ,chalbadst.state_name ,                                                          
   chlb.branch_name , chlb.note , BC.cust_name ,                                                      
   el.name ,BC.billing_party_gst_no ,vd.amount,                                                         
    leg.row_id ,vd.amount   ,legNm.sub_name      ,sGstAmt.amount,CGstAmt.amount,BillAmt.Amount,IGstAmt.amount,UGstAmt.amount                                     
      ,vtp.vt_name  ,legNm.billing_party_gst_no ,stg.GSTIN  ,legNm.referenceid                                
   --having (                                  
   --                 ISNULL(IGstAmt.amount,0)+                                         
   --ISNULL(sGstAmt.amount,0)+                                  
   --ISNULL(CGstAmt.amount ,0) +                                  
   --ISNULL(UGstAmt.amount,0)                                     
   --) > 0                    
                                            
)                                                
                              
select * from temp    ORDER BY  bill_date                                       
end   