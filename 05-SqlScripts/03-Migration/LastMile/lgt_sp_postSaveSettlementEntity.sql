if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveSettlementEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveSettlementEntity;
end

go 

CREATE PROCEDURE [dbo].[lgt_sp_postSaveSettlementEntity]                                     

(@settHead int,@sDeletedGcRowIds varchar(max),@sAddedGCRowIds varchar(max),@LoginBranchID int,                                    

@LoginDeptID int,@LoginAccountID int,@LoginUserID int,@finYearID int,@isNew int,@LoginGodownId int=null)                                    

as                                    

begin                       

		Declare @settlement_no varchar(50),@entry_date datetime2,@financialyer2finyear int,@settlement_by int, @IsStopCashCheckPosting int=0,           

			@remark varchar(150),@isFinal int,@payment_status2app_elm int,@bank2Ledger int,@set_for2bus_cust int,                                    

			@siteid int,@vmaster2vouchertype int,@BILLRECEIPTStblID int,@BILLRECEIPTSdettblID int,                                          

			@ChallenHeadSalestblID int,@tblVoucharDetailstblID int,@tblVmastertblID int ,            

			@settheadpayment_status2app_elm int,@set_for2ts_head int;                                    

          select @IsStopCashCheckPosting=isnull(def_value,0) from TBL_APP_CONFIG_VAR where var_name='LGT_IS_STOP_CHECK_POSTING_FROM_DS'

        
	 DECLARE @ApprovechallenRowId INT = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS','APPROVE');             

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

		 

		if @isNew = 1                                    

		begin                                    

			EXEC lgt_sp_GetSettlementNumber @LoginBranchID,@settlement_no output                                    

                                    

			update tbl_settlement_head set settlement_no=@settlement_no,savethrangularpage =1,set2godown=@LoginGodownId where row_id=@settHead                                    

		end          

		

		-- additional amount logic start

	-- Additional amount logic START

DECLARE @challenheadRowId INT;
DECLARE @ADCHeadId INT;
DECLARE @rowId_challen_chargesale INT;
DECLARE @AdditionalCharge DECIMAL(19,4);

-- Get @ADC charge head
SELECT TOP (1)
    @ADCHeadId = row_id
FROM dbo.TBL_CHRG_HEAD
WHERE chrg_code = '@ADC'
ORDER BY row_id;

IF ISNULL(@ADCHeadId, 0) = 0
    THROW 51202, 'Charge head @ADC was not found.', 1;

-- Process all challans for this settlement, including NULL and zero amounts
--DECLARE additional_charge_cursor CURSOR LOCAL FAST_FORWARD FOR
--    SELECT
--        sd.challen2challen_head,
--        CONVERT(DECIMAL(19,4), SUM(ISNULL(sd.additionalcharge, 0)))
--    FROM dbo.TBL_settlement_detail AS sd
--    WHERE sd.challen2challen_head IS NOT NULL
--      AND ISNULL(sd.is_cancel, 0) = 0
--    GROUP BY sd.challen2challen_head
--    ORDER BY sd.challen2challen_head;
DECLARE additional_charge_cursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT
        x.challen2challen_head,
        CONVERT(DECIMAL(19,4), SUM(ISNULL(sd.additionalcharge, 0)))
    FROM (SELECT DISTINCT challen2challen_head
          FROM dbo.TBL_settlement_detail
          WHERE set_for2st_head = @settHead
            AND challen2challen_head IS NOT NULL
            AND ISNULL(is_cancel, 0) = 0) AS x
    JOIN dbo.TBL_settlement_detail AS sd
      ON sd.challen2challen_head = x.challen2challen_head
     AND ISNULL(sd.is_cancel, 0) = 0
    GROUP BY x.challen2challen_head
    ORDER BY x.challen2challen_head;
OPEN additional_charge_cursor;

FETCH NEXT FROM additional_charge_cursor
INTO @challenheadRowId, @AdditionalCharge;

WHILE @@FETCH_STATUS = 0
BEGIN
    -- If @ADC charge already exists, update it even when amount is NULL or zero
    IF EXISTS
    (
        SELECT 1
        FROM dbo.TBL_CHALLEN_CHARGES_SALES
        WHERE chal_for2chal_head = @challenheadRowId
          AND chal_charges2charg_head = @ADCHeadId
    )
    BEGIN
        UPDATE dbo.TBL_CHALLEN_CHARGES_SALES
        SET charges_amount = @AdditionalCharge,
            updatedate = GETDATE()
        WHERE chal_for2chal_head = @challenheadRowId
          AND chal_charges2charg_head = @ADCHeadId;
    END
    ELSE
    BEGIN
        -- Insert only when the amount is greater than zero
        IF @AdditionalCharge > 0
        BEGIN
            SELECT
                @rowId_challen_chargesale =
                    NEXT VALUE FOR dbo.seq_CHALLEN_CHARGES_SALES;

            INSERT INTO dbo.TBL_CHALLEN_CHARGES_SALES
            (
                row_id,
                chal_for2chal_head,
                chal_charges2charg_head,
                charges_amount,
                _f_row_id,
                _f_obj_id,
                createdate,
                chal_for2challr_head,
                chal_chrg_bp2app_elm
            )
            SELECT TOP (1)
                @rowId_challen_chargesale,
                @challenheadRowId,
                @ADCHeadId,
                @AdditionalCharge,
                ccs._f_row_id,
                ccs._f_obj_id,
                GETDATE(),
                ccs.chal_for2challr_head,
                ccs.chal_chrg_bp2app_elm
            FROM dbo.TBL_CHALLEN_CHARGES_SALES AS ccs
            WHERE ccs.chal_for2chal_head = @challenheadRowId
            ORDER BY ccs.row_id;

            IF @@ROWCOUNT = 0
                THROW 51203,
                    'Cannot create @ADC charge because the challan has no charge-template row.',
                    1;
        END;
    END;

    FETCH NEXT FROM additional_charge_cursor
    INTO @challenheadRowId, @AdditionalCharge;
END;

CLOSE additional_charge_cursor;
DEALLOCATE additional_charge_cursor;

-- Additional amount logic END



		-- additional amount logic start

                 ---

				declare @setlementtype int=-1;

				select @setlementtype= settlement_by from TBL_Settlement_Head where row_id=@settHead









    /*
       LR accounting cleanup/re-posting is intentionally owned by
       dbo.lgt_sp_account_posting_settlement_lr.  Keeping it there makes the
       reference, voucher-detail, voucher-master and receipt deletes one
       atomic operation with the replacement posting.
    */







				 ---

                                    

		select top 1 @settlement_no=settlement_no,@entry_date=entry_date, @financialyer2finyear=financialyer2finyear,                                    

		@settlement_by=settlement_by,@remark=remark,@isFinal=isFinal,@payment_status2app_elm=payment_status2app_elm,                                    

		@bank2Ledger=bank2Ledger,@set_for2bus_cust=set_for2bus_cust, @settheadpayment_status2app_elm=isnull(payment_status2app_elm,0),@set_for2ts_head=set_for2ts_head                                      

		from tbl_settlement_head with(nolock) where row_id=@settHead                                    

                        update TBL_settlement_detail set   settlement_by= @settlement_by where   set_for2st_head=    @settHead

        -- PARTIAL_SETTLEMENT_GUARD
        declare @LGT_IS_PARTIAL_CS int=0;
        select @LGT_IS_PARTIAL_CS=ISNULL(TRY_CONVERT(int,def_value),0)
        from dbo.TBL_APP_CONFIG_VAR where var_name='LGT_IS_PARTIAL_CS';

        if @LGT_IS_PARTIAL_CS=1
        begin


            --if @isNew=0 and exists
            --(
            --    select 1 from dbo.TBL_SETTLEMENT_DETAIL sd
            --    join dbo.TBL_CHALLEN_HEAD_SALES ch on ch.row_id=sd.challen2challen_head
            --    where sd.set_for2st_head=@settHead
            --      and NULLIF(ch.latest_settlement_no,'') is not null
            --      and ch.latest_settlement_no<>@settlement_no
            --)
            --    throw 51111,'This CS belongs to a newer settlement. Refresh the page; the older settlement cannot be changed.',1;

            if @isNew=1 and exists
            (
                select 1 from dbo.TBL_SETTLEMENT_DETAIL current_sd
                join dbo.TBL_SETTLEMENT_DETAIL other_sd
                  on other_sd.challen2challen_head=current_sd.challen2challen_head
                 and other_sd.set_for2st_head<>@settHead
                 and ISNULL(other_sd.is_cancel,0)=0
                join dbo.TBL_SETTLEMENT_HEAD other_sh on other_sh.row_id=other_sd.set_for2st_head
                where current_sd.set_for2st_head=@settHead and ISNULL(other_sh.isFinal,0)=0
            )
                throw 51112,'This CS is already reserved in another open settlement.',1;

            if exists
            (
                select 1
                from dbo.TBL_SETTLEMENT_DETAIL sd
                where sd.set_for2st_head=@settHead and ISNULL(sd.is_cancel,0)=0
                  and ISNULL(sd.payment_status2app_elm,0) not in (select row_id
        FROM dbo.TBL_APP_LIST_ELM
          WHERE elm_ref = 'CREDIT')
		  and isnull(sd.challen2challen_head,0) <> 0
                group by sd.challen2challen_head,sd.lr2lr_head
                having SUM(ISNULL(sd.Total_Received_Amount,0)+ISNULL(sd.TDS,0)+ISNULL(sd.Deduction,0))<0
                    or
                    (
                        dbo.lgt_fn_challan_lr_pending_amount(sd.challen2challen_head,sd.lr2lr_head,@settHead)+SUM(ISNULL(sd.additionalcharge,0))>0
                        and SUM(ISNULL(sd.Total_Received_Amount,0)+ISNULL(sd.TDS,0)+ISNULL(sd.Deduction,0))<=0
                    )
                    or SUM(ISNULL(sd.Total_Received_Amount,0)+ISNULL(sd.TDS,0)+ISNULL(sd.Deduction,0))>
                       dbo.lgt_fn_challan_lr_pending_amount(sd.challen2challen_head,sd.lr2lr_head,@settHead)+SUM(ISNULL(sd.additionalcharge,0))+0.01
            )
                throw 51113,'Settlement amount must be positive when pending amount exists and cannot exceed the pending CS amount.',1;

            update sd
               set total_pending_amount=dbo.lgt_fn_challan_lr_pending_amount(sd.challen2challen_head,sd.lr2lr_head,@settHead)+ISNULL(sd.additionalcharge,0)
            from dbo.TBL_SETTLEMENT_DETAIL sd where sd.set_for2st_head=@settHead;

            update ch set latest_settlement_no=@settlement_no
            from dbo.TBL_CHALLEN_HEAD_SALES ch
            where exists (select 1 from dbo.TBL_SETTLEMENT_DETAIL sd
                          where sd.set_for2st_head=@settHead and sd.challen2challen_head=ch.row_id
                            and ISNULL(sd.is_cancel,0)=0);
        end   

		

                                    

		 if(@sAddedGCRowIds<>'')                                                  

		 begin                                    

                                    

				update TBL_CHALLEN_HEAD_SALES set chal_status=@SETTLED,isFinal=1 where row_id in  

				(select cast( isnull(item,0) as int) as item from dbo.SplitString(@sAddedGCRowIds,','))                                    

                             

				

				update LH set LH.ToPayPaymentStatus2App_Elm=SD.payment_status2app_elm                 

						from TBL_settlement_detail SD inner join TBL_LR_HEAD LH  on LH.row_id=SD.lr2lr_head             

						where SD.challen2challen_head in (select cast( isnull(item,0) as int) as item                 

						from dbo.SplitString(@sAddedGCRowIds,','))                

						and SD.set_for2st_head=@settHead and isnull(SD.ops_status2app_elm,0) not in (@RTO_T,@RETURN_T)                 

						and lh.lr_payment_type2app_elm=@TO_PAY_row_id                

                

				update LH set LH.PaidPaymentStatus2App_Elm=SD.payment_status2app_elm                 

						from TBL_settlement_detail SD inner join TBL_LR_HEAD LH                

						on LH.row_id=SD.lr2lr_head                

						where SD.challen2challen_head in (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sAddedGCRowIds,','))                                    

						and SD.set_for2st_head=@settHead and isnull(SD.ops_status2app_elm,0)           

						not in (@RTO_T,@RETURN_T) and lh.lr_payment_type2app_elm=@PAID_row_id                

                                    

		 end                                    

                                    

		 if(@sDeletedGcRowIds <>'')    ------------------------------------------------------------------------------                 

		 begin                                    

				 update TBL_CHALLEN_HEAD_SALES set chal_status=null, isFinal=0 where row_id in             

				 (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedGcRowIds,','))               

                 

				 --update LH set LH.lr_ops_status2app_elm=CDS.last_lr_ops_status2app_elm , LH.OPS_STATUS=CDS.last_lr_ops_status2app_elm                 

				 --FROM TBL_CHALLEN_DETAILS_SALES CDS                

					--	inner join TBL_LR_HEAD LH on LH.row_id= CDS.chal_for2challr_head                

				 --WHERE CDS.chal_for2chal_head IN                

					--		(select cast( isnull(item,0) as int) as item
					--		from dbo.SplitString(@sDeletedGcRowIds,','))                          
					UPDATE LH
                 SET LH.lr_ops_status2app_elm = CDS.last_lr_ops_status2app_elm,
                     LH.OPS_STATUS            = CDS.last_lr_ops_status2app_elm
                 FROM dbo.TBL_CHALLEN_DETAILS_SALES CDS
                 INNER JOIN dbo.TBL_LR_HEAD LH
                     ON LH.row_id = CDS.chal_for2challr_head
                 WHERE CDS.chal_for2chal_head IN
                 (
                     SELECT TRY_CONVERT(INT, item)
                     FROM dbo.SplitString(@sDeletedGcRowIds, ',')
                     WHERE TRY_CONVERT(INT, item) IS NOT NULL
                 )
                 AND NOT EXISTS
                 (
                     SELECT 1
                     FROM dbo.TBL_SETTLEMENT_DETAIL SD2
                     INNER JOIN dbo.TBL_SETTLEMENT_HEAD SH2
                         ON SH2.row_id = SD2.set_for2st_head
                     WHERE SD2.lr2lr_head = LH.row_id
                       AND ISNULL(SD2.is_cancel, 0) = 0
                       AND ISNULL(SH2.isFinal, 0) = 1
                       AND SD2.ops_status2app_elm IN
                           (@DELIVERY_DONE, @RETURN_T, @RTO_T)
                 );
                                    

				if @settlement_by =1                                    

				  begin                                    

					  declare @temposheetIds varchar(max)                                    

					  select distinct @temposheetIds=COALESCE(@temposheetIds + ', ', '') + set_for2ts_head  from TBL_settlement_detail where challen2challen_head in  (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedGcRowIds,','))               
    

                

					  update TBL_TEMPOSHEET_HEAD set ts_status2app_elm=@CREATED where row_id in (select cast( isnull(item,0) as bigint) as item from dbo.SplitString(@temposheetIds,','))                                    

				 end                                    

                                    

		 end                                    

		 --Change status @sDeletedGcRowIds to null for TBL_CHALLEN_HEAD_SALES End ---                                    

		 -----------------------------------------------------------------------------------------------------------                                   

		-- if settlement type is temposheet Start--- --################################################################################                                      

		if @settlement_by =1                                  

		begin                                    

                

					-- change status temposheet to SETTLED Start ----                                    

				 update TBL_TEMPOSHEET_HEAD set ts_status2app_elm=@SETTLED where row_id=@set_for2ts_head                                    

					-- change status temposheet to SETTLED End ----                    

              

			  ---Update LR status ----------------------------------------------------------------

			  if (@isFinal=1)  -- Upadte LR status only after finalized

			  BEGIN

					declare @settlement_detail table(  Id int primary key, lr_row_id int, ops_status int)                                             

					declare @nnnLRCounts int = 0, @nnnLRIndex int = 0                                              

				

					insert into @settlement_detail (Id,lr_row_id,ops_status)                                              

					select ROW_NUMBER() over( order by lr2lr_head asc) AS Id, lr2lr_head as lr_row_id,ops_status2app_elm  ops_status                                    

					from TBL_settlement_detail where set_for2st_head=@settHead

				

					set @nnnLRCounts=@@rowcount;  set @nnnLRIndex = 1;      

					while (@nnnLRIndex <= @nnnLRCounts)                                                           

						begin  



							Declare @lr_row_id int, @ops_status int;   

							select @lr_row_id=lr_row_id, @ops_status=ops_status  from @settlement_detail where Id=@nnnLRIndex;   



							set @ops_status = case when @ops_status=@DELIVERY_DONE then @nDelivered 

													when   @ops_status=@RETURN_T then @nReturned 

													when   @ops_status=@RTO_T then @nRTO end ;

						

							 

						

							update tbl_lr_head set lr_ops_status2app_elm =  @ops_status, OPS_STATUS = @ops_status where row_id =@lr_row_id;

						

							exec lgt_sp_upsert_lr_tracking @lr_row_id,@ops_status,@settHead,'SETTLEMENT',@LoginBranchID,@LoginUserID



							set @nnnLRIndex = @nnnLRIndex + 1;

						end

				END

			---------------------------------------------------------------------------



				 update TBL_CHALLEN_HEAD_SALES set receiptmode2AppElm = @CREDIT,chal_status=null 

				 ,isFinal=@isFinal       

				 where row_id in  ( select challen2challen_head from TBL_settlement_detail with(nolock) where             

										 set_for2st_head=@settHead and payment_status2app_elm=@CREDIT                 

										 and ops_status2app_elm=@DELIVERY_DONE

								 )                

                 

				 update CHS set CHS.TDS=SD.TDS,CHS.Deduction=SD.Deduction,CHS.Total_Received_Amount=            

				 SD.Total_Received_Amount,                

				 CHS.receiptmode2AppElm=SD.payment_status2app_elm,CHS.bank2Ledger=SD.bank2Ledger                

				 from TBL_settlement_detail SD                 

						inner join TBL_CHALLEN_HEAD_SALES CHS on SD.challen2challen_head=CHS.row_id                

				 where SD.set_for2st_head=@settHead  and  isnull(SD.payment_status2app_elm,0)<>@CREDIT                 

						and SD.ops_status2app_elm=@DELIVERY_DONE                

                

				 update CDS set CDS.TDS=SD.TDS,CDS.Deduction=SD.Deduction                

					 from TBL_settlement_detail SD                 

					 inner join TBL_CHALLEN_HEAD_SALES CHS on SD.challen2challen_head=CHS.row_id                

					 inner join TBL_CHALLEN_DETAILS_SALES CDS on CHS.row_id=CDS.chal_for2chal_head                

					 where SD.set_for2st_head=@settHead  and  isnull(SD.payment_status2app_elm,0)<>@CREDIT                 

					 and SD.ops_status2app_elm=@DELIVERY_DONE                

                                   

		end                                    

		-- if settlement type is temposheet End---        

		else      

		begin      

				update TBL_CHALLEN_HEAD_SALES set receiptmode2AppElm = @CREDIT,chal_status=null ,isFinal=@isFinal    where row_id in           

				( select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead and payment_status2app_elm=@CREDIT           

				)       

		end      

		--Posting process if IsFinal is =1 Start---                                    

		                                  

		if @isFinal=1                                  

		begin                  

		IF EXISTS
(
    SELECT 1
    FROM TBL_SETTLEMENT_DETAIL sd
    INNER JOIN TBL_CHALLEN_HEAD_SALES ch
        ON ch.row_id = sd.challen2challen_head
    WHERE ch.approvestatus2applist = @ApprovechallenRowId
      AND sd.payment_status2app_elm IN (268435632, 268435634)
      AND sd.set_for2st_head = @settHead
)
BEGIN
    DECLARE @ChallenId NVARCHAR(MAX);

    SELECT @ChallenId = STRING_AGG(CONVERT(NVARCHAR(MAX), ch.challen_id), ', ')
    FROM TBL_SETTLEMENT_DETAIL sd
    INNER JOIN TBL_CHALLEN_HEAD_SALES ch
        ON ch.row_id = sd.challen2challen_head
    WHERE ch.approvestatus2applist = @ApprovechallenRowId
      AND sd.payment_status2app_elm IN (268435632, 268435634)
      AND sd.set_for2st_head = @settHead;

    DECLARE @ErrorMessage NVARCHAR(2048);

    SET @ErrorMessage =
        'Challan ' + ISNULL(@ChallenId, '') +
        ' is already finalized from the CS Approve screen. You cannot modify or change it.';

    THROW 51110, @ErrorMessage, 1;
END;

           declare @cash_mode int,@credit_mode int;

 SET @return_t     = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RETURN_T');  

    SET @rto_t        = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RTO_T');  

    SET @delivery_done= dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','DELIVERY_DONE');  

    SET @cash_mode    = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');  

       SET @credit_mode  = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');  



               

		  exec lgt_sp_account_posting_settlement_lr             

					 @settHead = @settHead,            

				     @LoginBranchID = @LoginBranchID,  

					 @LoginDeptID = @LoginDeptID,

					 @LoginAccountID=@LoginAccountID,

					 @LoginUserID=@LoginUserID,

					 @finYearID = @finYearID, 

					 @isNew = @isNew ,  

					 @LoginGodownId=@LoginGodownId;

            



				 exec lgt_sp_account_posting_settlement_purchase             

					 @settHead = @settHead,            

					 @isNew = @isNew ,               

					 @LoginBranchID = @LoginBranchID,              

					 @finYearID = @finYearID,         

					 @sJsonEntity = '',

					 @LoginGodownId=@LoginGodownId;     

					 

					  UPDATE cs  

               SET   

      cs.trans_no=sd.transaction_id,  

      cs.receiptmode2AppElm=sd.payment_status2app_elm,  

      cs.transaction_id=sd.transaction_id,  

                   cs.transaction_date=sd.transaction_date,  

                   cs.bank2Ledger=sd.bank2Ledger  

            FROM dbo.TBL_SETTLEMENT_DETAIL sd  

            LEFT JOIN dbo.TBL_LR_HEAD lr ON lr.row_id=sd.lr2lr_head  

            JOIN dbo.TBL_CHALLEN_HEAD_SALES cs ON cs.row_id=sd.challen2challen_head  

            WHERE sd.set_for2st_head=@settHead  

              AND sd.challen2challen_head IS NOT NULL  

               

           --   AND sd.payment_status2app_elm NOT IN (@cash_mode,@credit_mode)  

              AND ISNULL(sd.ops_status2app_elm,0) NOT IN (@return_t,@rto_t);  

  

         

             

        

		end                                    


        if @LGT_IS_PARTIAL_CS=1

		
   
        begin
            update ch
               set chal_status=case when dbo.lgt_fn_challan_lr_pending_amount(ch.row_id,NULL,NULL)<=0
                                    then @SETTLED else null end,
                   receiptmode2AppElm=case
                       when dbo.lgt_fn_challan_lr_pending_amount(ch.row_id,NULL,NULL)>0
                       then @CREDIT else ch.receiptmode2AppElm end
            from dbo.TBL_CHALLEN_HEAD_SALES ch
            where exists (select 1 from dbo.TBL_SETTLEMENT_DETAIL sd
                          where sd.set_for2st_head=@settHead and sd.challen2challen_head=ch.row_id);

            if NULLIF(@sDeletedGcRowIds,'') is not null
                update ch set latest_settlement_no=
                    (select top 1 sh.settlement_no
                     from dbo.TBL_SETTLEMENT_DETAIL sd
                     join dbo.TBL_SETTLEMENT_HEAD sh on sh.row_id=sd.set_for2st_head
                     where sd.challen2challen_head=ch.row_id and ISNULL(sd.is_cancel,0)=0
                     order by sh.row_id desc)
                from dbo.TBL_CHALLEN_HEAD_SALES ch
                where ch.row_id in (select TRY_CONVERT(int,item) from dbo.SplitString(@sDeletedGcRowIds,','));
        end

  --$$$$$$$$$$$ FINAL  $$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$                             

end
GO


GO

