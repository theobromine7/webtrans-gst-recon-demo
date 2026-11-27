CREATE OR ALTER PROCEDURE dbo.lgt_sp_sync_lhs_auxiliary_posting
    @nLhsHeadRowId int,
    @nLoginBranch int,
    @nLoginAccount int,
    @nLoginUser int,
    @nLoginDept int,
    @nFinYear int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END,
            @advancePurpose int, @voucherId int;
    BEGIN TRY
        IF @own=1 BEGIN TRANSACTION;
        SELECT @advancePurpose=e.row_id
        FROM dbo.TBL_APP_LIST l JOIN dbo.TBL_APP_LIST_ELM e ON e.list_elm2app_list=l.row_id
        WHERE l.list_ref='TRANS_ADV_TYPE' AND e.elm_ref='ADVANCE';

        DECLARE @old TABLE(row_id int PRIMARY KEY);
        INSERT @old
        SELECT v.row_id FROM dbo.TBL_VMASTER v
        WHERE v._f_obj_id=46 AND v._f_row_id=@nLhsHeadRowId
          AND v.Trans_type2app_list=@advancePurpose AND ISNULL(v.source_detail_id,0)>0
          AND NOT EXISTS
          (
              SELECT 1 FROM dbo.tbl_lhs_advance a
              WHERE a.row_id=v.source_detail_id AND a.lhs_advance2lhs_head=@nLhsHeadRowId
                AND ISNULL(a.amount,0)<>0 AND ISNULL(a.IsExcluded,0)=0
          );
        IF EXISTS
        (
            SELECT 1 FROM @old o JOIN dbo.TBL_VMASTER v ON v.row_id=o.row_id
            WHERE dbo.lgt_fn_is_period_locked(v.vch_date,v.vmaster2branch,v.vch_doc_type2app_elm)=1
        ) THROW 52600, 'A removed LHS advance voucher belongs to a locked period.', 1;

        EXEC sys.sp_set_session_context N'lgt_allow_sealed_edit',1;
        DELETE r FROM dbo.[TBL_REFERENCE ] r
        JOIN dbo.TBL_VOUCHER_DETAIL d ON d.row_id=r.ref_vch_no2voucherdetail
        JOIN @old o ON o.row_id=d.voucherdetail2vmaster;
        DELETE d FROM dbo.TBL_VOUCHER_DETAIL d JOIN @old o ON o.row_id=d.voucherdetail2vmaster;
        DELETE v FROM dbo.TBL_VMASTER v JOIN @old o ON o.row_id=v.row_id;
        EXEC sys.sp_set_session_context N'lgt_allow_sealed_edit',0;

        EXEC dbo.lgt_sp_posting_exp_trip_closing @nRowId=0,
             @nLhsHeadRowId=@nLhsHeadRowId, @nLoginBranch=@nLoginBranch,
             @nLoginAccount=@nLoginAccount, @nLoginUser=@nLoginUser,
             @LoginDeptID=@nLoginDept, @finYearID=@nFinYear;
        IF @own=1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        EXEC sys.sp_set_session_context N'lgt_allow_sealed_edit',0;
        IF @own=1 AND XACT_STATE()<>0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
