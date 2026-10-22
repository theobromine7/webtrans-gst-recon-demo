alter PROCEDURE [dbo].[PSP_EwayBillFailedDetails] --                         
 -- Add the parameters for the stored procedure here                          
@BillDate datetime,                           
@State nvarchar(MAX),                        
@Status int                          
AS                          
BEGIN                          
                           
 SET NOCOUNT ON;    
    
  if @Status=3  --  Intransit n Expired    
   begin    
   SELECT  distinct  isnull(acc.name,'') as Company,  fd.state_name as State,fb.branch_name  as Branch  ,    
lr.lr_id as [CN NO],lr.creation_dt as [CN Date],p.cust_name as [Customer] , lrs.eway_bill_no as EwayBillNO, e.ValidUptoDate ExpiryDate     
,v.rto_no  VehicleNo,lhs.driver_name [Driver Name],lhs.driver_contact as [Driver No],ven.Cust_name as [Broker],ven.cell_no as [Broker No]                
    FROM                   
   tbl_lr_head lr with (nolock)      
   left join tbl_bus_cust p  with (nolock) on p.row_id=lr.lr_billingparty2bc_cust                                                               
  left join TBL_LR_ewaybills lrs with (nolock) on lr.row_id = lrs.lr_id2lr_head                                                                                 
 left join TBL_BUS_ACC acc with (nolock) on acc.row_id = lr.lr_created_for2account                                                                                 
  left JOIN TBL_BRANCH fb with (nolock) on fb.row_id  =lr.lr_frm2branch         
  left JOIN TBL_BRANCH tb with (nolock) on tb.row_id  =lr.lr_to2branch                    
  left JOIN vw_address_all fd with (nolock) on fb.br_primary_add2address   =fd.row_id                                                                              
  left JOIN vw_address_all td with (nolock) on tb.br_primary_add2address   =td.row_id    
  left join TBL_GDM_DETAILS gdmd with(nolock) on lr.row_id=gdmd.lr_dispatched2lr_head     
  left join tbl_gdm_head gdmh with(nolock) on gdmh.row_id=gdmd.gdm_det2gdm_head                        
                                                                              
   left join TBL_LHS_DET lhsdet with(nolock) on lhsdet.lhs_gdm2gdm_head=gdmh.row_id                      
                    
left join TBL_LHS_HEAD lhs with(nolock)   on lhsdet.lhs_det2lhs_head=lhs.row_id    
left join TBL_VEHICLE_MASTER v with (nolock) on v.row_id=lhs.veh_no2vehicle_master             
  left join tbl_bus_cust ven with (nolock) on  ven.row_id=lhs.lhs_veh_vendor2bus_cust    
  LEFT  JOIN (                    
                           
    
SELECT   L.row_id  as row_id                                                    
 FROM dbo.TBL_LR_HEAD AS l with (nolock) INNER JOIN  dbo.TBL_BUS_CUST AS cr  with (nolock)  ON l.lr_cor2bc_cust = cr.row_id                                            
 left outer join TBL_POD_DETAILS pod with(nolock) on pod.pod_lr2lr_head=l.row_id                        
 left outer join TBL_APP_LIST_ELM pods with(nolock) on pod.pod_status2app_elm=pods.row_id                        
 left outer join TBL_APP_LIST_ELM dm on dm.row_id=l.lr_ops_status2app_elm                       
 where isnull(pod.del_date,'')<>'1900-01-01 00:00:00.000'      
 union all    
    
 select lr_dispatched2lr_head as row_id    
 from tbl_lar_details lard inner join     
tbl_gdm_details gdt with (nolock) on gdt.row_id = lar_details2gdm_details    
--where --deliverydate is not null  and deliverydate <> '1900-01-01 00:00:00.000'    
                                 
                                   
  ) DelGC  on  DelGC.row_id = lr.row_id                    
                    
                                                
 LEFT JOIN tbl_EWAYBILLNOS e on lrs.eway_bill_no = e.ewaybillNo                                                   
 LEFT JOIN TBL_STATEWISEUSERDATA st  on st.TRASPORTERID = e.transporterId    --and   st.company2bus_acc=  lr.lr_created_for2account                                                  
  WHERE                                                                 
                                                               
   lr.creation_dt >'2025-04-01'          
      
        
         
                               
 and len(isnull(lrs.eway_bill_no ,'')) >=10                                                            
                                                             
 and  DelGC.row_id is null                                               
                                               
 and                        
 (                        
   e.ValidUptoDate <> '0001-01-01 00:00:00.0000000'  and                      
  CONVERT(DATE,e.ValidUptoDate ) < CONVERT(DATE, @billdate, 103)                                 
   )     
    
   order by e.ValidUptoDate desc    
    end                          
   else if @Status=2  ---  expiring today    
   begin    
  SELECT  distinct  isnull(acc.name,'') as Company,  fd.state_name as State,fb.branch_name  as Branch  ,    
lr.lr_id as [CN NO],lr.creation_dt as [CN Date],p.cust_name as [Customer] , lrs.eway_bill_no as EwayBillNO, e.ValidUptoDate ExpiryDate     
,v.rto_no  VehicleNo,lhs.driver_name [Driver Name],lhs.driver_contact as [Driver No],ven.Cust_name as [Broker],ven.cell_no as [Broker No]                
    FROM                   
   tbl_lr_head lr with (nolock)      
   left join tbl_bus_cust p  with (nolock) on p.row_id=lr.lr_billingparty2bc_cust                                                               
  left join TBL_LR_ewaybills lrs with (nolock) on lr.row_id = lrs.lr_id2lr_head                                                                                 
 left join TBL_BUS_ACC acc with (nolock) on acc.row_id = lr.lr_created_for2account                                                                                 
  left JOIN TBL_BRANCH fb with (nolock) on fb.row_id  =lr.lr_frm2branch         
  left JOIN TBL_BRANCH tb with (nolock) on tb.row_id  =lr.lr_to2branch                    
  left JOIN vw_address_all fd with (nolock) on fb.br_primary_add2address   =fd.row_id                                                                              
  left JOIN vw_address_all td with (nolock) on tb.br_primary_add2address   =td.row_id    
  left join TBL_GDM_DETAILS gdmd with(nolock) on lr.row_id=gdmd.lr_dispatched2lr_head     
  left join tbl_gdm_head gdmh with(nolock) on gdmh.row_id=gdmd.gdm_det2gdm_head                        
                                                                              
   left join TBL_LHS_DET lhsdet with(nolock) on lhsdet.lhs_gdm2gdm_head=gdmh.row_id                      
                    
left join TBL_LHS_HEAD lhs with(nolock)   on lhsdet.lhs_det2lhs_head=lhs.row_id    
left join TBL_VEHICLE_MASTER v with (nolock) on v.row_id=lhs.veh_no2vehicle_master             
  left join tbl_bus_cust ven with (nolock) on  ven.row_id=lhs.lhs_veh_vendor2bus_cust    
  LEFT  JOIN (                    
                           
    
SELECT   L.row_id  as row_id                                                    
 FROM dbo.TBL_LR_HEAD AS l with (nolock) INNER JOIN  dbo.TBL_BUS_CUST AS cr  with (nolock)  ON l.lr_cor2bc_cust = cr.row_id                                            
 left outer join TBL_POD_DETAILS pod with(nolock) on pod.pod_lr2lr_head=l.row_id                        
 left outer join TBL_APP_LIST_ELM pods with(nolock) on pod.pod_status2app_elm=pods.row_id                        
 left outer join TBL_APP_LIST_ELM dm on dm.row_id=l.lr_ops_status2app_elm                       
 where isnull(pod.del_date,'')<>'1900-01-01 00:00:00.000'      
 union all    
    
 select lr_dispatched2lr_head as row_id    
 from tbl_lar_details lard inner join     
tbl_gdm_details gdt with (nolock) on gdt.row_id = lar_details2gdm_details    
--where deliverydate is not null  and deliverydate <> '1900-01-01 00:00:00.000'    
                             
                                   
  ) DelGC  on  DelGC.row_id = lr.row_id                    
                    
                                                
 LEFT JOIN tbl_EWAYBILLNOS e on lrs.eway_bill_no = e.ewaybillNo                                                   
 LEFT JOIN TBL_STATEWISEUSERDATA st  on st.TRASPORTERID = e.transporterId    --and   st.company2bus_acc=  lr.lr_created_for2account                                                  
  WHERE                                                                 
                                                               
   lr.creation_dt >'2024-01-01'          
      
        
         
                               
 and len(isnull(lrs.eway_bill_no ,'')) >=10                                                            
                                                             
 and  DelGC.row_id is null                                               
 and                        
 (                        
 --CONVERT(DATE,e.ValidUptoDate ) ='0001-01-01 00:00:00.0000000'   or                        
  CONVERT(DATE,e.ValidUptoDate ) = (case when CONVERT (TIME, CURRENT_TIMESTAMP) < CONVERT (TIME, '08:00:00.00') then CAST((dateadd(day,-1,getdate())) as date)                                  
   else  CAST(getdate() as date) end                                  
   ) )--- if sp execute after 12 mid night then current date -1  else current date    
   end 
   else if @Status=4
   begin
		select * from tbl_EWAYBILLNOS where cast(CREATEDATE as Date)  = cast(@BillDate as Date) 
		order by CREATEDATE
   end
   else    
   begin                       
                             
 SELECT  distinct  isnull(bc.name,'') as Company,  st.state_name as State,fb.branch_name  as Branch  ,    
lr.lr_id as [CN NO],lr.creation_dt as [CN Date],p.cust_name as [Customer] , ew.eway_bill_no as EwayBillNO    
,v.rto_no  VehicleNo,l.driver_name [Driver Name],l.driver_contact as [Driver No],ven.Cust_name as [Broker],ven.cell_no as [Broker No] ,    
ew.reason,EW.entry_date as [ExtensionDate]                
   FROM TBL_EWAYBILL_EXTENSION_LOG EW                         
 left JOIN TBL_LR_HEAD LR ON LR.row_id = EW.lr2lr_head     
  left join tbl_bus_cust p  with (nolock) on p.row_id=lr.lr_billingparty2bc_cust                                                               
   left JOIN TBL_BRANCH fb with (nolock) on fb.row_id  =lr.lr_frm2branch     
 left join tbl_gdm_details gd on  gd.lr_dispatched2lr_head = lr.row_id        
 left join tbl_lhs_det ld on ld.lhs_gdm2gdm_head=gd.gdm_det2gdm_head        
 left join tbl_lhs_head l on l.row_id=ld.lhs_det2lhs_head        
 left join tbl_vehicle_master v on v.row_id=l.veh_no2vehicle_master        
 left join tbl_branch b on b.row_id=LR.lr_frm2branch                        
 left JOIN TBL_BUS_ACC BC ON BC.row_id = EW.company2bus_cust                          
 left JOIN TBL_STATE ST ON ST.row_id = EW.state2state                          
  left join tbl_bus_cust ven with (nolock) on  ven.row_id=l.lhs_veh_vendor2bus_cust    
                              
                         
 where cast(EW.entry_date as date) = cast(@BillDate as Date)                         
                       
 and EW.state2state in (SELECT [VAL] FROM dbo.[fn_String_To_Table](@State,',',1) )                         
 and isnull(EW.EwaybillStatus,0) = @Status                           
  end                        
                        
END 
GO

