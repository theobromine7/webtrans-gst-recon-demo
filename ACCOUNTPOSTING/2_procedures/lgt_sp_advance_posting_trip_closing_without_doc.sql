SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
IF TYPE_ID('dbo.LGT_VoucherLine') IS NULL OR OBJECT_ID('dbo.lgt_sp_post_voucher') IS NULL
BEGIN PRINT 'Posting framework missing; procedure not deployed.'; SET NOEXEC ON; END
GO
CREATE OR ALTER PROCEDURE dbo.lgt_sp_advance_posting_trip_closing_without_doc
 @nRowId int,@nLoginBranch int,@nLoginAccount int,@nLoginUser int,
 @LoginDeptID int,@finYearID int
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 DECLARE @trip varchar(100),@doc varchar(150),@vehicle int,@vehno varchar(100),
  @debit int,@branch int,@amt decimal(19,4),@vt int,@obj int,@doctype int,
  @dt datetime2,@vm int,@series varchar(50),@line int=1;
 SELECT @trip=ISNULL(trip_id,CONVERT(varchar(100),row_id)),@vehicle=TRY_CONVERT(int,vehicle_no),
        @dt=ISNULL(close_date,SYSDATETIME()) FROM dbo.tbl_trip WHERE row_id=@nRowId;
 IF @trip IS NULL THROW 50001,'Trip not found for advance without document posting.',1;
 SET @doc=@trip+'-ADV-WITHOUT-DOC';
 SELECT @vehno=rto_no,@debit=ISNULL(veh2ledger,0) FROM dbo.TBL_VEHICLE_MASTER WHERE row_id=@vehicle;
 SET @branch=dbo.lgt_fn_branch_ledger(@nLoginBranch);
 IF dbo.lgt_fn_ledger_exists(@debit)=0 THROW 50001,'Vehicle ledger is missing.',1;
 SELECT TOP 1 @obj=tbl_id FROM dbo.tbl_nms WHERE LOWER(name) IN ('tbl_trip','trip');
 SET @vt=dbo.lgt_fn_voucher_type('Payment');
 SELECT TOP 1 @doctype=row_id FROM dbo.TBL_APP_LIST_ELM
 WHERE UPPER(elm_ref) IN ('ADVANCE','TRIP_ADVANCE','TRIP') ORDER BY row_id;
 SELECT @amt=CONVERT(decimal(19,4),ISNULL(SUM(ISNULL(amount,0)),0))
 FROM dbo.tbl_lhs_advance WHERE triprow_id=@nRowId
 AND ISNULL(lhs_advance2lhs_head,0) IN(-1,0) AND ISNULL(isexcluded,0)<>1;
 DECLARE @lines dbo.LGT_VoucherLine;
 IF @amt>0
 BEGIN
  INSERT INTO @lines(line_no,ledger_id,dr_cr,amount,narration,reference_id,
   reference_date,reference_type,reference_amount,ref_from_doc)
  VALUES(1,@debit,'DR',@amt,'Advance without document - vehicle',@trip,@dt,268435682,@amt,'TRIP_ADVANCE_WITHOUT_DOC');
  INSERT INTO @lines(line_no,ledger_id,dr_cr,amount,narration)
  SELECT 1+ROW_NUMBER() OVER(ORDER BY la.row_id),
   CASE WHEN UPPER(ISNULL(pm.elm_ref,pm.name))='CASH' THEN @branch ELSE ISNULL(la.bank_name2ledger,0) END,
   'CR',CONVERT(decimal(19,4),la.amount),'Advance without document paid'
  FROM dbo.tbl_lhs_advance la LEFT JOIN dbo.TBL_APP_LIST_ELM pm ON pm.row_id=la.pay_mode2app_list_elm
  WHERE la.triprow_id=@nRowId AND ISNULL(la.lhs_advance2lhs_head,0) IN(-1,0)
   AND ISNULL(la.isexcluded,0)<>1 AND ISNULL(la.amount,0)>0;
 END
 IF EXISTS(SELECT 1 FROM @lines WHERE dbo.lgt_fn_ledger_exists(ledger_id)=0)
  THROW 50001,'An advance payment ledger is missing.',1;
 IF EXISTS (SELECT 1 FROM @lines)
 BEGIN
  EXEC dbo.lgt_sp_GetSeriesNumber @nLoginBranch,@series OUTPUT;
  DECLARE @remarks varchar(500)='Advance Without Document Posting Trip No: '+@trip+' Vehicle No: '+ISNULL(@vehno,'');
  IF EXISTS (SELECT 1 FROM @lines)
  BEGIN
      EXEC dbo.lgt_sp_post_voucher @lines=@lines,@source_obj_id=@obj,@source_row_id=@nRowId,
   @voucher_type_id=@vt,@doc_num=@doc,@posting_purpose='ADVANCE',@source_detail_id=0,
   @branch_id=@nLoginBranch,@dept_id=@LoginDeptID,@bus_acc_id=@nLoginAccount,@user_id=@nLoginUser,
   @fin_year_id=@finYearID,@vch_date=@dt,@vch_doc_type_id=@doctype,@remarks=@remarks,
   @series_id=@series,@on_existing='AUTO',@caller='lgt_sp_advance_posting_trip_closing_without_doc',
   @vmaster_row_id=@vm OUTPUT;
  END;
  UPDATE dbo.TBL_VMASTER SET APIEntry=0 WHERE row_id=@vm;
 END
 SELECT 1 Status,'Advance without document posting completed successfully' Message,
        ISNULL(@vm,0) VmasterRowId,ISNULL(@amt,0) AmountForPost;
END
GO
SET NOEXEC OFF;
GO
