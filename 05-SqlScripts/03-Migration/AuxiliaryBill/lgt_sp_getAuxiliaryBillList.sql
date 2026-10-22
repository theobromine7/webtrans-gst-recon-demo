if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getAuxiliaryBillList') and type = 'P')
begin
   drop procedure lgt_sp_getAuxiliaryBillList;
end

go

  
  -- [lgt_sp_getAuxiliaryBillList] 268436333,268435552,'%%',1,'2025-07-01','2026-04-08'
CREATE procedure [dbo].[lgt_sp_getAuxiliaryBillList]                          
@nLoginBranch int,  
 @nLoginUser int, 
 @sUmbrellaSearchText varchar(30),  
-- @party int=-1,
 @lIsShowOpenAuxiliaryBillList bit,
 @fromDate datetime = null,
 @toDate datetime = null
as                          
begin       
Declare @AUXILIARYBILL int       
 select @AUXILIARYBILL=row_id from tbl_app_list_elm where elm_ref='AUXILIARYBILL'      
 select  distinct top 1000                          
  a.row_id as RowId, a.challen_id as InvoiceNo, 

isnull(a.total_amount,0) as TaxableAmount,
ISNULL(a.CGST, 0) + ISNULL(a.SGST, 0) + ISNULL(a.IGST, 0) + ISNULL(a.UGST, 0) AS GstCalculation,
isnull(a.grand_Total,0) as TotalAmount,
  
   isnull((select billing_party_gst_no from TBL_BUS_CUST where row_id=a.chal_for2bus_cust),'') as PartyGstNo,
   --isnull(PBA.GST_NO,'') as PartyGstNo,
  -- isnull((select name from tbl_app_list_elm where row_id=a.transport_mode2app_elm),'') as TransportMode,
 -- ISNULL(elm.name, '') AS TransportMode,
ISNULL((
    SELECT STUFF((
        SELECT ',' + ISNULL(CAST(c.title AS VARCHAR), '')
        FROM TBL_CHALLEN_DETAILS_SALES b WITH (NOLOCK)
        left JOIN tbl_chrg_head c WITH (NOLOCK) ON b.cha_det2chrg_hd = c.row_id
        WHERE b.cha_det2chrg_hd = a.row_id
        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
), '') AS LRIds,
  format(a.create_dt, 'dd/MM/yyyy') as CreateDate,  

                
  case                       
  when a.chal_for2bus_cust is not null then (select cust_name+(isnull(note,'')) from TBL_BUS_CUST with(nolock) where row_id=a.chal_for2bus_cust)                      
  else ''                      
  End as CustomerName,                          
 isnull( c.name,'') as Status ,  
  isnull(c.elm_ref,'') as StatusRef    
      
 from TBL_CHALLEN_HEAD_SALES a with(nolock) --, TBL_BUS_CUST c                        
          
left outer join tbl_app_list_elm c with(nolock) on isnull(a.chal_status,0) = c.row_id  
left join TBL_BUS_CUST bc on bc.row_id=a.chal_for2bus_cust
left Join TBL_ADDRESS PBA with(nolock) on PBA.address2bus_cust=bc.row_id
--LEFT JOIN tbl_app_list_elm elm ON elm.row_id = a.transport_mode2app_elm
 where                        
                         
   a.chal_createdby2branch = @nLoginBranch       
   and a.chal_type2app_elm=@AUXILIARYBILL      
                        
 and  1 = case                          
   when @sUmbrellaSearchText ='%' then 1                          
   when (a.challen_id like @sUmbrellaSearchText or  EXISTS (
                SELECT 1
                FROM TBL_CHALLEN_DETAILS_SALES b WITH (NOLOCK)
				left JOIN tbl_chrg_head ch ON b.cha_det2chrg_hd = ch.row_id
                WHERE b.chal_for2chal_head = a.row_id
                AND ch.title LIKE @sUmbrellaSearchText
            ) ) then 1                          
                           
   else 0                          
  end    
  
    
      AND (@fromDate IS NULL OR CAST(a.create_dt AS DATE) >= CAST(@fromDate AS DATE))
      AND (@toDate IS NULL OR CAST(a.create_dt AS DATE) <= CAST(@toDate AS DATE))    
	  AND (  
            ( @lIsShowOpenAuxiliaryBillList = 1 AND a.isFinal = 0) OR  
            ( @lIsShowOpenAuxiliaryBillList = 0 AND a.isFinal = 1) OR  
            ( @lIsShowOpenAuxiliaryBillList IS NULL)  
        )  

 order by a.row_id desc;                  
                 
end; 
GO


