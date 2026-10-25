 
 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveCashInvoiceEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveCashInvoiceEntity;
end

go        
 
 
create proc [dbo].[lgt_sp_postSaveCashInvoiceEntity]                                     
(@ChHDID int,@LoginBranchID int,@LoginAccountID int,@LoginUserID int,@LoginDeptID int,@isNew int,
@sLRLastStatusIDs varchar(max),@sDeletedGcRowIds varchar(max),@sAddedGCRowIds varchar(max),@JsonData varchar(max),@finYearID int
, @LoginGodownId int=null,@ApproveRowid int=null
)                             
   
as                                      
begin      
 declare @bIsCallNewRefinedNumScheme bit = isnull(
			(select cast(def_value as bit) from tbl_app_config_var where upper(var_name) = 'RWF_REFINED_MIGRATED_NUM_SCHEME'),
		0);

  declare @chalnote varchar(200)='';
  select @chalnote = isnull(chal_note,'')
  from TBL_CHALLEN_HEAD_SALES
  where row_id = @ChHDID;

  if (@chalnote = 'cancelled')
  begin
    throw 50001, 'Selected Challen is cancel ', 1;
  end
  

  ---Approve challenapprovestatus start logic-------
 declare @ApprovechallenRowId int = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS','APPROVE');           
  declare @InitiatedchallenRowId int = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS','INITIATE');  
  declare @CashReceiptModeRowId int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');
  declare @CreditReceiptModeRowId int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');

-- The CS approval page may be open while settlement is changed in another tab.
-- Do not allow a stale approval request to post a CS that is now Cash/Credit.
IF (@ApproveRowid > 0
    AND EXISTS
    (
        SELECT 1
        FROM TBL_CHALLEN_HEAD_SALES WITH (UPDLOCK, HOLDLOCK)
        WHERE row_id = @ApproveRowid
          AND ISNULL(receiptmode2AppElm, 0) IN (@CashReceiptModeRowId, @CreditReceiptModeRowId)
    ))
BEGIN
    RAISERROR('CS approval cannot be posted because the settlement payment mode is now Cash or Credit. Refresh the CS Approval list.', 16, 1);
    RETURN;
END

IF (@ApproveRowid > 0 )
BEGIN
    UPDATE TBL_CHALLEN_HEAD_SALES
    SET approvestatus2applist = @ApprovechallenRowId
    WHERE row_id = @ApproveRowid and (approvestatus2applist =@InitiatedchallenRowId  or approvestatus2applist is null ) and isFinal=1 ;
END

DECLARE @IsApproveRequired INT = 0 ,@ISApproveFromScreen int=0;

SET @IsApproveRequired = isnull((SELECT def_value 
                          FROM tbl_app_config_var 
                          WHERE var_name = 'LGT_IS_APPROVE_REQUIRED'),0);

IF EXISTS (
    SELECT 1
    FROM TBL_CHALLEN_HEAD_SALES
    WHERE approvestatus2applist = @ApproveChallenRowId
      AND row_id = @ChHDID
)
BEGIN
    SET @ISApproveFromScreen = 1;
END
ELSE
BEGIN
    SET @ISApproveFromScreen = 0;
END
---Approve challenapprovestatus end logic-------
 -----------------INSERT ZERO FRT IF NO CHARGE HEAD FOUND----------------------  
  
 declare @notexist as int =isnull((  
 select tbl_lr_head.row_id from tbl_lr_head with (nolock) where         lr_payment_type2app_elm=268435463   and row_id in (select chal_for2challr_head from TBL_CHALLEN_DETAILS_SALES with (nolock)   where chal_for2chal_head =@ChHDID )    and row_id not in 
 (select chal_for2challr_head from TBL_CHALLEN_CHARGES_SALES  with (nolock) where   
 chal_chrg_bp2app_elm=268435565 and chal_for2chal_head =@ChHDID)),0)
 --and row_id not in (Select ts_det2lr_head from TBL_TEMPOSHEET_DET )   
 if @notexist >0  
begin   
 insert into TBL_CHALLEN_CHARGES_SALES   
  (row_id, charges_amount, chal_charges2charg_head,chal_for2chal_head,  
  chal_chrg_bp2app_elm,chal_for2challr_head,createdate,updatedate,_f_row_id,_f_obj_id)    
  select (NEXT VALUE FOR seq_CHALLEN_CHARGES_SALES) , amount,  
  lr_chrg_hd2chrg_hd,@ChHDID, lr_chrg_bp2app_elm  
  ,lr_chrg_item2lr_head, getdate(), getdate(),@ChHDID,1001    
  from tbl_lr_charges  with (nolock)  
  where lr_chrg_item2lr_head =@notexist and lr_chrg_bp2app_elm =268435565  
  
end  
   
 If not exists (select row_id from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head=@ChHDID)  
 Begin  
  declare @nChargeRowId int, @nLrRowId int, @billing_bp int ;  
  SELECT @nChargeRowId= NEXT VALUE FOR seq_CHALLEN_CHARGES_SALES ;  
            
  EXEC [Usp_Getapp_list_elm] 'BILLING_BP', 'LR_BUSINESS_PROCESS',@billing_bp output   
    
  select @nLrRowId=cast( isnull(item,0) as int) from dbo.SplitString(@sAddedGCRowIds,',')  
  
  insert into TBL_CHALLEN_CHARGES_SALES (row_id, charges_amount, chal_charges2charg_head,chal_for2chal_head,chal_chrg_bp2app_elm,chal_for2challr_head,createdate,updatedate,_f_row_id,_f_obj_id)  
  values (@nChargeRowId, 0, (select row_id from tbl_chrg_head where chrg_code ='@FRT'), @ChHDID,@billing_bp,@nLrRowId, getdate(), getdate(),@ChHDID,1001)  
  
 end  
 -----------------------------------------------------------------------------------  
 declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');           
 declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');           
          
--Declare @Debit_RowID int,@Credit_RowID int;                    
----set @Debit_RowID=268435687; set @Credit_RowID=268435634;                
--EXEC [Usp_Getapp_list_elm] 'CREDIT', 'BILL_RECEIPT_TYPES',@Credit_RowID output                  
--EXEC [Usp_Getapp_list_elm] 'DEBIT', 'VOUVHER_TYPE',@Debit_RowID output                    
Declare @CSAmount float ,@CSNumber varchar(50),@ChequeNumber varchar(50),@ChequeDate datetime2,                                      
@vmaster2vouchertype int,@vch_doc_type2app_elm int,@f_obj_id int,@f_row_id int,                                      
@vch_remarks varchar(max),@csDate datetime2,@series_id varchar(150),@Total_Received_Amount float,@CSTDS float,@CSDeduction float,                                      
@receiptmode2AppElm int,@MOP varchar(150),@CSBankID int,@CSCGST float,@CSSGST float,@CSIGST float, @siteid int,@IsFinal int                                      
set @siteid =1                            
declare @branches2ledgers int;    

         set @branches2ledgers =0;             
--select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID  

DECLARE @GodownWiseCashLedger INT = 0  
  
SET @GodownWiseCashLedger = isnull((SELECT def_value   
                          FROM tbl_app_config_var   
                          WHERE var_name = 'LGT_IS_GODOWNWISE_CASHLEDGER'),0);  
	--declare @branches2ledgers int;  
	 					  
	 IF @GodownWiseCashLedger = 1 
  BEGIN                          
	select top 1  @branches2ledgers=ISNULL(branches2ledgers,0) from tbl_branch with (nolock) where row_id =@LoginGodownId --@LoginBranchID                            
  END
  
  					                                            
   IF @branches2ledgers = 0 
  BEGIN                                      
  select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID                                            
    END 
	

                        
      declare @PaymentType int ;
	  select @PaymentType= receiptmode2AppElm  from tbl_challen_head_sales where row_id=@ChHDID
set @f_obj_id=1001                                      
set @f_row_id =@ChHDID                                      
--set @vch_status2app_elm=268435547                      
--EXEC [Usp_Getapp_list_elm] 'ACTIVE', 'OBJECT_STATUS',@vch_status2app_elm output             
        
 declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');          
        
 declare @ChlnType as varchar(20),@chltyperowid as int          
  select @ChlnType = elm.name ,@chltyperowid = elm.row_id from tbl_app_list_elm elm , tbl_app_list e           
  where e.row_id = elm.list_elm2app_list           
  and elm.elm_ref ='CASHINVOICE' and e.list_ref ='CHALLEN_TYPE'                 
                                       
            
 set  @vch_doc_type2app_elm = @chltyperowid        
--select @vch_doc_type2app_elm=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref = 'CASHINVOICE'                                      
select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Receipt'                       
     
	declare @DELIVERED int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');

   IF(@sAddedGCRowIds<>'')                                      
   BEGIN                                      
		 declare @tAddedLr table (id int, lr_row_id int); declare @nRowCount int, @nIndex int=1;      
         insert into @tAddedLr select ROW_NUMBER() over( order by item asc) AS Id,  cast( isnull(item,0) as int) as lr_row_id 
								from dbo.SplitString(@sAddedGCRowIds,',')
		 select @nRowCount = @@ROWCOUNT;
		while 	(@nIndex <= @nRowCount) 
			begin 	
				print  'cs added lr count' + cast( @nRowCount as varchar) + ' Index ' + cast(@nIndex as varchar)
				select @nLrRowId = lr_row_id from @tAddedLr where id= @nIndex;
				
				set @nIndex=@nIndex+1;

				print 'Added CS LR - ' + cast(@nLrRowId as varchar);

				update TBL_LR_HEAD set lr_ops_status2app_elm=@DELIVERED , OPS_STATUS=@DELIVERED,ToPayPaymentStatus2App_Elm=@PaymentType where row_id = @nLrRowId;

				exec lgt_sp_upsert_lr_tracking @nLrRowId,@DELIVERED,@ChHDID,'CS',@LoginBranchID,@LoginUserID;
			
			
			END
    END                                      
                                     
                        
if(@isNew=1)                                      
begin                                      
		DECLARE @getCashNumber VARCHAR(150); 
		 DECLARE @docTypeRowId INT;
			SELECT @docTypeRowId = row_id 
			FROM TBL_DOCUMENT_TYPES 
			WHERE doc_type = 'CASHINVOICE';
		
		/* Pradeep 25-05-2026 call new num scheme or call existing num scheme SP */
		if (@bIsCallNewRefinedNumScheme = 1)
			exec lgt_sp_get_next_document_no @sDocType = 'CS',  @nLinkedRowId = @LoginBranchID, @sFinancialYear = '', @sNewDocNo =  @getCashNumber output;
		else 
			EXEC lgt_sp_GetCashInvoiceNumber  @LoginBranchID, @LoginGodownId  , @getCashNumber output;
		
		update TBL_CHALLEN_HEAD_SALES set challen_id=@getCashNumber,         
		chal_type2app_elm=@chltyperowid, chal_sale_sub_type=@ChlnType, chal_doc_type2app_elm =
		 @docTypeRowId,challen_god2godown=@LoginGodownId , _F_OBJ_ID = 1001,_f_row_id=@ChHDID,approvestatus2applist=@InitiatedchallenRowId
		 where row_id=@ChHDID;     
end                      
                      
select @CSCGST=ISNULL(CGST,0),@CSSGST=ISNULL(SGST,0),@CSIGST=ISNULL(IGST,0),@CSBankID=ISNULL(bank2Ledger,0),@receiptmode2AppElm=receiptmode2AppElm,@CSTDS=ISNULL(TDS,0),@CSDeduction=ISNULL(Deduction,0),@Total_Received_Amount=Total_Received_Amount,        
 
@csDate=create_dt, @CSAmount=ISNULL(total_amount,0),@CSNumber=ISNULL(challen_id,''),                  
@ChequeNumber=transaction_id,@ChequeDate=transaction_date,@IsFinal=isnull(isFinal,0) from TBL_CHALLEN_HEAD_SALES with(nolock) where row_id=@ChHDID              
--set @vch_remarks= 'CS Number: ' +@CSNumber+' ; CS Amount: '+cast(@CSAmount as varchar(20))+';';                                      
select @MOP=elm_ref from TBL_APP_LIST_ELM with(nolock) where row_id=@receiptmode2AppElm       

   --arc-2-2-25     
  update TBL_CHALLEN_HEAD_SALES set isFinal = @IsFinal where row_id = @ChHDID    
  update TBL_settlement_detail set settlement_by = @receiptmode2AppElm where challen2challen_head = @ChHDID      
  --arc-2-2-25  
  if(@receiptmode2AppElm=268435634) begin
  update TBL_CHALLEN_DETAILS_SALES set
  --set CSAmount =  isnull( BookingAmount,0) +isnull(AdditionalCharges,0)  , 
    RecievedAmount =0  
   where 
   chal_for2chal_head = @ChHDID 
   --and CSAmount <>isnull( BookingAmount,0) +isnull(AdditionalCharges,0)  
  end
  else begin
   update TBL_CHALLEN_DETAILS_SALES set CSAmount =  isnull(AdditionalCharges,0)   
   , RecievedAmount =isnull( BookingAmount,0) +isnull(AdditionalCharges,0) - isnull(Deduction,0)  
   where 
   chal_for2chal_head = @ChHDID and CSAmount <>isnull( BookingAmount,0) +isnull(AdditionalCharges,0)  
    end
	
  if @MOP not in ('CASH','CREDIT') begin
	set @csDate =(select  transaction_date from tbl_challen_head_sales where
	row_id = @ChHDID and @IsFinal =1)  
	update TBL_CHALLEN_HEAD_SALES set create_dt = @csDate where row_id = @ChHDID  and @IsFinal =1
end
 


if(@MOP <> 'CREDIT')                                      
begin                                      
             
 --Is Final Start            
		  exec lgt_sp_account_posting_cash_invoice
		  @ChHDID =@ChHDID,
		  @LoginBranchID =@LoginBranchID,
		  @LoginAccountID =@LoginAccountID,
		  @LoginUserID =@LoginUserID,
		  @LoginDeptID =@LoginDeptID,
		  @isNew =@isNew,
          @finYearID =@finYearID,
         @LoginGodownId =@LoginGodownId,
	     @ApproveRowid =@ApproveRowid
          
            
                      
                             
if(@sDeletedGcRowIds <> '')                            
 begin                            
  -- delete LR status reverse start                  
                      
	if(@JsonData <> '')                                          
	 begin                                          
	  -- delete LR status reverse start                                          
                        
	DECLARE @lr_data TABLE (     LrRowId INT,     StatusRowId INT,     DbAction VARCHAR(10) );                        
                        
	INSERT INTO @lr_data (LrRowId, StatusRowId, DbAction) SELECT LrRowId, StatusRowId, DbAction FROM OPENJSON(@JsonData) WITH (     LrRowId INT '$.LrRowId',     StatusRowId INT '$.StatusRowId',     DbAction VARCHAR(10) '$.DbAction' );                        
                        
	update a  set a.lr_ops_status2app_elm=b.StatusRowId,a.ToPayPaymentStatus2App_Elm=null  from tbl_lr_head a inner join @lr_data b on a.row_id = b.LrRowId and DbAction='Delete'                        
                                 
	 -- delete LR status reverse End                                          
	 end                             
                            
 -- delete LR status reverse End                            
 end                            
                            
end                                      
end                                      
---end proc                   

go
