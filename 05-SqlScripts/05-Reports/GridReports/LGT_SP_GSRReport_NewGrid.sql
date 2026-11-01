 create or alter PROC               
[dbo].[LGT_SP_GSRReport_NewGrid]  --    SP_GSRReport_NewGrid   '01/01/2026','06/06/2026'                                               
@frombranchId varchar(max)='',                                                    
@FromDate datetime,                                                    
@ToDate datetime 
,@nLoginBranch int=null
,@nLoginUser int =null
as                                                    
begin                                                    
with temp as (    
      
                             
            
select DISTINCT             
             
  0 as Sr_No,              
             
 GCL.LR_ID  AS BillNo,            
             
 GCL.creation_dt as BillDate,                                                
                                                  
 buscustState.state_name  AS  Party_State,                    
chalbadst.state_name  AS  Bill_From_State,                   
chlb.branch_name as Bill_From_Branch,                   
                         
 stg.GSTIN  as Bill_GSTIn,                                      
                                              
 chalpt.cust_name as Party_Name,                                                    
'REGISTER' as prtytype,chalpt.billing_party_gst_no AS Party_GSTIn,            
                            
(            
SELECT SUM(AMOUNT) AS DELIGST  FROM  TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN             
 tbl_lr_charges WITH (NOLOCK) ON LR.ROW_ID =tbl_lr_charges.LR_CHRG_ITEM2LR_HEAD               
 INNER JOIN                                                                   
--TBL_CHALLEN_HEAD CDD WITH (NOLOCK) ON CDD.row_id = lr_chrg_challan2challen    INNER JOIN                                                            
TBL_APP_LIST_ELM AP WITH (NOLOCK) ON AP.ROW_ID = TBL_LR_CHARGES.lr_chrg_bp2app_elm    INNER JOIN                                                            
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = TBL_LR_CHARGES.lr_chrg_hd2chrg_hd                                                                
WHERE  elm_ref IN ('BOOKING_BP')    AND LR_ID =GCL.LR_ID                                                               
--AND   CDD.CHALLEN_ID = VBLR.CHALLENNO             
)  AS Invoice_Value ,                             
--'996511' as sac1,                                                    
           
  '996511'                                  
as sac,                                
                                
0 as gstrate1 ,'Yes' as rcm,                                             
                                            
12                                            
  AS  gstrate,                                            
                
 (            
 SELECT SUM(isnull(AMOUNT,0)) AS DELCGST  FROM  TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN             
 tbl_lr_charges WITH (NOLOCK)      ON LR.ROW_ID =tbl_lr_charges.LR_CHRG_ITEM2LR_HEAD   INNER JOIN                                                                   
--TBL_CHALLEN_HEAD CDD WITH (NOLOCK) ON CDD.row_id = lr_chrg_challan2challen    INNER JOIN                                                            
TBL_APP_LIST_ELM AP WITH (NOLOCK) ON AP.ROW_ID = TBL_LR_CHARGES.lr_chrg_bp2app_elm    INNER JOIN                                                            
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = TBL_LR_CHARGES.lr_chrg_hd2chrg_hd                                                                
WHERE  elm_ref IN ('BOOKING_BP') AND CHD.CHRG_CODE='@CGS'  AND LR_ID =GCL.LR_ID                                                               
--AND   CDD.CHALLEN_ID = VBLR.CHALLENNO             
 )   CGST ,             
            
  (            
 SELECT SUM(isnull(AMOUNT,0)) AS DELSGST  FROM  TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN             
 tbl_lr_charges WITH (NOLOCK)      ON LR.ROW_ID =tbl_lr_charges.LR_CHRG_ITEM2LR_HEAD   INNER JOIN                                                                   
--TBL_CHALLEN_HEAD CDD WITH (NOLOCK) ON CDD.row_id = lr_chrg_challan2challen    INNER JOIN                                                            
TBL_APP_LIST_ELM AP WITH (NOLOCK) ON AP.ROW_ID = TBL_LR_CHARGES.lr_chrg_bp2app_elm    INNER JOIN                                                            
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = TBL_LR_CHARGES.lr_chrg_hd2chrg_hd                                                                
WHERE  elm_ref IN ('BOOKING_BP') AND CHD.CHRG_CODE='@SGS'  AND LR_ID =GCL.LR_ID                                                               
--AND   CDD.CHALLEN_ID = VBLR.CHALLENNO              
 )AS SGST ,             
            
   (            
 SELECT SUM(isnull(AMOUNT,0)) AS DELIGST  FROM  TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN             
 tbl_lr_charges WITH (NOLOCK)      ON LR.ROW_ID =tbl_lr_charges.LR_CHRG_ITEM2LR_HEAD   INNER JOIN                                                                   
--TBL_CHALLEN_HEAD CDD WITH (NOLOCK) ON CDD.row_id = lr_chrg_challan2challen    INNER JOIN                                                            
TBL_APP_LIST_ELM AP WITH (NOLOCK) ON AP.ROW_ID = TBL_LR_CHARGES.lr_chrg_bp2app_elm    INNER JOIN                                                            
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = TBL_LR_CHARGES.lr_chrg_hd2chrg_hd                                                                
WHERE  elm_ref IN ('BOOKING_BP') AND CHD.CHRG_CODE='@IGS'  AND LR_ID =GCL.LR_ID                                                               
--AND   CDD.CHALLEN_ID = VBLR.CHALLENNO              
)AS IGST ,                     
             
  (            
 SELECT SUM(isnull(AMOUNT,0)) AS DELUGST FROM  TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN             
 tbl_lr_charges WITH (NOLOCK)      ON LR.ROW_ID =tbl_lr_charges.LR_CHRG_ITEM2LR_HEAD   INNER JOIN                                                                   
--TBL_CHALLEN_HEAD CDD WITH (NOLOCK) ON CDD.row_id = lr_chrg_challan2challen    INNER JOIN                                                            
TBL_APP_LIST_ELM AP WITH (NOLOCK) ON AP.ROW_ID = TBL_LR_CHARGES.lr_chrg_bp2app_elm    INNER JOIN                                                            
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = TBL_LR_CHARGES.lr_chrg_hd2chrg_hd                                                                
WHERE  elm_ref IN ('BOOKING_BP') AND CHD.CHRG_CODE='@UGS'  AND LR_ID =GCL.LR_ID                                                               
--AND   CDD.CHALLEN_ID = VBLR.CHALLENNO             
)AS UGST ,                     
             
                          
 '' AS BillStatus,                             
 'LR'  AS BillType  ,                                    
 ''     as VchNo,                                    
 ''    as VchDate ,                    
 '' AS auxi_no                   
                      
 ,isnull(lrcDed.Discountamt,0) as Discount               
 , (            
SELECT SUM(isnull(AMOUNT,0)) AS Taxable_Value  FROM  TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN             
 tbl_lr_charges WITH (NOLOCK)      ON LR.ROW_ID =tbl_lr_charges.LR_CHRG_ITEM2LR_HEAD   INNER JOIN                                                                   
--TBL_CHALLEN_HEAD CDD WITH (NOLOCK) ON CDD.row_id = lr_chrg_challan2challen    INNER JOIN                                                            
TBL_APP_LIST_ELM AP WITH (NOLOCK) ON AP.ROW_ID = TBL_LR_CHARGES.lr_chrg_bp2app_elm    INNER JOIN                                                            
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = TBL_LR_CHARGES.lr_chrg_hd2chrg_hd                                                                
WHERE  elm_ref IN ('BOOKING_BP')   AND CHD.CHRG_CODE not in ('@CGS','@SGS','@IGS','@UGS')  AND LR_ID =GCL.LR_ID                                                               
--AND   CDD.CHALLEN_ID = VBLR.CHALLENNO             
)  AS Taxable_Value              
            
, (            
SELECT SUM(isnull(AMOUNT,0)) AS Taxable_Value  FROM  TBL_LR_HEAD LR WITH (NOLOCK) INNER JOIN           
 tbl_lr_charges WITH (NOLOCK)      ON LR.ROW_ID =tbl_lr_charges.LR_CHRG_ITEM2LR_HEAD   INNER JOIN                                                                   
--TBL_CHALLEN_HEAD CDD WITH (NOLOCK) ON CDD.row_id = lr_chrg_challan2challen    INNER JOIN                                                         
TBL_APP_LIST_ELM AP WITH (NOLOCK) ON AP.ROW_ID = TBL_LR_CHARGES.lr_chrg_bp2app_elm    INNER JOIN                                                            
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = TBL_LR_CHARGES.lr_chrg_hd2chrg_hd                                                                
WHERE  elm_ref IN ('BOOKING_BP')    AND LR_ID =GCL.LR_ID                                                               
--AND   CDD.CHALLEN_ID = VBLR.CHALLENNO             
)  AS Grand_Total   ,  
ISNULL(tds.TDS,0) TDS           
            
 from                             
 --VIEW_GCFORGSTR VBLR WITH (NOLOCK)  INNER JOIN        
 TBL_LR_HEAD GCL WITH (NOLOCK)   INNER JOIN            
 tbl_branch fb with (nolock) on fb.row_id = gcl.lr_frm2branch  INNER JOIN             
--TBL_LR_CHARGES LC WITH (NOLOCK) ON LC.LR_CHRG_ITEM2LR_HEAD = LR.ROW_ID  INNER JOIN                                     
--dbo.TBL_CHALLEN_HEAD ch  WITH (NOLOCK)  ON VBLR.CHALLENNO =  CH.CHALLEN_ID INNER JOIN                                                   
dbo.TBL_BRANCH chlb WITH (NOLOCK)  on chlb.row_id=gcl.lr_frm2branch inner join                                                    
dbo.TBL_ADDRESS chlbad  WITH (NOLOCK) on chlbad.row_id=fb.br_primary_add2address inner join                                                    
dbo.TBL_STATE chalbadst  WITH (NOLOCK) on chalbadst.row_id=chlbad.address2state LEFT OUTER join                        
TBL_STATEWISEUSERDATA stg with (nolock) on stg.STATEROW_ID  =chalbadst.row_id    LEFT OUTER join                                               
dbo.TBL_BUS_CUST chalpt  WITH (NOLOCK) on chalpt.row_id =GCL.lr_billingparty2bc_cust  left outer join                                   
dbo.TBL_ADDRESS buscustadd  WITH (NOLOCK) on buscustadd.row_id=chalpt.bc2primary_addr LEFT OUTER join                                                              
dbo.TBL_STATE buscustState  WITH (NOLOCK) on buscustState.row_id=buscustadd.address2state left outer join                                                
dbo.TBL_app_list_elm ptyp  WITH (NOLOCK) on ptyp.row_id=chalpt.bc_type2app_elm   left outer join                                  
                   
              
(  select sum(isnull(lc.amount,0)) as Discountamt,lr_chrg_item2lr_head                                                     
from tbl_lr_charges lc WITH (NOLOCK)  inner join                                                    
TBL_app_list_elm ap  WITH (NOLOCK) on ap.row_id =lc.lr_chrg_bp2app_elm                                             
 INNER JOIN                                                            
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = lc.lr_chrg_hd2chrg_hd                                                  
 --INNER JOIN TBL_CHALLEN_HEAD CH  WITH (NOLOCK) ON CH.row_id = LC.lr_chrg_challan2challen                               
 --LEFT OUTER JOIN TBL_AUXILIARY_HEAD AX  WITH (NOLOCK) ON AX.auxi_no = CH.challen_id                                                     
where ap.elm_ref in ('DEDUCTION')  --AND AX.auxi_no IS NULL                               
AND CHD.CHRG_CODE NOT IN ('@UGS' ,'@CGS'   ,'@SGS'   ,'@IGS'   )                               
--AND CH.challen_id  NOT IN (SELECT auxi_no FROM TBL_AUXILIARY_HEAD WITH (NOLOCK))                              
group by lr_chrg_item2lr_head                                                     
)lrcDed on lrcDed.lr_chrg_item2lr_head=GCL.row_id              
left outer join  
              
( select sum(isnull(lc.amount,0)) as TDS,lr_chrg_item2lr_head                                                     
from tbl_lr_charges lc WITH (NOLOCK)  inner join                                                    
TBL_app_list_elm ap  WITH (NOLOCK) on ap.row_id =lc.lr_chrg_bp2app_elm                                             
 INNER JOIN                                                            
TBL_CHRG_HEAD CHD WITH (NOLOCK) ON CHD.ROW_ID = lc.lr_chrg_hd2chrg_hd                                                          
where ap.elm_ref in ('TDS')                               
AND CHD.CHRG_CODE NOT IN ('@UGS' ,'@CGS'   ,'@SGS'   ,'@IGS'   )                               
 group by lr_chrg_item2lr_head                                                     
)tds on tds.lr_chrg_item2lr_head=GCL.row_id                   
                                                   
where             
               
  --   (convert(date,GCL.creation_dt) between @FromDate and @ToDate)      
  --AND ISNULL(gcl.IsNonGST ,0)=0   
  
     (convert(date,GCL.creation_dt) between @FromDate and @ToDate)
  AND ISNULL(gcl.IsNonGST ,0)=0
  AND ( ISNULL(@frombranchId,'') = ''
        OR ',' + REPLACE(@frombranchId,' ','') + ','
           LIKE '%,' + CAST(gcl.lr_frm2branch AS varchar(20)) + ',%' )
                                                
)                                                          
                                        
select ISNULL(t.Sr_No, 0) AS Sr_No,  
    ISNULL(t.BillNo, '') AS BillNo,  
    ISNULL(t.BillDate, '') AS BillDate,  
    ISNULL(t.Party_State, '') AS Party_State,  
    ISNULL(t.Bill_From_State, '') AS Bill_From_State,  
    ISNULL(t.Bill_From_Branch, '') AS Bill_From_Branch,  
    ISNULL(t.Bill_GSTIn, '') AS Bill_GSTIn,  
    ISNULL(t.Party_Name, '') AS Party_Name,  
    ISNULL(t.prtytype, '') AS prtytype,  
    ISNULL(t.Party_GSTIn, '') AS Party_GSTIn,  
    ISNULL(t.Invoice_Value, 0) AS Invoice_Value,  
    ISNULL(t.sac, '') AS sac,  
    ISNULL(t.gstrate1, 0) AS gstrate1,  
    ISNULL(t.rcm, '') AS rcm,  
    ISNULL(t.gstrate, 0) AS gstrate,  
    ISNULL(t.CGST, 0) AS CGST,  
    ISNULL(t.SGST, 0) AS SGST,  
    ISNULL(t.IGST, 0) AS IGST,  
    ISNULL(t.UGST, 0) AS UGST,  
    ISNULL(t.BillStatus, '') AS BillStatus,  
    ISNULL(t.BillType, '') AS BillType,  
    ISNULL(t.VchNo, '') AS VchNo,  
    ISNULL(t.VchDate, '') AS VchDate,  
    ISNULL(t.auxi_no, '') AS auxi_no,  
    ISNULL(t.Discount, 0) AS Discount,  
    ISNULL(t.Taxable_Value, 0) AS Taxable_Value,  
    ISNULL(t.Grand_Total, 0) AS Grand_Total,  
 ISNULL(t.TDS,0) TDS from temp t left join TBL_LR_HEAD lrh on lrh.lr_id=t.BillNo left join TBL_APP_LIST_ELM ape on lrh.lr_ops_status2app_elm = ape.row_id             
  where  isnull(ape.elm_ref ,0) not in ('CANCELLED')  ORDER BY  BillDate                                                 
end