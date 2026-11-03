CREATE OR ALTER PROCEDURE dbo.lgt_sp_call_all_posting_for_trip_closing
(
    @nRowId INT,             
    @nLoginBranch INT,
    @nLoginAccount INT,
    @nLoginUser INT,
    @LoginDeptID INT,
    @finYearID INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @isfinal INT = 0;
    DECLARE @Drsrowid INT,@_f_obj_id int;
    DECLARE @lhsRowid INT,@TripNo varchar(max),@ExpenseDocNo varchar(max);



	SELECT TOP 1 @_f_obj_id = tbl_id
    FROM dbo.tbl_nms WITH (NOLOCK)
    WHERE LOWER(LTRIM(RTRIM(name))) IN ('tbl_trip', 'trip');

    IF ISNULL(@_f_obj_id, 0) = 0
    BEGIN
        THROW 50001, 'Trip object ID is missing in tbl_nms.', 1;
    END;

    SELECT @isfinal = ISNULL(is_final_close, 0)
	,@TripNo = ISNULL(trip_id, CAST(row_id AS VARCHAR(100)))
    FROM tbl_trip WITH (NOLOCK)
    WHERE row_id = @nRowId;
   SET @ExpenseDocNo = @TripNo + '-EXP';

    IF NOT EXISTS (
        SELECT 1
        FROM tbl_trip WITH (NOLOCK)
        WHERE row_id = @nRowId
    )
    BEGIN
        THROW 50001, 'Trip not found for posting', 1;
    END;

    DECLARE drs_cursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT row_id
    FROM TBL_TEMPOSHEET_HEAD WITH (NOLOCK)
    WHERE ts_head2trip = @nRowId;

    OPEN drs_cursor;

    FETCH NEXT FROM drs_cursor INTO @Drsrowid;

    WHILE @@FETCH_STATUS = 0
    BEGIN
	-- Temposheet advance trip  posting
        EXEC lgt_sp_trip_closing_adv_drs
            @DRSHeadID = @Drsrowid,
            @nLoginBranch = @nLoginBranch,
            @nLoginAccount = @nLoginAccount,
            @nLoginUser = @nLoginUser,
            @LoginDeptID = @LoginDeptID,
            @finYearID = @finYearID;

        FETCH NEXT FROM drs_cursor INTO @Drsrowid;
    END;

    CLOSE drs_cursor;
    DEALLOCATE drs_cursor;

    DECLARE lhs_cursor CURSOR LOCAL FAST_FORWARD FOR
     SELECT distinct  lh.row_id
    FROM TBL_LHS_HEAD lh ,tbl_lhs_advance ad
	 WHERE
	ad.lhs_advance2lhs_head=lh.row_id
	 and ad.triprow_id = @nRowId;

    OPEN lhs_cursor;

    FETCH NEXT FROM lhs_cursor INTO @lhsRowid;

    WHILE @@FETCH_STATUS = 0
    BEGIN
		-- lhs advance trip  posting
        EXEC lgt_sp_advance_posting_trip_closing_lhs
            @nRowId = @lhsRowid,
            @nLoginBranch = @nLoginBranch,
            @nLoginAccount = @nLoginAccount,
            @nLoginUser = @nLoginUser,
            @LoginDeptID = @LoginDeptID,
            @finYearID = @finYearID;

	 --EXEC lgt_sp_advance_posting_trip_closing_lhs
     --       @nRowId = 500012234,
     --       @nLoginBranch = 268436349,
     --       @nLoginAccount = 268435457,
     --       @nLoginUser = 268436231,
     --       @LoginDeptID = 268435502,
     --       @finYearID = 268435490;

        FETCH NEXT FROM lhs_cursor INTO @lhsRowid;
    END;

    CLOSE lhs_cursor;
    DEALLOCATE lhs_cursor;
	-- fuel trip  posting
	declare @FuelTotalAmount  float;
	 SELECT @FuelTotalAmount = ISNULL(SUM(ISNULL(total_amount, 0)), 0)
        FROM tbl_fuel_details WITH (NOLOCK)
        WHERE trip_id2trip_head = @nRowId
          AND ISNULL(IsExcluded, 0) = 0;
		  if(@FuelTotalAmount <> 0) begin
    EXEC lgt_sp_posting_fuel_exp_tripclosing
        @nRowId = @nRowId,
        @nLoginBranch = @nLoginBranch,
        @nLoginAccount = @nLoginAccount,
        @nLoginUser = @nLoginUser,
        @LoginDeptID = @LoginDeptID,
        @finYearID = @finYearID;
		end
		
		declare @ExpTotalAmount float;
		SELECT @ExpTotalAmount = ISNULL(SUM(ISNULL(amount, 0)), 0)
        FROM TBL_TRIP_EXPENSE_DETAILS WITH (NOLOCK)
        WHERE trip_id2trip_head = @nRowId
          AND ISNULL(IsExcluded, 0) = 0;

		  if(@ExpTotalAmount <> 0) begin
    EXEC lgt_sp_posting_exp_trip_closing
        @nRowId = @nRowId,
        @nLoginBranch = @nLoginBranch,
        @nLoginAccount = @nLoginAccount,
        @nLoginUser = @nLoginUser,
        @LoginDeptID = @LoginDeptID,
        @finYearID = @finYearID;
		end

	
		ELSE
		BEGIN
            /* Cancel only when this trip already has a framework-created
               TRIP_EXPENSE voucher. */
            IF EXISTS
            (
                SELECT 1
                FROM dbo.TBL_VMASTER vm
                INNER JOIN dbo.TBL_APP_LIST_ELM elm
                    ON elm.row_id = vm.Trans_type2app_list
                INNER JOIN dbo.TBL_APP_LIST app
                    ON app.row_id = elm.list_elm2app_list
                WHERE vm._f_obj_id = @_f_obj_id
                  AND vm._f_row_id = @nRowId
                  AND ISNULL(vm.source_detail_id, 0) = 0
                  AND UPPER(LTRIM(RTRIM(app.list_ref))) = 'TRANS_ADV_TYPE'
                  AND UPPER(LTRIM(RTRIM(elm.elm_ref))) = 'TRIP_EXPENSE'
            )
            BEGIN
                DECLARE @cancelled int = 0, @reversed int = 0;

                EXEC dbo.lgt_sp_cancel_posting
                     @source_obj_id    = @_f_obj_id,
                     @source_row_id    = @nRowId,
                     @reason           = 'Trip expense lines removed during repost.',
                     @user_id          = @nLoginUser,
                     @posting_purpose  = 'TRIP_EXPENSE',
                     @source_detail_id = 0,
                     @cancelled        = @cancelled OUTPUT,
                     @reversed         = @reversed OUTPUT;
            END;
		END;
		
		-- fast  track posting

		declare @FasttrackTotalAmount float;
			  SELECT @FasttrackTotalAmount = ISNULL(SUM(ISNULL(amount, 0)), 0)
        FROM tbl_toll_tax_detail WITH (NOLOCK)
        WHERE trip_id2trip_head = @nRowId
          AND ISNULL(IsExcluded, 0) = 0;
		print 'Expence Posting Done Sussesfully'
		if(@FasttrackTotalAmount <> 0)
		begin
		EXEC lgt_sp_posting_fast_track_trip_closing
            @nRowId = @nRowId,
            @nLoginBranch = @nLoginBranch,
            @nLoginAccount = @nLoginAccount,
            @nLoginUser = @nLoginUser,
            @LoginDeptID = @LoginDeptID,
            @finYearID = @finYearID;

			end
			declare @AmountForPost float;
			  SELECT
            @AmountForPost = ISNULL(SUM(ISNULL(amount, 0)), 0)
        FROM tbl_lhs_advance WITH (NOLOCK)
        WHERE triprow_id = @nRowId
          AND isnull(lhs_advance2lhs_head,0) in (-1,0)
          AND ISNULL(isexcluded, 0) <> 1;
		  if(@AmountForPost <> 0) begin
   EXEC lgt_sp_advance_posting_trip_closing_without_doc
            @nRowId = @nRowId,
            @nLoginBranch = @nLoginBranch,
            @nLoginAccount = @nLoginAccount,
            @nLoginUser = @nLoginUser,
            @LoginDeptID = @LoginDeptID,
            @finYearID = @finYearID;
			end

			declare   @AdvanceAmtLhs FLOAT,
            @AdvanceAmtTemposheet FLOAT,
            @AdvanceAmt FLOAT,
            @ExpenseAmt FLOAT,
            @FuelExp FLOAT,
            @FastTagAmt FLOAT,
			@nonDocumentAdvance float,
            @BalanceAmount FLOAT,
            @PostingAmount FLOAT;
        SELECT @AdvanceAmtLhs = ISNULL(SUM(ISNULL(ad.amount, 0)), 0)
        FROM tbl_lhs_advance ad WITH (NOLOCK)
        INNER JOIN tbl_lhs_head lh WITH (NOLOCK)
            ON ad.lhs_advance2lhs_head = lh.row_id
        INNER JOIN tbl_trip tp WITH (NOLOCK)
            ON tp.row_id = lh.lhs_head2trip
        WHERE tp.row_id = @nRowId;

        SELECT @AdvanceAmtTemposheet = ISNULL(SUM(ISNULL(tc.amount, 0)), 0)
        FROM TBL_TEMPOSHEET_HEAD tm WITH (NOLOCK)
        INNER JOIN tbl_trip tp WITH (NOLOCK)
            ON tm.ts_head2trip = tp.row_id
        INNER JOIN TBL_TS_PURCHASE_CHARGES tc WITH (NOLOCK)
            ON tc.ts_purchase_chrg2ts_head = tm.row_id
        INNER JOIN TBL_CHRG_HEAD ch WITH (NOLOCK)
            ON ch.row_id = tc.ts_purchase_chrg2chrg_head
        WHERE tp.row_id = @nRowId
          AND ch.chrg_code = '@ADV';
		  
		  SELECT @nonDocumentAdvance = ISNULL(SUM(ISNULL(ad.amount, 0)), 0)
        FROM tbl_lhs_advance ad WITH (NOLOCK)
        
        WHERE ad.triprow_id = @nRowId and  isnull(ad.lhs_advance2lhs_head,0) in (-1,0) ;


 SET @AdvanceAmt = 
 ISNULL(@AdvanceAmtLhs, 0) + ISNULL(@AdvanceAmtTemposheet, 0) + ISNULL(@nonDocumentAdvance,0);



        SELECT @ExpenseAmt = ISNULL(SUM(ISNULL(te.amount, 0)), 0)
        FROM TBL_TRIP_EXPENSE_DETAILS te WITH (NOLOCK)
        WHERE te.trip_id2trip_head = @nRowId
          AND ISNULL(te.IsExcluded, 0) = 0;

        SELECT @FuelExp = ISNULL(SUM(ISNULL(fd.total_amount, 0)), 0)
        FROM tbl_fuel_details fd WITH (NOLOCK)
        WHERE fd.trip_id2trip_head = @nRowId
          AND ISNULL(fd.IsExcluded, 0) = 0;

        SELECT @FastTagAmt = ISNULL(SUM(ISNULL(ft.amount, 0)), 0)
        FROM tbl_toll_tax_detail ft WITH (NOLOCK)
        WHERE ft.trip_id2trip_head = @nRowId
          AND ISNULL(ft.IsExcluded, 0) = 0;

        SET @BalanceAmount = ISNULL(@AdvanceAmt, 0)
                           - (ISNULL(@FastTagAmt, 0) + ISNULL(@ExpenseAmt, 0) + ISNULL(@FuelExp, 0));

        SET @PostingAmount = ABS(ISNULL(@BalanceAmount, 0));

    IF (@isfinal = 1 and @PostingAmount <> 0)
    BEGIN
		-- final main trip closing posting
        EXEC lgt_sp_posting_trip_closing_final_setllement
            @nRowId = @nRowId,
            @nLoginBranch = @nLoginBranch,
            @nLoginAccount = @nLoginAccount,
            @nLoginUser = @nLoginUser,
            @LoginDeptID = @LoginDeptID,
            @finYearID = @finYearID;

			--EXEC lgt_sp_posting_trip_closing_final_setllement
   --         @nRowId = 136,
   --         @nLoginBranch = 268436349,
   --         @nLoginAccount = 268435457,
   --         @nLoginUser = 268436231,
   --         @LoginDeptID = 268435502,
   --         @finYearID = 268435490;
    END;
    SELECT
        1 AS Status,
        'Trip closing posting completed successfully' AS Message;
END;
GO

