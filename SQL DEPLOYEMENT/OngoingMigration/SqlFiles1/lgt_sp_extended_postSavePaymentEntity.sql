 -- exec lgt_sp_getBillReceiptList 268436497, '%',1
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_extended_postSavePaymentEntity' and type = 'P')
begin
   drop procedure [lgt_sp_extended_postSavePaymentEntity];
end
      go    
create procedure [dbo].[lgt_sp_extended_postSavePaymentEntity] (                            
                   
    @nRowId int,        
   @lIsNewEntry bit,           
   @nLoginBranchRowId int,          
   @sFinancialYear varchar(4),           
   @sAddedGcRowIds varchar(3000),          
   @sDeletedGcRowIds varchar(3000),        
   @sJsonEntity varchar(max)        
                               
 )                        
as                      
begin                       
  declare @sCustomErrMsg varchar(500) = ''                       
                
  declare  @siteid float,@vch_remarks varchar(450);                                    
  set @siteid =1   
  --update settled amound correctlt here start
  update tbl_bill_receipt_on_account_details set settled_amount=0 where on_account_details2receipt_head = @nRowId and is_payment=1
  DECLARE @totalToSettle FLOAT = 0
DECLARE @remaining FLOAT = 0


SELECT @totalToSettle =
    ISNULL(SUM(ISNULL(recd_amt,0)  + ISNULL(deduction,0)),0)
FROM tbl_bill_challans_det
WHERE bill_chal_det2bill_receipt = @nRowId AND is_payment=1

SET @remaining = @totalToSettle


DECLARE 
    @rowId INT,
    @balance FLOAT,
    @settled FLOAT,
    @available FLOAT,
    @applyAmount FLOAT

DECLARE settle_cursor CURSOR FOR
SELECT row_id, balance_amount, settled_amount
FROM tbl_bill_receipt_on_account_details
WHERE on_account_details2receipt_head = @nRowId AND  is_payment=1
ORDER BY row_id   

OPEN settle_cursor

FETCH NEXT FROM settle_cursor INTO @rowId, @balance, @settled

WHILE @@FETCH_STATUS = 0 AND @remaining > 0
BEGIN
    SET @available = @balance - @settled

    IF @available < 0
        SET @available = 0

    SET @applyAmount =
        CASE 
            WHEN @remaining <= @available THEN @remaining
            ELSE @available
        END

    IF @applyAmount > 0
    BEGIN
        UPDATE tbl_bill_receipt_on_account_details
        SET 
            settled_amount = settled_amount + @applyAmount
        WHERE row_id = @rowId AND is_payment=1
        AND (settled_amount + @applyAmount) <= balance_amount
    END

    SET @remaining = @remaining - @applyAmount

    FETCH NEXT FROM settle_cursor INTO @rowId, @balance, @settled
END

CLOSE settle_cursor
DEALLOCATE settle_cursor


UPDATE TBL_PAYMENT_RECEIPTS
SET net_pay =
    ISNULL((
        SELECT SUM(ISNULL(recd_amt,0) + ISNULL(deduction,0))
        FROM tbl_bill_challans_det
        WHERE bill_chal_det2bill_receipt = @nRowId  and is_payment=1
    ),0)
    -
    ISNULL((
        SELECT SUM(ISNULL(settled_amount,0))
        FROM tbl_bill_receipt_on_account_details
        WHERE on_account_details2receipt_head = @nRowId AND  is_payment=1
    ),0)
WHERE row_id = @nRowId



 
                        
  declare @billdate as datetime, @total_amount float ,@tdsamt float,@dedamt float  
  , @excessamt float                     
   ,@bill_createdby2branch int ,@bill_createdfor2bus_acc int,   
   @bill_createdfor2bus_dept int,                       
   @bill_createdby2user int ,  @paymode as int,                    
   @bill_for2bus_cust int,  @bill_number varchar(20), 
   @frombr varchar(250), @tobranch varchar(250)  ,@bankledgers int , @is_final int                   
              declare @RefrenceId varchar(max)
			  select @RefrenceId= bill_number from TBL_PAYMENT_RECEIPTS where row_id=@nRowId
			  
			  

 

  select @bill_number = bill_number, @billdate =billdate,@bill_createdby2branch =  
  bill_recfor2branch, @bill_createdfor2bus_acc = bill_createdfor2bus_acc                      
  ,@bill_createdfor2bus_dept = bill_createdfor2bus_dept , @paymode= receipt_type2app_elm, 
  @bill_createdby2user = bill_createdby2user, @bill_for2bus_cust = bill_for2bus_cust
  ,@total_amount = total_inv_rec_amt,@bankledgers = isnull(chq_bank2ledgers,0)
  , @is_final = isnull(isfinal,0)
   from TBL_PAYMENT_RECEIPTS WITH (NOLOCK) where row_id= @nRowId                      
 declare @settleamt float=0;
 SELECT 
    @settleamt =
        ISNULL((
            SELECT SUM(ISNULL(recd_amt,0))
            FROM tbl_bill_challans_det
            WHERE bill_chal_det2bill_receipt = @nRowId AND  is_payment=1
        ),0)
        -
        ISNULL((
            SELECT OnAccountAmt
            FROM TBL_PAYMENT_RECEIPTS
            WHERE row_id IN (
                SELECT on_account_id2receipt_head
                FROM tbl_bill_receipt_on_account_details
                WHERE on_account_details2receipt_head = @nRowId AND  is_payment=1
            )
        ),0);
   declare  @vmaster_row_id  as [int] =0,@vmaster2vouchertype as int =0                      
   ,@vch_doc_type2app_elm as int=0 ,@finYearID as int   =0  ,@Parentreference_row_id int                          
    
	select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Payment'   
	--  select * from TBL_VOUCHERTYPE with(nolock) where vt_name='Payment'   
 
   set @vmaster_row_id =0                      
   select top 1 @vmaster_row_id=row_id from TBL_VMASTER with(nolock) where _f_row_id=@nRowId
   and _f_obj_id=131                          
    and vmaster2vouchertype =@vmaster2vouchertype and row_id >0                    
                      
  if   exists(select top 1 row_id from  tbl_vmaster  with(nolock) where row_id =@vmaster_row_id)                             
  begin                            
    delete from tbl_vmaster where row_id =@vmaster_row_id        and row_id >0  
	delete from [TBL_REFERENCE ] where ref_vch_no2voucherdetail in (select row_id from
			    TBL_VOUCHER_DETAIL where voucherdetail2vmaster=@vmaster_row_id   and row_id >0)
	 delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster=@vmaster_row_id   and row_id >0                            
  end                      
            
   if @is_final =0                      
	begin                      
		set @sCustomErrMsg = replace('Receipt posting will post after Final Tick clicked. ', '{0}',                       
						@bill_number);                      
		goto Normal_Exit;                      
	end  
			

   select @total_amount = sum(recd_amt) + sum(isnull(tds,0)) + sum(isnull(deduction,0)) 
   , @dedamt= sum(isnull(deduction,0)) , @tdsamt =sum(isnull(tds,0)),
   @excessamt =  sum(isnull(excess_amt,0))
   from TBL_BILL_CHALLANS_DET WITH (NOLOCK) 
   where bill_chal_det2bill_receipt = @nRowId
   --select @total_amount=(@total_amount);
   declare @Net_Pay int;
   select @Net_Pay =net_pay from TBL_PAYMENT_RECEIPTS where row_id=@nRowId;
   declare  @voucherdetail2ledgers as int=0,@branchledger as int=0                      
   select @voucherdetail2ledgers = isnull((select bus_cust_ledger2ledgers from tbl_bus_cust  with(nolock)                      
			where row_id =  @bill_for2bus_cust ),0)                      
   	if @voucherdetail2ledgers =0                      
   begin   
   declare @ChallenNo varchar(max);
   SELECT @ChallenNo=bill_number FROM TBL_PAYMENT_RECEIPTS WHERE row_id = @nRowId;

  set @sCustomErrMsg = replace('Ledger Not Link To selected Customer,please link ledger to Customer ,save process aborted','{0}',                      
  @ChallenNo);                      
   goto Custom_Error_Exit;                      
   end  
   Declare @Debit_RowID int,@Credit_RowID int                      
		declare   @againstREFERENCE as int =268435683                    
		declare   @OnAccountREFERENCE as int =268435684                    
		set @Debit_RowID=268435687; set @Credit_RowID=268435634;                     
                       
  
   select  top 1 @finYearID=row_id from TBL_FIN_YEAR with(nolock) where (YEAR(year1))=
   YEAR(@billdate)-1                       
   and (YEAR(year2))= YEAR(@billdate)                       
                         
                     
   --set @vch_remarks='  Bill receipt:'+ @bill_number       
declare  @custname as varchar(200),@paymodedetails as varchar(200)                          
   select @custname = isnull((select cust_name from tbl_bus_cust  with(nolock)                          
   where row_id =  @bill_for2bus_cust ),0)  
   select  @paymodedetails = (select top 1 elm_ref from tbl_app_list_elm where 
   row_id = @paymode)

  --declare @referenceid as varchar(100)  
  --  select @referenceid = (select top 1 r.referenceid
  -- from [TBL_REFERENCE ]    r with (nolock),  
  -- TBL_BILL_CHALLANS_DET  bd  with (nolock) where bd.bill_chal2challan = r.row_id  and bd.is_payment=1
  -- and bill_chal_det2bill_receipt = @nRowId) 
  DECLARE @referenceid VARCHAR(MAX);

SELECT @referenceid = STUFF((
    SELECT ',' + r.referenceid
    FROM [TBL_REFERENCE ] r WITH (NOLOCK)
    INNER JOIN TBL_BILL_CHALLANS_DET bd WITH (NOLOCK)
        ON bd.bill_chal2challan = r.row_id
    WHERE bd.is_payment = 1
    AND bd.bill_chal_det2bill_receipt = @nRowId
    FOR XML PATH(''), TYPE
).value('.', 'NVARCHAR(MAX)'), 1, 1, '');
     set @vch_remarks='Payment NO.-'+ isnull(@bill_number,'') +','
   + isnull(@paymodedetails,'') +' , ISSUED TO '  + isnull(@custname ,'')    
   + ' against :' +isnull(@referenceid ,'')
       
  set @vmaster_row_id =0                      
  declare @OnAccount int,@onAccountAmt float;
select @OnAccount = isnull(OnAccount,0) ,@onAccountAmt=isnull(OnAccountAmt,0)  from TBL_PAYMENT_RECEIPTS where row_id=@nRowId


  if @total_amount <>0   

     begin 
	 if(@Net_Pay < 0)
	 begin
	 set @Net_Pay=0;
	 end
	 select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                       
   update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                             
   select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                    
                           
                      
   declare @series_id as varchar(50)                      
   Declare @tblseries_id table(InvoiceNumber varchar(50) )                        
   delete from @tblseries_id                      
   insert into @tblseries_id(InvoiceNumber) exec lgt_sp_GetCashSeriesNumber @nLoginBranchRowId                           
   SELECT @series_id=InvoiceNumber FROM @tblseries_id                         
                           
  declare  @BILLRECEIPTStblID int  =131     
                                       
     insert into   tbl_vmaster  (                      
      row_id, vch_date ,vch_remarks,  create_date,                       
      doc_num, vmaster2vouchertype ,vmaster2branch ,vmaster2busdept, vch_createdfor2bus_acc,                      
      vch_createdby2user ,vch_belongs2fin_year, vch_status2app_elm, series_id,                       
      vch_doc_type2app_elm, is_edit ,_f_row_id, _f_obj_id )                      
     values                      
      (@vmaster_row_id,@billdate ,@vch_remarks,getdate(),@bill_number,@vmaster2vouchertype,                      
      @bill_createdby2branch   , @bill_createdfor2bus_dept,@bill_createdfor2bus_acc,                       
      @bill_createdby2user,@finYearID ,268435647                      
     ,@series_id,  @vch_doc_type2app_elm,0,@nRowId,@BILLRECEIPTStblID  )                      
                      
      declare @vdetails_row_id    as [int]                                                                                                                     
      select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                   
      update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                 
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
  ---credit to vendor ledger                      
     
	 insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
    ,vch_amt_type2app_elm,narration)                      
    values (@vdetails_row_id,@Net_Pay+@tdsamt,@vmaster_row_id,@voucherdetail2ledgers
	,@Debit_RowID,'Debit') 
 
DECLARE @StartOffset BIGINT
DECLARE @InsertCount INT


SELECT @StartOffset = offset
FROM tbl_rowids WITH (UPDLOCK, HOLDLOCK)
WHERE tbl_id = 136
SELECT @InsertCount = COUNT(*)
FROM tbl_bill_challans_det
WHERE bill_chal_det2bill_receipt = @nRowId AND is_payment=1
-- Update offset correctly
UPDATE tbl_rowids
SET offset = offset + @InsertCount
WHERE tbl_id = 136


INSERT INTO [TBL_REFERENCE ]
(
    row_id,
    referenceid,
    amount,
    referencedate,
    ref_vch_no2voucherdetail,
    ref_branch2branch,
    ref_type2app_elm,
    amt_type2app_elm,
    party2Buscust,
    parent_ref2Reference,
    Total_Received_Amount,
    Ref_FromDocument
)
SELECT
    POWER(2,28)*@siteid +
    @StartOffset +
    ROW_NUMBER() OVER (ORDER BY d.bill_chal2challan)-1,

    ch.referenceid,
    ISNULL(d.recd_amt,0) + ISNULL(d.deduction,0) + ISNULL(d.tds,0),
    @billdate,
    @vdetails_row_id,
    @bill_createdby2branch,
    @againstREFERENCE,
    @Credit_RowID,
    @bill_for2bus_cust,
    0,
    0,
    'RECEIPT'

FROM tbl_bill_challans_det d
INNER JOIN [TBL_REFERENCE ] ch
    ON ch.row_id = d.bill_chal2challan
WHERE d.bill_chal_det2bill_receipt = @nRowId AND d.is_payment=1



   ---on account reference record insert start
				  

	IF EXISTS (
    SELECT 1 
    FROM tbl_bill_receipt_on_account_details
    WHERE on_account_details2receipt_head = @nRowId
    AND ISNULL(settled_amount,0) > 0 AND  is_payment=1
)
BEGIN

    DECLARE @StartOffset1 BIGINT
    DECLARE @InsertCount1 INT

    -- Lock and get starting offset
    SELECT @StartOffset1 = offset
    FROM tbl_rowids WITH (UPDLOCK, HOLDLOCK)
    WHERE tbl_id = 136

    -- Count rows to insert
    SELECT @InsertCount1 = COUNT(*)
    FROM tbl_bill_receipt_on_account_details
    WHERE on_account_details2receipt_head = @nRowId
    AND ISNULL(settled_amount,0) > 0  AND  is_payment=1

    -- Insert rows
    INSERT INTO [TBL_REFERENCE ]
    (
        row_id,
        referenceid,
        amount,
        referencedate,
        ref_vch_no2voucherdetail,
        ref_branch2branch,
        ref_type2app_elm,
        amt_type2app_elm,
        party2Buscust,
        parent_ref2Reference,
        Total_Received_Amount,
        Ref_FromDocument
    )
    SELECT
        POWER(2,28)*@siteid + 
        @StartOffset1 + ROW_NUMBER() OVER (ORDER BY d.row_id)-1,

        br.bill_number,
        d.settled_amount,
        @billdate,
        @vdetails_row_id,
        @bill_createdby2branch,
        @againstREFERENCE,
		
        @Debit_RowID,
        @bill_for2bus_cust,
        0,
        0,
        'RECEIPT'

    FROM tbl_bill_receipt_on_account_details d
    INNER JOIN TBL_PAYMENT_RECEIPTS br
        ON br.row_id = d.on_account_id2receipt_head
    WHERE d.on_account_details2receipt_head = @nRowId
    AND ISNULL(d.settled_amount,0) > 0 AND  d.is_payment=1

    -- Update offset exactly by inserted count
    UPDATE tbl_rowids
    SET offset = offset + @InsertCount1
    WHERE tbl_id = 136

END

	
	--on account reference record insert end
 --if @paymode ='CASH' --credit posting cash    
 if @bankledgers =0--if cash 
     begin                      
		  select @branchledger = isnull((select branches2ledgers from tbl_branch  with(nolock)                      
			where row_id =  @bill_createdby2branch ),0)                      
                         
			if @branchledger =0                      
			begin                      
				set @sCustomErrMsg = replace('branch Ledgers is not linked with the Ledger , save process aborted','{0}',                      
								@bill_number);                      
				goto Custom_Error_Exit;                      
			end   
			IF NOT EXISTS (
    SELECT 1 
    FROM tbl_ledgers WITH (NOLOCK)
    WHERE row_id = @branchledger
)
BEGIN
    SET @sCustomErrMsg = REPLACE(
        'branch Ledgers is not linked with the Ledger , save process aborted', '{0}',
        @bill_number
    );
    GOTO Custom_Error_Exit;
END
			select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
			update tbl_rowids  set offset = offset +1  where tbl_id = 134                         
			select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
               if(@Net_Pay=0)
			   begin
			insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration )                                    
			values (@vdetails_row_id,@Net_Pay,@vmaster_row_id,@branchledger,@Credit_RowID,'CREDIT')                        
           end
		   else
		   begin
		    	insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration )                                    
			values (@vdetails_row_id,(@Net_Pay - (@dedamt )),@vmaster_row_id,@branchledger,@Credit_RowID,'CREDIT')                        
          
		   end
	end
else
 begin
       	select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
			update tbl_rowids  set offset = offset +1  where tbl_id = 134                         
			select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                   if(   @Net_Pay=0) begin
			insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration )                                    
			values (@vdetails_row_id,(@Net_Pay),@vmaster_row_id,@bankledgers,@Credit_RowID,'CREDIT')                        
                                
             end
			 else begin
			 	insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration )                                    
			values (@vdetails_row_id,(@Net_Pay- (@dedamt + @tdsamt)),@vmaster_row_id,@bankledgers,@Credit_RowID,'CREDIT')                        
              
			 end
     end               
	end	 

	declare @IsOnAccount int=0;
	select @IsOnAccount= isnull(onaccount,0) from TBL_PAYMENT_RECEIPTS where row_id=@nRowId
	if(@IsOnAccount=1)
	begin
	declare @PayModeType int,	 @Onaccountledger int, @OnaccountAmount float,@branchledgeroAC int,@branchAc int;
	 select @PayModeType =isnull(receipt_type2app_elm,0) from TBL_PAYMENT_RECEIPTS where row_id=@nRowId
	 select @branchAc=isnull(bill_recfor2branch,0) from TBL_PAYMENT_RECEIPTS where row_id=@nRowId
	 select @branchledgeroAC=isnull(branches2ledgers,0) from TBL_BRANCH where row_id=@branchAc
	 select @OnaccountAmount =isnull(OnAccountAmt,0) from TBL_PAYMENT_RECEIPTS where row_id=@nRowId

	 if(@branchledgeroAC=0)
	 BEGIN
    SET @sCustomErrMsg = REPLACE(
        'branch Ledgers is not linked with the Ledger , save process aborted', '{0}',
        @bill_number
    );
    GOTO Custom_Error_Exit;
END
IF NOT EXISTS (
    SELECT 1 
    FROM TBL_LEDGERS 
    WHERE row_id = @branchledgeroAC
)
BEGIN
    SET @sCustomErrMsg = REPLACE(
        'Branch Ledger is not available, save process aborted',
        '{0}',
        @bill_number
    );
    GOTO Custom_Error_Exit;
END
	 if(@PayModeType=268435632)--cash
	 begin
	select  @Onaccountledger=@branchledgeroAC ;
	 end
	 else
	 begin
	select  @Onaccountledger=@bankledgers ; 
	 end
	  select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                       
   update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                             
   select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                    
                           
                      
  -- declare @series_id as varchar(50)                      
  -- Declare @tblseries_id table(InvoiceNumber varchar(50) )                        
   delete from @tblseries_id                      
   insert into @tblseries_id(InvoiceNumber) exec lgt_sp_GetCashSeriesNumber @nLoginBranchRowId                           
   SELECT @series_id=InvoiceNumber FROM @tblseries_id                         
                  select @custname = isnull((select cust_name from tbl_bus_cust  with(nolock)                          
   where row_id =  @bill_for2bus_cust ),0)  
   select  @paymodedetails = (select top 1 elm_ref from tbl_app_list_elm where 
   row_id = @paymode)

  insert into   tbl_vmaster  (                      
      row_id, vch_date ,vch_remarks,  create_date,                       
      doc_num, vmaster2vouchertype ,vmaster2branch ,vmaster2busdept, vch_createdfor2bus_acc,                      
      vch_createdby2user ,vch_belongs2fin_year, vch_status2app_elm, series_id,                       
      vch_doc_type2app_elm, is_edit ,_f_row_id, _f_obj_id )                      
     values                      
      (@vmaster_row_id,@billdate ,@vch_remarks,getdate(),@bill_number,@vmaster2vouchertype,                      
      @bill_createdby2branch   , @bill_createdfor2bus_dept,@bill_createdfor2bus_acc,                       
      @bill_createdby2user,@finYearID ,268435647                      
     ,@series_id,  @vch_doc_type2app_elm,0,@nRowId,131 ) 

		select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
			update tbl_rowids  set offset = offset +1  where tbl_id = 134                         
			select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                 
			insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration )                                    
			values (@vdetails_row_id,(@OnaccountAmount),@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                        
                      
			 select @Parentreference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                             
     update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                                                        
     select @Parentreference_row_id = POWER(2,28)*@siteid + isnull(@Parentreference_row_id,1)                                            
                       
   insert into [TBL_REFERENCE ](row_id,referenceid,amount,referencedate, ref_vch_no2voucherdetail,ref_branch2branch,                    
		  ref_type2app_elm,amt_type2app_elm,party2Buscust, parent_ref2Reference,  
		  Total_Received_Amount,Ref_FromDocument)                                                    
     values 
			(@Parentreference_row_id,@RefrenceId,@OnaccountAmount,@billdate, @vdetails_row_id,  
			 @bill_createdby2branch,@OnAccountREFERENCE,@Credit_RowID,@bill_for2bus_cust,0,0,'RECEIPT')      
			 
			 select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
			update tbl_rowids  set offset = offset +1  where tbl_id = 134                         
			select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1) 
             
			 	insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration )                                    
			values (@vdetails_row_id,(@OnaccountAmount),@vmaster_row_id,@Onaccountledger,@Credit_RowID,'Credit')                        
             

	end

if @dedamt >0 
begin 
	declare @dedLedger as int
		select top 1 @dedLedger=ISNULL(chrg_expenses2ledger,0)
		from TBL_CHRG_HEAD with(nolock) where chrg_code   in ('@DED','@DCT'   )                               
         

		   IF NOT EXISTS (
    SELECT 1 
    FROM tbl_ledgers WITH (NOLOCK)
    WHERE row_id = @dedLedger
)
BEGIN
    SET @sCustomErrMsg = REPLACE(
        'Deduction ChargeHead is not linked with the Ledger , save process aborted', '{0}',
        @bill_number
    );
    GOTO Custom_Error_Exit;
END
if(@Net_Pay <>0) begin
		   select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
			update tbl_rowids  set offset = offset +1  where tbl_id = 134                         
			select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                      
			insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration )                                    
			values (@vdetails_row_id,@dedamt,@vmaster_row_id,@dedLedger,@Credit_RowID,'CREDIT')                        
           end 
end

if @tdsamt >0 
begin 
--if(@Net_Pay <>0) begin
		declare @tdsLedger as int
		select top 1 @tdsLedger=ISNULL(chrg_expenses2ledger,0)
		from TBL_CHRG_HEAD with(nolock) where chrg_code   in ('@TDS'   )
		
     	select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
			update tbl_rowids  set offset = offset +1  where tbl_id = 134                         
			select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                      
			insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration)                                   
			values (@vdetails_row_id,@tdsamt,@vmaster_row_id,@tdsLedger,@Credit_RowID,'CREDIT')                        
    --end        
end
    declare @validmessage as varchar(150)            
   exec [lgt_sp_AccountPostingValidations] @vmaster_row_id,  @validmessage output             
 if len(@validmessage)>1                         
   begin                          
      set @sCustomErrMsg = replace(@validmessage,'{0}',   @bill_number);                          
      goto Custom_Error_Exit;                          
    end                                
  set @sCustomErrMsg =' Receipt Save successfully in Voucher : ' + @series_id                      
                        
   goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
   throw 50001, @sCustomErrMsg, 0;                      
                       
Normal_Exit:                      
                      
 end; 