  if exists (select 1 from sys.all_objects where lower(name) = lower('[lgt_drs_CashinvoicePosting_revert]') and type = 'P')
	drop procedure [lgt_drs_CashinvoicePosting_revert];

go                                           
          
create proc [lgt_drs_CashinvoicePosting_revert]
@sAddedGCRowIds int-- =812421947                     
as                        
begin                       
        begin try              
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
@nChallenHead_RowId int  ,@tobranchrowid int   , @olddata int       ,@lrfmcust  int        
                  
                      
 select @tdate = creation_dt,@LoginBranchID = lr_frm2branch,@LoginAccountID = lr_created_for2account                      
   , @LoginDeptID =lr_created2bus_dept,@LoginUserID = lr_create2user,                      
    @LRpaytype= lr_payment_type2app_elm   ,@lr_id = lr_id   ,@tobranchrowid = lr_to2branch  
	, @lrfmcust = lr_franchise2bus_cust                
 , @olddata =isnull( lr_chrg2chrg_tmpl,0) -- 0 for new data.. 1 for old (before migrtion) data               
 from tbl_lr_head  where row_id = @sAddedGCRowIds                        
                
  if @olddata =1 -- for old data logic              
  begin              
 goto NoPosting              
  end              
      
           
   Declare @To_branchname as varchar(150) = (select branch_name from tbl_Branch with (nolock) where row_id  = @tobranchrowid)        
        
              
 declare @booking_bp int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');                   
 declare @TOPAYtype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');                    
 declare @PAIDpaytype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');                    
 declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');                    
 declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');                   
 declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');                   
                      
 select @BookingAmount = (select sum(amount) from tbl_lr_Charges with (nolock) where                      
  lr_chrg_item2lr_head =@sAddedGCRowIds and lr_chrg_bp2app_elm =@booking_bp)                      
                       
          
 begin                      
       
	
              
  declare @chrowid int                       
 select @chrowid = ( select top 1 chal_for2chal_head from TBL_CHALLEN_DETAILS_SALES   with(nolock) 
			  where chal_for2challr_head = @sAddedGCRowIds group by chal_for2chal_head)
			                        
 if    @chrowid >0                                           
   begin
   
   
	 	delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster in (select row_id 
		from TBL_vmaster with (nolock) where _f_row_id =  (@chrowid) and _f_obj_id = 1001)
		delete from TBL_vmaster where _f_row_id = @chrowid and _f_obj_id = 1001

	 insert into TBL_CHALLEN_HEAD_SALES_deleted select row_id,	challen_id,	create_dt,	total_amount,	CGST	,SGST,	IGST,	UGST,	TDS,	Deduction,	chal_note,
		chal_status,	reserv1	,reserv2	,reserv3,	reserv4,	chal_createdby2branch,	chal_createdfor2bus_acc	,
		chal_createdfor2bus_dept,	chal_createdby2user,	chal_type2app_elm,	chal_for2bus_cust,
		chal_doc_type2app_elm,	chal_sale_sub_type,	old_inv_date,	old_inv_num,inv_state2app_elm	,
		inv_status2app_elm	,inv_tot_amt	,vehicle_no	,veh_ven_wise,	inv_vehicle2vehicle,	inv_veh_own_type2app_elm	,
		inv_type2app_elm,	getdate() as paid_frm_date,	paid_to_date,	vendor_bill_no,	chal_own_inv2bus_cust,	vendor_bill_date,
		is_edit	,chal_bp2app_elm,	sertaxamt,	sertax_pay2app_elm,	third_party2bus_cust,	challen_head2mathadihead,
		updatedate,	challen_god2godown,	pos_id,	trans_no,	_f_row_id	,_f_obj_id,	bill_of_entry,	hsnsac_no	,
		rec_person2contact	,upload_path,	IsMailSent,	mail_ids	,receiptmode2AppElm	,transaction_id	,transaction_date,
		bank2Ledger,	Total_Received_Amount,isFinal,chal_for2billingState,	
		isSubmitted,	grand_Total	,IRNNo	,discount
from TBL_CHALLEN_HEAD_SALES
		where row_id in (@chrowid)   
		 
--select top 1 * from TBL_CHALLEN_HEAD_SALES_deleted from TBL_CHALLEN_HEAD_SALES
 
		delete from TBL_CHALLEN_HEAD_SALES where row_id = @chrowid   and row_id >0                    
		delete from TBL_CHALLEN_DETAILS_SALES where chal_for2chal_head = @chrowid  and row_id >0                    
		delete from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head = @chrowid and row_id >0 
	


  end                
  end
  
   NoPosting:              
   END TRY                                                                                                                          
  BEGIN CATCH                                                                                     
    PRINT ERROR_MESSAGE();                                                                                                           
      DECLARE @ErrorMessage NVARCHAR(4000);                                                                                                                              
   DECLARE @ErrorSeverity INT;                                                                                                                    
   DECLARE @ErrorState INT;                                                                                                                                                                                
   DECLARE @Errornumber1 INT;                 
   DECLARE @ErrorSP varchar(50),@Errorline int;                                                             
   DECLARE @loguserid nvarchar(120);                                                                                          
                                                                                                      
 SELECT                                                                                                                                                                                 
  @ErrorMessage = ERROR_MESSAGE(),                                                                                                                         
  @ErrorSeverity = ERROR_SEVERITY(),                                                                                                                                    
  @ErrorState = ERROR_STATE(),                    
  @Errornumber1 =  ERROR_NUMBER() ,                                                                                           
  @ErrorSP=ERROR_PROCEDURE(),                                                                                                                                                                           
  @Errorline=ERROR_LINE(),                                                                                                                                 
  @loguserid=11                                              
        
  INSERT INTO TBL_ErrorMessage  select @Errornumber1,@ErrorSeverity,@ErrorState,@ErrorSP,@ErrorMessage,@Errorline,GETDATE(),@loguserid,'',257,'POST','POST'                                            
                                                      
                                                                                                                                                             
  END CATCH                     
 end         