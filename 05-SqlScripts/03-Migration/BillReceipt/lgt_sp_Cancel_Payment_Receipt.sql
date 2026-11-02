IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = 'lgt_sp_Cancel_Payment_Receipt' AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_Cancel_Payment_Receipt;
END
GO
Create PROCEDURE [dbo].[lgt_sp_Cancel_Payment_Receipt]    
(    
     @nRowId VARCHAR(MAX) ,       
     @nLoginBranch INT = 0,       
     @nLoginUser INT = 0,      
     @case INT = 0  -- 0 for receipt, 1 for payment
)    
AS    
BEGIN    
    SET NOCOUNT ON;    
          DECLARE @CancelPayment INT = dbo.rwf_fn_getAppListElmRowId('RECEIPT_STATUS','CANCEL');
		  set @nRowId=CAST(@nRowId as int)
    IF (@case = 0)  
    BEGIN  
		
        DECLARE @billnumber VARCHAR(100), @VmasterRowId INT, @wasPosted BIT = 0;
        SELECT @wasPosted = ISNULL(is_posting_dn,0) FROM tbl_receipts_head WHERE row_id=@nRowId;
        
        update tbl_receipts_head set status=@CancelPayment,cancel_user=@nLoginUser,isFinal=1 where row_id = @nRowId
		
		update reoa
		set reoa.not_allow=0
		from 
		tbl_receipts_head reoa
		left join TBL_RECEIPT_ON_ACCOUNT_DETAILS oa on oa.on_account_id2receipt_head=reoa.row_id
		where 
		oa.on_account_details2receipt_head=@nRowId
		and reoa.not_allow=1
		 
		 --revers challen rec amount
		 
UPDATE ch
SET ch.Total_Received_Amount = CASE WHEN ISNULL(ch.Total_Received_Amount, 0) >= src.TotalDeductionAmount
                                   THEN ISNULL(ch.Total_Received_Amount, 0) - src.TotalDeductionAmount ELSE 0 END,
    ch.is_not_allow = 0

FROM TBL_REFERENCE ch
INNER JOIN (
   
    SELECT 
        recdet2chalen_head,
        SUM(ISNULL(recd_amt, 0) + ISNULL(tds, 0) + ISNULL(deduction, 0)) AS TotalDeductionAmount
    FROM TBL_RECEIPT_DET
    WHERE recdet2rec_head = @nRowId
      AND recdet2chalen_head IS NOT NULL
    GROUP BY recdet2chalen_head
) src ON ch.row_id = src.recdet2chalen_head
WHERE @wasPosted = 1;



update TBL_RECEIPT_DET set recd_amt= 0,deduction= 0,tds=0 where recdet2rec_head=@nRowId


        SELECT @billnumber = bill_number 
        FROM tbl_receipts_head 
        WHERE row_id = @nRowId;
        select * from TBL_RECEIPT_DET where recdet2rec_head=@nRowId

        
        SELECT @VmasterRowId = row_id 
        FROM TBL_VMASTER 
        WHERE doc_num = @billnumber;

       
        DECLARE @reverseonaccount TABLE (
            receiptrowid INT,
            amount FLOAT
        );

       update r set is_not_allow=0
		from TBL_REFERENCE r
		left join TBL_RECEIPT_DET pd on pd.recdet2chalen_head=r.row_id
		where pd.recdet2rec_head=@nRowId
		and isnull(is_not_allow,0)=1

        INSERT INTO @reverseonaccount (receiptrowid, amount)
        SELECT 
            _f_row_id, 
            SUM(ISNULL(amount, 0)) 
        FROM [TBL_REFERENCE ] 
        WHERE ref_vch_no2voucherdetail IN (
            SELECT row_id 
            FROM TBL_VOUCHER_DETAIL 
            WHERE voucherdetail2vmaster = @VmasterRowId
        )
        AND _f_row_id IS NOT NULL
        GROUP BY _f_row_id; 

        UPDATE rh
        SET rh.on_account_settled_amount = ISNULL(rh.on_account_settled_amount, 0) - rev.amount
		--,not_allow=0
        FROM tbl_receipts_head rh
        INNER JOIN @reverseonaccount rev ON rh.row_id = rev.receiptrowid
		where isnull(rh.on_account_settled_amount,0) >=isnull(rev.amount,0);

		--delete posting
        delete from  [TBL_REFERENCE ] WHERE ref_vch_no2voucherdetail IN (
            SELECT row_id 
            FROM TBL_VOUCHER_DETAIL 
            WHERE voucherdetail2vmaster = @VmasterRowId
        ) 

		delete FROM TBL_VOUCHER_DETAIL WHERE voucherdetail2vmaster in( @VmasterRowId)
		delete FROM TBL_VMASTER WHERE row_id = @VmasterRowId

    END  


	    IF (@case = 1)  
    BEGIN  
       
        DECLARE @billnumberpay VARCHAR(100), @VmasterRowIdPay INT;
        
        update TBL_PAYMENT_HEAD set status=@CancelPayment,cancel_user=@nLoginUser,isFinal=1 where row_id = @nRowId
		
		update reoa
		set reoa.not_allow=0
		from 
		TBL_PAYMENT_HEAD reoa
		left join tbl_payment_on_account_details oa on oa.on_account_id2payment_id=reoa.row_id
		where 
		oa.on_account_details2payment_head=@nRowId
		and reoa.not_allow=1

        SELECT @billnumberpay = bill_number 
        FROM TBL_PAYMENT_HEAD 
        WHERE row_id = @nRowId;
        select * from TBL_RECEIPT_DET where recdet2rec_head=@nRowId

        
        SELECT @VmasterRowIdPay = row_id 
        FROM TBL_VMASTER 
        WHERE doc_num = @billnumberpay;

       
        DECLARE @reverseonaccountPay TABLE (
            Paymentrowid INT,
            amount FLOAT
        );

		update r set is_not_allow=0
		from [TBL_REFERENCE ] r
		left join TBL_PAYMENT_DET pd on pd.paydet2refrence=r.row_id
		where pd.paydet2pay_head=@nRowId
		and is_not_allow=1
       
        INSERT INTO @reverseonaccountPay (Paymentrowid, amount)
        SELECT 
            _f_row_id, 
            SUM(ISNULL(amount, 0)) 
        FROM [TBL_REFERENCE ] 
        WHERE ref_vch_no2voucherdetail IN (
            SELECT row_id 
            FROM TBL_VOUCHER_DETAIL 
            WHERE voucherdetail2vmaster = @VmasterRowIdPay
        )
        AND _f_row_id IS NOT NULL
        GROUP BY _f_row_id; 

        UPDATE rh
        SET rh.on_account_settled_amount = ISNULL(rh.on_account_settled_amount, 0) - rev.amount
		--,not_allow=0
        FROM TBL_PAYMENT_HEAD rh
        INNER JOIN @reverseonaccountPay rev ON rh.row_id = rev.Paymentrowid
		where isnull(rh.on_account_settled_amount,0) >=isnull(rev.amount,0);
		--delete posting
        delete from  [TBL_REFERENCE ] WHERE ref_vch_no2voucherdetail IN (
            SELECT row_id 
            FROM TBL_VOUCHER_DETAIL 
            WHERE voucherdetail2vmaster = @VmasterRowIdPay
        ) 

		delete FROM TBL_VOUCHER_DETAIL WHERE voucherdetail2vmaster in( @VmasterRowIdPay)
		delete FROM TBL_VMASTER WHERE row_id = @VmasterRowIdPay

    END  

END
