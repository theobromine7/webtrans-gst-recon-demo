        
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveCreditInvoiceEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveCreditInvoiceEntity;
end

go
         
          
CREATE proc [dbo].[lgt_sp_postSaveCreditInvoiceEntity]                                         
(@ChHDID int,@LoginBranchID int,@LoginAccountID int,@LoginUserID int,
@LoginDeptID int,@isNew int,@sLRLastStatusIDs varchar(max),
@sDeletedGcRowIds varchar(max),@sAddedGCRowIds varchar(max),@JsonData varchar(max),@finYearID int,
@ManualInvoiceNo bit = 0,@InvoiceNo varchar(250) = NULL)
              
AS                                          
BEGIN     
IF EXISTS
(
    SELECT 1
    FROM tbl_bill_challans_det
    WHERE bill_chal2challan = @ChHDID
      AND ISNULL(is_payment,0) = 0
)
BEGIN
    THROW 50001,
    'Payment Entry already exists for this Credit Invoice. Please Refresh.',
    1;
END;
declare @createdate datetime2;
select @createdate=isnull(create_dt,'0001-01-01 00:00:00') from TBL_CHALLEN_HEAD_SALES where row_id=@ChHDID;
if(@createdate='0001-01-01 00:00:00')
begin
update TBL_CHALLEN_HEAD_SALES set create_dt=GETDATE() where row_id=@ChHDID;
end

Declare @Debit_RowID int,@Credit_RowID int,@NEWREFERENCE int;                        
EXEC [Usp_Getapp_list_elm] 'CREDIT', 'BILL_RECEIPT_TYPES',@Credit_RowID output                      
EXEC [Usp_Getapp_list_elm] 'DEBIT', 'VOUVHER_TYPE',@Debit_RowID output            
EXEC [Usp_Getapp_list_elm] 'NEWREFERENCE', 'REFERNCE_TYPE' ,@NEWREFERENCE output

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
                                  
                                        
select @vch_doc_type2app_elm=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref = 'CREDITINVOICE'              
select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Sales'                                          
  
  
            UPDATE lh
SET lh.is_used_after_closed = 0
FROM tbl_lr_head lh
WHERE lh.row_id in(select chal_for2challr_head from TBL_CHALLEN_CHARGES_SALES  where chal_for2chal_head = @ChHDID )

     
if(@isNew=1)                                          
begin          
Declare @CREDITINVOICE int   

 select @CREDITINVOICE=row_id from tbl_app_list_elm where elm_ref='CREDITINVOICE'   
		DECLARE @getCashNumber VARCHAR(150), @nBillingState int,@isinvoicecom int=0;     
		select @nBillingState=chal_for2billingState from TBL_CHALLEN_HEAD_SALES where row_id=@ChHDID;
		IF ISNULL(@ManualInvoiceNo, 0) = 1
		BEGIN
			SET @InvoiceNo = NULLIF(LTRIM(RTRIM(@InvoiceNo)), '');
			IF @InvoiceNo IS NULL
				THROW 50001, 'Please enter a manual invoice number.', 1;
			IF LEN(@InvoiceNo) > 50
				THROW 50001, 'Manual invoice number cannot exceed 50 characters.', 1;

			IF EXISTS
			(
				SELECT 1
				FROM TBL_CHALLEN_HEAD_SALES WITH (UPDLOCK, HOLDLOCK)
				WHERE challen_id = @InvoiceNo
				  AND row_id <> @ChHDID
			)
				THROW 50001, 'This invoice number is already in use.', 1;

			UPDATE TBL_CHALLEN_HEAD_SALES
			SET challen_id = @InvoiceNo,
				chal_type2app_elm = @CREDITINVOICE,
				bill_currunt_branch = @LoginBranchID
			WHERE row_id = @ChHDID;
		END
		ELSE
		BEGIN
		select @isinvoicecom=ISNULL(def_value,0) from TBL_APP_CONFIG_VAR where var_name='LGT_IS_SHOW_INVOICE_FEILD'
		if(@isinvoicecom = 1) begin
		EXEC lgt_sp_GetCreditInvoiceNumber  @LoginBranchID, @getCashNumber output , @nBillingState ,@ChHDID                             
		end
		else
		begin
	EXEC lgt_sp_GetCreditInvoiceNumber  @LoginBranchID, @getCashNumber output , @nBillingState                      

		end
		update TBL_CHALLEN_HEAD_SALES set challen_id=@getCashNumber,chal_type2app_elm=@CREDITINVOICE 
		, bill_currunt_branch = @LoginBranchID
		 where row_id=@ChHDID;                          
		END;
end                          
                          
select @CSCGST=ISNULL(CGST,0),@CSSGST=ISNULL(SGST,0),@CSIGST=ISNULL(IGST,0),@CSDiscount=ISNULL(Discount,0),@Total_Received_Amount=grand_Total,                      
		@csDate=create_dt, @CSAmount=ISNULL(total_amount,0),@CSNumber=ISNULL(challen_id,''),                      
		@IsFinal=isnull(isFinal,0),@chal_for2bus_cust=chal_for2bus_cust , @nTransportMode=transport_mode2app_elm
from TBL_CHALLEN_HEAD_SALES with(nolock) where row_id=@ChHDID             
 
 --- Update GST Percent to Challen Head -----------------------------------
Declare @CGST float,@SGST float,@IGST float,@UGST float              
select top 1 @CGST=cgst_reg,@SGST=sgst_reg,@IGST=igst_reg,@UGST=ugst_reg from TBL_GST_TAX_DTLS with(nolock)  where gst_mode=@nTransportMode

update TBL_CHALLEN_HEAD_SALES 

	set cgstPEr=case when CGST>0 then @CGST else 0 end,
	 SgstPEr=case when SGST>0 then @SGST else 0 end,
	 IgstPEr=case when IGST>0 then @IGST else 0 end
where row_id=@ChHDID     
-------------------------------------------------------------------------------
select top 1 @PartyName=cust_name from TBL_BUS_CUST where row_id=@chal_for2bus_cust           
                                         
                 ---update deleted lrid satus
				 
 IF @sDeletedGcRowIds IS NOT NULL AND LEN(@sDeletedGcRowIds) > 0
BEGIN
--    PRINT 'Deleted Row IDs: ' + @sDeletedRowIds;


UPDATE TBL_LR_HEAD SET lr_billing_status2app_elm= null,is_used_after_closed = 1 WHERE row_id IN (select Val from [dbo].[fn_String_To_Table] (@sDeletedGcRowIds,',',0));
UPDATE TBL_LR_CHARGES SET lr_chrg_challan2challen= null WHERE
 lr_chrg_challan2challen=@ChHDID  and lr_chrg_item2lr_head IN (select Val from [dbo].[fn_String_To_Table] (@sDeletedGcRowIds,',',0));
END

 -------------------IS FINAL START------------------------------------------------------------------               
           
 if @IsFinal=1                
 begin
 exec lgt_sp_account_posting_credit_invoice
  @ChHDID =@ChHDID,
  @LoginBranchID =@LoginBranchID,
  @LoginAccountID =@LoginAccountID,
  @LoginUserID =@LoginUserID,
  @LoginDeptID =@LoginDeptID,
  @isNew =@isNew,
  @finYearID =@finYearID
 end                
                 
 ---------------IS FINAL END------------------------------------------------------------------------                
                
 if(@sAddedGCRowIds<>'')                                          
   begin                                          
                               
	declare @BILL_CLOSED_Row_ID int = dbo.rwf_fn_getAppListElmRowId('LR_BILLING_STATUS','BILL_CLOSED');        
	declare @DELIVERED int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');        
                
                
	update TBL_LR_HEAD set lr_billing_status2app_elm=@BILL_CLOSED_Row_ID where row_id in (                                            
		select CDS.chal_for2challr_head from TBL_CHALLEN_DETAILS_SALES  CDS with(nolock) inner join                                 
	 TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.chal_for2challr_head where CDS.chal_for2chal_head=@ChHDID                                
	 and CDS.chal_for2challr_head in (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sAddedGCRowIds,','))                                
	 )                                          
    -- LR status update delivered end                                          
    end                                  
           
if(@sDeletedGcRowIds <> '')                                
 begin                                
  -- delete LR status reverse start                      
                          
if(@JsonData <> '')                                              
 begin                            
  -- delete LR status reverse start                                              
                            
DECLARE @lr_data TABLE (     LrRowId INT,     StatusRowId INT,     DbAction VARCHAR(10) );                            
               
INSERT INTO @lr_data (LrRowId, StatusRowId, DbAction) SELECT LrRowId, StatusRowId, DbAction FROM OPENJSON(@JsonData) WITH ( LrRowId INT '$.LrRowId',     StatusRowId INT '$.StatusRowId',     DbAction VARCHAR(10) '$.DbAction' );                            
                            
update a  set a.lr_ops_status2app_elm=b.StatusRowId  from tbl_lr_head a inner join @lr_data b on a.row_id = b.LrRowId and DbAction='Delete'                            
                                     
 -- delete LR status reverse End                                              
 end                                 
                                
 -- delete LR status reverse End                                
 end                                
                                
--end                                          
end                                          
---end proc 
