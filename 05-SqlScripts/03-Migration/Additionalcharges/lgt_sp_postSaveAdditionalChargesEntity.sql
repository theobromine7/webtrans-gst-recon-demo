IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_postSaveAdditionalChargesEntity' AND type = 'P')
BEGIN
    DROP Procedure lgt_sp_postSaveAdditionalChargesEntity;
END
GO
Create Procedure lgt_sp_postSaveAdditionalChargesEntity (
    @nAdditionalChargeHeadRowId INT,
    @lIsNewEntry BIT,   
    @nLoginBranchRowId INT,  
    @sFinancialYear VARCHAR(4),   
    @sAddedRowIds VARCHAR(3000),  
    @sDeletedRowIds VARCHAR(3000),
    @sJsonEntity VARCHAR(MAX)
)  
AS 
Begin 
    Declare 
        @sCustomErrMsg VARCHAR(500) = '', 
        @sLhsSaveFailedMsg VARCHAR(500) = '',
        @sNewAdditionalChargeNo VARCHAR(20) = '';
		Declare 
        @AddtoBill Bit = 0,
        @BillableAmount float = 0,
		@LrRowId Varchar = '',
		@ChargeHeadId Int = 0;
		--DECLARE @NextRowId BIGINT;
		--SET @NextRowId = NEXT VALUE FOR seq_lr_charges

		-- select 
  --      @AddtoBill = isnull(json_value(@sJsonEntity, '$.additionalDetail[0].AddtoBill'), 0),
  --      @BillableAmount = isnull(json_value(@sJsonEntity, '$.additionalDetail[0].Addtocustbill'), 0),
		--@LrRowId = isnull(json_value(@sJsonEntity, '$.additionalDetail[0].CN'), 0),
		--@ChargeHeadId = isnull(json_value(@sJsonEntity, '$.additionalDetail[0].ChargeHead'), 0);
		Begin Try



		  ------------------------------------------------------------
    -- JSON VALUES
    ------------------------------------------------------------
    DECLARE @DepartmentRowId INT,
            @BranchRowId INT,
            @State INT,
            @TripCategory INT,
            @sNewGrnNo VARCHAR(20),
			@FuelStationBranchRowId INT

    SELECT
        @DepartmentRowId = JSON_VALUE(@sJsonEntity, '$.DepartmentRowId'),
        @BranchRowId     = JSON_VALUE(@sJsonEntity, '$.BranchRowId'),
        @State           = JSON_VALUE(@sJsonEntity, '$.State'),
        @TripCategory    = JSON_VALUE(@sJsonEntity, '$.TripCategory');

    ------------------------------------------------------------
    -- Generate GRN Number
    ------------------------------------------------------------
    IF @lIsNewEntry = 1
    BEGIN
        EXEC lgt_sp_generate_doc_SeriesNumber
             @DepartmentRowId = @DepartmentRowId,
             @BranchRowId     = @nLoginBranchRowId,
             @State           = @State,
             @TripCategory    = @TripCategory,
             @ComponentName   = 'ADDITIONALCHARGES',
             @GeneratedSeriesNumber = @sNewGrnNo OUTPUT;

        UPDATE tbl_additional_charge_head
        --SET fuelstock_no = @sNewGrnNo,
		  SET  doc_no       = @sNewGrnNo

        WHERE row_id = @nAdditionalChargeHeadRowId;
    END
         Begin Tran;
--IF EXISTS (
--    SELECT TOP 1 1
--    FROM tbl_additional_charge_detail d
--    -- HEAD for branch filter
--    INNER JOIN tbl_additional_charge_head h
--        ON h.row_id = d.parent2additional_charge_head
--    -- JSON incoming data
--    INNER JOIN OPENJSON(@sJsonEntity, '$.additionalDetail') j
--        ON d.charge_head2chrg_head = 
--            TRY_CAST(JSON_VALUE(j.value, '$.ChargeHead.Code') AS INT)
--       AND d.doc_type2doc_type = 
--            TRY_CAST(JSON_VALUE(j.value, '$.DocType.Code') AS INT)
--       AND d.lr_row_ids = 
--            TRY_CAST(JSON_VALUE(j.value, '$.CN.Code') AS BIGINT)
--    WHERE h.branch2branch = @nLoginBranchRowId
--      -- ignore same record (edit case)
--      AND d.row_id <> 
--          TRY_CAST(JSON_VALUE(j.value, '$.RowId') AS BIGINT)
--)
--BEGIN
--    THROW 50002, 
--    'Duplicate entry: Same Charge Head + Doc Type + LR already exists in this branch.', 
--    1;
--END


IF EXISTS
(
    SELECT 1
    FROM tbl_additional_charge_detail d
    INNER JOIN tbl_additional_charge_head h
        ON h.row_id = d.parent2additional_charge_head
    INNER JOIN OPENJSON(@sJsonEntity, '$.additionalDetail') j
        ON d.charge_head2chrg_head =
           TRY_CAST(JSON_VALUE(j.value, '$.ChargeHead.Code') AS INT)

       AND d.doc_type2doc_type =
           TRY_CAST(JSON_VALUE(j.value, '$.DocType.Code') AS INT)

       AND d.doc_row_id =
           TRY_CAST(JSON_VALUE(j.value, '$.CN.Code') AS BIGINT)

    WHERE h.branch2branch = @nLoginBranchRowId

      -- Ignore same detail while editing
      AND ISNULL(d.row_id, 0) <>
          ISNULL(TRY_CAST(JSON_VALUE(j.value, '$.RowId') AS BIGINT), 0)
)
BEGIN
    THROW 50002,
    'Duplicate entry: Same Charge Head + Doc Type + LR already exists in this branch.',
    1;
END




		 --IF (@lIsNewEntry = 1)
   --     BEGIN
   --         PRINT 'Generating new Doc No...';
   --         EXEC lgt_sp_GetSeriesNumber_AdditionalCharges 
   --             @LoginBrachID = @nLoginBranchRowId,
   --             @SeriesNumber = @sNewAdditionalChargeNo OUTPUT;

   --         PRINT 'Generated Additional Doc No: ' + ISNULL(@sNewAdditionalChargeNo, 'NULL');

   --         -- ? Update the newly created record with the Doc No
   --         UPDATE tbl_additional_charge_head
   --         SET doc_no = @sNewAdditionalChargeNo
   --         WHERE row_id = @nAdditionalChargeHeadRowId;
   --     END
   --     ELSE
   --     BEGIN
   --         PRINT 'Edit mode detected — Doc No generation skipped.';
   --     END
   DECLARE @IsFinal int=0;
   select @IsFinal=isnull(IsFinal,0) from tbl_additional_charge_head where row_id=@nAdditionalChargeHeadRowId;
   
    --select row_id 
    --from tbl_additional_charge_head 
    --where row_id = @nAdditionalChargeHeadRowId;
	IF(@IsFinal = 1)
BEGIN
  EXEC lgt_sp_account_posting_additional_charges  @nAdditionalChargeHeadRowId,@nLoginBranchRowId

END
	PRINT 'Starting Insert';

	--IF @AddtoBill = 1 AND @BillableAmount > 0
	BEGIN
            INSERT INTO TBL_LR_CHARGES (
			    row_id,
                amount,
                paid_dt,
                billedas_type_id,
                billed_rowid,
                paid_status,
                foc_row_id,
                foc_obj_id,
                lr_chrg_hd2chrg_hd,
                lr_chrg_item2lr_head,
                lr_chrg_bp2app_elm,
                lr_chrg_bp_owner2branch,
				lr_chrg_to_be_paidby2acc,
                lr_chrg_challan2challen,
                lr_chrg_bill_rec2bil_receipt,
                lr_against_bp2app_elm,
                lr_charges2reason,
				lr_chrg_add_charge2detail,
                createdate
            )
			select 
			    NEXT VALUE FOR seq_lr_charges,
				Try_Cast(Json_value(value, '$.Addtocustbill') AS float),
				GETDATE(),
				1,
				0, 
				1,
				Cast(Json_value(value, '$.CN.Code') AS int),
				20,
				Cast(Json_value(value, '$.ChargeHead.Code')As int),
				Cast(Json_value(value, '$.CN.Code') As int),             
                268435570,             
                @nLoginBranchRowId,
				Null,
				Null,
				Null,
				Null,
				Null,
				Try_Cast(Json_value(value, '$.RowId') As int),
				GETDATE()
			    From OpenJson(@sJsonEntity, '$.additionalDetail')
                Where Lower(Json_value(value, '$.AddtoBill')) in ('true', '1')
                AND Try_Cast(Json_value(value, '$.Addtocustbill') As Float) > 0;

				;With ParsedData As (
    select
        Try_Cast(Json_value(value, '$.Addtocustbill') As Float) As Addtocustbill,
        Try_Cast(Json_value(value, '$.CN.Code') As INT) AS CNCode,
        Try_Cast(Json_value(value, '$.ChargeHead.Code') As INT) As ChargeHeadCode,
        Try_Cast(Json_value(value, '$.RowId') As BIGINT) As DetailRowId
    From OpenJson(@sJsonEntity, '$.additionalDetail')
    Where lower(Json_value(value, '$.AddtoBill')) In ('true', '1')
      AND Try_Cast(Json_value(value, '$.Addtocustbill') As Float) > 0
      AND Isnumeric(Json_value(value, '$.RowId')) = 1
)

Update lrc
Set 
    lrc.amount = pdt.Addtocustbill,
    lrc.paid_dt = GETDATE(),
    lrc.foc_row_id = pdt.CNCode,
    lrc.lr_chrg_hd2chrg_hd = pdt.ChargeHeadCode,
    lrc.lr_chrg_item2lr_head = pdt.CNCode,
    lrc.lr_chrg_bp2app_elm = 268435570,
    lrc.lr_chrg_bp_owner2branch = @nLoginBranchRowId,
    lrc.updatedate = GETDATE()
From TBL_LR_CHARGES lrc
Inner join ParsedData pdt On lrc.lr_chrg_add_charge2detail = pdt.DetailRowId;

				IF @@ROWCOUNT = 0
        PRINT 'Insert skipped - no matching rows';
			End

			COMMIT TRAN;

			END TRY
   BEGIN CATCH
    ROLLBACK TRAN;
    THROW;
END CATCH
Normal_Exit:    
    RETURN;    
END;

 