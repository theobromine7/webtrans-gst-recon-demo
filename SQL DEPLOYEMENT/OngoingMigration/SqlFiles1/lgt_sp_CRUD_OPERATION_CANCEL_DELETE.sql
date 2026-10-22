  
--lgt_sp_CRUD_OPERATION_CANCEL_DELETE 'DELETE_LAR_ENTRY','3297','268436597',''  
Alter PROCEDURE lgt_sp_CRUD_OPERATION_CANCEL_DELETE                  
 @sOpr varchar(100),                  
 @sDoc int = null,  
 @sLoginUser int= null  ,                
 @sRemark varchar(max)= null                  
AS                  
BEGIN             
              
 SET NOCOUNT ON;                  
 SET DATEFORMAT dmy;                
BEGIN TRANSACTION                                                                                                                                                                                                                   
BEGIN TRY                                                                                                                                                                                       
                
              
 IF(@sOpr='CANCEL_LHS')               
BEGIN          
               
  if exists(select 1 from TBL_LAR_DETAILS where lar_details2lhs_head=@sDoc)                     
begin                          
raiserror('LAR Already created you cant Cancel Lhs', 16, -1) --with log                     
end           
 else          
 begin                      
                  
   Update lrh SET lr_ops_status2app_elm=  (select row_id from TBL_APP_LIST_ELM where list_elm2app_list=268435461 and elm_ref='CANCELLED' )                  
           from TBL_LR_HEAD lrh join TBL_LHS_DET lhsd          
     on lrh.row_id=lhsd.row_id2lr_head          
              WHERE lhsd.lhs_det2lhs_head =@sDoc                      
             
    update ind set  ind.lr_ops_status2app_elm= case when isnull(ind.is_autoindent,0)=1 then ind.lr_ops_status2app_elm else (select row_id from TBL_APP_LIST_ELM where list_elm2app_list=268435461 and elm_ref='CANCELLED')   end                         
    from [dbo].tbl_Indent_head ind join TBL_LR_HEAD lrh                           
    on ind.row_id=lrh.indentid2Indent_Head     join TBL_LHS_DET lhsd          
     on lrh.row_id=lhsd.row_id2lr_head          
              WHERE lhsd.lhs_det2lhs_head =@sDoc                     
                 
  update t                                                                                                                                        
set   t.lhs_status2app_elm= (select row_id from TBL_APP_LIST_ELM where list_elm2app_list=268435466 and elm_ref='CANCELLED_LHS')               
   ,cancelled_by=@sLoginUser,  cancelled_on=GETDATE() ,CancelRemark=@sRemark                                                     
          FROM TBL_LHS_HEAD  T   where t.row_id = @sDoc            
--                  begin                       
--exec  [dbo].[sp_InsertUpdateLog_LhsEntry] @scall_type='LHS',@nLhsEntryRowId=@sDoc                      
--end         
     SELECT 'LHS cancel successfully...' ReturnMSg;      
      
  update vm set veh_trip_status2applist_elm =case when  lr_ops_status2app_elm=898435930 then 898435930 --AtOrigin            
  when lr_ops_status2app_elm=268435474 then 268435474 --Intransit          
   when lr_ops_status2app_elm=268435629 then 268435629  -- Trip Initiated          
   when lr_ops_status2app_elm=268435477 then NULL  -- Trip Delivered          
  else veh_trip_status2applist_elm end          
from tbl_lr_head lrh with (nolock) join TBL_LHS_DET lhsd with (nolock)           
on lrh.row_id=lhsd.row_id2lr_head          
join tbl_lhs_head lhsh with (nolock) on lhsh.row_id=lhsd.lhs_det2lhs_head          
join TBL_VEHICLE_MASTER vm  on vm.row_id=lhsh.veh_no2vehicle_master          
left outer join TBL_LAR_DETAILS lard with (nolock) on lard.lar_details2lhs_head=lhsh.row_id     
and lard.lar_details2lhs_details=lhsd.row_id                      
and lard.lar_details2lR_head=lrh.row_id                      
left outer join tbl_lar_head larh with (nolock) on larh.row_id=lard.lar_details2lar_head           
where is_stellantis_veh=1 and           
lrh.location2location=9            
and lhsh.row_id= @sDoc      ;     
              
  end                  
             
END         
    
 IF(@sOpr='CANCEL_LHS_FREE_LR')      --cansel lhs only          
BEGIN          
               
  if exists(select 1 from TBL_LAR_DETAILS where lar_details2lhs_head=@sDoc    )                     
begin                          
raiserror('LAR Already created you cant Cancel Lhs', 16, -1) --with log                     
end           
 else          
 begin                      
                  
   Update lrh SET lr_ops_status2app_elm=  (select row_id from TBL_APP_LIST_ELM where list_elm2app_list=268435461 and elm_ref='BOOKING' )                      
           from TBL_LR_HEAD lrh join TBL_LHS_DET lhsd          
     on lrh.row_id=lhsd.row_id2lr_head          
              WHERE lhsd.lhs_det2lhs_head =@sDoc                          
             
    update ind set  ind.lr_ops_status2app_elm= case when isnull(ind.is_autoindent,0)=1 then ind.lr_ops_status2app_elm else (select row_id from TBL_APP_LIST_ELM where list_elm2app_list=268435461 and elm_ref='BOOKING')   end                         
    from [dbo].tbl_Indent_head ind join TBL_LR_HEAD lrh                           
    on ind.row_id=lrh.indentid2Indent_Head     join TBL_LHS_DET lhsd          
     on lrh.row_id=lhsd.row_id2lr_head          
              WHERE lhsd.lhs_det2lhs_head =@sDoc                         
                 
  update t                                                                                                                                        
set   t.lhs_status2app_elm= (select row_id from TBL_APP_LIST_ELM where list_elm2app_list=268435466 and elm_ref='CANCELLED_LHS')               
   ,cancelled_by=@sLoginUser,  cancelled_on=GETDATE() ,CancelRemark=@sRemark                                                     
          FROM TBL_LHS_HEAD  T   where t.row_id = @sDoc                
--                  begin                       
--exec  [dbo].[sp_InsertUpdateLog_LhsEntry] @scall_type='LHS',@nLhsEntryRowId=@sDoc                          
--end         
delete tbl_lhs_det where lhs_det2lhs_head=@sDoc  
     SELECT 'LHS cancel successfully...' ReturnMSg;                
  end                  
              
END      
        
   IF(@sOpr='INITIATE_LHS')           
   BEGIN            
     update t                                                                                                                                        
            set   t.lhs_status2app_elm= (select row_id from TBL_APP_LIST_ELM where list_elm2app_list=268435466 and elm_ref='INITIATED')               
  -- ,cancelled_by=@sLoginUser,  cancelled_on=GETDATE()                                                      
          FROM TBL_LHS_HEAD  T   where t.row_id = @sDoc               
--                begin                       
--exec  [dbo].[sp_InsertUpdateLog_LhsEntry] @scall_type='LHS',@nLhsEntryRowId=@sDoc                      
--end          
      SELECT 'LHS Initiated successfully...' ReturnMSg;          
   END          
   IF(@sOpr='DELETE_LAR_ENTRY')           
   BEGIN             
   -- raiserror('In Progress',16,1);          
--   raiserror('In Progress',16,1);          
          
declare @lhs_row_id int, @CnLhsCreatedStatus int, @lar_number varchar(30),@validateLar int=0          
select @lhs_row_id=lar_lhs2lhs_head,@lar_number=lar_numer  from TBL_LAR_HEAD where row_id=@sDoc              
select @CnLhsCreatedStatus=row_id from TBL_APP_LIST_ELM where list_elm2app_list=268435461 and elm_ref='DEPART_FROM_ORIGIN'          
          
if not exists(select * FROM TBL_LAR_HEAD LARH     join tbl_lhs_head lhsh           
 on larh.lar_lhs2lhs_head=lhsh.row_id               
  JOIN TBL_LAR_DETAILS LARD ON LARH.row_id=LARD.lar_details2lar_head           
  JOIN TBL_LR_HEAD LRH ON LRH.row_id=lard.lar_details2lR_head            
  WHERE  LARH.row_id=@sDoc     and (lhsh.lhs_billing_status2app_elm in (268435482,268435483,999535999) or LRH.lr_billing_status2app_elm in (268435482,268435483,999535999)))          
  begin          
  select @validateLar=1          
  end          
 --  select top 10 * from TBL_APP_LIST_ELM where row_id in (268435481,268435482,268435483,999535999)          
          
    if(@validateLar=0 )            
  begin           
  select 0 status,'Cant delete arrival entry :'+@lar_number+' , due Bill Entry Done' as ReturnMSg;          
           
  end          
  else          
  begin          
          
          
update IHEXT set lar_row_id_last=NULL, lar_no_last=NULL, lar_UnloadDtAtDest=NULL            
FROM TBL_LAR_HEAD LARH               
  JOIN TBL_LAR_DETAILS LARD ON LARH.row_id=LARD.lar_details2lar_head           
  JOIN TBL_LR_HEAD LRH ON LRH.row_id=lard.lar_details2lR_head                
  JOIN TBL_INDENT_HEAD INDENTH ON LRH.indentid2Indent_Head=INDENTH.row_id                  
  JOIN TBL_INDENT_HEAD_EXT IHEXT ON IHEXT.Indent_row_id=INDENTH.row_id            
and IHEXT.Lr_row_id=lard.lar_details2lR_head          
and IHEXT.lar_row_id_last=LARH.row_id          
  WHERE  LARH.row_id=@sDoc                
            
  update LRH set lrh.lr_ops_status2app_elm=@CnLhsCreatedStatus  FROM TBL_LAR_HEAD LARH                  
  JOIN TBL_LAR_DETAILS LARD ON LARH.row_id=LARD.lar_details2lar_head            
  JOIN TBL_LR_HEAD LRH ON LRH.row_id=lard.lar_details2lR_head                    
  JOIN TBL_INDENT_HEAD INDENTH ON LRH.indentid2Indent_Head=INDENTH.row_id           
  WHERE  LARH.row_id=@sDoc                
          
    update INDENTH set INDENTH.lr_ops_status2app_elm=@CnLhsCreatedStatus  FROM TBL_LAR_HEAD LARH             
  JOIN TBL_LAR_DETAILS LARD ON LARH.row_id=LARD.lar_details2lar_head            
  JOIN TBL_LR_HEAD LRH ON LRH.row_id=lard.lar_details2lR_head                 
  JOIN TBL_INDENT_HEAD INDENTH ON LRH.indentid2Indent_Head=INDENTH.row_id            
  WHERE  LARH.row_id=@sDoc               
          
  update a set a.lhs_status2app_elm=(select row_id from TBL_APP_LIST_ELM where list_elm2app_list=268435466 and elm_ref='LHS_DISPATCHED') from TBL_LHS_HEAD a where row_id=@lhs_row_id          
 -- exec Update_Lr_Status @sDocType='LHS',@sDocNo=@gdm_row_id          
  EXEC [dbo].[UPDATE_RELATIONAL_DATA_FROM_LHSLAR]  @MODE='LHS_LR',@DOC_ROW_ID=@lhs_row_id           
          
  --exec  [dbo].[sp_InsertUpdateLog_LarEntry] @scall_type='LAR',@nLarEntryRowId=@sLarRowId           
  delete from TBL_LAR_HEAD where row_id=@sDoc               
  delete from TBL_LAR_DETAILS where lar_details2lar_head=@sDoc               
            
  if not exists(select * from TBL_LAR_HEAD where row_id=@sDoc     )          
  begin          
    select 1 status,'Arrival Entry : '+@lar_number+ '  delete successfully' as ReturnMSg;          
 end          
 else          
 begin          
    select 0 status,'Issue in delete record' as ReturnMSg;          
 end          
  end          
  END           
   if(@sOpr='CANCELINDENT')  
   begin   
  update Indh set Indh.lr_ops_status2app_elm = (select row_id from TBL_APP_LIST_ELM where elm_ref in ('CANCELLED')) , indh.Cancel_Remark = @sRemark   
  from TBL_INDENT_HEAD Indh   
  where Indh.row_id = @sDoc;   
  
  --Update lrh SET lrh.lr_ops_status2app_elm = (select row_id from TBL_APP_LIST_ELM where elm_ref in ('CANCELLED'))               
  --from TBL_LR_HEAD lrh        
  --WHERE lrh.indentid2Indent_Head = @sDoc   
  --and lrh.lr_ops_status2app_elm = (select row_id from TBL_APP_LIST_ELM where elm_ref in ('BOOKING'));   
   end   
    if(@sOpr='CANCELCN')  
   begin   
  -- Update lrh table with CANCELLED status  
  UPDATE lrh  
  SET lrh.lr_ops_status2app_elm = (SELECT row_id FROM TBL_APP_LIST_ELM WHERE elm_ref = 'CANCELLED'), lrh.Cancel_Remark = @sRemark   
  FROM TBL_LR_HEAD lrh  
  WHERE lrh.row_id = @sDoc  
  and lrh.lr_ops_status2app_elm = (select row_id from TBL_APP_LIST_ELM where elm_ref in ('BOOKING'));   
    
  -- Update Indh table with CANCELLED status based on the relationship with lrh  
  --UPDATE Indh  
  --SET Indh.lr_ops_status2app_elm = (SELECT row_id FROM TBL_APP_LIST_ELM WHERE elm_ref = 'CANCELLED')  
  --FROM TBL_INDENT_HEAD Indh  
  --JOIN TBL_LR_HEAD lrh ON lrh.indentid2Indent_Head = Indh.row_id  
  --WHERE lrh.row_id = @sDoc;  
   end   
  
 END TRY                                                                                                                                                             
 BEGIN CATCH                             
 PRINT ERROR_MESSAGE();                                                                                                                                    
 rollback transaction ;                 
 DECLARE @ErrorMessage NVARCHAR(4000),@ErrorSeverity INT, @ErrorState INT, @Errornumber1 INT,@ErrorSP varchar(50),@Errorline int,@loguserid nvarchar(120);                                                                                                     
 
               
 SELECT @ErrorMessage = ERROR_MESSAGE(),@ErrorSeverity = ERROR_SEVERITY(),@ErrorState = ERROR_STATE(),@Errornumber1 =  ERROR_NUMBER() ,@ErrorSP=ERROR_PROCEDURE(),@Errorline=ERROR_LINE(),@loguserid=11;                            
 INSERT INTO TBL_ErrorMessage  select @Errornumber1,@ErrorSeverity,@ErrorState,@ErrorSP,@ErrorMessage,@Errorline,GETDATE(),@loguserid,'',121,'GDMLHS','GDMLHS';                            
 SELECT @ErrorMessage ReturnMSg;              
END CATCH                                          
IF @@TRANCOUNT > 0                                                                                                                                                     
COMMIT TRANSACTION;                 
END 