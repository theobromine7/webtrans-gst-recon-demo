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
          @vehicle int,@vehicle_nature int,@vendor_ledger int,@vehno varchar(200),@frombr varchar(250),@tobr varchar(250),
          @doctype int,@vt int,@cashmode int,@against int=268435683,@receiptType int,
          @coll decimal(18,2),@parent int=@nRowId;
  SELECT @lhsno=h.lhs_no,@dt=h.create_dt,@branch=h.lhs_org_br2branch,@dept=h.lhs_created2bus_dept,
         @acc=h.lhs_created2bus_acc,@usr=h.lhs_create2user,@vendor=h.lhs_veh_vendor2bus_cust,
         @vehicle=h.veh_no2vehicle_master,@vehicle_nature=h.lhs_veh_owner_type2app_elm,@vehno=ISNULL(v.rto_no,h.veh_no),
         @frombr=ob.branch_name,@tobr=fb.branch_name
  FROM dbo.TBL_LHS_HEAD h
  LEFT JOIN dbo.TBL_VEHICLE_MASTER v ON v.row_id=h.veh_no2vehicle_master
  LEFT JOIN dbo.TBL_BRANCH ob ON ob.row_id=h.lhs_org_br2branch
  LEFT JOIN dbo.TBL_BRANCH fb ON fb.row_id=h.lhs_final_br2branch WHERE h.row_id=@nRowId;
  SET @vendor_ledger=dbo.lgt_fn_party_ledger(@vendor);
  IF ISNULL(@vendor_ledger,0)=0 THROW 50001,'Vendor is not linked with a ledger; save process aborted',1;
  DECLARE @own_vehicle int=dbo.rwf_fn_getAppListElmRowId('VEHICLE_OWNER_TYPE','OWNED'),
          @trip_applicable int=dbo.lgt_fn_app_var_int('LGT_IS_TRIP_APPLICABLE'),
          @trip_ledger int=dbo.lgt_fn_app_var_int('LGT_IS_TRIP_APPLICABLE_LEDGER'),
          @advance_debit_ledger int=@vendor_ledger;
  IF @vehicle_nature=@own_vehicle AND @trip_applicable=1
  BEGIN
   IF dbo.lgt_fn_ledger_exists(@trip_ledger)=0
      THROW 50001,'LGT_IS_TRIP_APPLICABLE_LEDGER is missing or invalid.',1;
   SET @advance_debit_ledger=@trip_ledger;
  END;
  SELECT @doctype=dbo.rwf_fn_getAppListElmRowId('CHALLAN_DOC_TYPE','LHS'),
         @cashmode=dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH'),
         @receiptType=dbo.rwf_fn_getAppListElmRowId('BILL_TYPE','PAYMENT');
  SELECT TOP(1) @vt=row_id FROM dbo.TBL_VOUCHERTYPE WHERE vt_name='Payment';
  SELECT @coll=ISNULL(SUM(ISNULL(c.amount,0)),0) FROM dbo.TBL_LHS_CHARGES c
   JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id=c.lhs_chrg_hd2chrg_hd
   WHERE c.lhs_chrg_det2lhs_head=@nRowId AND ch.chrg_code IN('@DED','@DEC')
     AND c.lhs_chrg_bp2app_elm=dbo.rwf_fn_getAppListElmRowId('LHS_BUSINESS_PROCESS','LHS_BOOKING');

  DECLARE @a table(seq int identity(1,1),advance_id int NOT NULL,amount decimal(18,2),paymode int,
                   paydate datetime,paybranch int,chq varchar(200),chqdate datetime,
                   bankledger int,remark varchar(250));
  INSERT @a(advance_id,amount,paymode,paydate,paybranch,chq,chqdate,bankledger,remark)
  SELECT a.row_id,CONVERT(decimal(18,2),ISNULL(a.amount,0)),a.pay_mode2app_list_elm,a.pay_date,
         ISNULL(a.payable_at2branch,@branch),a.cheque_or_trans_id,a.cheque_or_trans_date,
         ISNULL(a.bank_name2ledger,0),a.remark
  FROM dbo.tbl_lhs_advance a
  WHERE a.lhs_advance2lhs_head=@nRowId AND ISNULL(a.isexcluded,0)<>1
    AND ISNULL(a.amount,0)<>0;
  IF EXISTS(SELECT 1 FROM @a WHERE paymode=@cashmode)
   UPDATE @a SET amount=amount+@coll WHERE seq=(SELECT MIN(seq) FROM @a WHERE paymode=@cashmode);
  ELSE IF @coll>0 INSERT @a(advance_id,amount,paymode,paydate,paybranch,chq,chqdate,bankledger,remark)
   VALUES(0,@coll,@cashmode,@dt,@branch,'',NULL,0,NULL);

  DELETE d FROM dbo.TBL_BILL_CHALLANS_DET d JOIN dbo.TBL_BILL_RECEIPTS r ON r.row_id=d.bill_chal_det2bill_receipt
   WHERE r._f_obj_id=46 AND r._f_row_id=@nRowId;
  DELETE FROM dbo.TBL_BILL_RECEIPTS WHERE _f_obj_id=46 AND _f_row_id=@nRowId;

  DECLARE @seq int,@adv_id int,@amt decimal(18,2),@pm int,@pdate datetime,@pbranch int,@chq varchar(200),
          @chqdt datetime,@bank int,@payref varchar(20),@credit int,@series varchar(50),@vm int,
          @remarks varchar(500),@lines dbo.LGT_VoucherLine,@billid int,@billdet int,@billno varchar(20),@challan int;
  DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT seq,advance_id,amount,paymode,paydate,paybranch,chq,chqdate,bankledger FROM @a ORDER BY seq;
  OPEN c; FETCH NEXT FROM c INTO @seq,@adv_id,@amt,@pm,@pdate,@pbranch,@chq,@chqdt,@bank;
  WHILE @@FETCH_STATUS=0 BEGIN
   SET @pdate=ISNULL(@pdate,@dt);
   SELECT @payref=elm_ref FROM dbo.TBL_APP_LIST_ELM WHERE row_id=@pm;
   IF @payref='CASH' SELECT @credit=branches2ledgers FROM dbo.TBL_BRANCH WHERE row_id=@pbranch ELSE SET @credit=@bank;
   IF ISNULL(@credit,0)=0 THROW 50001,'Cash/Bank ledger is missing for LHS advance posting',1;
   DELETE FROM @lines;
   INSERT @lines(line_no,ledger_id,dr_cr,amount,narration,reference_id,reference_date,reference_type,party_id,ref_from_doc,parent_ref_id)
   VALUES(1,@credit,'CR',@amt,'credit',NULL,NULL,NULL,NULL,NULL,NULL),
         (2,@advance_debit_ledger,'DR',@amt,'debit',@lhsno,@dt,@against,@vendor,'LHS',@parent);
   SET @series=NULL; EXEC dbo.lgt_sp_GetSeriesNumber @nLoginBranch,@series OUTPUT;
   SET @remarks=' LHS NO.- '+ISNULL(@lhsno,'')+' ADVANCE PAID TO VEH NO.- '+ISNULL(@vehno,'')+
                ' , FROM '+ISNULL(@frombr,'')+' TO '+ISNULL(@tobr,'');
   IF EXISTS(SELECT 1 FROM @lines)
   BEGIN
    /* Adopt one unambiguous pre-framework ADVANCE voucher before posting. */
    DECLARE @advance_purpose_id int=
    (
      SELECT e.row_id FROM dbo.TBL_APP_LIST_ELM e
      JOIN dbo.TBL_APP_LIST l ON l.row_id=e.list_elm2app_list
      WHERE l.list_ref='TRANS_ADV_TYPE' AND e.elm_ref='ADVANCE'
    );
    DECLARE @legacy_vmaster_id int=NULL;
    IF @adv_id>0
       AND (SELECT COUNT(*) FROM dbo.tbl_lhs_advance
            WHERE lhs_advance2lhs_head=@nRowId AND ISNULL(isexcluded,0)<>1 AND ISNULL(amount,0)<>0)=1
       AND NOT EXISTS(SELECT 1 FROM dbo.TBL_VMASTER
                      WHERE _f_obj_id=46 AND _f_row_id=@nRowId
                        AND Trans_type2app_list=@advance_purpose_id AND source_detail_id=@adv_id)
       AND (SELECT COUNT(*) FROM dbo.TBL_VMASTER
            WHERE _f_obj_id=46 AND _f_row_id=@nRowId AND vmaster2vouchertype=@vt
              AND Trans_type2app_list IS NULL AND ISNULL(source_detail_id,0)=0)=1
    BEGIN
      SELECT @legacy_vmaster_id=row_id
      FROM dbo.TBL_VMASTER WITH(UPDLOCK,HOLDLOCK)
      WHERE _f_obj_id=46 AND _f_row_id=@nRowId AND vmaster2vouchertype=@vt
        AND Trans_type2app_list IS NULL AND ISNULL(source_detail_id,0)=0;
      UPDATE dbo.TBL_VMASTER
         SET Trans_type2app_list=@advance_purpose_id,source_detail_id=@adv_id
       WHERE row_id=@legacy_vmaster_id;
    END;
    EXEC dbo.lgt_sp_post_voucher @lines=@lines,@source_obj_id=46,@source_row_id=@nRowId,@voucher_type_id=@vt,
     @doc_num=@lhsno,@posting_purpose='ADVANCE',@source_detail_id=@adv_id,@branch_id=@pbranch,@dept_id=@dept,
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
   FETCH NEXT FROM c INTO @seq,@adv_id,@amt,@pm,@pdate,@pbranch,@chq,@chqdt,@bank;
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
Go