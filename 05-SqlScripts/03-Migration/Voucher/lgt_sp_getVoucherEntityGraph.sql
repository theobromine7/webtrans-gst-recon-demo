IF EXISTS(SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_getVoucherEntityGraph' AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getVoucherEntityGraph;
END
GO

--     lgt_sp_getVoucherEntityGraph 273480103,268436333  

CREATE PROCEDURE lgt_sp_getVoucherEntityGraph(
    @nEntityRowId INT
  --  @nLoginBranchRowId INT
)    
AS
BEGIN
    -- 1. Voucher Master
    -- Fetches the main header info using the Master Row ID
    SELECT 
        a.row_id,
        a.vch_date,
        a.doc_num,
        a.chqdate,
        a.chqno,
        a.infavour,
		a.series_id,
        a.vmaster2vouchertype AS VoucherType_Code,
        vtyp.vt_name AS VoucherType_Text,
        isnull(a.vch_remarks,'') as vch_remarks,
		isnull(entrByusr.login_id,'') as EnteredBy
		,isnull(aprvelBy.login_id,'') as ApprovedBy
		,isnull(bc.name,'') as CompanyName,
		isnull(ad.line1,'') as CompanyAddress

    FROM TBL_VMASTER a
    INNER JOIN TBL_VOUCHERTYPE vtyp ON vtyp.row_id = a.vmaster2vouchertype
	LEFT JOIN TBL_USER entrByusr ON entrByusr.row_id = a.vch_createdby2user
	LEFT JOIN TBL_USER aprvelBy ON aprvelBy.row_id = a.vmaster_Approval2user
	LEFT JOIN TBL_BUS_ACC bc ON a.vch_createdfor2bus_acc = bc.row_id
	LEFT JOIN TBL_ADDRESS ad ON bc.account2primary_addr = ad.row_id

	

    WHERE a.row_id = @nEntityRowId;    

    -- 2. Voucher Detail
    -- Fetches all line items belonging to the Voucher Master Row ID
    SELECT
        a.row_id,
        a.amount,
        a.unique_code,
        a.vch_amt_type2app_elm AS AmountType_Code,
        atyp.name AS AmountType_Text,
        a.voucherdetail2ledgers AS Ledger_Code,
        a.voucherdetail2vmaster,
        ldg.sub_name AS Ledger_Text,
        ISNULL(ldg.billwisebalance, '0') AS IsBillWise
    FROM TBL_VOUCHER_DETAIL a
    INNER JOIN TBL_APP_LIST_ELM atyp ON atyp.row_id = a.vch_amt_type2app_elm
    INNER JOIN TBL_LEDGERS ldg ON ldg.row_id = a.voucherdetail2ledgers
    WHERE a.voucherdetail2vmaster = @nEntityRowId;

    -- 3. Voucher Reference
    -- Joins Reference to Details, then filters by the Master ID
    -- This handles the "Details contains multiple references" requirement
    SELECT
        ref.row_id,
        ref.referenceid,
        ref.unique_code,
        ref.Total_Received_Amount,
        ref.amount,
        ref.ref_type2app_elm AS RefType2AppElm_Code,
        reftyp.name AS RefType2AppElm_Text, -- Fixed Alias
        ref.amt_type2app_elm AS AmtType2AppElm_Code,
        amtyp.name AS AmtType2AppElm_Text, -- Fixed Alias
        ref.ref_vch_no2vmaster,
        ref.ref_vch_no2voucherdetail
		,ref.referencedate
		,referencedate
		
		
		FROM TBL_REFERENCE ref
    INNER JOIN TBL_VOUCHER_DETAIL vdet ON vdet.row_id = ref.ref_vch_no2voucherdetail
    LEFT JOIN TBL_APP_LIST_ELM reftyp ON reftyp.row_id = ref.ref_type2app_elm
    LEFT JOIN TBL_APP_LIST_ELM amtyp ON amtyp.row_id = ref.amt_type2app_elm

    WHERE vdet.voucherdetail2vmaster = @nEntityRowId;

END;
GO


