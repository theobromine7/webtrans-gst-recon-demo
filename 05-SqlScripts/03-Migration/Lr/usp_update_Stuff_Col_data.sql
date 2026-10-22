Create proc [dbo].[usp_update_Stuff_Col_data]                
(                
 @sDoc_Type varchar(200),                
 @nDoc_Row_id Int                
)                
as                
begin                
 IF(@sDoc_Type='LHS')                
 BEGIN            
       
  print 'update_Stuff_Col_data1'  
  ;with cte as (            
          
  select distinct hl.row_id Lhs_Row_Id,  
   STUFF((SELECT distinct ', ' + lh.lr_id from TBL_LHS_DET ld with(nolock)   
   inner join  TBL_LR_HEAD lh with(nolock) on lh.row_id=ld.row_id2lr_head                                                                                              
  WHERE ld.lhs_det2lhs_head=hl.row_id                                                                                               
  FOR XML PATH(''), TYPE                                                                                              
  ).value('.', 'NVARCHAR(MAX)'),1,2,'') Lr_Id  ,                                                  
                                                  
  STUFF((SELECT distinct ', ' + CustLoc.location                                                  
  from TBL_LHS_DET ld with(nolock) inner join  TBL_LR_HEAD lh with(nolock) on lh.row_id=ld.row_id2lr_head                                                    
  inner join tbl_location CustLoc with(nolock) On CustLoc.row_id=lh.location2location                                                                                            
  WHERE ld.lhs_det2lhs_head=hl.row_id                                                                                               
  FOR XML PATH(''), TYPE                                                                                              
  ).value('.', 'NVARCHAR(MAX)'),1,2,'') Location ,                                                   
          
  STUFF((SELECT distinct ', ' + CorCust.cust_name                                                  
  from TBL_LHS_DET ld with(nolock)                                                  
  inner join TBL_LR_HEAD lh with(nolock) on lh.row_id=ld.row_id2lr_head                                                  
  inner join tbl_bus_cust CorCust with(nolock) On CorCust.row_id=lh.lr_cor2bc_cust                                                                                            
  WHERE ld.lhs_det2lhs_head=hl.row_id                                                                                               
  FOR XML PATH(''), TYPE                                                                                              
  ).value('.', 'NVARCHAR(MAX)'),1,2,'') Consignor       
  ,  STUFF((SELECT distinct ', ' + ConCust.cust_name                                                  
  from TBL_LHS_DET ld with(nolock)                                                  
  inner join TBL_LR_HEAD lh with(nolock) on lh.row_id=ld.row_id2lr_head                                                  
  inner join tbl_bus_cust ConCust with(nolock) On ConCust.row_id=lh.lr_con2bc_cust                                                                                            
  WHERE ld.lhs_det2lhs_head=hl.row_id                                                                                               
  FOR XML PATH(''), TYPE                                                                                              
  ).value('.', 'NVARCHAR(MAX)'),1,2,'') Consignee                                                                                             
  from tbl_lhs_head hl with(nolock)                                                   
  WHERE hl.row_id =@nDoc_Row_id            
  )update lh             
  set lh.stf_lr_id =c.Lr_Id,            
  lh.stf_Cust_location=c.Location       
  ,lh.stf_consignor=c.Consignor        
  ,lh.stf_consignee=c.Consignee         
  from TBL_LHS_HEAD lh inner join             
  cte c on c.Lhs_Row_Id=lh.row_id;            
  ------------------------------------------------------------------------------------  
      print 'update_Stuff_Col_data2'              
   update ih                
   SET   ih.rpt_VehNo     =vm.rto_no ,                
   ih.rpt_VehType     =vtt.type_id,                 
   ih.rpt_VehCapacity    =vtt.carry_capacity ,                
   ih.rpt_VehLength    =vtt.length ,                
   ih.rpt_VehBreadth    =vtt.widht ,                
   ih.rpt_VehHeight    =vtt.height,                
   ih.rpt_VehVolume   = isnull(vtt.length,0) * isnull(vtt.widht,0) * isnull(vtt.height,0)                
   from TBL_INDENT_HEAD ih inner join  TBL_VEHICLE_MASTER vm with(nolock) on vm.row_id=ih.lr_vehicle2vehicle                                                                                
    LEFT join TBL_VEHICLE_TYPE vtt with(nolock) on vtt.row_id=ih.lr_vehicle_type2app_elm      
 inner join TBL_LR_HEAD lh with(nolock) on ih.row_id=lh.indentid2Indent_Head  
  inner join TBL_LHS_DET ld with(nolock)  on lh.row_id=ld.row_id2lr_head                
  WHERE ld.lhs_det2lhs_head=@nDoc_Row_id;   
  print 'update_Stuff_Col_data3'  
    update lh                
   SET   lh.rpt_VehNo     =vm.rto_no ,                
   lh.rpt_VehType     =vtt.type_id,                 
   lh.rpt_VehCapacity    =vtt.carry_capacity ,                
   lh.rpt_VehLength    =vtt.length ,                
   lh.rpt_VehBreadth    =vtt.widht ,                
   lh.rpt_VehHeight    =vtt.height,                
   lh.rpt_VehVolume   = isnull(vtt.length,0) * isnull(vtt.widht,0) * isnull(vtt.height,0)                
   from  TBL_LR_HEAD lh with(nolock)    
  inner join TBL_LHS_DET ld with(nolock)  on lh.row_id=ld.row_id2lr_head    
   inner join  TBL_VEHICLE_MASTER vm with(nolock) on vm.row_id=lh.lr_vehicle2vehicle                                                                                
    LEFT join TBL_VEHICLE_TYPE vtt with(nolock) on vtt.row_id=lh.lr_vehicle_type2app_elm      
   
               
  WHERE ld.lhs_det2lhs_head=@nDoc_Row_id;   
  -----------------------------------------------------------------------------       
     print 'update_Stuff_Col_data4'     
 END                    
 IF(@sDoc_Type='INDENT')                
 BEGIN                
  ;with cte As(                 
    select   c1.row_id,                                 
    sum(isnull(ld.item_act_wt,0)) as 'rpt_ActualShipmentWeight',                                                    
    sum(isnull(ld.invoice_amt,0))   as rpt_InvAmt,                 
                                                         
    REPLACE(                                                      
    STUFF( (SELECT ', ' + convert(varchar(100), dl.item_desc, 120)                                                                 
    from TBL_INDENT_DETAILS dl with (nolock)                                                                             
    where dl.lr_details2lr_head=c1.row_id                                                                                 
    group by dl.item_desc FOR XML PATH (''))  , 1, 1, ''),                                                      
    '&amp;','&')  AS rpt_ItemDesc,                                                       
                                         
    REPLACE(                                                      
    STUFF( (SELECT ', ' + convert(varchar(100), la.name, 120)                                                                       
    from TBL_INDENT_DETAILS dl with (nolock)                                                       
    LEFT OUTER JOIN  dbo.TBL_APP_LIST_ELM  la with (nolock) ON dl.lr_pkg_type2app_elm= la.row_id                                                                                 
    where dl.lr_details2lr_head=c1.row_id                                                                                  
    group by la.name FOR XML PATH (''))  , 1, 1, ''),                                                      
    '&amp;','&') as rpt_TypeOfPackage,                
                             
    REPLACE(                                                      
    STUFF( (SELECT ', ' + cast(dl.invoice_no as varchar(100) )                                                                                 
    from TBL_INDENT_DETAILS dl with (nolock)                                                                             
    where dl.lr_details2lr_head=c1.row_id                                                                                  
    group by dl.invoice_no FOR XML PATH (''))  , 1, 1, ''),                                                      
    '&amp;','&')  as rpt_SupInvNo,                                                                                
                                                         
    Stuff((SELECT ', ' + Cast(dl.item_qty AS VARCHAR(400))                                                                       
    FROM   TBL_INDENT_DETAILS dl WITH (nolock)                               
    WHERE  dl.lr_details2lr_head = c1.row_id                                                                       
    ORDER  BY dl.row_id                               
    FOR xml path ('')), 1, 1, '') as rpt_Packates,                                                                       
                                                             
    Stuff((SELECT ', ' + Cast(dl.pieces AS VARCHAR(400))                                                                       
    FROM   TBL_INDENT_DETAILS dl WITH (nolock)                                                                       
    WHERE  dl.lr_details2lr_head = c1.row_id                                             
    ORDER  BY dl.row_id                                                                       
    FOR xml path ('')), 1, 1, '') as rpt_RecQty,                                                        
                                                      
    max(isnull(ld.item_length,0)) as rpt_CargoLength,                                                      
    max(isnull(ld.item_width,0)) as rpt_CargoBreadth,                                                                                
    max(isnull(ld.item_height,0)) as rpt_CargoHeight,                                                                                
                                                        
    Stuff((SELECT ', '+ CONVERT(VARCHAR(100), dl.eway_bill_no, 120)                                                                       
    FROM   TBL_INDENT_DETAILS dl WITH (nolock)                
    WHERE  dl.lr_details2lr_head = c1.row_id                                                                       
    ORDER  BY dl.row_id                                                  
    FOR xml path ('')), 1, 1, '') rpt_EwayBillNo,                                                      
                                                                              
    (SELECT TOP 1 Cast(Format (dl.eway_bill_date, 'dd/MM/yyyy ') AS VARCHAR(400))                                                                       
    FROM   TBL_INDENT_DETAILS dl WITH (nolock)                                                               
    WHERE  dl.lr_details2lr_head = c1.row_id                                                                       
    ORDER  BY dl.row_id) as  rpt_EwayBilDate,                                                                       
                                                          
    (SELECT TOP 1 Cast(Format (dl.eway_bill_validupto, 'dd/MM/yyyy ') AS VARCHAR(400))                                                                       
    FROM   TBL_INDENT_DETAILS dl WITH (nolock)                                                         
    WHERE  dl.lr_details2lr_head = c1.row_id                                                                       
    ORDER  BY dl.row_id)as rpt_EwayBIllExpDate,                
                          
    vm.rto_no rpt_VehNo,                
                      
    vtt.type_id as 'rpt_VehType',                                                                                
    vtt.carry_capacity as 'rpt_VehCapacity',                                                                                
    vtt.length as 'rpt_VehLength',                                                                                
    vtt.widht as 'rpt_VehBreadth',                                                                                
    vtt.height as 'rpt_VehHeight',                
    isnull(vtt.length,0) * isnull(vtt.widht,0) * isnull(vtt.height,0)  as 'rpt_VehVolume'                                                                                              
    from TBL_INDENT_HEAD c1 with(nolock)                                                        
    INNER join TBL_INDENT_DETAILS ld with (nolock) on ld.lr_details2lr_head=c1.row_id                
    LEFT join TBL_VEHICLE_MASTER vm with(nolock) on vm.row_id=c1.lr_vehicle2vehicle                                                                                
    LEFT join TBL_VEHICLE_TYPE vtt with(nolock) on vtt.row_id=c1.lr_vehicle_type2app_elm                     
    WHERE c1.row_id=@nDoc_Row_id                                                                  
    group by c1.row_id,vtt.type_id ,vtt.carry_capacity  ,vtt.length ,vtt.widht ,vtt.height,vm.rto_no                
     )                 
   update ih                
   SET                
   ih.rpt_ActualShipmentWeight=c.rpt_ActualShipmentWeight,          
   ih.rpt_InvAmt     =c.rpt_InvAmt ,                
   ih.rpt_ItemDesc     =c.rpt_ItemDesc,                 
   ih.rpt_TypeOfPackage   =c.rpt_TypeOfPackage ,                
   ih.rpt_SupInvNo     =c.rpt_SupInvNo ,                
   ih.rpt_Packates     =c.rpt_Packates ,                
   ih.rpt_RecQty     =c.rpt_RecQty ,                
   ih.rpt_CargoLength    =c.rpt_CargoLength ,                
   ih.rpt_CargoBreadth    =c.rpt_CargoBreadth ,                
   ih.rpt_CargoHeight    =c.rpt_CargoHeight ,                
   ih.rpt_EwayBillNo    =c.rpt_EwayBillNo ,                
   ih.rpt_EwayBilDate    =c.rpt_EwayBilDate,                 
   ih.rpt_EwayBIllExpDate   =c.rpt_EwayBIllExpDate ,                
   ih.rpt_VehNo     =c.rpt_VehNo ,                
   ih.rpt_VehType     =c.rpt_VehType,                 
   ih.rpt_VehCapacity    =c.rpt_VehCapacity ,                
   ih.rpt_VehLength    =c.rpt_VehLength ,                
   ih.rpt_VehBreadth    =c.rpt_VehBreadth ,                
   ih.rpt_VehHeight    =c.rpt_VehHeight ,                
   ih.rpt_VehVolume    =c.rpt_VehVolume                
   from TBL_INDENT_HEAD ih inner join cte c on c.row_id=ih.row_id;                
                
 END                
 IF(@sDoc_Type='LR')                
 BEGIN                
             
   ;with cte as(                
    select   c1.row_id,              
    sum(isnull(ld.item_act_wt,0)) as 'rpt_ActualShipmentWeight',                                                    
    sum(isnull(ld.invoice_amt,0))   as rpt_InvAmt,                                     
                                                         
    REPLACE(                                                      
    STUFF( (SELECT ', ' + convert(varchar(100), dl.item_desc, 120)                                                                 
    from TBL_LR_DETAILS dl with (nolock)                                                                             
    where dl.lr_details2lr_head=c1.row_id                                                                                 
    group by dl.item_desc FOR XML PATH (''))  , 1, 1, ''),                                                      
    '&amp;','&')  AS rpt_ItemDesc,                                                       
                                         
    REPLACE(                                                      
    STUFF( (SELECT ', ' + convert(varchar(100), la.name, 120)                                                                       
    from TBL_LR_DETAILS dl with (nolock)                                                       
    LEFT OUTER JOIN  dbo.TBL_APP_LIST_ELM  la with (nolock) ON dl.lr_pkg_type2app_elm= la.row_id                                                                                 
    where dl.lr_details2lr_head=c1.row_id                                                                                  
    group by la.name FOR XML PATH (''))  , 1, 1, ''),                                                      
    '&amp;','&') as rpt_TypeOfPackage,                
                                                         
    REPLACE(                                                      
    STUFF( (SELECT ', ' + cast(dl.invoice_no as varchar(100) )                                                                                 
    from TBL_LR_DETAILS dl with (nolock)                                                                             
where dl.lr_details2lr_head=c1.row_id                                                                                  
    group by dl.invoice_no FOR XML PATH (''))  , 1, 1, ''),                                                      
    '&amp;','&')  as rpt_SupInvNo,                                                                                
                                              
    Stuff((SELECT ', ' + Cast(dl.item_qty AS VARCHAR(400))                                                                       
    FROM   TBL_LR_DETAILS dl WITH (nolock)                               
    WHERE  dl.lr_details2lr_head = c1.row_id                                                                       
    ORDER  BY dl.row_id                                   
    FOR xml path ('')), 1, 1, '') as rpt_Packates,                                                                       
                                                             
    Stuff((SELECT ', ' + Cast(dl.pieces AS VARCHAR(400))                                                                       
    FROM   TBL_LR_DETAILS dl WITH (nolock)                                                                       
    WHERE  dl.lr_details2lr_head = c1.row_id                                             
    ORDER  BY dl.row_id                                                                       
    FOR xml path ('')), 1, 1, '') as rpt_RecQty,                                                        
                                                      
    max(isnull(ld.item_length,0)) as rpt_CargoLength,                                                      
    max(isnull(ld.item_width,0)) as rpt_CargoBreadth,                                                                                
    max(isnull(ld.item_height,0)) as rpt_CargoHeight,                                                                                
                                                        
    Stuff((SELECT ', '+ CONVERT(VARCHAR(100), dl.eway_bill_no, 120)                                                                       
    FROM   tbl_lr_details dl WITH (nolock)                                                                       
    WHERE  dl.lr_details2lr_head = c1.row_id                                                                       
    ORDER  BY dl.row_id                                                  
    FOR xml path ('')), 1, 1, '') rpt_EwayBillNo,                                                      
                      
    (SELECT TOP 1 Cast(Format (dl.eway_bill_date, 'dd/MM/yyyy ') AS VARCHAR(400))                                                                       
 FROM   tbl_lr_details dl WITH (nolock)                                                               
    WHERE  dl.lr_details2lr_head = c1.row_id                                                                       
    ORDER  BY dl.row_id) as  rpt_EwayBilDate,                                                                       
                           
    (SELECT TOP 1 Cast(Format (dl.eway_bill_validupto, 'dd/MM/yyyy ') AS VARCHAR(400))     
    FROM   tbl_lr_details dl WITH (nolock)                                                         
    WHERE  dl.lr_details2lr_head = c1.row_id                                                                       
    ORDER  BY dl.row_id)as rpt_EwayBIllExpDate ,                
                    
    vm.rto_no rpt_VehNo,                
       vtt.type_id as 'rpt_VehType',                                                                                
    vtt.carry_capacity as 'rpt_VehCapacity',                                                                                
    vtt.length as 'rpt_VehLength',                                                                                
    vtt.widht as 'rpt_VehBreadth',                                                                                
    vtt.height as 'rpt_VehHeight',                
                    
    isnull(vtt.length,0) * isnull(vtt.widht,0) * isnull(vtt.height,0)  as 'rpt_VehVolume'                                                            
                                                      
    from TBL_LR_HEAD c1 with(nolock)                                                         
    INNER join TBL_Lr_DETAILS ld  with (nolock) on ld.lr_details2lr_head=c1.row_id                 
    LEFT join TBL_VEHICLE_MASTER vm  with(nolock) on vm.row_id=c1.lr_vehicle2vehicle                                                                                
    LEFT join TBL_VEHICLE_TYPE vtt   with(nolock) on vtt.row_id=c1.lr_vehicle_type2app_elm                                                                      
    where c1.row_id =@nDoc_Row_id                                                                               
    group by c1.row_id,vtt.type_id ,vtt.carry_capacity  ,vtt.length ,vtt.widht ,vtt.height,vm.rto_no                
     )                 
   update ih                
   SET                
   ih.rpt_ActualShipmentWeight=c.rpt_ActualShipmentWeight,                 
   ih.rpt_InvAmt     =c.rpt_InvAmt ,                
   ih.rpt_ItemDesc     =c.rpt_ItemDesc,                 
   ih.rpt_TypeOfPackage   =c.rpt_TypeOfPackage ,                
   ih.rpt_SupInvNo     =c.rpt_SupInvNo ,                
   ih.rpt_Packates     =c.rpt_Packates ,                
   ih.rpt_RecQty     =c.rpt_RecQty ,                
   ih.rpt_CargoLength    =c.rpt_CargoLength ,                
   ih.rpt_CargoBreadth    =c.rpt_CargoBreadth ,                
   ih.rpt_CargoHeight    =c.rpt_CargoHeight ,                
   ih.rpt_EwayBillNo    =c.rpt_EwayBillNo ,                
   ih.rpt_EwayBilDate    =c.rpt_EwayBilDate,                 
   ih.rpt_EwayBIllExpDate   =c.rpt_EwayBIllExpDate ,                
   ih.rpt_VehNo     =c.rpt_VehNo ,                
   ih.rpt_VehType     =c.rpt_VehType,                 
   ih.rpt_VehCapacity    =c.rpt_VehCapacity ,                
   ih.rpt_VehLength    =c.rpt_VehLength ,                
   ih.rpt_VehBreadth    =c.rpt_VehBreadth ,                
   ih.rpt_VehHeight    =c.rpt_VehHeight ,                
   ih.rpt_VehVolume    =c.rpt_VehVolume                
   from TBL_LR_HEAD ih inner join cte c on c.row_id=ih.row_id;           
            
      ;with cte1 as (     select distinct hl.row_id Lr_Row_Id,                
  STUFF((SELECT distinct ', ' + lhsh.lhs_no+'/'+isnull(larh.lar_numer,'') from TBL_LHS_HEAD lhsh with(nolock) join TBL_LHS_DET lhsd with(nolock)       
 on lhsh.row_id=lhsd.lhs_det2lhs_head         
  left outer join TBL_LAR_DETAILS lard with(nolock) on lard.lar_details2lhs_head=lhsd.lhs_det2lhs_head      
 and lard.lar_details2lhs_details=lhsd.row_id      
 and lard.lar_details2lR_head=lhsd.row_id2lr_head      
 left outer join tbl_lar_head larh with(nolock) on lard.lar_details2lar_head=larh.row_id                                                                                          
  WHERE lhsd.row_id2lr_head=hl.row_id                                                                                               
  FOR XML PATH(''), TYPE                                                                                
  ).value('.', 'NVARCHAR(MAX)'),1,2,'') Lhs_Id                                  
        
  from TBL_LR_HEAD hl with(nolock)                                                   
   WHERE hl.row_id =@nDoc_Row_id            
  )        
 -- select * from cte1      
   update lrh set lrh.rpt_LhsLarNo=c.Lhs_Id            
  from TBL_LR_HEAD lrh inner join             
  cte1 c on c.Lr_Row_Id=lrh.row_id;       
      
  DECLARE @nIndent_Row_Id1 Int=0;          
  select  distinct @nIndent_Row_Id1=lh.indentid2Indent_Head            
  from   TBL_LR_HEAD lh  with(nolock)                                                                                   
  --inner join TBL_INDENT_HEAD ih with(nolock) on ih.row_id=lh.indentid2Indent_Head          
  WHERE lh.row_id=@nDoc_Row_id;            
             
          
   EXEC usp_update_Stuff_Col_data 'INDENT',@nIndent_Row_Id1;                
 END                 
    IF(@sDoc_Type='LAR')                
 BEGIN        
     print 'no updation required for lr and indent'    
 -- DECLARE @TempTable1 TABLE(ID INT IDENTITY(1,1),indent_row_id int,lr_row_id int);          
 -- INSERT INTO @TempTable1          
 -- select distinct ih.row_id ,lh.row_id           
 -- from TBL_LHS_DET ld with(nolock)                                                   
 -- inner join TBL_LR_HEAD lh with(nolock) on lh.row_id=ld.row_id2lr_head                                                   
 -- inner join tbl_location CustLoc with(nolock) On CustLoc.row_id=lh.location2location                                                                                            
 -- inner join TBL_INDENT_HEAD ih with(nolock) on ih.row_id=lh.indentid2Indent_Head          
 -- WHERE ld.lhs_det2lhs_head=@nDoc_Row_id;            
           
 --DECLARE @count1 INT=0,@StartCntr1 INT=1;          
 --Select @count1 = count(*) from @TempTable1;          
           
 --WHILE(@StartCntr1<= @count1)          
 --BEGIN          
 --    DECLARE @nIndent_Row_Id2 Int=0,@nLr_Row_Id1 Int=0;          
               
 --    select @nIndent_Row_Id2=t.indent_row_id,@nLr_Row_Id1=t.lr_row_id       
 --    from @TempTable1 t where ID=@StartCntr1;          
          
 --    EXEC usp_update_Stuff_Col_data 'INDENT',@nIndent_Row_Id2;          
 --    EXEC usp_update_Stuff_Col_data 'LR',@nLr_Row_Id1;          
          
 --    SET @StartCntr1 = @StartCntr1 + 1;          
 --END;        
 end               
END                
--usp_update_Stuff_Col_data 'INDENT',268436143                
--usp_update_Stuff_Col_data 'LR',268436396                
--usp_update_Stuff_Col_data 'LHS',268436396 