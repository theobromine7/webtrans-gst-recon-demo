            
        
create PROCEDURE [dbo].[GETDOCFORPAY_OTHERDOC]  --    268964862, 268435627,'22BWD00388'                                                                
 -- Add the parameters for the stored procedure here                                                                        
  @CHAL_FOR2BUS_CUST NVARCHAR(MAX),                                                                               
 @CHAL_TYPE2APP_ELM  NVARCHAR(MAX),                                                                              
  @DOC_ID NVARCHAR(20)--= 'PR00472847'---  '19A7807494'               
          --SELECT * FROM TBL_BUS_CUST WHERE ROW_ID = 268486375        
              
 with recompile                                                                       
AS            
--DECLARE  @CHAL_FOR2BUS_CUST NVARCHAR(MAX)=268486375,                                                                               
-- @CHAL_TYPE2APP_ELM  NVARCHAR(MAX)=268435627,                                                                              
--  @DOC_ID NVARCHAR(20)='1668000002'--= 'PR00472847'---  '19A7807494'               
                  
----select * from tbl_lhs_head order by create_dt desc              
----select * from tbl_lhs_head where lhs_no='1969014749' order by create_dt desc              
----select * from tbl_challen_head  where row_id = 273415529              
----select * from TBL_LHS_CHARGES where lhs_chrg_det2lhs_head= 268569045              
--declare @CHAL_FOR2BUS_CUST NVARCHAR(MAX)=268486375,                                                                               
-- @CHAL_TYPE2APP_ELM  NVARCHAR(MAX)=268435627,                                                                              
--  @DOC_ID NVARCHAR(20)=   '8000001049'--'1944011963'---                                                                       
BEGIN                                                                        
 -- SET NOCOUNT ON added to prevent extra result sets from                                                                        
 -- interfering with SELECT staements.                                                                        
 SET NOCOUNT ON;                                                                        
 DECLARE @RECTYPE AS NVARCHAR(20)                                                                            
   SELECT @RECTYPE=ROW_ID FROM TBL_APP_LIST_ELM  WHERE ELM_REF='VENDOR'                                                                          
    -- Insert statements for procedure here                   
  declare @tdate as date ='10/01/2019'                 
              
 if object_id ('tempdb..#tchlndoc') is not null              
 drop table #tchlndoc              
SELECT _f_row_id,_f_obj_id,DOCUMENT_ID,chal_docs2chal_head  into #tchlndoc FROM (        
 select BALANCEPAY._f_row_id ,BALANCEPAY._f_obj_id,BALANCEPAY.document_id ,case when BALANCEPAY._f_obj_id in ( 208,269,330) then balancepay.chal_docs2chal_head            
 else TBL_CHALLEN_DOCUMENTS.chal_docs2chal_head end as chal_docs2chal_head  from              
 (   select row_id as _f_row_id ,   53 as _f_obj_id ,  COLL_NO as document_id,0 as chal_docs2chal_head  FROM TBL_COLL_HEAD        WITH (NOLOCK) WHERE COLL_NO like @DOC_ID+'%'                                                                          
   union all              
    select row_id,   46 ,    TBL_LHS_HEAD.LHS_NO,0 as chal_docs2chal_head  FROM TBL_LHS_HEAD WITH (NOLOCK)                 
    INNER JOIN                                                                                
    (SELECT  LHS_DET2LHS_HEAD FROM                                                                                
    TBL_LAR_DETAILS LAR  WITH (NOLOCK)    INNER JOIN TBL_LHS_DET LDT   WITH (NOLOCK)   ON LAR.LAR_DETAILS2GDM_HEAD =LDT.LHS_GDM2GDM_HEAD                                                                                
    GROUP BY LHS_DET2LHS_HEAD) AS LARDT ON LARDT.LHS_DET2LHS_HEAD =TBL_LHS_HEAD.ROW_ID                                              
    WHERE lhs_no like @DOC_ID+'%'                            
   union all               
    select row_id,49,    LDM_NO ,0 as chal_docs2chal_head  FROM TBL_LDM_HEAD   WITH (NOLOCK)  WHERE  ldm_no like @DOC_ID+'%'             
   union all              
    select v.row_id , 330 ,vasuli_no ,branchvas_purchase_chrg2challen_head as chal_docs2chal_head  FROM TBL_BRANCH_VASULI  v with (nolock),          
 TBL_BRANCHVASULI_PURCHASE_CHARGES cd   WITH (NOLOCK)           
    WHERE  vasuli_no like @DOC_ID+'%'      and branchvas_purchase_chrg2branchvas_head  =v.row_id           
    and branchvas_purchase_chrg2chrg_head=268435583             
    group by    v.row_id   ,vasuli_no ,branchvas_purchase_chrg2challen_head                                                                                    
   union all              
    select t.row_id, 269,   Temposheet_no ,ts_purchase_chrg2challen_head as chal_docs2chal_head FROM          
  TBL_TEMPOSHEET_HEAD t  WITH (NOLOCK) ,TBL_TS_PURCHASE_CHARGES  tc           
 with (nolock)     WHERE  Temposheet_no like @DOC_ID+'%'                       
   and tc.ts_purchase_chrg2ts_head = t.row_id and ts_purchase_chrg2chrg_head=268435583          
                                                                        
   union all              
    select row_id,310,  Temposheet_no,0 as chal_docs2chal_head FROM TBL_frntemposheet_head   WITH (NOLOCK)  WHERE  Temposheet_no like @DOC_ID+'%'                                                                                                        
   union all              
               
    select h.row_id,208,transferno,tc.trans_chrg2challen_head FROM TBL_TRANSFER_HEAD h   WITH (NOLOCK), TBL_TRANSFER_CHARGES tc  with (nolock)          
 , tbl_challen_documents cd   with (nolock)          
  WHERE  transferno like @DOC_ID+'%'             
 and h.row_id = trans_chrg_det2trans_head  and trans_chrg_hd2chrg_hd =268435583            
 and cd.chal_docs2chal_head = tc.trans_chrg2challen_head and cd._f_row_id = tc.trans_chrg_det2trans_head and cd._f_obj_id = 208             
           group by  h.row_id, transferno,tc.trans_chrg2challen_head                                                                                        
   union all              
    select TBL_FRN_HEAD.row_id,  257  , FRN_NO,0 as chal_docs2chal_head FROM TBL_FRN_HEAD  WITH (NOLOCK)  INNER JOIN   
 TBL_FM_CHARGES LC WITH (NOLOCK) ON LC.fm_chrg_det2fm_head=TBL_FRN_HEAD.row_id  INNER JOIN          
TBL_CHRG_HEAD CH WITH (NOLOCK) ON CH.row_id =LC.fm_chrg_hd2chrg_hd AND CH.chrg_code ='@ADV'    
   
  WHERE  FRN_NO like @DOC_ID+'%'                  
                                                                                                        
 ) as BALANCEPAY              
    left outer join TBL_CHALLEN_DOCUMENTS  on  BALANCEPAY._f_row_id = TBL_CHALLEN_DOCUMENTS._f_row_id              
 and BALANCEPAY._f_obj_id = TBL_CHALLEN_DOCUMENTS._f_obj_id       
 inner join TBL_CHALLEN_HEAD ch with (nolock) on ch.row_id =  TBL_CHALLEN_DOCUMENTS.chal_docs2chal_head           
  where  (BALANCEPAY.DOCUMENT_ID  like @DOC_ID+'%')               and isnull(ch.chal_for2bus_cust,0) <>  0    
 --and balancepay._f_obj_id =  TBL_CHALLEN_DOCUMENTS. _f_obj_id                                                     
                                --OR  BALANCEPAY.CHALLEN_ID  like 'PR00466757'+'%')                              
         group by BALANCEPAY._f_row_id ,BALANCEPAY._f_obj_id,BALANCEPAY.document_id , BALANCEPAY._f_obj_id,           
    balancepay.chal_docs2chal_head  ,          
   TBL_CHALLEN_DOCUMENTS.chal_docs2chal_head  ) AS DD        
   GROUP BY  _f_row_id,_f_obj_id,DOCUMENT_ID,chal_docs2chal_head        
                 
  --select * from #tchlndoc               
    
    
     if object_id ('tempdb..#tchln') is not null              
    drop table #tchln              
              
    select row_id into #tchln   from (select a.row_id from tbl_challen_head  a --left outer join #tchlndoc td on td.chal_docs2chal_head =a.row_id              
     where    A.CHAL_TYPE2APP_ELM  IN (@RECTYPE) and                             
     --AND A.CREATE_DT >='01/01/2019' and       
      
                                        
     a.CHAL_FOR2BUS_CUST IN ( CASE WHEN @CHAL_FOR2BUS_CUST IS NULL THEN 0                                                                              
                     WHEN @CHAL_FOR2BUS_CUST ='' THEN 0 ELSE @CHAL_FOR2BUS_CUST END )         
    
    
  --isnull(a.CHAL_FOR2BUS_CUST ,0) <> 0    
                                                                             
      --AND a.CHAL_TYPE2APP_ELM IN ( CASE WHEN @CHAL_TYPE2APP_ELM IS NULL THEN 0                                                                   
      --                         WHEN @CHAL_TYPE2APP_ELM ='' THEN 0 ELSE @CHAL_TYPE2APP_ELM END )               
      and    -- (td.DOCUMENT_ID  like @DOC_ID+'%'  OR                                                           
 a.CHALLEN_ID  like @DOC_ID+'%'--)                               
        --AND A.CREATE_DT >=@tdate               
      union all              
      select chal_docs2chal_head as row_id from #tchlndoc group by chal_docs2chal_head)   as ss              
                     
     create index idxtchl on #tchln (row_id)              
        --select * from #tchln                
 -- DELETE lHS records who has pending CASES
 delete from #tchlndoc where _f_obj_id=46 and dbo.lgt_fn_GetLarCaseCountForLHS(_f_row_id) > 0
                                                                  
 SELECT * FROM                                                                                 
(                                                                                                 
SELECT  A.ROW_ID,  A.CHALLEN_ID  AS CHALLEN_ID, A.CREATE_DT, A.TOTAL_AMOUNT      ,A.CHAL_CREATEDBY2BRANCH                                                           
,TBL_APP_LIST_ELM.NAME AS DOCTYPE ,DBO.TBL_CHALLEN_DOCUMENTS.DOCUMENT_FLD  ,  A.CHAL_FOR2BUS_CUST,A.CHAL_TYPE2APP_ELM,                                                         
'VEHNO' aS Veh_no,                                                      
  tc.document_id                                                           
   DOCUMENT_ID   ,                                                                              
DBO.TBL_CHALLEN_DOCUMENTS._F_ROW_ID AS DOCUMENT_ROW_ID  -- , ISNULL(SUM( CHECK1.RECD_AMT) ,0) AS RECDAMT                                                                          
FROM      DBO.TBL_CHALLEN_HEAD AS A  WITH (NOLOCK)                    
                                                                                       
LEFT OUTER JOIN DBO.TBL_CHALLEN_DOCUMENTS  WITH (NOLOCK) ON A.ROW_ID = DBO.TBL_CHALLEN_DOCUMENTS.CHAL_DOCS2CHAL_HEAD                                                                                                        
left outer join  #tchlndoc tc on tc._f_row_id =TBL_CHALLEN_DOCUMENTS._f_row_id               
and tc._f_obj_id = TBL_CHALLEN_DOCUMENTS._f_obj_id and tc.document_id = TBL_CHALLEN_DOCUMENTS.document_id              
LEFT OUTER JOIN TBL_BILL_CHALLANS_DET CHECK1 WITH (NOLOCK) ON  CHECK1.BILL_CHAL2CHALLAN = A.ROW_ID                                                                                                    
LEFT OUTER JOIN TBL_APP_LIST_ELM  WITH (NOLOCK) ON TBL_APP_LIST_ELM.ROW_ID=TBL_CHALLEN_DOCUMENTS.DOCUMENT_FLD               
                                                                           
    inner join #tchln taa on taa.row_id = a.row_id           
--where  isnull(a.chal_for2bus_cust,0) <> 0    
           
                                                           
GROUP BY  A.ROW_ID,  A.CHALLEN_ID ,A.RESERV2 , A.CREATE_DT,A.TOTAL_AMOUNT                                                                            ,     DBO.TBL_CHALLEN_DOCUMENTS.DOCUMENT_FLD,  tc.document_id  ,                                         
  
                                     
TBL_APP_LIST_ELM.NAME ,TBL_CHALLEN_DOCUMENTS._F_ROW_ID, TBL_CHALLEN_DOCUMENTS._F_OBJ_ID                                                                              
 ,  DBO.TBL_CHALLEN_DOCUMENTS.DOCUMENT_ID ,  A.CHAL_FOR2BUS_CUST,A.CHAL_TYPE2APP_ELM ,A.CHAL_CREATEDBY2BRANCH ,                                    
  TBL_CHALLEN_DOCUMENTS.chal_docs2chal_head                                        
HAVING ISNULL( A.TOTAL_AMOUNT ,0) - ISNULL(SUM( CHECK1.RECD_AMT) ,0)  > 0                                                                               
----AND A.CHAL_TYPE2APP_ELM  IN (@RECTYPE)                              
----AND A.CREATE_DT >=@tdate--'01/01/2019'                                       
   
) AS BALANCEPAY                                                                                
WHERE                  
                                                       
BALANCEPAY.CHAL_FOR2BUS_CUST                
IN ( CASE WHEN @CHAL_FOR2BUS_CUST IS NULL THEN 0                                                                              
                 WHEN @CHAL_FOR2BUS_CUST ='' THEN 0 ELSE @CHAL_FOR2BUS_CUST END )                                                                            
             AND BALANCEPAY.CHAL_TYPE2APP_ELM              
     IN ( CASE WHEN @CHAL_TYPE2APP_ELM IS NULL THEN 0                                                                   
                               WHEN @CHAL_TYPE2APP_ELM ='' THEN 0 ELSE @CHAL_TYPE2APP_ELM END )                
    --AND                                                                          
    --                            (BALANCEPAY.DOCUMENT_ID  like @DOC_ID+'%'                                                             
    --                            OR  BALANCEPAY.CHALLEN_ID  like @DOC_ID+'%')                                                        
                                               
END 