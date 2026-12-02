
if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_postSaveFirstmileEntity') and type = 'P')
	drop procedure lgt_sp_postSaveFirstmileEntity;	
	
go
CREATE  PROCEDURE dbo.lgt_sp_postSaveFirstmileEntity
(
    @FmileHeadID       int,
    @LoginBranchID     int,
    @LoginAccountID    int,
    @LoginUserID       int,
    @LoginDeptID       int,
    @isNew             int,
    @sLRLastStatusIDs  varchar(max),
    @sDeletedGcRowIds  varchar(max),
    @sAddedGCRowIds    varchar(max),
    @JsonData          varchar(max),
    @finYearID         int,
    @sUpdatedGCRowIds  varchar(max),
    @LoginGodownId     int = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @sInvalidLrId varchar(8000);
    EXEC dbo.lgt_sp_validateLrForDelivery
         @FmileHeadID, @sAddedGCRowIds, @sInvalidLrId OUTPUT;

    IF LEN(ISNULL(@sInvalidLrId,'')) > 0
    BEGIN
        DECLARE @validation_error varchar(8000) =
            CONCAT('LR already delivered or delivery planned LrIds:',@sInvalidLrId);
        THROW 50001, @validation_error, 1;
    END;

    IF @isNew = 1
    BEGIN
        DECLARE @sNewFirstmileNo varchar(20) = '';
        EXEC dbo.lgt_sp_generate_doc_SeriesNumber
             @DepartmentRowId       = NULL,
             @BranchRowId           = @LoginBranchID,
             @State                 = NULL,
             @TripCategory          = NULL,
             @ComponentName         = 'FIRSTMILE',
             @GeneratedSeriesNumber = @sNewFirstmileNo OUTPUT;

        UPDATE dbo.TBL_FIRSTMILE_HEAD
           SET firstmile_no = @sNewFirstmileNo
         WHERE row_id = @FmileHeadID;
    END;

    DECLARE @source_obj_id int;
    SELECT TOP (1) @source_obj_id = tbl_id
    FROM dbo.tbl_nms
    WHERE LOWER(name) = 'firstmile_head';

    IF @source_obj_id IS NULL
        THROW 50002, 'First Mile object mapping is missing in tbl_nms.', 1;

    IF NULLIF(LTRIM(RTRIM(ISNULL(@sAddedGCRowIds,''))), '') IS NOT NULL
    BEGIN
        DECLARE @tLrCharges table
        (
            LrRowId             int,
            ChargeHeadRowId     int,
            Amount              decimal(19,4),
            BusinessProcessRowId int
        );

        INSERT INTO @tLrCharges
            (LrRowId, ChargeHeadRowId, Amount, BusinessProcessRowId)
        EXEC dbo.lgt_sp_geToPayLrBookingCharges @sAddedGCRowIds;

        INSERT INTO dbo.tbl_CHALLEN_CHARGES_SALES
        (
            row_id, charges_amount, reserv2, reserv3, reserv4,
            chal_charges2charg_head, chal_for2chal_head,
            reserv5, reserv6, chal_chrg_bp2app_elm,
            chal_for2challr_head, createdate, updatedate,
            _f_row_id, _f_obj_id, is_aux
        )
        SELECT NEXT VALUE FOR dbo.seq_CHALLEN_CHARGES_SALES,
               Amount, 0, 0, 0, ChargeHeadRowId, NULL,
               0, 0, BusinessProcessRowId, LrRowId,
               GETDATE(), GETDATE(), @FmileHeadID, @source_obj_id, 0
        FROM @tLrCharges;

        DECLARE @collection_done_id int =
            dbo.rwf_fn_getAppListElmRowId('LR_COLLECTION_STATUS','COLLECTION_DONE');

        DECLARE @FirstMileDet table
        (
            Id                int PRIMARY KEY,
            fm_det2lr_head    int,
            fm_det2fm_head    int,
            walkin_partyname  varchar(100)
        );

        INSERT INTO @FirstMileDet
            (Id, fm_det2lr_head, fm_det2fm_head, walkin_partyname)
        SELECT ROW_NUMBER() OVER (ORDER BY fm_det2lr_head),
               fm_det2lr_head, fm_det2fm_head, walkin_partyname
        FROM dbo.TBL_FIRSTMILE_DET
        WHERE fm_det2fm_head = @FmileHeadID
          AND fm_det2lr_head IN
              (SELECT TRY_CONVERT(int,item) FROM dbo.SplitString(@sAddedGCRowIds,','));

        DECLARE @lr_count int = @@ROWCOUNT, @lr_index int = 1;
        DECLARE @unusedInvoiceNo varchar(150), @unusedBaseCounter int,
                @unusedSeriesLength int, @unusedPrefix varchar(10);

        EXEC dbo.lgt_sp_GetCashInvoiceNumber_ex
             @LoginBranchID, @lr_count, @unusedInvoiceNo OUTPUT,
             @unusedBaseCounter OUTPUT, @unusedSeriesLength OUTPUT,
             @unusedPrefix OUTPUT;

        WHILE @lr_index <= @lr_count
        BEGIN
            DECLARE @lr_id int, @fm_id int;
            SELECT @lr_id = fm_det2lr_head, @fm_id = fm_det2fm_head
            FROM @FirstMileDet WHERE Id = @lr_index;

            UPDATE dbo.TBL_LR_HEAD
               SET lr_coll_status2app_elm = @collection_done_id
             WHERE row_id = @lr_id;

            EXEC dbo.lgt_sp_upsert_lr_tracking
                 @lr_id, @collection_done_id, @fm_id, 'Firstmile',
                 @LoginBranchID, @LoginUserID;

            SET @lr_index += 1;
        END;
    END;

    EXEC dbo.lgt_sp_first_mile_account_posting
         @FmileHeadID       = @FmileHeadID,
         @LoginBranchID     = @LoginBranchID,
         @LoginAccountID    = @LoginAccountID,
         @LoginUserID       = @LoginUserID,
         @LoginDeptID       = @LoginDeptID,
         @isNew             = @isNew,
         @finYearID         = @finYearID,
         @LoginGodownId     = @LoginGodownId;

    IF NULLIF(LTRIM(RTRIM(ISNULL(@JsonData,''))), '') IS NOT NULL
    BEGIN
        DECLARE @lr_data table
        (
            LrRowId    int,
            StatusRowId int,
            DbAction   varchar(10)
        );

        INSERT INTO @lr_data (LrRowId, StatusRowId, DbAction)
        SELECT LrRowId, StatusRowId, DbAction
        FROM OPENJSON(@JsonData)
        WITH
        (
            LrRowId     int         '$.LrRowId',
            StatusRowId int         '$.StatusRowId',
            DbAction    varchar(10) '$.DbAction'
        );

        UPDATE lr
           SET lr.lr_ops_status2app_elm = d.StatusRowId,
               lr.OPS_STATUS = d.StatusRowId
        FROM dbo.tbl_lr_head lr
        JOIN @lr_data d ON d.LrRowId = lr.row_id
        WHERE d.DbAction = 'Delete';
    END;
END;
GO
