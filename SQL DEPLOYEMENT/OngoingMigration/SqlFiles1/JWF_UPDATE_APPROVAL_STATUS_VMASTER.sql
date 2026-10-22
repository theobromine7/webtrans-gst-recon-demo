--    JWF_UPDATE_APPROVAL_STATUS_VMASTER  '274162942','Approved','274162944'              
              
CREATE  PROC JWF_UPDATE_APPROVAL_STATUS_VMASTER               
    @sUser VARCHAR(100),              
 @sStatus varchar(150),              
 @sRowId varchar(100)              
AS              
BEGIN              
if @sStatus='Approved'                
begin       
--declare @voucher_no nvarchar(400)            
-- set @voucher_no=(select series_id from tbl_vmaster where row_id=@sRowId)        
-- if  exists (select 1 from tbl_vmaster where ( isnull(Vmaster_Approval2app_elm,805308798)=805308798 ) and  row_id=@sRowId )        
-- begin      
          
-- exec POST_DATA_TO_BILL_CHAL_DET_FROM_VOUCHER @voucher_no         
-- end            
update tbl_vmaster 
set Vmaster_Approval2app_elm=805308800--(select row_id from TBL_APP_LIST_ELM where elm_ref= 'DOC_AUTHORIZED')              
, vmaster_Approval2user=@suser,Approval_dt=getdate()              
 where row_id=@sRowId             
              
 end              
 if @sStatus='Reject'                
begin               
update tbl_vmaster set Vmaster_Approval2app_elm=(select row_id from TBL_APP_LIST_ELM where elm_ref= 'DOC_REJECTED')              
, vmaster_Approval2user=@suser,Approval_dt=getdate()              
 where row_id=@sRowId              
 end              
  select 1              
END 