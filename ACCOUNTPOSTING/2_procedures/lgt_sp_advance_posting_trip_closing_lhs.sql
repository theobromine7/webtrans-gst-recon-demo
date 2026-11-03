CREATE OR ALTER PROCEDURE dbo.lgt_sp_advance_posting_trip_closing_lhs
 @nRowId int,@nLoginBranch int,@nLoginAccount int,@nLoginUser int,@LoginDeptID int,@finYearID int
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
 BEGIN TRY
  IF @own=1 BEGIN TRANSACTION;
  IF NOT EXISTS(SELECT 1 FROM dbo.TBL_LHS_HEAD WHERE row_id=@nRowId) THROW 50001,'LHS not found for advance posting',1;
  IF ISNULL((SELECT TOP(1) is_not_allow FROM dbo.[TBL_REFERENCE ] WHERE row_id=@nRowId),0)=1
     THROW 50001,'This LHS No is used in Payment Entry. Please approve that Payment Entry first.',1;

  DECLARE @lhsno varchar(50),@dt datetime,@branch int,@dept int,@acc int,@usr int,@vendor int,
          @vehicle int,@vehledger int,@vehno varchar(200),@frombr varchar(250),@tobr varchar(250),
          @doctype int,@vt int,@cashmode int,@against int=268435683,@receiptType int,
          @coll decimal(18,2),@parent int=@nRowId;
  SELECT @lhsno=h.lhs_no,@dt=h.create_dt,@branch=h.lhs_org_br2branch,@dept=h.lhs_created2bus_dept,
         @acc=h.lhs_created2bus_acc,@usr=h.lhs_create2user,@vendor=h.lhs_veh_vendor2bus_cust,
         @vehicle=h.veh_no2vehicle_master,@vehno=ISNULL(v.rto_no,h.veh_no),@vehledger=v.veh2ledger,
         @frombr=ob.branch_name,@tobr=fb.branch_name
  FROM dbo.TBL_LHS_HEAD h
  LEFT JOIN dbo.TBL_VEHICLE_MASTER v ON v.row_id=h.veh_no2vehicle_master
  LEFT JOIN dbo.TBL_BRANCH ob ON ob.row_id=h.lhs_org_br2branch
  LEFT JOIN dbo.TBL_BRANCH fb ON fb.row_id=h.lhs_final_br2branch WHERE h.row_id=@nRowId;
  IF ISNULL(@vehledger,0)=0 THROW 50001,'Vehicle not linked with the Ledger, save process aborted',1;
  SELECT @doctype=dbo.rwf_fn_getAppListElmRowId('CHALLAN_DOC_TYPE','LHS'),
         @cashmode=dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH'),
         @receiptType=dbo.rwf_fn_getAppListElmRowId('BILL_TYPE','PAYMENT');
  SELECT TOP(1) @vt=row_id FROM dbo.TBL_VOUCHERTYPE WHERE vt_name='Payment';
  SELECT @coll=ISNULL(SUM(ISNULL(c.amount,0)),0) FROM dbo.TBL_LHS_CHARGES c
   JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id=c.lhs_chrg_hd2chrg_hd
   WHERE c.lhs_chrg_det2lhs_head=@nRowId AND ch.chrg_code IN('@DED','@DEC')
     AND c.lhs_chrg_bp2app_elm=dbo.rwf_fn_getAppListElmRowId('LHS_BUSINESS_PROCESS','LHS_BOOKING');

  DECLARE @a table(seq int identity(1,1),amount decimal(18,2),paymode int,paydate datetime,paybranch int,
                   chq varchar(200),chqdate datetime,bankledger int,remark varchar(250));
  INSERT @a(amount,paymode,paydate,paybranch,chq,chqdate,bankledger,remark)
  SELECT SUM(ISNULL(amount,0)),pay_mode2app_list_elm,MAX(pay_date),payable_at2branch,
         MAX(cheque_or_trans_id),MAX(cheque_or_trans_date),MAX(bank_name2ledger),MAX(remark)
  FROM dbo.tbl_lhs_advance WHERE lhs_advance2lhs_head=@nRowId AND ISNULL(isexcluded,0)<>1
  GROUP BY pay_mode2app_list_elm,payable_at2branch;
  IF EXISTS(SELECT 1 FROM @a WHERE paymode=@cashmode)
   UPDATE @a SET amount=amount+@coll WHERE seq=(SELECT MIN(seq) FROM @a WHERE paymode=@cashmode);
  ELSE IF @coll>0 INSERT @a VALUES(@coll,@cashmode,@dt,@branch,'',NULL,NULL,NULL);

  DELETE d FROM dbo.TBL_BILL_CHALLANS_DET d JOIN dbo.TBL_BILL_RECEIPTS r ON r.row_id=d.bill_chal_det2bill_receipt
   WHERE r._f_obj_id=46 AND r._f_row_id=@nRowId;
  DELETE FROM dbo.TBL_BILL_RECEIPTS WHERE _f_obj_id=46 AND _f_row_id=@nRowId;

  DECLARE @seq int,@amt decimal(18,2),@pm int,@pdate datetime,@pbranch int,@chq varchar(200),
          @chqdt datetime,@bank int,@payref varchar(20),@credit int,@series varchar(50),@vm int,
          @remarks varchar(500),@lines dbo.LGT_VoucherLine,@billid int,@billdet int,@billno varchar(20),@challan int;
  DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT seq,amount,paymode,paydate,paybranch,chq,chqdate,bankledger FROM @a ORDER BY seq;
  OPEN c; FETCH NEXT FROM c INTO @seq,@amt,@pm,@pdate,@pbranch,@chq,@chqdt,@bank;
  WHILE @@FETCH_STATUS=0 BEGIN
   SELECT @payref=elm_ref FROM dbo.TBL_APP_LIST_ELM WHERE row_id=@pm;
   IF @payref='CASH' SELECT @credit=branches2ledgers FROM dbo.TBL_BRANCH WHERE row_id=@pbranch ELSE SET @credit=@bank;
   IF ISNULL(@credit,0)=0 THROW 50001,'Cash/Bank ledger is missing for LHS advance posting',1;
   DELETE FROM @lines;
   INSERT @lines(line_no,ledger_id,dr_cr,amount,narration,reference_id,reference_date,reference_type,party_id,ref_from_doc,parent_ref_id)
   VALUES(1,@credit,'CR',@amt,'credit',NULL,NULL,NULL,NULL,NULL,NULL),
         (2,@vehledger,'DR',@amt,'debit',@lhsno,@dt,@against,@vendor,'LHS',@parent);
   SET @series=NULL; EXEC dbo.lgt_sp_GetSeriesNumber @nLoginBranch,@series OUTPUT;
   SET @remarks=' LHS NO.- '+ISNULL(@lhsno,'')+' ADVANCE PAID TO VEH NO.- '+ISNULL(@vehno,'')+
                ' , FROM '+ISNULL(@frombr,'')+' TO '+ISNULL(@tobr,'');
   IF EXISTS(SELECT 1 FROM @lines)
   BEGIN
    EXEC dbo.lgt_sp_post_voucher @lines=@lines,@source_obj_id=46,@source_row_id=@nRowId,@voucher_type_id=@vt,
     @doc_num=@lhsno,@posting_purpose='ADVANCE',@source_detail_id=@seq,@branch_id=@pbranch,@dept_id=@dept,
     @bus_acc_id=@acc,@user_id=@usr,@fin_year_id=@finYearID,@vch_date=@pdate,@vch_doc_type_id=@doctype,
     @remarks=@remarks,@series_id=@series,@chq_no=@chq,@chq_date=@chqdt,@on_existing='AUTO',
     @caller='lgt_sp_advance_posting_trip_closing_lhs',@vmaster_row_id=@vm OUTPUT;
    UPDATE dbo.TBL_VMASTER SET APIEntry=0 WHERE row_id=@vm;
   END;
   SET @billid=NEXT VALUE FOR dbo.seq_bill_receipts;
   EXEC dbo.lgt_sp_GetBillingRecieptNumber @branch,@billno OUTPUT;
   INSERT dbo.TBL_BILL_RECEIPTS(row_id,billdate,receipt_type,chq_dt,chq_no,chq_bank,bill_number,[status],receipt_type2app_elm,
    bill_for2bus_cust,bill_type2app_elm,bill_createdfor2bus_acc,bill_createdfor2bus_dept,bill_createdby2user,total_inv_rec_amt,
    total_inv_est_amt,note,chq_bank2ledgers,is_edit,bill_recfor2branch,_f_row_id,_f_obj_id)
   VALUES(@billid,@pdate,'REC',@chqdt,@chq,'',@billno,0,@pm,@vendor,@receiptType,@acc,@dept,@usr,@amt,@amt,@payref,@bank,0,@branch,@nRowId,46);
   SET @billdet=NEXT VALUE FOR dbo.seq_bill_challans_det;
   INSERT dbo.TBL_BILL_CHALLANS_DET(row_id,amount,bill_chal_det2bill_receipt,bill_chal2challan,balance,tds,excess_amt,recd_amt)
   VALUES(@billdet,@amt,@billid,0,0,0,0,@amt);
   FETCH NEXT FROM c INTO @seq,@amt,@pm,@pdate,@pbranch,@chq,@chqdt,@bank;
  END; CLOSE c; DEALLOCATE c;
  UPDATE dbo.[TBL_REFERENCE ] SET Total_Received_Amount=(SELECT ISNULL(SUM(amount),0) FROM dbo.[TBL_REFERENCE ] WHERE parent_ref2Reference=@parent)
   WHERE row_id=@parent;
  IF @own=1 COMMIT;
  SELECT 1 Status,'Saved Successfully' Message;
 END TRY BEGIN CATCH
  IF CURSOR_STATUS('local','c')>=0 CLOSE c; IF CURSOR_STATUS('local','c')>-3 DEALLOCATE c;
  IF @own=1 AND @@TRANCOUNT>0 ROLLBACK;
  THROW;
 END CATCH
END
GO
