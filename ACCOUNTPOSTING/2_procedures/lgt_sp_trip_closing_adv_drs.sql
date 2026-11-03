SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
IF TYPE_ID('dbo.LGT_VoucherLine') IS NULL OR OBJECT_ID('dbo.lgt_sp_post_voucher') IS NULL
BEGIN PRINT 'Posting framework missing; procedure not deployed.'; SET NOEXEC ON; END
GO
CREATE OR ALTER PROCEDURE dbo.lgt_sp_trip_closing_adv_drs
 @DRSHeadID int,@nLoginBranch int,@nLoginAccount int,@nLoginUser int,
 @LoginDeptID int,@finYearID int
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 DECLARE @obj int,@vendor int,@tsno varchar(150),@dt datetime2,@vehicle int,
         @debit int,@credit int,@amt decimal(19,4),@vt int,@doctype int,
         @vm int,@series varchar(50),@newref int,@remarks varchar(200);
 SELECT TOP 1 @obj=tbl_id FROM dbo.tbl_nms WHERE name='TEMPOSHEET_HEAD';
 SELECT @vendor=ISNULL(vendor2bus_Cust,0),@tsno=temposheet_no,@dt=tdate,
        @vehicle=ts_vehicle2vehicle
 FROM dbo.TBL_TEMPOSHEET_HEAD WHERE row_id=@DRSHeadID;
 IF @tsno IS NULL THROW 50001,'Temposheet not found.',1;
 SELECT @debit=ISNULL(veh2ledger,0) FROM dbo.TBL_VEHICLE_MASTER WHERE row_id=@vehicle;
 SET @credit=dbo.lgt_fn_branch_ledger(@nLoginBranch);
 IF dbo.lgt_fn_ledger_exists(@debit)=0 THROW 50001,'Vehicle ledger is missing.',1;
 IF dbo.lgt_fn_ledger_exists(@credit)=0 THROW 50001,'Branch cash ledger is missing.',1;
 SELECT @amt=CONVERT(decimal(19,4),ISNULL(SUM(ISNULL(c.amount,0)),0))
 FROM dbo.TBL_TS_PURCHASE_CHARGES c JOIN dbo.TBL_CHRG_HEAD h
 ON h.row_id=c.ts_purchase_chrg2chrg_head
 WHERE c.ts_purchase_chrg2ts_head=@DRSHeadID AND h.chrg_code='@Adv';
 SET @vt=dbo.lgt_fn_voucher_type('Payment');
 SET @doctype=dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','TEMPOSHEET');
 SELECT @newref=ref_against FROM dbo.vw_lgt_constants;
 SET @remarks='Temposheet Number: '+ISNULL(@tsno,'')+' ; ';
 DECLARE @lines dbo.LGT_VoucherLine;
 IF @amt>0
 BEGIN
  INSERT INTO @lines(line_no,ledger_id,dr_cr,amount,narration,reference_id,
   reference_date,reference_type,reference_amount,party_id,ref_from_doc)
  VALUES(1,@debit,'DR',@amt,'Temposheet advance - vehicle',@tsno,@dt,@newref,@amt,@vendor,'DRS'),
        (2,@credit,'CR',@amt,'Temposheet advance - cash',NULL,NULL,NULL,NULL,NULL,NULL);
 END
 IF EXISTS (SELECT 1 FROM @lines)
 BEGIN
  EXEC dbo.lgt_sp_GetSeriesNumber @nLoginBranch,@series OUTPUT;
  IF EXISTS (SELECT 1 FROM @lines)
  BEGIN
      EXEC dbo.lgt_sp_post_voucher @lines=@lines,@source_obj_id=@obj,@source_row_id=@DRSHeadID,
   @voucher_type_id=@vt,@doc_num=@tsno,@posting_purpose='ADVANCE',@source_detail_id=0,
   @branch_id=@nLoginBranch,@dept_id=@LoginDeptID,@bus_acc_id=@nLoginAccount,
   @user_id=@nLoginUser,@fin_year_id=@finYearID,@vch_date=@dt,@vch_doc_type_id=@doctype,
   @remarks=@remarks,@series_id=@series,@on_existing='AUTO',
   @caller='lgt_sp_trip_closing_adv_drs',@vmaster_row_id=@vm OUTPUT;
  END;
  UPDATE dbo.TBL_VMASTER SET APIEntry=0 WHERE row_id=@vm;
 END
END
GO
SET NOEXEC OFF;
GO
