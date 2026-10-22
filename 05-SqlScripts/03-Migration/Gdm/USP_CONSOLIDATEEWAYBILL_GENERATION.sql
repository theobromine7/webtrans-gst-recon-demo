   if exists(select 1 from sys.objects where lower(name) = 'USP_CONSOLIDATEEWAYBILL_GENERATION' and type = 'P')
begin
   drop procedure USP_CONSOLIDATEEWAYBILL_GENERATION;
end
    
 -- exec USP_CONSOLIDATEEWAYBILL_GENERATION @DOCTYPE='GDM', @ROW_ID='809472353',@BRANCH_ROW_ID='268435724'                                              
CREATE PROCEDURE USP_CONSOLIDATEEWAYBILL_GENERATION                 
@DOCTYPE varchar(50),                                                                         
@ROW_ID  nvarchar(50),                                                                                            
@BRANCH_ROW_ID  nvarchar(50),                      
@COMPANY_ROW_ID varchar(50)=null,                    
@DEPT_ROW_ID varchar(50)=null                                                                                               
AS                                                                                             
BEGIN          
declare @BranchName varchar(50);    
select @BranchName = branch_name from TBL_BRANCH with (nolock) where row_id = @BRANCH_ROW_ID    
                                                                                      
  if (@DOCTYPE='GDM')                    
  begin                                             
  ;                                                                                   
 with lr_det as(                                                                                           
 SELECT distinct lre .eway_bill_no,TBL_VEHICLE_MASTER.rto_no,TBL_GDM_HEAD.gdm_id as doc_id,    
  convert(varchar(10),TBL_GDM_HEAD.create_date,103) as create_date,                                                                                          
  TBL_GDM_HEAD.row_id,s.State_code,s.state_name,gbf.branch_name   ,                                                
  su.id as staterowid   , l.row_id as LrRowID,l.lr_id as LrID,                
   l.lr_created_for2account,l.lr_created2bus_dept as DeptRowId,                    
   l.lr_id                                                                                         
 FROM TBL_GDM_DETAILS         with (nolock)                                        
INNER join tbl_lr_head l with (nolock) on l.row_id =TBL_GDM_DETAILS.lr_dispatched2lr_head                                                   
inner join tbl_lr_ewaybills  lre  with(nolock) on lre. lr_id2lr_head=l.row_id                                                
INNER join TBL_GDM_HEAD with (nolock) on TBL_GDM_HEAD.row_id =TBL_GDM_DETAILS.gdm_det2gdm_head                                                                                             
INNER JOIN TBL_BRANCH with (nolock) on TBL_BRANCH.row_id  =l.lr_created_at2branch                                                                      
INNER JOIN TBL_BRANCH gbf with (nolock) on gbf.row_id  =TBL_GDM_HEAD.gdm_create2branch                                                                      
                                                                    
                                                                                                      
INNER JOIN TBL_ADDRESS with (nolock) on TBL_BRANCH.br_primary_add2address   =TBL_ADDRESS.row_id                                                                                              
INNER JOIN TBL_STATE s with (nolock) on s.row_id  =TBL_ADDRESS.address2state                 
inner join TBL_STATEWISEUSERDATA su with (nolock) on  s.row_id =su.STATEROW_ID and l.lr_created2bus_dept=su.dept_row_id and  l.lr_created_for2account= su.company2bus_acc                                                                                      
  
INNER JOIN TBL_VEHICLE_MASTER with (nolock)  on TBL_VEHICLE_MASTER.row_id  =TBL_GDM_HEAD.gdm_vehicle2vehicle                                                                                            
WHERE    
len(lre.eway_bill_no)>10 and  
EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@ROW_ID,',',1) WHERE [val] = TBL_GDM_HEAD.row_id)                                                                                             
AND TBL_GDM_HEAD.gdm_create2branch =@BRANCH_ROW_ID               
 )                                               
                                              
 select * from lr_det                                   
 where  lr_det.lr_id not in (    select rtrim(ltrim(item)) from dbo.SplitString(                                                
 (select top 1 right(lr_nos, 1000) from TBL_EXEMPTED_PARTB_FOR_LR ) ,',')                                  
 )                                               
 end                    
 else if (@DOCTYPE='TEMPOSHEET')                    
 begin                    
 SELECT distinct lre.eway_bill_no,TBL_VEHICLE_MASTER.rto_no,TBL_TEMPOSHEET_HEAD.temposheet_no as  doc_id,convert(varchar(10),TBL_TEMPOSHEET_HEAD.tdate,103) as create_date,                                                              
 TBL_TEMPOSHEET_HEAD.row_id,s.State_code,s.state_name,@BranchName as branch_name , l.lr_created_for2account as lr_created_for2account,                     
 l.lr_created2bus_dept as DeptRowId,   l.row_id as LrRowID,l.lr_id as LrID,                        
  su.id as staterowid                      
                  
                                                                
 FROM TBL_TEMPOSHEET_DET                                                                
INNER join tbl_lr_head l with (nolock) on l.row_id =TBL_TEMPOSHEET_DET.ts_det2lr_head                     
inner join tbl_lr_ewaybills  lre  with(nolock) on lre. lr_id2lr_head=l.row_id                                                                  
INNER join TBL_TEMPOSHEET_HEAD with (nolock) on TBL_TEMPOSHEET_HEAD.row_id =TBL_TEMPOSHEET_DET.ts_det2ts_head                                                                 
INNER JOIN TBL_BRANCH with (nolock) on TBL_BRANCH.row_id  =l.lr_created_at2branch                                            
                                                                            
INNER JOIN TBL_ADDRESS with (nolock) on TBL_BRANCH.br_primary_add2address   =TBL_ADDRESS.row_id                                                                  
INNER JOIN TBL_STATE s with (nolock) on s.row_id  =TBL_ADDRESS.address2state                  
inner join TBL_STATEWISEUSERDATA su with (nolock) on  s.row_id =su.STATEROW_ID and l.lr_created2bus_dept=su.dept_row_id and  l.lr_created_for2account= su.company2bus_acc                                                                                     
   
   
                                                                
INNER JOIN TBL_VEHICLE_MASTER with (nolock)  on TBL_VEHICLE_MASTER.row_id  =TBL_TEMPOSHEET_HEAD.ts_vehicle2vehicle                                                                
WHERE                          
 len(lre.eway_bill_no)>10                                                                 
AND                          
 EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@ROW_ID,',',1) WHERE [val] = TBL_TEMPOSHEET_HEAD.row_id)                                                                 
AND TBL_TEMPOSHEET_HEAD.ts_from2branch =@BRANCH_ROW_ID                                                  
   and  l.lr_id not in (    select rtrim(ltrim(item)) from dbo.SplitString(                                                  
 (select top 1 right(lr_nos, 1000) from TBL_EXEMPTED_PARTB_FOR_LR ) ,',')                                    
 )                                                        
                                                 
                         
 end                      
                     
 else if (@DOCTYPE='STOCKTRANSFER')                    
 begin                    
 SELECT distinct eway .eway_bill_no,TBL_VEHICLE_MASTER.rto_no,TBL_TRANSFER_HEAD.transferno as doc_id,convert(varchar(10),TBL_TRANSFER_HEAD.transdate,103) as create_date,                                                            
 TBL_TRANSFER_HEAD.row_id,s.State_code,s.state_name,@BranchName as branch_name ,                  
  su.id as staterowid    ,l.lr_created_for2account ,l.lr_created2bus_dept as DeptRowId    , l.row_id as LrRowID,l.lr_id as LrID                                                         
 FROM TBL_TRANSFER_DETAILS                                                              
INNER join tbl_lr_head l with (nolock) on l.row_id =TBL_TRANSFER_DETAILS.transdet2lr_head                       
inner join tbl_lr_ewaybills eway with (nolock) on  eway.lr_id2lr_head =  l.row_id                                                              
INNER join TBL_TRANSFER_HEAD with (nolock) on TBL_TRANSFER_HEAD.row_id =TBL_TRANSFER_DETAILS.transdet2transfer_head                                                               
INNER JOIN TBL_BRANCH with (nolock) on TBL_BRANCH.row_id  =l.lr_created_at2branch                
                                                                        
INNER JOIN TBL_ADDRESS with (nolock) on TBL_BRANCH.br_primary_add2address   =TBL_ADDRESS.row_id                                                               
INNER JOIN TBL_STATE s with (nolock) on s.row_id  =TBL_ADDRESS.address2state                  
inner join TBL_STATEWISEUSERDATA su with (nolock) on  s.row_id =su.STATEROW_ID and l.lr_created2bus_dept=su.dept_row_id and  l.lr_created_for2account= su.company2bus_acc                                                                                  
                                                              
INNER JOIN TBL_VEHICLE_MASTER with (nolock)  on TBL_VEHICLE_MASTER.row_id  =TBL_TRANSFER_HEAD.trans_vehicle2vehicle                                                              
WHERE len(eway.eway_bill_no)>10                                                               
AND EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@ROW_ID,',',1) WHERE [val] = TBL_TRANSFER_HEAD.row_id)                                                               
AND TBL_TRANSFER_HEAD.trans_from_1br2branch =@BRANCH_ROW_ID                                                
 and   l.lr_id not in  (    select rtrim(ltrim(item)) from dbo.SplitString(                                                    
 (select top 1 right(lr_nos, 1000) from TBL_EXEMPTED_PARTB_FOR_LR ) ,',')  )                                                        
                                                
                                                       
                             
 end                      
                   
 else if(@DOCTYPE='BRANCHVASULI')                    
 begin                    
 SELECT distinct e .eway_bill_no,TBL_VEHICLE_MASTER.rto_no,TBL_BRANCH_VASULI.vasuli_no as doc_id,convert(varchar(10),TBL_BRANCH_VASULI.createdatetime,103) as create_date,                                                    
 TBL_BRANCH_VASULI.row_id,s.State_code,s.state_name,@BranchName as branch_name,l.lr_created_for2account ,l.lr_created2bus_dept as DeptRowId,                  
  su.id as staterowid    , l.row_id as LrRowID,l.lr_id as LrID                                                      
 FROM TBL_BRANCHVASULI_DET                                                      
INNER join tbl_lr_head l with (nolock) on l.row_id =TBL_BRANCHVASULI_DET.branchvas_det2lr_head                                                       
INNER join TBL_BRANCH_VASULI with (nolock) on TBL_BRANCH_VASULI.row_id =TBL_BRANCHVASULI_DET.branchvas_det2branchvasuli                                                       
INNER JOIN TBL_BRANCH with (nolock) on TBL_BRANCH.row_id  =l.lr_created_at2branch                                  
 inner join tbl_lr_ewaybills e with (nolock) on e.lr_id2lr_head=l.row_id                                                               
INNER JOIN TBL_ADDRESS with (nolock) on TBL_BRANCH.br_primary_add2address   =TBL_ADDRESS.row_id                                                        
INNER JOIN TBL_STATE s with (nolock) on s.row_id  =TBL_ADDRESS.address2state                
inner join TBL_STATEWISEUSERDATA su with (nolock) on  s.row_id =su.STATEROW_ID and l.lr_created2bus_dept=su.dept_row_id and  l.lr_created_for2account= su.company2bus_acc                                  
   
                                                        
INNER JOIN TBL_VEHICLE_MASTER with (nolock)  on TBL_VEHICLE_MASTER.row_id  =TBL_BRANCH_VASULI.branchvas_vehicle2vehicle                                                      
WHERE len(e.eway_bill_no)>10                                                       
AND EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@ROW_ID,',',1) WHERE [val] = TBL_BRANCH_VASULI.row_id)                                                       
AND TBL_BRANCH_VASULI.branchvas_from2branch =@BRANCH_ROW_ID                                        
     and  l.lr_id not in (    select rtrim(ltrim(item)) from dbo.SplitString(                                                
 (select top 1 right(lr_nos, 1000) from TBL_EXEMPTED_PARTB_FOR_LR ) ,',')                           
 )                                             
                                              
                            
 end                    
                      
  else if (@DOCTYPE='LDM')                    
  begin                    
                               
SELECT distinct e.eway_bill_no,TBL_VEHICLE_MASTER.rto_no,TBL_LDM_HEAD.ldm_no as doc_id,convert(varchar(10),TBL_LDM_HEAD.create_dt,103) as create_date,                                                    
 TBL_LDM_HEAD.row_id,s.State_code,s.state_name,@BranchName as branch_name ,l.lr_created_for2account ,l.lr_created2bus_dept as DeptRowId ,                   
 su.id as staterowid    , l.row_id as LrRowID,l.lr_id as LrID                                
 FROM TBL_LDM_DET                                                    
INNER join tbl_lr_head l with (nolock) on l.row_id =TBL_LDM_DET.ldm_delv2lr_head                                                       
INNER join TBL_LDM_HEAD with (nolock) on TBL_LDM_HEAD.row_id =TBL_LDM_DET.ldm_det2ldm_head                                                       
INNER JOIN TBL_BRANCH with (nolock) on TBL_BRANCH.row_id  =l.lr_created_at2branch                        
   inner join tbl_lr_ewaybills e with (nolock) on e.lr_id2lr_head=l.row_id                                                    
INNER JOIN TBL_ADDRESS with (nolock) on TBL_BRANCH.br_primary_add2address   =TBL_ADDRESS.row_id                                                        
INNER JOIN TBL_STATE s with (nolock) on s.row_id  =TBL_ADDRESS.address2state                
inner join TBL_STATEWISEUSERDATA su with (nolock) on  s.row_id =su.STATEROW_ID and l.lr_created2bus_dept=su.dept_row_id and  l.lr_created_for2account= su.company2bus_acc                                                                                     
   
   
                                                        
INNER JOIN TBL_VEHICLE_MASTER with (nolock)  on TBL_VEHICLE_MASTER.row_id  =TBL_LDM_HEAD.ldm_vehicle2vehicle_master                                                      
WHERE len(e.eway_bill_no)>10                                                       
AND EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@ROW_ID,',',1) WHERE [val] = TBL_LDM_HEAD.row_id)                                                       
AND TBL_LDM_HEAD.ldm_create_br2branch =@BRANCH_ROW_ID                                      
                                                
     and  l.lr_id not in (    select rtrim(ltrim(item)) from dbo.SplitString(                                                
 (select top 1 right(lr_nos, 1000) from TBL_EXEMPTED_PARTB_FOR_LR ) ,',')                                  
 )                                        
                   
  end                                      
                                            
END 