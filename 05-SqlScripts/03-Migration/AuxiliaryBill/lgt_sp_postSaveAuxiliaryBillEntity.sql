        
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveAuxiliaryBillEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveAuxiliaryBillEntity;
end

go
         
          
CREATE proc [dbo].[lgt_sp_postSaveAuxiliaryBillEntity]                                         
(@ChHDID int,@LoginBranchID int,@LoginAccountID int,@LoginUserID int,
@LoginDeptID int,@isNew int,@sLRLastStatusIDs varchar(max),
@sDeletedGcRowIds varchar(max),@sAddedGCRowIds varchar(max),@JsonData varchar(max),@finYearID int)                             
              
AS                                          
BEGIN                                          


Declare @CSAmount float ,@CSNumber varchar(50), @chal_for2bus_cust int,   @PartyName varchar(200),                                     
@vmaster2vouchertype int,@vch_doc_type2app_elm int,@f_obj_id int,@f_row_id int,@vch_status2app_elm int,                                          
@vch_remarks varchar(max),@csDate datetime2,@series_id varchar(150),@Total_Received_Amount float,@CSDiscount float,                                          
@CSCGST float,@CSSGST float,@CSIGST float, @siteid int,@IsFinal int , @nTransportMode int ;    

set @siteid =1

declare @branches2ledgers int;                              
select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID                              
                                       
set @f_obj_id=1001 ;                                        
set @f_row_id =@ChHDID ;                                         
                         
EXEC [Usp_Getapp_list_elm] 'ACTIVE', 'OBJECT_STATUS',@vch_status2app_elm output                       
                                  
                                        
--select @vch_doc_type2app_elm=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref = 'AUXILIARYBILL'  
 select @vch_doc_type2app_elm=dbo.rwf_fn_getAppListElmRowId('CHALLEN_TYPE','AUXILIARYBILL');
--select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Sales'                                          
  
  

     
if(@isNew=1)                                          
begin          
Declare @AUXILIARYBILL int= dbo.rwf_fn_getAppListElmRowId('CHALLEN_TYPE','AUXILIARYBILL');  

 
		DECLARE @getAuxiliaryNumber VARCHAR(150), @nBillingState int;     
		select @nBillingState=chal_for2billingState from TBL_CHALLEN_HEAD_SALES where row_id=@ChHDID;
		EXEC lgt_sp_GetCreditInvoiceNumber  @LoginBranchID, @getAuxiliaryNumber output , @nBillingState                          
		update TBL_CHALLEN_HEAD_SALES set challen_id=@getAuxiliaryNumber,chal_type2app_elm=@AUXILIARYBILL  where row_id=@ChHDID;                          
end                          
                          
select @CSCGST=ISNULL(CGST,0),@CSSGST=ISNULL(SGST,0),@CSIGST=ISNULL(IGST,0),@CSDiscount=ISNULL(Discount,0),@Total_Received_Amount=grand_Total,                      
		@csDate=create_dt, @CSAmount=ISNULL(total_amount,0),@CSNumber=ISNULL(challen_id,''),                      
		@IsFinal=isnull(isFinal,0),@chal_for2bus_cust=chal_for2bus_cust 
from TBL_CHALLEN_HEAD_SALES with(nolock) where row_id=@ChHDID             
 
                                   
end                                          
