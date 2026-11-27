CREATE OR ALTER PROCEDURE dbo.lgt_sp_posting_exp_trip_closing
    @nRowId int,
    @nLoginBranch int,
    @nLoginAccount int,
    @nLoginUser int,
    @LoginDeptID int,
    @finYearID int,
    @nLhsHeadRowId int = NULL,
    @internal bit = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END,
            @tripObject int, @tripNo varchar(100), @docNo varchar(150),
            @vehicle int, @vehicleLedger int, @vehicleNo varchar(100),
            @cashLedger int, @voucherType int, @docType int, @purpose int,
            @voucherDate datetime2, @voucherId int, @total decimal(19,4),
            @lhs int, @trip int, @lockResult int, @resource nvarchar(255),
            @remarks varchar(500);

    BEGIN TRY
        IF @own=1 BEGIN TRANSACTION;

        IF @internal=0
        BEGIN
            CREATE TABLE #expenseTrips(row_id int PRIMARY KEY);
            CREATE TABLE #expenseLhs(row_id int PRIMARY KEY);
            IF ISNULL(@nLhsHeadRowId,0)>0
                INSERT #expenseLhs VALUES(@nLhsHeadRowId);
            ELSE
                INSERT #expenseTrips VALUES(@nRowId);

            DECLARE @added int=1;
            WHILE @added>0
            BEGIN
                SET @added=0;
                INSERT #expenseLhs
                SELECT DISTINCT x.lhs_id FROM
                (
                    SELECT COALESCE(NULLIF(e.lhs_id2lhs_head,0),
                           CASE WHEN e.Doc_Type2app_list=dbo.rwf_fn_getAppListElmRowId('CHALLAN_DOC_TYPE','LHS')
                                THEN e.Doc_Id END) lhs_id
                    FROM dbo.TBL_TRIP_EXPENSE_DETAILS e JOIN #expenseTrips t ON t.row_id=e.trip_id2trip_head
                    UNION
                    SELECT h.row_id FROM dbo.TBL_LHS_HEAD h JOIN #expenseTrips t ON t.row_id=h.lhs_head2trip
                    UNION
                    SELECT v.source_detail_id FROM dbo.TBL_VMASTER v
                    JOIN #expenseTrips t ON t.row_id=v._f_row_id
                    JOIN dbo.tbl_nms n ON n.tbl_id=v._f_obj_id AND LOWER(n.name) IN ('tbl_trip','trip')
                    JOIN dbo.TBL_APP_LIST_ELM p ON p.row_id=v.Trans_type2app_list AND p.elm_ref='TRIP_EXPENSE'
                    JOIN dbo.TBL_APP_LIST l ON l.row_id=p.list_elm2app_list AND l.list_ref='TRANS_ADV_TYPE'
                ) x
                JOIN dbo.TBL_LHS_HEAD h ON h.row_id=x.lhs_id
                WHERE NOT EXISTS(SELECT 1 FROM #expenseLhs a WHERE a.row_id=x.lhs_id);
                SET @added=@added+@@ROWCOUNT;

                INSERT #expenseTrips
                SELECT DISTINCT x.trip_id FROM
                (
                    SELECT e.trip_id2trip_head trip_id FROM dbo.TBL_TRIP_EXPENSE_DETAILS e
                    JOIN #expenseLhs a ON a.row_id=COALESCE(NULLIF(e.lhs_id2lhs_head,0),
                         CASE WHEN e.Doc_Type2app_list=dbo.rwf_fn_getAppListElmRowId('CHALLAN_DOC_TYPE','LHS')
                              THEN e.Doc_Id END)
                    UNION
                    SELECT h.lhs_head2trip FROM dbo.TBL_LHS_HEAD h JOIN #expenseLhs a ON a.row_id=h.row_id
                    UNION
                    SELECT v._f_row_id FROM dbo.TBL_VMASTER v
                    JOIN #expenseLhs a ON a.row_id=v.source_detail_id
                    JOIN dbo.tbl_nms n ON n.tbl_id=v._f_obj_id AND LOWER(n.name) IN ('tbl_trip','trip')
                    JOIN dbo.TBL_APP_LIST_ELM p ON p.row_id=v.Trans_type2app_list AND p.elm_ref='TRIP_EXPENSE'
                    JOIN dbo.TBL_APP_LIST l ON l.row_id=p.list_elm2app_list AND l.list_ref='TRANS_ADV_TYPE'
                ) x
                JOIN dbo.tbl_trip t ON t.row_id=x.trip_id
                WHERE NOT EXISTS(SELECT 1 FROM #expenseTrips a WHERE a.row_id=x.trip_id);
                SET @added=@added+@@ROWCOUNT;
            END;

            DECLARE trips CURSOR LOCAL FAST_FORWARD FOR SELECT row_id FROM #expenseTrips ORDER BY row_id;
            DECLARE @tripBranch int, @tripAccount int, @tripUser int, @tripDept int, @tripYear int;
            OPEN trips;
            FETCH NEXT FROM trips INTO @trip;
            WHILE @@FETCH_STATUS=0
            BEGIN
                SELECT @tripBranch=@nLoginBranch, @tripAccount=@nLoginAccount,
                       @tripUser=@nLoginUser, @tripDept=@LoginDeptID, @tripYear=@finYearID;
                SELECT TOP(1) @tripBranch=ISNULL(v.vmaster2branch,@tripBranch),
                       @tripAccount=ISNULL(v.vch_createdfor2bus_acc,@tripAccount),
                       @tripUser=ISNULL(v.vch_createdby2user,@tripUser),
                       @tripDept=ISNULL(v.vmaster2busdept,@tripDept),
                       @tripYear=ISNULL(v.vch_belongs2fin_year,@tripYear)
                FROM dbo.TBL_VMASTER v
                JOIN dbo.tbl_nms n ON n.tbl_id=v._f_obj_id AND LOWER(n.name) IN ('tbl_trip','trip')
                JOIN dbo.TBL_APP_LIST_ELM p ON p.row_id=v.Trans_type2app_list AND p.elm_ref='TRIP_EXPENSE'
                JOIN dbo.TBL_APP_LIST l ON l.row_id=p.list_elm2app_list AND l.list_ref='TRANS_ADV_TYPE'
                WHERE v._f_row_id=@trip
                ORDER BY CASE WHEN ISNULL(v.source_detail_id,0)=0 THEN 0 ELSE 1 END, v.row_id;
                EXEC dbo.lgt_sp_posting_exp_trip_closing @nRowId=@trip,
                     @nLoginBranch=@tripBranch, @nLoginAccount=@tripAccount,
                     @nLoginUser=@tripUser, @LoginDeptID=@tripDept, @finYearID=@tripYear,
                     @internal=1;
                FETCH NEXT FROM trips INTO @trip;
            END;
            CLOSE trips;
            DEALLOCATE trips;

            DECLARE lhs_cursor CURSOR LOCAL FAST_FORWARD FOR SELECT row_id FROM #expenseLhs ORDER BY row_id;
            OPEN lhs_cursor;
            FETCH NEXT FROM lhs_cursor INTO @lhs;
            WHILE @@FETCH_STATUS=0
            BEGIN
                EXEC dbo.lgt_sp_posting_lhs_trip_expense @nLhsHeadRowId=@lhs,
                     @nLoginBranch=@nLoginBranch, @nLoginAccount=@nLoginAccount,
                     @nLoginUser=@nLoginUser, @LoginDeptID=@LoginDeptID, @finYearID=@finYearID;
                FETCH NEXT FROM lhs_cursor INTO @lhs;
            END;
            CLOSE lhs_cursor;
            DEALLOCATE lhs_cursor;
            IF @own=1 COMMIT TRANSACTION;
            RETURN;
        END;

        SELECT @tripNo=ISNULL(t.trip_id,CONVERT(varchar(100),t.row_id)),
               @vehicle=TRY_CONVERT(int,t.vehicle_no)
        FROM dbo.tbl_trip t WHERE t.row_id=@nRowId;
        IF @tripNo IS NULL THROW 52500, 'Trip not found for expense posting.', 1;
        SELECT @tripObject=tbl_id FROM dbo.tbl_nms WHERE LOWER(name) IN ('tbl_trip','trip');
        SELECT @purpose=e.row_id FROM dbo.TBL_APP_LIST l
        JOIN dbo.TBL_APP_LIST_ELM e ON e.list_elm2app_list=l.row_id
        WHERE l.list_ref='TRANS_ADV_TYPE' AND e.elm_ref='TRIP_EXPENSE';
        IF ISNULL(@tripObject,0)<=0 OR ISNULL(@purpose,0)<=0
            THROW 52501, 'Trip expense object or posting purpose is missing.', 1;
        SET @docNo=@tripNo+'-EXP';
        SET @resource=N'LGT_POST_DOC_'+CONVERT(nvarchar(20),@tripObject)+'_'+CONVERT(nvarchar(20),@nRowId);
        EXEC @lockResult=sys.sp_getapplock @Resource=@resource, @LockMode='Exclusive',
             @LockOwner='Transaction', @LockTimeout=15000;
        IF @lockResult<0 THROW 52502, 'Trip expense posting is busy; try again.', 1;

        UPDATE e SET lhs_id2lhs_head=e.Doc_Id
        FROM dbo.TBL_TRIP_EXPENSE_DETAILS e
        JOIN dbo.TBL_LHS_HEAD h ON h.row_id=e.Doc_Id
        WHERE e.trip_id2trip_head=@nRowId AND ISNULL(e.lhs_id2lhs_head,0)<=0
          AND e.Doc_Type2app_list=dbo.rwf_fn_getAppListElmRowId('CHALLAN_DOC_TYPE','LHS');

        DECLARE @old TABLE(row_id int PRIMARY KEY);
        INSERT @old
        SELECT v.row_id FROM dbo.TBL_VMASTER v WITH (UPDLOCK,HOLDLOCK)
        WHERE v._f_obj_id=@tripObject AND v._f_row_id=@nRowId
          AND (v.Trans_type2app_list=@purpose OR (v.Trans_type2app_list IS NULL AND v.doc_num=@docNo));

        IF EXISTS
        (
            SELECT 1 FROM @old o JOIN dbo.TBL_VMASTER v ON v.row_id=o.row_id
            WHERE dbo.lgt_fn_is_period_locked(v.vch_date,v.vmaster2branch,v.vch_doc_type2app_elm)=1
        ) THROW 52503, 'An existing trip expense voucher belongs to a locked period.', 1;

        EXEC sys.sp_set_session_context N'lgt_allow_sealed_edit',1;
        DELETE r FROM dbo.[TBL_REFERENCE ] r
        JOIN dbo.TBL_VOUCHER_DETAIL d ON d.row_id=r.ref_vch_no2voucherdetail
        JOIN @old o ON o.row_id=d.voucherdetail2vmaster;
        DELETE d FROM dbo.TBL_VOUCHER_DETAIL d JOIN @old o ON o.row_id=d.voucherdetail2vmaster;
        DELETE v FROM dbo.TBL_VMASTER v JOIN @old o ON o.row_id=v.row_id;
        EXEC sys.sp_set_session_context N'lgt_allow_sealed_edit',0;

        SELECT @total=ISNULL(SUM(CONVERT(decimal(19,4),ISNULL(amount,0))),0),
               @voucherDate=ISNULL(MAX(transaction_date),SYSDATETIME())
        FROM dbo.TBL_TRIP_EXPENSE_DETAILS
        WHERE trip_id2trip_head=@nRowId AND ISNULL(lhs_id2lhs_head,0)<=0
          AND ISNULL(IsExcluded,0)=0 AND ISNULL(amount,0)>0;
        IF EXISTS(SELECT 1 FROM dbo.TBL_TRIP_EXPENSE_DETAILS
                  WHERE trip_id2trip_head=@nRowId AND ISNULL(lhs_id2lhs_head,0)<=0
                    AND ISNULL(IsExcluded,0)=0 AND amount<0)
            THROW 52506, 'Trip expense amount cannot be negative.', 1;
        IF @total>0
        BEGIN
            SELECT @vehicleNo=rto_no, @vehicleLedger=veh2ledger
            FROM dbo.TBL_VEHICLE_MASTER WHERE row_id=@vehicle;
            SET @cashLedger=dbo.lgt_fn_branch_ledger(@nLoginBranch);
            SET @voucherType=dbo.lgt_fn_voucher_type('Journal');
            SELECT TOP(1) @docType=row_id FROM dbo.TBL_APP_LIST_ELM
            WHERE UPPER(elm_ref) IN ('TRIP_EXPENSE','EXPENSE','TRIP')
            ORDER BY CASE UPPER(elm_ref) WHEN 'TRIP_EXPENSE' THEN 1 WHEN 'EXPENSE' THEN 2 ELSE 3 END, row_id;
            IF ISNULL(@voucherType,0)<=0 THROW 52504, 'Journal voucher type is missing.', 1;

            IF EXISTS
            (
                SELECT 1 FROM dbo.TBL_TRIP_EXPENSE_DETAILS e
                LEFT JOIN dbo.TBL_CHRG_HEAD c ON c.row_id=e.charge2charge_head
                LEFT JOIN dbo.TBL_LEDGERS l ON l.row_id=c.chrg_expenses2ledger
                LEFT JOIN dbo.TBL_APP_LIST_ELM p ON p.row_id=e.payment_mode2app_elm
                WHERE e.trip_id2trip_head=@nRowId AND ISNULL(e.lhs_id2lhs_head,0)<=0
                  AND ISNULL(e.IsExcluded,0)=0 AND ISNULL(e.amount,0)>0
                  AND (l.row_id IS NULL OR p.row_id IS NULL
                    OR dbo.lgt_fn_ledger_exists(CASE
                         WHEN UPPER(ISNULL(p.elm_ref,p.name)) IN ('CASH','CASH1') THEN @cashLedger
                         WHEN UPPER(ISNULL(p.elm_ref,p.name))='CREDIT' THEN @vehicleLedger
                         ELSE e.bankledger2ledger END)=0)
            ) THROW 52505, 'Trip expense charge, payment mode or payment ledger is missing.', 1;

            DECLARE @lines dbo.LGT_VoucherLine;
            INSERT @lines(line_no,ledger_id,dr_cr,amount,narration)
            SELECT ROW_NUMBER() OVER(ORDER BY e.row_id), c.chrg_expenses2ledger, 'DR',
                   CONVERT(decimal(19,4),e.amount),
                   LEFT('Trip Expense Debit - '+ISNULL(c.title,'Expense')+' '+ISNULL(e.description,''),500)
            FROM dbo.TBL_TRIP_EXPENSE_DETAILS e
            JOIN dbo.TBL_CHRG_HEAD c ON c.row_id=e.charge2charge_head
            WHERE e.trip_id2trip_head=@nRowId AND ISNULL(e.lhs_id2lhs_head,0)<=0
              AND ISNULL(e.IsExcluded,0)=0 AND ISNULL(e.amount,0)>0;

            DECLARE @offset int=(SELECT ISNULL(MAX(line_no),0) FROM @lines);
            INSERT @lines(line_no,ledger_id,dr_cr,amount,narration)
            SELECT @offset+ROW_NUMBER() OVER(ORDER BY q.ledger_id),q.ledger_id,'CR',q.amount,'Trip Expense Credit'
            FROM
            (
                SELECT CASE WHEN UPPER(ISNULL(p.elm_ref,p.name)) IN ('CASH','CASH1') THEN @cashLedger
                            WHEN UPPER(ISNULL(p.elm_ref,p.name))='CREDIT' THEN @vehicleLedger
                            ELSE e.bankledger2ledger END AS ledger_id,
                       SUM(CONVERT(decimal(19,4),e.amount)) AS amount
                FROM dbo.TBL_TRIP_EXPENSE_DETAILS e
                JOIN dbo.TBL_APP_LIST_ELM p ON p.row_id=e.payment_mode2app_elm
                WHERE e.trip_id2trip_head=@nRowId AND ISNULL(e.lhs_id2lhs_head,0)<=0
                  AND ISNULL(e.IsExcluded,0)=0 AND ISNULL(e.amount,0)>0
                GROUP BY CASE WHEN UPPER(ISNULL(p.elm_ref,p.name)) IN ('CASH','CASH1') THEN @cashLedger
                              WHEN UPPER(ISNULL(p.elm_ref,p.name))='CREDIT' THEN @vehicleLedger
                              ELSE e.bankledger2ledger END
            ) q;
            SET @remarks='Trip Expense Trip: '+@tripNo+' Vehicle: '+ISNULL(@vehicleNo,'');
            EXEC dbo.lgt_sp_post_voucher @lines=@lines, @source_obj_id=@tripObject,
                 @source_row_id=@nRowId, @voucher_type_id=@voucherType, @doc_num=@docNo,
                 @posting_purpose='TRIP_EXPENSE', @source_detail_id=0,
                 @branch_id=@nLoginBranch, @dept_id=@LoginDeptID, @bus_acc_id=@nLoginAccount,
                 @user_id=@nLoginUser, @fin_year_id=@finYearID, @vch_date=@voucherDate,
                 @vch_doc_type_id=@docType, @remarks=@remarks, @on_existing='AUTO',
                 @caller='lgt_sp_posting_exp_trip_closing', @vmaster_row_id=@voucherId OUTPUT;
        END;

        IF @own=1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        EXEC sys.sp_set_session_context N'lgt_allow_sealed_edit',0;
        IF @own=1 AND XACT_STATE()<>0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
