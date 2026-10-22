  
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getBillSummaryReport') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getBillSummaryReport;  
END
GO 
 -- [lgt_sp_getBillSummaryReport] '%',268436534,-1,'2025-01-01','2026-01-01'  
CREATE procedure [dbo].[lgt_sp_getBillSummaryReport]                            
 --@nLoginBranch int,                            
 @sUmbrellaSearchText varchar(30),    
 @TransportMode int=-1,  
 @party int=-1,  
 --@lIsShowOpenCreditInvoiceList bit ,    
  @fromDate datetime = null,  
 @toDate datetime = null  
as                            
begin         
Declare @CREDITINVOICE int         
 select @CREDITINVOICE=row_id from tbl_app_list_elm where elm_ref='CREDITINVOICE'        
 select top 1000                            
  a.row_id as RowId, a.challen_id as InvoiceNo,   
  
isnull(a.total_amount,0) as TaxableAmount,  
ISNULL(a.CGST, 0) + ISNULL(a.SGST, 0) + ISNULL(a.IGST, 0) + ISNULL(a.UGST, 0) AS GstCalculation,  
isnull(a.grand_Total,0) as TotalAmount,  
   (select Bill_Report_Name from TBL_BUS_CUST where row_id=a.chal_for2bus_cust) as PrintPath,  
   --isnull((select billing_party_gst_no from TBL_BUS_CUST where row_id=a.chal_for2bus_cust),'') as PartyGstNo,  
   isnull(PBA.GST_NO,'') as PartyGstNo,  
  -- isnull((select name from tbl_app_list_elm where row_id=a.transport_mode2app_elm),'') as TransportMode,  
  ISNULL(elm.name, '') AS TransportMode,  
--ISNULL((  
--    SELECT STUFF((  
--        SELECT ',' + ISNULL(CAST(c.lr_id AS VARCHAR), '')  
--        FROM TBL_CHALLEN_DETAILS_SALES b WITH (NOLOCK)  
--        INNER JOIN TBL_LR_HEAD c WITH (NOLOCK) ON b.chal_for2challr_head = c.row_id  
--        WHERE b.chal_for2chal_head = a.row_id  
--        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')  
--), '') AS LRIds,  
  format(a.create_dt, 'dd/MM/yyyy') as CreateDate,    
  
                  
  case                         
  when a.chal_for2bus_cust is not null then (select cust_name+(isnull(note,'')) from TBL_BUS_CUST with(nolock) where row_id=a.chal_for2bus_cust)                        
  else ''                        
  End as CustomerName,                            
  c.name as Status ,    
  c.elm_ref as StatusRef      
        
 from TBL_CHALLEN_HEAD_SALES a with(nolock) --, TBL_BUS_CUST c                          
            
left outer join tbl_app_list_elm c with(nolock) on isnull(a.chal_status,0) = c.row_id    
left join TBL_BUS_CUST bc on bc.row_id=a.chal_for2bus_cust  
left Join TBL_Multi_ADDRESS PBA with(nolock) on PBA.address2bus_cust=bc.row_id  
LEFT JOIN tbl_app_list_elm elm ON elm.row_id = a.transport_mode2app_elm  
 where                          
                           
  -- a.chal_createdby2branch = @nLoginBranch       
   -- a.chal_type2app_elm=@CREDITINVOICE        
   --and                       
  -- 1 = case                            
  -- when @sUmbrellaSearchText ='%' then 1                            
  -- when (a.challen_id like @sUmbrellaSearchText or  EXISTS (  
  --              SELECT 1  
  --              FROM TBL_CHALLEN_DETAILS_SALES b WITH (NOLOCK)  
  --              INNER JOIN TBL_LR_HEAD c WITH (NOLOCK) ON b.chal_for2challr_head = c.row_id  
  --              WHERE b.chal_for2chal_head = a.row_id  
  --              AND c.lr_id LIKE @sUmbrellaSearchText  
  --          ) ) then 1                            
                             
  -- else 0                            
  --end      
  --and  1 = case                            
  -- when @TransportMode =-1 then 1                            
  -- when a.transport_mode2app_elm = @TransportMode then 1                            
                             
  -- else 0                            
  --end    
   (
    @sUmbrellaSearchText = '%' 
    OR a.challen_id LIKE '%' + @sUmbrellaSearchText + '%'
    OR EXISTS (
        SELECT 1
        FROM TBL_CHALLEN_DETAILS_SALES b WITH (NOLOCK)
        INNER JOIN TBL_LR_HEAD c WITH (NOLOCK) 
            ON b.chal_for2challr_head = c.row_id
        WHERE b.chal_for2chal_head = a.row_id
        AND c.lr_id LIKE '%' + @sUmbrellaSearchText + '%'
    )
)
 and  1 = case                          
   when @TransportMode =-1 then 1                          
   when a.transport_mode2app_elm = @TransportMode then 1                          
                           
   else 0                          
  end  
    and  1 = case                            
   when @party =-1 then 1                            
   when a.chal_for2bus_cust = @party then 1                            
                             
   else 0                            
  end   
      AND (@fromDate IS NULL OR CAST(a.create_dt AS DATE) >= CAST(@fromDate AS DATE))  
      AND (@toDate IS NULL OR CAST(a.create_dt AS DATE) <= CAST(@toDate AS DATE))      
 order by a.row_id desc;                    
                   
end;   