  
    if exists(select 1 from sys.objects where lower(name) = lower('jwf_sp_lr_postUpdateLrEntry') and type = 'P')
begin
   drop procedure jwf_sp_lr_postUpdateLrEntry;
end

go  
    
    
create procedure [dbo].[jwf_sp_lr_postUpdateLrEntry]    
(    
   @nLrEntryRowId int,    
   @sLrEntryEntityId varchar(50),    
   @sWalkinConsignor varchar(250) = null,    
 @sWalkinConsignorPincode varchar(6) = null,       
   @sWalkinConsignee varchar(250) = null,    
 @sWalkinConsigneePincode varchar(6) = null,          
 @nConsignorRowId int = null,    
 @sConsignorGstNo varchar(15) = null,    
 @nConsigneeRowId int = null,    
 @sConsigneeGstNo varchar(15) = null,     
 @nBillingPartyRowId int = null,       
 @sBillingPartyGstNo varchar(15) = null,      
 @lDirectPrint bit = 0,    
 @sUserLoginId varchar(75) = null       
)    
as    
begin    
   declare @nWalkinPartyRowId int = null, @nNewRowId int = 0, @nRowCount int = 0, @nUserRowId int = 0;    
   declare @oTable table (NewRowId int);      
    
 select @nWalkinPartyRowId = (select row_id from tbl_walkin_party where walkinparty2lr_head = @nLrEntryRowId);    
    
 if (len(@sWalkinConsignorPincode) < 1) set @sWalkinConsignorPincode = null;    
 if (len(@sWalkinConsigneePincode) < 1) set @sWalkinConsigneePincode = null;    
     
 /* (a) Remove relation to LR entry - Previously walk in used in LR entry and but now converted both into parties */    
 if (isNull(@nWalkinPartyRowId, 0) > 1) and (len(@sWalkinConsignor) < 1) and (len(@sWalkinConsignee) < 1) begin    
  update tbl_walkin_party    
  set walkinparty2lr_head = null, walkinconsignor = null, walkinconsignee = null, updatedate = sysdatetime()    
  where row_id = @nWalkinPartyRowId;    
      
  goto update_linked_data;    
 end;    
     
 /* (b) Update walk in party record - Previously walk in used in LR entry and some changes to parties */    
 if (isNull(@nWalkinPartyRowId, 0) > 1) and (len(@sWalkinConsignor + @sWalkinConsignee) > 1) begin    
  update tbl_walkin_party    
  set walkinconsignor = @sWalkinConsignor, consignor_pincode = @sWalkinConsignorPincode,    
   walkinconsignee = @sWalkinConsignee, consignee_pincode = @sWalkinConsigneePincode,    
   updatedate = sysdatetime()    
  where row_id = @nWalkinPartyRowId;    
      
  goto update_linked_data;    
 end;    
    
 --update tbl_lr_head  set  lr_ops_status2app_elm =268435479 where row_id =@nLrEntryRowId  and lr_to2branch <>  lr_current_br2site and lr_ops_status2app_elm=268435475    
 --update  tbl_lr_head set ser_tax =0  where  row_id=@nLrEntryRowId  
    
  
--       update tbl_lr_head set   lr_total_weight = LrI.ActWt  from tbl_lr_head L  with (nolock)  inner join      
--(select lr_details2lr_head , sum(item_act_wt)  as ActWt from TBL_LR_DETAILS LD with (nolock)   
--where lr_details2lr_head=@nLrEntryRowId group by lr_details2lr_head) LrI on LrI.lr_details2lr_head = L.row_id       
--where l.row_id = @nLrEntryRowId;      
  
update tbl_lr_head set  grand_total = GTotal ,ser_tax=0 from tbl_lr_head L  with (nolock)  inner join    
(select lr_chrg_item2lr_head , sum(Amount)  as GTotal   
 from TBL_LR_Charges LC with (nolock) inner join    
 TBL_APP_LIST_ELM ap with (nolock) on ap.row_id =lr_chrg_bp2app_elm   
 where ap.elm_ref ='BOOKING_BP'  
 and lr_chrg_item2lr_head= @nLrEntryRowId   
  group by lr_chrg_item2lr_head  ) LrI on LrI.lr_chrg_item2lr_head = L.row_id     
where l.row_id = @nLrEntryRowId;  
  
  
  
 /* (c) Insert walk in party record - Previously walk in not used in LR entry and but now at least consinor or consignee is walk in or both */    
 if (isNull(@nWalkinPartyRowId, 0) < 1) and (len(@sWalkinConsignor + @sWalkinConsignee) > 1) begin    
   insert @oTable(NewRowId) exec dbo.jwf_sp_getNewRowId @sObject = 'walkin_party';    
   select @nNewRowId = NewRowId from @oTable;      
      
   insert into tbl_walkin_party     
    (row_id, entry_date, walkinconsignor, consignor_pincode, walkinconsignee, consignee_pincode, walkinparty2lr_head, _f_row_id, _f_obj_id, createdate, updatedate)    
   values    
    (@nNewRowId, sysdatetime(), @sWalkinConsignor, @sWalkinConsignorPincode, @sWalkinConsignee, @sWalkinConsigneePincode, @nLrEntryRowId, @nLrEntryRowId, 20, sysdatetime(), sysdatetime());    
 end;    
     
update_linked_data:    
    
 /* Insert or update print status if user selected direct print flag on GUI page  */      
 if @lDirectPrint = 1 begin    
  select @nRowCount = count(*)     
  from tbl_print_status     
  where _f_row_id = @nLrEntryRowId    
  and   _f_obj_id = 20    
  and   upper(status) = 'UPDATE';    
    
  if @nRowCount < 1 begin    
   select @nUserRowId = (select row_id from tbl_user where login_id = @sUserLoginId);    
    
   delete from @oTable;     
   insert @oTable(NewRowId) exec dbo.jwf_sp_getNewRowId @sObject = 'print_status';    
   select @nNewRowId = NewRowId from @oTable;    
    
   insert into tbl_print_status    
    (row_id, entry_date, status, doc_num, no_of_print, printuser2user, _f_row_id, _f_obj_id)    
   values    
    (@nNewRowId, sysdatetime(), 'Update', @sLrEntryEntityId, 1, @nUserRowId, @nLrEntryRowId, 20);    
  end else    
   update tbl_print_status    
    set no_of_print = no_of_print + 1    
   where _f_row_id = @nLrEntryRowId    
   and   _f_obj_id = 20    
   and   upper(status) = 'UPDATE';    
 end;       
    
 if (len(isNull(@sConsignorGstNo, '')) > 0)    
  update tbl_bus_cust    
  set billing_party_gst_no = @sConsignorGstNo, updatedate = sysdatetime()    
  where row_id = @nConsignorRowId    
  and   isNull(billing_party_gst_no,'') <> @sConsignorGstNo;    
    
 if (len(isNull(@sConsigneeGstNo, '')) > 0)    
  update tbl_bus_cust    
  set billing_party_gst_no = @sConsigneeGstNo, updatedate = sysdatetime()    
  where row_id = @nConsigneeRowId    
  and   isNull(billing_party_gst_no,'') <> @sConsigneeGstNo;    
      
 if (len(isNull(@sBillingPartyGstNo, '')) > 0)    
  update tbl_bus_cust    
  set billing_party_gst_no = @sBillingPartyGstNo, updatedate = sysdatetime()    
  where row_id = @nBillingPartyRowId    
  and   isNull(billing_party_gst_no,'') <> @sBillingPartyGstNo;    
    
exec jwf_sp_lr_ewaybill_inser_update @nLrEntryRowId ;           
 
 exec  lgt_GCwise_CashinvoicePosting @nLrEntryRowId ;  
 
normal_exit:    
 select @sLrEntryEntityId as SavedGcId, '' as NextGcIdHint;    
end;    