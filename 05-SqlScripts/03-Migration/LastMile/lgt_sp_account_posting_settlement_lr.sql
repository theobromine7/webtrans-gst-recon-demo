
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_account_posting_settlement_lr') and type = 'P')
begin
   drop procedure lgt_sp_account_posting_settlement_lr;
end

go         
                   
                                     
                                    
CREATE proc [dbo].lgt_sp_account_posting_settlement_lr                                     
(@settHead int
,@LoginBranchID int,                                    
@LoginDeptID int,@LoginAccountID int,@LoginUserID int,@finYearID int,@isNew int,@LoginGodownId int=null
)                                    
as                                    
begin


Declare @settlement_no varchar(50),@setlementtype int=-1,@entry_date datetime2,@financialyer2finyear int,@settlement_by int, @IsStopCashCheckPosting int=0,           
			@remark varchar(150),@isFinal int,@payment_status2app_elm int,@bank2Ledger int,@set_for2bus_cust int,                                    
			@siteid int,@vmaster2vouchertype int,@BILLRECEIPTStblID int,@BILLRECEIPTSdettblID int,                                          
			@ChallenHeadSalestblID int,@tblVoucharDetailstblID int,@tblVmastertblID int ,            
			@settheadpayment_status2app_elm int,@set_for2ts_head int;                                    
          select @IsStopCashCheckPosting=isnull(def_value,0) from TBL_APP_CONFIG_VAR where var_name='LGT_IS_STOP_CHECK_POSTING_FROM_DS'

		declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');             
		declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');            
		declare @RECEIPT_rowID int = dbo.rwf_fn_getAppListElmRowId('BILL_TYPE','RECEIPT');            
		declare @TO_PAY_row_id int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');              
		declare @PAID_row_id int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');              
		declare @LRdeliverStatusId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');              
		declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');              
		declare @vch_doc_type2app_elm int = dbo.rwf_fn_getAppListElmRowId('CHALLEN_TYPE','CASHINVOICE');              
		declare @nReturned int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED');
		declare @nDelivered int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');          
		declare @nRTO int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RTO');          
         
		declare @SETTLED int = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS','SETTLED');            
		declare @CREATED int = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS','CREATED');            
		declare @CREDIT int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');            
		declare @CASH int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');            
		declare @DELIVERY_DONE int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','DELIVERY_DONE');            
            
		declare @RETURN_T int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RETURN_T');            
		declare @RTO_T int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RTO_T');   

		set @ChallenHeadSalestblID=1001;   set @tblVoucharDetailstblID=134;    set @BILLRECEIPTStblID=131;                                 
		set @BILLRECEIPTSdettblID=126;     set @tblVmastertblID=133;                             
		                                   
		select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Receipt'                                     
		 set @siteid =1;  
		 
select top 1 @settlement_no=settlement_no,@entry_date=entry_date, @financialyer2finyear=financialyer2finyear,                                    
		@settlement_by=settlement_by,@remark=remark,@isFinal=isFinal,@payment_status2app_elm=payment_status2app_elm,                                    
		@bank2Ledger=bank2Ledger,@set_for2bus_cust=set_for2bus_cust, @settheadpayment_status2app_elm=isnull(payment_status2app_elm,0),@set_for2ts_head=set_for2ts_head                                      
		,@setlementtype= settlement_by from tbl_settlement_head with(nolock) where row_id=@settHead 
		
		declare @branches2ledgers int;                                      
		set @branches2ledgers=0
		--select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID                                      
		DECLARE @GodownWiseCashLedger INT = 0  
  
SET @GodownWiseCashLedger = isnull((SELECT def_value   
                          FROM tbl_app_config_var   
                          WHERE var_name = 'LGT_IS_GODOWNWISE_CASHLEDGER'),0);  
	-- declare @branches2ledgers int;  
	 					  
	 IF @GodownWiseCashLedger = 1 
  BEGIN                          
	select top 1  @branches2ledgers=ISNULL(branches2ledgers,0) from tbl_branch with (nolock) where row_id =@LoginGodownId --@LoginBranchID                            
  END
  
  					                                            
   IF @branches2ledgers = 0 
  BEGIN                                      
  select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID                                            
    END 
if @isFinal=1                                    
		begin                  
                
                
				                                  
				if @settlement_by =1                                    
				begin             
           
						 update TBL_CHALLEN_HEAD_SALES set chal_status=null,receiptmode2AppElm=@CREDIT 
						 ,isFinal=@isFinal    where row_id in           
						 ( select challen2challen_head from TBL_settlement_detail with(nolock) 
						 where set_for2st_head=@settHead and payment_status2app_elm=@CREDIT           
						 and ops_status2app_elm=@DELIVERY_DONE)           
      
						 update LH set LH.lr_ops_status2app_elm=SD.ops_status2app_elm                 
						 from TBL_settlement_detail SD                 
						 inner join  tbl_lr_head LH on LH.row_id=SD.lr2lr_head                
						 where SD.set_for2st_head=@settHead
						 and isnull(SD.ops_status2app_elm,0) in (@RETURN_T,@RTO_T)                
                    
                
						   delete from TBL_CHALLEN_DETAILS_SALES where chal_for2chal_head in          
						   (select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead           
						   and isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )                                  
            
						  delete from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head in          
						   (select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead           
						   and isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )                                    
             
						   delete from TBL_CHALLEN_HEAD_SALES where row_id in           
						   (select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead          
						   and isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )                         
             
						   update TBL_settlement_detail set challen2challen_head=null, payment_status2app_elm=null where row_id in           
						   (select row_id from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead and           
						   isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )                       
                
                                   
				end           
				else      
				begin      
						 update TBL_CHALLEN_HEAD_SALES set chal_status=null,receiptmode2AppElm=@CREDIT ,isFinal=@isFinal  
						 where row_id in           
						 ( select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead and payment_status2app_elm=@CREDIT           
						 )        
				end      
                
				 --posting part Start---                                    
				 declare @tblchallenpost table (chal_index int primary key,challen_head int,CGST float,SGST float,IGST float,CSAMOUNT float,                                    
										TDS float,Deduction float,payment_status2app_elm int,Total_Received_Amount float,CSBankID int,set_for2ts_head int,                                    
										transaction_date date,transaction_id varchar(150))                                    
				 declare @nchalCounts int = 0, @nchalIndex int = 0 
				
	if (@settlement_by =1 and  @IsStopCashCheckPosting=1)
	begin
	 insert into @tblchallenpost (chal_index ,challen_head,CGST,SGST,IGST,CSAMOUNT,TDS,Deduction,                                    
				  payment_status2app_elm,CSBankID,set_for2ts_head,transaction_date,transaction_id,Total_Received_Amount)                                    
				  select ROW_NUMBER() over(order by sd.challen2challen_head asc) ,sd.challen2challen_head,SUM(isnull(sd.CGST,0)) as CGST,SUM(isnull(sd.SGST,0)) as SGST,                                     
				  SUM(isnull(sd.IGST,0)) as IGST, SUM(isnull(sd.CSAMOUNT,0)) as CSAMOUNT,SUM(isnull(sd.TDS,0)) as TDS                                    
				  ,SUM(isnull(sd.Deduction,0)) as Deduction, max(isnull(sd.payment_status2app_elm,0)) as payment_status2app_elm,                                    
				  MAX(isnull(sd.bank2Ledger,0)) as CSBankID,                                    
				  max(isnull(sd.set_for2ts_head,0)) as set_for2ts_head,max(sd.transaction_date) as transaction_date,                                    
				  max(isnull(sd.transaction_id,0)) as transaction_id,sum(ISNULL(sd.Total_Received_Amount,0)) as Total_Received_Amount                                    
				  from TBL_settlement_detail sd 
				  left join TBL_LR_HEAD lr on lr.row_id=sd.lr2lr_head
				  where set_for2st_head=@settHead                                     
				  and sd.challen2challen_head is not null                                    
				  --and sd.payment_status2app_elm <>  (@CREDIT)   
				  AND ((lr.lr_payment_type2app_elm = @TO_PAY_row_id  AND sd.payment_status2app_elm = @CASH)
                  OR 
                 (lr.lr_payment_type2app_elm <> @TO_PAY_row_id 
                  AND sd.payment_status2app_elm <> @CREDIT))
				  and isnull(sd.ops_status2app_elm,0) not in (@RETURN_T,@RTO_T)                                    
				  group by sd.challen2challen_head       
				  set @nchalCounts = @@ROWCOUNT;
				  update cs
				  set cs.trans_no=sd.transaction_id,cs.transaction_id=sd.transaction_id,cs.transaction_date=sd.transaction_date,cs.bank2Ledger=sd.bank2Ledger
				  from TBL_settlement_detail sd 
				  left join TBL_LR_HEAD lr on lr.row_id=sd.lr2lr_head
				  inner join tbl_challen_head_sales cs on cs.row_id=sd.challen2challen_head
				  where set_for2st_head=@settHead                                     
				  and sd.challen2challen_head is not null                                    
				  --and sd.payment_status2app_elm <>  (@CREDIT)   
				  AND ((lr.lr_payment_type2app_elm = @TO_PAY_row_id  AND sd.payment_status2app_elm not in ( @CASH,@CREDIT)))
				  and isnull(sd.ops_status2app_elm,0) not in (@RETURN_T,@RTO_T)                                    
	end
	else
	begin 
	 insert into @tblchallenpost (chal_index ,challen_head,CGST,SGST,IGST,CSAMOUNT,TDS,Deduction,                                    
				  payment_status2app_elm,CSBankID,set_for2ts_head,transaction_date,transaction_id,Total_Received_Amount)                                    
				  select ROW_NUMBER() over(order by challen2challen_head asc) ,challen2challen_head,SUM(isnull(CGST,0)) as CGST,SUM(isnull(SGST,0)) as SGST,                                     
				  SUM(isnull(IGST,0)) as IGST, SUM(isnull(CSAMOUNT,0)) as CSAMOUNT,SUM(isnull(TDS,0)) as TDS                                    
				  ,SUM(isnull(Deduction,0)) as Deduction, max(isnull(payment_status2app_elm,0)) as payment_status2app_elm,                                    
				  MAX(isnull(bank2Ledger,0)) as CSBankID,                                    
				  max(isnull(set_for2ts_head,0)) as set_for2ts_head,max(transaction_date) as transaction_date,                                    
				  max(isnull(transaction_id,0)) as transaction_id,sum(ISNULL(Total_Received_Amount,0)) as Total_Received_Amount                                    
				  from TBL_settlement_detail where set_for2st_head=@settHead                                     
				  and challen2challen_head is not null                                    
				  and payment_status2app_elm <> (@CREDIT)                                    
				  and isnull(ops_status2app_elm,0) not in (@RETURN_T,@RTO_T)                                    
				  group by challen2challen_head    
				  
				  set @nchalCounts = @@rowcount;
	end
				 
      
    
				   --set @nchalCounts = @@rowcount;                                                    
				   set @nchalIndex = 1;                                     
              
				 while (@nchalIndex <= @nchalCounts)                                      
				   begin                                    
				   declare @challen_head int,@CGST float,@SGST float,@IGST float,@CSAMOUNT float,@TDS float,@Deduction float,                                    
				   @MOP varchar(150),@receiptmode2AppElm int,@Total_Received_Amount float,@CSBankID int,                                    
				   @set_for2ts_headBill int,@transaction_date date,@transaction_id varchar(150)                                    
					select top 1 @challen_head=challen_head,@CGST=CGST,@SGST=SGST,@IGST=IGST,@CSAMOUNT=CSAMOUNT,@TDS=tds,                                     
					@Deduction=Deduction,@receiptmode2AppElm=payment_status2app_elm,@Total_Received_Amount=Total_Received_Amount,                                    
					@CSBankID=CSBankID,@set_for2ts_headBill =set_for2ts_head,@transaction_date=transaction_date,@transaction_id=transaction_id                                    
					from  @tblchallenpost where chal_index=@nchalIndex                                       
                  
				  select @MOP=elm.elm_ref from TBL_APP_LIST_ELM elm with(nolock), TBL_APP_LIST e with(nolock)            
				   where elm.row_id=@receiptmode2AppElm     
				   and e.row_id = elm.list_elm2app_list and e.list_ref ='BILL_RECEIPT_TYPES'                                   
                  
				  declare @f_row_id int,@f_obj_id int;                                    
                                    
					--tbl_bill_receipts Start                                    
				  declare @BILLRECEIPTS_row_id    as [int]                                                                                                                 
				  select @BILLRECEIPTS_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTStblID                                                                                                                                 
				  update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTStblID             
              
				 -- select @BILLRECEIPTS_row_id = POWER(2,28)*@siteid + isnull(@BILLRECEIPTS_row_id,1)                                     
				  select @BILLRECEIPTS_row_id = next value for seq_bill_receipts                                   
				  declare @bill_number varchar(150);                                    
				  EXEC lgt_sp_GetBillingRecieptNumber @LoginBranchID,@bill_number output                                    
				  print 'Bill No:'                                    
				  print @bill_number                                    
				  declare @BankName varchar(250);                                    
				  select top 1 @BankName=sub_name from TBL_LEDGERS with(nolock) where row_id=@CSBankID                                    
				  print @BILLRECEIPTS_row_id                                    
				  insert into TBL_BILL_RECEIPTS (row_id,billdate,receipt_type,chq_dt,chq_no,chq_bank,bill_number,                                    
				  receipt_type2app_elm,bill_for2bus_cust,bill_type2app_elm,bill_createdfor2bus_acc,                                    
				  bill_createdfor2bus_dept,bill_createdby2user,total_inv_rec_amt,chq_bank2ledgers,is_edit,                                    
				  bill_recfor2branch,_f_row_id,_f_obj_id,chqamount,bill_remarks)                                    
					  values(@BILLRECEIPTS_row_id,@entry_date,'REC',@transaction_date,@transaction_id,@BankName,@bill_number,                                    
					  @receiptmode2AppElm,@set_for2bus_cust,@RECEIPT_rowID,@LoginAccountID,@LoginDeptID,@LoginUserID,@CSAMOUNT,                                    
					  @CSBankID,1,@LoginBranchID,@challen_head,@ChallenHeadSalestblID,@CSAMOUNT,@remark)                                    
                                    
					  declare @BILLRECEIPTS_det_row_id    as [int]                                                                                                                                   
					 select @BILLRECEIPTS_det_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTSdettblID                                                                                                                                 
					   update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTSdettblID                                                               
					   --select @BILLRECEIPTS_det_row_id = POWER(2,28)*@siteid + isnull(@BILLRECEIPTS_det_row_id,1)                                     
                          select BILLRECEIPTS_det_row_id = next value for seq_bill_challans_det                                   

                                    
					  insert into TBL_BILL_CHALLANS_DET (row_id,amount,bill_chal_det2bill_receipt,bill_chal2challan,balance,tds,recd_amt,_f_row_id,_f_obj_id)                                    
					  values (@BILLRECEIPTS_det_row_id,@CSAMOUNT,@BILLRECEIPTS_row_id,@challen_head,0,@TDS,@Total_Received_Amount,@challen_head,@ChallenHeadSalestblID)                                    
					 --tbl_bill_receipts End                                    
                                    
					   -- debit part start                                                  
				   --------------------------------------------------------                                                  
				   -----SQL Script to generate voucher datsil row_id                                                  
					 declare @vdetails_row_id    as [int]                                                                                                    
					 select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                                                                 
					   update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                               
					   select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
					declare @voucherdetail2ledgers int                     
               
					select @MOP=elm.elm_ref from TBL_APP_LIST_ELM elm with(nolock), TBL_APP_LIST e with(nolock)            
				  where elm.row_id=@receiptmode2AppElm  and e.row_id = elm.list_elm2app_list           
				  and e.list_ref ='BILL_RECEIPT_TYPES'                                   
              
					--select @MOP=elm_ref from TBL_APP_LIST_ELM with(nolock) where row_id=@receiptmode2AppElm              
              
					if(@MOP='CASH')                                                  
					begin                                                  
					 set @voucherdetail2ledgers=@branches2ledgers                                                  
					end                                                  
					else                                        
					begin                                                  
					set @voucherdetail2ledgers=@CSBankID                                                  
					end                                    
					declare @vch_remarks varchar(max)                                    
					if(@settlement_by=1)        --drswise                            
					begin                          
					DECLARE @TGCno VARCHAR(MAX)                          
					set @TGCno='';                        
					select  @TGCno=COALESCE(@TGCno + ', ', '') + LH.lr_id from TBL_settlement_detail CDS with(nolock)                                    
					inner join TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.lr2lr_head                                    
					where CDS.challen2challen_head=@challen_head and CDS.set_for2st_head=@settHead                         
					declare @tempoNo varchar(150);                                    
					select @tempoNo=temposheet_no from TBL_TEMPOSHEET_HEAD where row_id=@set_for2ts_headBill                                    
					set @vch_remarks= 'Settlement Number: ' +isnull(@settlement_no,'')+' ; Temposheet No: '+cast(@tempoNo as varchar(20))+' ; GC No: '+cast(@TGCno as varchar(max))+';';                                     
					end                                    
				else if(@settlement_by=2)      --gcwise                              
					begin                                    
                                    
					DECLARE @GCno VARCHAR(MAX)                         
				  set @GCno='';                        
					select  @GCno=COALESCE(@GCno + ', ', '') + LH.lr_id from TBL_settlement_detail CDS with(nolock)                                    
					inner join TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.lr2lr_head                                    
					where CDS.challen2challen_head=@challen_head and CDS.set_for2st_head=@settHead                            
                                    
					set @vch_remarks= 'Settlement Number: ' +@settlement_no+' ; GC No: '+cast(@GCno as varchar(max))+';';                                     
					end                                    
				else if(@settlement_by=3)       --party                             
					begin                                    
               
					DECLARE @PGCno VARCHAR(MAX)                         
					set @PGCno='';                        
					select  @PGCno=COALESCE(@PGCno + ', ', '') + LH.lr_id from TBL_settlement_detail CDS with(nolock)                                     
					inner join TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.lr2lr_head                                    
					where CDS.challen2challen_head=@challen_head and CDS.set_for2st_head=@settHead                                    
					Declare @PartyName varchar(150);                                    
					select top 1 @PartyName=cust_name from TBL_BUS_CUST with(nolock) where row_id=@set_for2bus_cust                                    
                                    
					set @vch_remarks= 'Settlement Number: ' +@settlement_no+'; '+@PartyName+' ; GC No: '+cast(@PGCno as varchar(max))+';';                                     
                                        
					end                                    
                                    
					 declare @vmaster_row_id int;                                    
					--SQL Script to generate VMaster Row Id                                  
					 select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVmastertblID                                                               
					 update tbl_rowids  set offset = offset +1  where tbl_id = @tblVmastertblID                                                                           
					 select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                                  
               
					 Declare @tblseries_id table(InvoiceNumber varchar(50) )                                     
					 declare @series_id varchar(150)                                    
				  DECLARE @getSeriesId VARCHAR(20);                                    
				--  EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@getSeriesId output    
				declare @nGenerateSeries int = 1 
	  while (@nGenerateSeries > 0) -- this blok is to avoid duplicate series number error
		begin
			EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@getSeriesId output
			select @nGenerateSeries = count(1) from tbl_vmaster where series_id =@getSeriesId
		end
				  set @series_id=@getSeriesId              
              print '@vmaster_row_id'
			  print @vmaster_row_id
				  insert into TBL_VMASTER (row_id,vch_date,vch_remarks,chqno,create_date,chqdate,doc_num,vmaster2vouchertype,vmaster2branch,                    
				  vmaster2busdept,vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,            
				  vch_status2app_elm,series_id,vch_doc_type2app_elm, is_edit,_f_row_id,_f_obj_id,APIEntry)                                                  
				  values (@vmaster_row_id,@entry_date,@vch_remarks,@transaction_id,GETDATE(),            
				  @transaction_date,@settlement_no,@vmaster2vouchertype,@LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,@finYearID,@vch_status2app_elm,@series_id,@vch_doc_type2app_elm                
				  ,  0,@BILLRECEIPTS_row_id,@BILLRECEIPTStblID,0)              
               
                   
				   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                  
					 values (@vdetails_row_id,@Total_Received_Amount,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                                  
                                    
					if(@TDS <> 0)                                    
					 begin                                                  
                                                                                                                                      
					  select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                                                                       
						update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                                                                      
						select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
                                                  
					 select top 1 @voucherdetail2ledgers=ISNULL(chrg_expenses2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@TDS'                                                  
                                                       
                                    
					 insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                  
					 values (@vdetails_row_id,@TDS,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                                  
					 end                                                  
                                                  
					if(@Deduction <> 0)                                        
					 begin                                                  
                                                                                                        
					  select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                        
						update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                                                                
						select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
                                                  
					 select top 1 @voucherdetail2ledgers=ISNULL(chrg_expenses2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@DED'                                                  
                                                       
                                                  
					 insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                  
					 values (@vdetails_row_id,@Deduction,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                                  
					 end                                                  
					 -- debit part end                              
                            
                          
					 --credit part start                                                  
					if @CGST <> 0                                                  
				   begin                                                  
				  select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                                                                       
				  update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                           
				  select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
                                                  
				  select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'                                                  
                                                  
				  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                  
				  values (@vdetails_row_id,@CGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                               
					end                                                  
                                                  
					  if @SGST <> 0                                                  
					begin                                                  
				  select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                                                                       
				  update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                                                                      
				  select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
                                                  
				  select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'                                                  
                                                  
				  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                  
				  values (@vdetails_row_id,@SGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                                  
					end                                                  
                                                  
					 if @IGST <> 0                                                  
					begin                                  
				  select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                    
				  update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                      
				  select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
                       
				  select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'                                                  
                                             
				  insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                          
				  values (@vdetails_row_id,@IGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                                  
					end                                                  
                                                  
				   --charge insert start                                        
					--charge insert start                                                  
                                                  
					declare @nchrgCounts int = 0, @nchrgIndex int = 0                                                  
                                           
					declare @aChrgeRowIds table (                                                    
				  chrg_index int  ,                                                  
				  chrg_row_id int primary key,                                                      
				  chrg_amt float                      
				   );                 
                 
				   delete from  @aChrgeRowIds                 
				   --select '@aChrgeRowIds' as aChrgeRowIds ,* from @aChrgeRowIds              
				   declare  @Addlr_payment_type2app_elm int;                                    
                                
				--EXEC [Usp_Getapp_list_elm] 'BOOKING_BP', 'LR_BUSINESS_PROCESS',@booking_bp output                 
               
				 declare @booking_bp int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');      
     
				   declare @olddata as int    
					 select @Addlr_payment_type2app_elm =lr.lr_payment_type2app_elm ,     
				  @olddata =isnull(lr_chrg2chrg_tmpl,0) from tbl_lr_head lr , TBL_CHALLEN_DETAILS_SALES cd               
				   where cd.chal_for2challr_head = lr.row_id and cd.chal_for2chal_head =@challen_head               
						  ---if @olddata =1 then old data, if 0 then new entry    
				 --select   @Addlr_payment_type2app_elm , @TO_PAY_row_id              
              
				if @Addlr_payment_type2app_elm = @TO_PAY_row_id --if topay__login branch debit ledger topay amt andcredit to chargheads              
				  begin    
				  if @olddata = 1     
				   begin              
				  insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                    
				   select  row_number() over(order by isnull(b.debitledger,0) asc) as row_num,              
					 isnull(b.debitledger,0) ,sum(charges_amount)                  
					 from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock) inner join TBL_CHALLEN_HEAD_SALES s               
					 on s.row_id = ccs.chal_for2chal_head inner join TBL_BRANCH_LINKING b  on b.branch_rowid =               
					 s.chal_createdby2branch                        
					 where ccS.chal_for2chal_head=@challen_head and chal_chrg_bp2app_elm = @booking_bp              
					 group by  isnull(b.debitledger,0)              
					end    
				 else ---new gc   
				  begin    
					declare @CRLedger as int    
					set @CRLedger = (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='ADHOCK')          
          
					insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                    
					 select  row_number() over(order by @CRLedger asc) as row_num,              
					   @CRLedger ,sum(charges_amount)                  
					   from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)     
					   where ccS.chal_for2chal_head=@challen_head and chal_chrg_bp2app_elm = @booking_bp              
          
				   end    
    
					 set @nchrgCounts = isnull((select count(*) from @aChrgeRowIds),0);               
              
					 insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                    
					select  row_number() over(order by crgh.chrg_income2ledger asc) +@nchrgCounts as row_num,              
					crgh.chrg_income2ledger ,              
					sum(charges_amount)                                             
					from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)                                                  
					inner join TBL_CHRG_HEAD crgh with(nolock) on ccS.chal_charges2charg_head=crgh.row_id                                                  
					where ccS.chal_for2chal_head=@challen_head and chal_chrg_bp2app_elm not in ( @booking_bp)              
					group by crgh.chrg_income2ledger               
                
                
					set @nchrgCounts = (select count(*) from @aChrgeRowIds);               
              
					--select * from @aChrgeRowIds              
					--select @nchrgCounts              
				   end              
				 else          --paid    
              
				   begin               
               
				   insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                        
					 select  row_number() over(order by crgh.chrg_income2ledger asc) as row_num,              
					 crgh.chrg_income2ledger ,sum(charges_amount)                                             
					 from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)                                                  
					 inner join TBL_CHRG_HEAD crgh with(nolock) on ccS.chal_charges2charg_head=crgh.row_id                                                  
					 where ccS.chal_for2chal_head=@challen_head group by crgh.chrg_income2ledger               
            
         
				  set @nchrgCounts = @@rowcount;               
				   end              
              
                 
                
              
                                                   
				   set @nchrgIndex = 1;                                                  
              
				while (@nchrgIndex <= @nchrgCounts)                                                   
				   begin                                                    
					Declare @chrgAmtvd float;                                                  
                     
				   --select @nchrgIndex,@nchrgCounts,1111 as ttt              
					select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                
					 update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                                                                      
					 select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
                             
					  set @chrgAmtvd =0               
					  set @voucherdetail2ledgers =0              
              
				   select top 1 @voucherdetail2ledgers=ISNULL(chrg_row_id,0),@chrgAmtvd=ISNULL(chrg_amt,0) from @aChrgeRowIds               
				   where chrg_index=@nchrgIndex                       
                 
				   if(@chrgAmtvd > 0)                                          
					 begin                                          
					insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                  
					values (@vdetails_row_id,@chrgAmtvd,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                                  
                  
					end              
						 set @nchrgIndex=@nchrgIndex+1;                
					--select 'vv' as vv ,@vmaster_row_id               
				   end                                                  
                                                  
					--charge insert end                                                  
                                                  
				   --credit part end                            
                                    
					 set @nchalIndex=@nchalIndex+1;                                     
				   end                                    
                                    
                                        
                                    
				 --Psting part End---           
         
            
				 --exec lgt_sp_extended_postSaveSettlementEntity             
					-- @settHead = @settHead,            
					-- @isNew = @isNew ,               
					-- @LoginBranchID = @LoginBranchID,              
					-- @finYearID = @finYearID,         
					-- @sJsonEntity = '',
					-- @LoginGodownId=@LoginGodownId;            
             
        
		end                                    
		end                                    
                             
go