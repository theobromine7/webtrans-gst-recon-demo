 
 /****** Object:  StoredProcedure [dbo].[lgt_sp_extended_postSaveLhsEntity]    Script Date: 7/19/2024 1:54:18 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_GCwise_CashinvoicePosting_ForFM') and type = 'P')
	drop procedure lgt_GCwise_CashinvoicePosting_ForFM;
go	
     
 
/****** Object:  StoredProcedure [dbo].[lgt_GCwise_CashinvoicePosting]    Script Date: 11/8/2024 8:44:31 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
    
--  select * from tbl_lr_head where row_id = 540398407 lr_id ='15840713070'  
--select * from tbl_vmaster where vch_remarks like '%15840713072%'  
----select * from tbl_branch where row_id = 268436502  
--select * from tbl_num_sch where des_row_id =268436502  
--select * from tbl_vmaster where VCH_REMARKS like '%1584071308%'  
--SELECT * FROM TBL_ErrorMessage ORDER BY errorrowID DESC  
--SELECT * FROM ddddddd  
CREATE proc [dbo].[lgt_GCwise_CashinvoicePosting_ForFM]                      
--declare                  
@sAddedGCRowIds int    
as                    
begin                   
          
--insert into  ddddddd select  @fmbranch as Loginbr,12 as sss           
DECLARE                   
@LoginBranchID int ,                  
@tdate datetime,                  
@LoginAccountID int,                  
@BookingAmount float=0,               
@LRpaytype int,                  
@LoginDeptID int ,                  
@LoginUserID int ,                  
@_f_object_id int =20  ,                  
@vmaster2vouchertype int ,                  
@lr_id varchar(20),                    
@debitLedgerrowid int,                
@vch_remarks   varchar(200)   ,                                                    
@nChallenHead_RowId int  ,@tobranchrowid int   , @olddata int    , @FMLR int =0     ,@lrfmcust  int,@fmbranchid int,@_F_obj_ID int =257  
              
                   
 select @tdate = creation_dt,@LoginBranchID =    lr_current_br2site  ,@LoginAccountID = lr_created_for2account                  
   , @LoginDeptID =lr_created2bus_dept,@LoginUserID = lr_create2user,                  
    @LRpaytype= lr_payment_type2app_elm   ,@lr_id = lr_id   ,@tobranchrowid = lr_to2branch              
 , @olddata =isnull( lr_chrg2chrg_tmpl,0), @lrfmcust = lr_franchise2bus_cust,  
  
 @FMLR =   1  -- 0 for new data.. 1 for old (before migrtion) data           
 from tbl_lr_head lr   
 where   lr.row_id = @sAddedGCRowIds                    
       
  
          
declare @booking_bp int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');               
declare @TOPAYtype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');                
declare @PAIDpaytype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');        
declare @TBBtype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TBB');    
declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');                
declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');               
declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');               
    
    
  if @olddata =1 -- for old data logic          
   begin          
   goto NoPosting          
  end     
  
  
  
  declare @ChlnType as varchar(20),@chltyperowid as int                    
  select @ChlnType = elm.name ,@chltyperowid = elm.row_id from tbl_app_list_elm elm , tbl_app_list e                     
  where e.row_id = elm.list_elm2app_list                     
  and elm.elm_ref ='CASHINVOICE' and e.list_ref ='CHALLEN_TYPE'                     
                         
 declare @vchrowid int                   
 select @vchrowid = (select top 1 row_id from tbl_vmaster where             
 _f_obj_id = @_F_obj_ID and _f_row_id =@sAddedGCRowIds and vch_doc_type2app_elm = @chltyperowid )                 
  --and vmaster2vouchertype= @vmaster2vouchertype )                  
 if   exists(select   row_id from  tbl_vmaster  with(nolock)  where row_id =@vchrowid)                                       
   begin                   
     delete from TBL_VOUCHER_DETAIL where                    
     exists (select row_id from tbl_vmaster v   with(nolock)  where  _f_obj_id = @_F_obj_ID and                  
  _f_row_id =@sAddedGCRowIds                   
  and vch_doc_type2app_elm = @chltyperowid --and vmaster2vouchertype= @vmaster2vouchertype                    
  and voucherdetail2vmaster =v.row_id and v.row_id >0)                  
                  
    delete   from tbl_vmaster where  _f_obj_id = @_F_obj_ID and _f_row_id =@sAddedGCRowIds                   
  and vch_doc_type2app_elm = @chltyperowid --and vmaster2vouchertype= @vmaster2vouchertype                   
  and  row_id >0                 
                  
  end                  
            
     
  if @lrpaytype in ( @PAIDpaytype,@TBBtype)  
  begin          
   goto NoPosting          
  end 

  DECLARE @series_id VARCHAR(20);                                
  EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@series_id output   
       
  
Declare @To_branchname as varchar(150) = (select branch_name from tbl_Branch with (nolock) where row_id  = @tobranchrowid)    
    
 declare @lrc as table                   
  (lrrowid int,                   
  lr_chargeheadrowid int,                  
  lrchrgamt float,                   
  LedgerRowid int,                  
  rowindex int identity(1,1) )      
    
 if @lrpaytype in ( @PAIDpaytype,@TBBtype)   
 BEGIN  
  select @BookingAmount = (select sum(amount) from tbl_lr_Charges RC with (nolock) , TBL_CHRG_HEAD C where                  
  lr_chrg_item2lr_head =@sAddedGCRowIds and lr_chrg_bp2app_elm =@booking_bp AND RC.LR_CHRG_HD2CHRG_HD =C.ROW_ID   
  AND C.CHRG_CODE NOT IN ('@FRT'))             
    
  insert into @lrc                   
    select    
     tlrc.lr_chrg_item2lr_head ,                   
     tlrc.lr_chrg_hd2chrg_hd ,                  
     sum(amount) as amt,                  
     isnull(chrg.chrg_income2ledger,0)                  
     from tbl_lr_Charges tlrc with (nolock)                  
     inner join TBL_CHRG_HEAD chrg with (nolock) on chrg.row_id = tlrc.lr_chrg_hd2chrg_hd                  
     where tlrc.lr_chrg_item2lr_head = @sAddedGCRowIds and tlrc.lr_chrg_bp2app_elm = @booking_bp     
     AND chrg.CHRG_CODE NOT IN ('@FRT')  
     group by  lr_chrg_item2lr_head , lr_chrg_hd2chrg_hd,isnull(chrg.chrg_income2ledger,0)                   
     
  
 END  
 ELSE  
 BEGIN  
  select @BookingAmount = (select sum(amount) from tbl_lr_Charges with (nolock) where                  
  lr_chrg_item2lr_head =@sAddedGCRowIds and lr_chrg_bp2app_elm =@booking_bp)                  
   
  
  insert into @lrc                   
    select                   
     tlrc.lr_chrg_item2lr_head ,                   
     tlrc.lr_chrg_hd2chrg_hd ,                  
     sum(amount) as amt,                  
     isnull(chrg.chrg_income2ledger,0)                  
     from tbl_lr_Charges tlrc with (nolock)                  
     inner join TBL_CHRG_HEAD chrg with (nolock) on chrg.row_id = tlrc.lr_chrg_hd2chrg_hd                  
     where tlrc.lr_chrg_item2lr_head = @sAddedGCRowIds and tlrc.lr_chrg_bp2app_elm = @booking_bp                  
     group by  lr_chrg_item2lr_head , lr_chrg_hd2chrg_hd,isnull(chrg.chrg_income2ledger,0)                   
     
  
 END   
                   
              
                  
                
   declare @cntlrc as int, @startcnt as int =1                  
   set @cntlrc = (select count(*) from @lrc)                  
                   
                    
 set @startcnt   =1    
                  
   select @vmaster2vouchertype  =  row_id from   TBL_VOUCHERTYPE with (nolock)  where vt_name ='SALES'      
   set @debitLedgerrowid =(select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='ADHOCK')      
    
 declare @fmCustomer  as varchar(300) =isnull( (select cust_name from tbl_bus_cust with (nolock) where   
  row_id = @lrfmcust),'')  
  
 set @vch_remarks= '  GC No: '+cast(@lr_id as varchar(20)) +' Franchisee:'+ @fmCustomer +'  ;';       
    
  
              
          
   
begin                  
VoucherPosting:              
                                
                   
 declare  @vmaster_row_id  as [int]                                                                  
                 
  exec  lgt_sp_CreateRowID 1, 133,@vmaster_row_id output             
            
    insert into TBL_VMASTER (row_id,vch_date,vch_remarks, create_date ,doc_num,                  
   vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,                  
   vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,vch_doc_type2app_elm                   
    ,  is_edit,_f_row_id,_f_obj_id,APIEntry)                                              
     values (@vmaster_row_id,@tdate,@vch_remarks, GETDATE() ,@lr_id,@vmaster2vouchertype,                          
    @LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,0,                  
    @vch_status2app_elm,@series_id,@chltyperowid,0,                          
    @sAddedGCRowIds,@_F_obj_ID,0)                          
                     
    declare @vdetails_row_id    as [int]                                                     
      exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output     
     
 insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                              
     values (@vdetails_row_id,@BookingAmount,@vmaster_row_id, @debitLedgerrowid,@Debit_RowID,'Debit')                                              
                     
 declare @lrc_ledgerwise as table                   
  (lrrowid int,                     
  lrchrgamt float,                   
  LedgerRowid int,                  
  rowindex int identity(1,1) )                  
   delete from @lrc_ledgerwise            
            
   declare @PostingChargeheadwise as int = (select def_value from TBL_APP_CONFIG_VAR with (nolock) where var_name ='ChargeHeadWisePosting')            
             
   if @PostingChargeheadwise =1             
   begin            
            
   insert into @lrc_ledgerwise                   
    select tlrc.lrrowid ,                 
    sum(tlrc.lrchrgamt) as amt, isnull(tlrc.LedgerRowid,0)                  
    from @lrc tlrc                  
    group by  tlrc.lrrowid, isnull(tlrc.LedgerRowid,0)               
   end            
   else            
              
              
  begin             
         
     
  
    declare @CRLedger as int             
    if  @LRpaytype in (@PAIDpaytype)             
     begin            
     set @CRLedger =  
  (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name  =   'FM_PAID_INCOME_LEDGER'  )            
     end            
    if @LRpaytype in ( @TOPAYtype )            
     begin            
      set @CRLedger = (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name =  'FM_TOPAY_INCOME_LEDGER'  )            
     end            
       if @LRpaytype in ( @TBBtype )            
     begin            
      set @CRLedger = (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name =  'FM_TBB_INCOME_LEDGER'  )            
     end      
    
  
   insert into @lrc_ledgerwise                   
      select tlrc.lrrowid ,                 
      sum(tlrc.lrchrgamt) as amt,    @CRLedger            
      from @lrc tlrc                  
      group by  tlrc.lrrowid              
                
   end            
            
   set @cntlrc =0               
   set @startcnt =1                  
   set @cntlrc = (select count(*) from @lrc_ledgerwise)                  
                    
  while @startcnt<= @cntlrc                    
  begin                  
                     
   --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                             
   --update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                           
   --select @vdetails_row_id = POWER(2,28)*1 + isnull(@vdetails_row_id,1)                   
         exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output            
               
      declare @creditLedgerrowid as int =0, @cramt as float                   
      set @cramt =0                  
      select  @creditLedgerrowid =  LedgerRowid,@cramt = tlrc.lrchrgamt                  
     from  @lrc_ledgerwise tlrc   where   tlrc.lrrowid = @sAddedGCRowIds                   
     and tlrc.rowindex = @startcnt                  
                      
                  
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                              
    values (@vdetails_row_id,@cramt,@vmaster_row_id, @creditLedgerrowid,@Credit_RowID,'Credit')                                              
                   
 set @startcnt =@startcnt+1                  
end                  
end                  
             
   NoPosting:          
          
 end     
