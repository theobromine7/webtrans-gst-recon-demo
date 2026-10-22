if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectGcListAvailableForDRS') and type = 'P')
begin
   drop procedure lgt_sp_SelectGcListAvailableForDRS;
end

go 

  
 --exec lgt_sp_SelectGcListAvailableForDRS 200,'1%','','268435458,268435461','268435724',''                                        
CREATE procedure [dbo].[lgt_sp_SelectGcListAvailableForDRS](                                            
 --declare    
  @nTopRows int=200,                                            
 @sUserSearchText varchar(30)='1%',                                            
 @sUmbrellaSearchText varchar(30)='',                                            
 @sExcludeRowIds varchar(2000)='',                                            
 @sLoginBranchRowId varchar(15)='268435724',                                        
 @sCustRowId varchar(15)=''                                        
                                             
)                                             
as                                            
begin try          
       declare    
  @nTopRows_Sniff int=@nTopRows,                                            
 @sUserSearchText_Sniff varchar(30)=@sUserSearchText,                                            
 @sUmbrellaSearchText_Sniff varchar(30)= @sUmbrellaSearchText,                                            
 @sExcludeRowIds_Sniff varchar(2000)=@sExcludeRowIds,                                            
 @sLoginBranchRowId_Sniff varchar(15)=@sLoginBranchRowId,                                        
 @sCustRowId_Sniff varchar(15)=@sCustRowId                      
        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                              
   declare @LR_IrrespectiveOfDelType  varchar(15),@GODOWNDELIVERY int           
   select top 1 @LR_IrrespectiveOfDelType=def_value from TBL_APP_CONFIG_VAR with(nolock) where var_name='LR_IrrespectiveOfDelType'          
   select top 1 @GODOWNDELIVERY= row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='GODOWN_DELIVERY'          
 declare @LoginBranchControlingbranch  varchar(15)                                       
 set @LoginBranchControlingbranch='';                                      
 declare @ControllingBrWiseLR  varchar(15)                                       
  select @ControllingBrWiseLR = def_value from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'                                      
  if @ControllingBrWiseLR ='1'                                      
  begin                                      
   select @LoginBranchControlingbranch = rep_branch2branch from tbl_branch with(nolock)  where row_id = @sLoginBranchRowId_Sniff                                      
   print @LoginBranchControlingbranch;                                      
  end                                      
  else                                      
  begin                                      
  set @LoginBranchControlingbranch ='1'                                      
  end                                      
   Print @LoginBranchControlingbranch              
   Declare @PAID_Row_Id int , @TO_PAY_Row_ID int ;        
         
 set @PAID_Row_Id=268435464;  set @TO_PAY_Row_ID=268435463;       
 Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int        
  set @CGS_rowID=268435624;set @SGS_rowID=268435625; set @IGS_rowID=268435626; set @UGS_rowID=268435627;      
               declare @lr_chrg_bp2app_elm int;                      
select @lr_chrg_bp2app_elm=row_id from tbl_app_list_elm  with(nolock)  where elm_ref = 'BOOKING_BP'                       
if(@sCustRowId_Sniff='')      
begin      
                                      
  select top (@nTopRows)                                            
   a.row_id as Code, a.lr_id as Text,                       
   cast(a.creation_dt as varchar(10)) as LrCreatedDate,                      
   b.elm_ref as LrStatus,                     
   a.lr_ops_status2app_elm as LrStatusID,                     
   d.branch_name as LrToBranch,                       
   e.cust_name as LrConsinor, f.cust_name as LrConsignee,                                            
   a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,                                            
   a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,                                            
   '0' as LrDeliveryArea,                                            
   a.lr_payment_type2app_elm as LrPaymentType_Code,                                             
     (select name from tbl_app_list_elm  with(nolock)  where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                                            
   (select name from tbl_app_list_elm with(nolock)  where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,                                            
      (select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrActualWeight,                        
   (select sum(item_qty) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrOrginalQuantity,                        
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrChargedWeight,                                              
  f.row_id,                       
  --a.grand_total as 'BookingAmount',                           
  case when a.lr_payment_type2app_elm=@TO_PAY_Row_ID then 
			(select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) 
			where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID) and 
			 lr_chrg_item2lr_head =a.row_id  
			and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm)                        
	when (a.lr_payment_type2app_elm=@PAID_Row_Id and a.lr_frm2branch=a.lr_current_br2site) then 
				(select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) 
						where --lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID) and
							  lr_chrg_item2lr_head =a.row_id and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm)                        
	when (a.lr_payment_type2app_elm=@PAID_Row_Id and a.lr_frm2branch <> a.lr_current_br2site) then 0                      
  else 0                      
  end as 'BookingAmount' ,                           
                       
  0 as AdditionalCharges,0 as CSAmount,a.grand_total as RecievedAmount,'' as Receiver,0 as ToBranchStateID,0 as FromBranchStateID,                            
  0 as BillingPartyStateID,j.branch_name as LrFromBranch                          
  from tbl_lr_head a  with(nolock) , tbl_app_list_elm b  with(nolock) , tbl_app_list_elm c  with(nolock), tbl_branch d  with(nolock) , tbl_bus_cust e  with(nolock) , tbl_bus_cust f  with(nolock) ,TBL_BRANCH j  with(nolock) ,tbl_branch CB  with(nolock)    
  
    
      
                       
  where a.lr_ops_status2app_elm = b.row_id                                            
  and   a.lr_payable2app_elm = c.row_id                                          
  and   a.lr_to2branch = d.row_id                                             
  and   a.lr_con2bc_cust = e.row_id                                            
  and   a.lr_cor2bc_cust = f.row_id                             
  and   a.lr_frm2branch = j.row_id          
  and a.lr_current_br2site=CB.row_id        
         
  and   (b.elm_ref <> 'DELIVERED' or b.elm_ref <>'CANCELLED')          
      
  and 1= case        
  when @ControllingBrWiseLR ='0' and (a.lr_to2branch = a.lr_current_br2site) then 1        
    when @ControllingBrWiseLR ='1' and (d.rep_branch2branch=CB.rep_branch2branch) then 1        
 else 0        
 end        
      
  and   1 = case                                            
     when @LoginBranchControlingbranch = '0' and (a.lr_current_br2site in (select row_id from tbl_branch where rep_branch2branch=@sLoginBranchRowId_Sniff) or a.lr_current_br2site = @sLoginBranchRowId_Sniff) then 1                                          
  
     when @LoginBranchControlingbranch <> '0' and  a.lr_current_br2site = @sLoginBranchRowId_Sniff  then 1                  
     else 0                                            
    end           
and 1= case          
 when @LR_IrrespectiveOfDelType='1'  then 1         
 when @LR_IrrespectiveOfDelType='0' and a.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1        
 else 0          
 end          
  and a.lr_id like @sUserSearchText_Sniff        
end      
else      
begin      
select top (@nTopRows)                                            
   a.row_id as Code, a.lr_id as Text,                       
   cast(a.creation_dt as varchar(10)) as LrCreatedDate,                      
   b.elm_ref as LrStatus,                     
   a.lr_ops_status2app_elm as LrStatusID,                     
   d.branch_name as LrToBranch,                       
   e.cust_name as LrConsinor, f.cust_name as LrConsignee,                                            
   a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,                                             
   a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,                                            
   '0' as LrDeliveryArea,                                      
   a.lr_payment_type2app_elm as LrPaymentType_Code,                                             
     (select name from tbl_app_list_elm  with(nolock)  where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                                            
   (select name from tbl_app_list_elm with(nolock)  where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,                                            
      (select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrActualWeight,                        
   (select sum(item_qty) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrOrginalQuantity,                        
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrChargedWeight,                                              
  f.row_id,                       
  --a.grand_total as 'BookingAmount',                           
  case when a.lr_payment_type2app_elm=@TO_PAY_Row_ID then (select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID) and lr_chrg_item2lr_head =a.row_id 
   
   
and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm)                        
  when (a.lr_payment_type2app_elm=@PAID_Row_Id and a.lr_frm2branch=a.lr_current_br2site) then (select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID) 
  
    
and       
lr_chrg_item2lr_head =a.row_id and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm)                        
  when (a.lr_payment_type2app_elm=@PAID_Row_Id and a.lr_frm2branch <> a.lr_current_br2site) then 0                      
  else 0                      
  end as 'BookingAmount' ,                           
                       
  0 as AdditionalCharges,0 as CSAmount,a.grand_total as RecievedAmount,'' as Receiver,0 as ToBranchStateID,0 as FromBranchStateID,                            
  0 as BillingPartyStateID,j.branch_name as LrFromBranch                          
  from tbl_lr_head a  with(nolock) , tbl_app_list_elm b  with(nolock) , tbl_app_list_elm c  with(nolock), tbl_branch d  with(nolock) , tbl_bus_cust e  with(nolock) , tbl_bus_cust f  with(nolock) ,TBL_BRANCH j  with(nolock) ,tbl_branch CB  with(nolock)    
  
    
      
                       
  where a.lr_ops_status2app_elm = b.row_id                                            
  and   a.lr_payable2app_elm = c.row_id                                          
  and   a.lr_to2branch = d.row_id                                             
  and   a.lr_con2bc_cust = e.row_id                                            
  and   a.lr_cor2bc_cust = f.row_id                             
  and   a.lr_frm2branch = j.row_id          
  and a.lr_current_br2site=CB.row_id        
         
  and   (b.elm_ref <> 'DELIVERED' or b.elm_ref <>'CANCELLED')          
      
  and 1= case        
  when @ControllingBrWiseLR ='0' and (a.lr_to2branch = a.lr_current_br2site) then 1        
    when @ControllingBrWiseLR ='1' and (d.rep_branch2branch=CB.rep_branch2branch) then 1        
 else 0        
 end        
      
  and   1 = case                                            
     when @LoginBranchControlingbranch = '0' and (a.lr_current_br2site in (select row_id from tbl_branch where rep_branch2branch=@sLoginBranchRowId_Sniff) or a.lr_current_br2site = @sLoginBranchRowId_Sniff) then 1                                          
 
   
     when @LoginBranchControlingbranch <> '0' and  a.lr_current_br2site = @sLoginBranchRowId_Sniff  then 1                                        
     else 0                                            
    end           
and 1= case          
 when @LR_IrrespectiveOfDelType='1'  then 1         
 when @LR_IrrespectiveOfDelType='0' and a.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1        
 else 0          
 end          
  and a.lr_id like @sUserSearchText_Sniff       
  and a.lr_cor2bc_cust=@sCustRowId_Sniff      
end      
                                              
goto Normal_Exit;                
                
Custom_Error_Exit:                
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                
                
Normal_Exit:                
                
end try                    
begin catch                     
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                
end catch;   
go


