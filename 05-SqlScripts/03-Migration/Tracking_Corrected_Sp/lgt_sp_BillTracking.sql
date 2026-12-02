IF EXISTS (
	SELECT 1
	FROM sys.objects
	WHERE LOWER(name) = LOWER('lgt_sp_BillTracking')
	AND type = 'P'
)
BEGIN
	DROP PROCEDURE lgt_sp_BillTracking;
END
GO
--    lgt_sp_BillTracking 'MH-INV26-00018'

CREATE PROCEDURE lgt_sp_BillTracking
(
	@sBillNo  VARCHAR(max)
	
)
AS
BEGIN

	SET NOCOUNT ON;

	DECLARE @nEntityRowId INT;

	SELECT TOP 1
    @nEntityRowId = bm.row_id
FROM tbl_challen_head_sales bm
WHERE ISNULL(bm.challen_id,'') = @sBillNo;

--  BILL

	SELECT
		bm.row_id         AS bill_row_id,
		bm.chal_createdby2branch AS document_branch_row_id,
		ISNULL(br.branch_name,'') AS document_branch_name,
		bm.chal_createdby2branch AS bill_branch_row_id,
		ISNULL(br.branch_name,'') AS bill_branch_name,
		isnull(bm.challen_id,'')   AS challen_id,
		''                      AS auto_bill_no,
		isnull(bm.create_dt,'')    AS create_dt,
		isnull(bm.total_amount,0)     AS total_amount,
		isnull(br.branch_name,'')     AS branch_name,
		''                             AS customer_type,
		isnull(bc.cust_name,'')           AS customer,
		isnull(usr.login_id, '')       AS login_id

	FROM tbl_challen_head_sales bm
	LEFT JOIN TBL_BRANCH br ON br.row_id = bm.chal_createdby2branch 
	LEFT JOIN TBL_BUS_CUST bc ON bc.row_id = bm.chal_for2bus_cust 
	LEFT JOIN TBL_USER usr ON usr.row_id = bm.chal_createdby2user	

	WHERE
	
		ISNULL(bm.challen_id, '') = @sBillNo  --  'BWDDL000010'   

	ORDER BY bm.row_id DESC;


	-- CREDIT INVOICE DETAILS

SELECT
    a.row_id,
    CAST(l.creation_dt AS VARCHAR(10)) AS LrDate,
	l.row_id AS lr_row_id,
    l.lr_frm2branch AS lr_branch_row_id,
    ISNULL(e.branch_name,'') AS lr_branch_name,
    isnull(l.lr_id,'') AS lr_id,
    STUFF(( SELECT ', ' + '|' + ISNULL(ch.title, '') + '|' + ISNULL(CAST(lc.amount AS NVARCHAR), '')
        FROM tbl_lr_charges lc
        INNER JOIN tbl_chrg_head ch
            ON lc.lr_chrg_hd2chrg_hd = ch.row_id
        WHERE lc.lr_chrg_item2lr_head = l.row_id
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)'),1,2,'') AS ChargesDetails,
    (
        SELECT cust_name + ' (' + ISNULL(note,'') + ')'
        FROM tbl_bus_cust
        WHERE l.lr_con2bc_cust = row_id
    ) AS LrConsignee,

    (
        SELECT cust_name + ' (' + ISNULL(note,'') + ')'
        FROM tbl_bus_cust
        WHERE l.lr_cor2bc_cust = row_id
    ) AS LrConsignor,
    (
        SELECT name
        FROM tbl_app_list_elm
        WHERE l.lr_payment_type2app_elm = row_id
    ) AS LrPaymentType,

    BookingAmount,
    AdditionalCharges,
    CSAmount,
    a.grand_Total,
    Discount,

    ISNULL(a.CGST,0) AS CGST,
    ISNULL(a.SGST,0) AS SGST,
    ISNULL(a.IGST,0) AS IGST,

    e.branch_name AS LrFromBranch,
    d.branch_name AS LrToBranch,
    l.lr_total_qty AS LrQuantity,
    l.lr_total_weight AS LrWeight

FROM TBL_CHALLEN_DETAILS_SALES a

LEFT JOIN tbl_lr_head l ON a.chal_for2challr_head = l.row_id
LEFT JOIN tbl_branch d ON l.lr_to2branch = d.row_id
LEFT JOIN tbl_branch e ON l.lr_frm2branch = e.row_id

WHERE a.chal_for2chal_head = @nEntityRowId;


--	  BILL FORWARDING

	SELECT 
	fwrd.row_id     as  bill_forwdr_rowId,
	fwrd.bill_frm2branch AS bill_forwarding_branch_row_id,
	ISNULL(fowdbr.branch_name,'') AS bill_forwarding_branch_name,
	isnull(fwrd.billfwd_no,'')  as billfwd_no,
	isnull(fowdbr.branch_name,'')  as bill_Forwarded_Branch,
	isnull(tobr.branch_name,'')   as bill_To_Branch,
	isnull(sdrct.fname,'')   as sender,
	isnull(recvr.fname,'')   as receiver,
	isnull(fwrd.flight_no,'') as flight_no

	FROM TBL_BILL_FORWARDED_HEAD fwrd
	LEFT JOIN TBL_BILL_FORWARDED_DETAIL det ON fwrd.row_id = det.detailid2bill_forwarded
	LEFT JOIN tbl_challen_head_sales cv ON cv.row_id = det.bill2chall_head_sales

	LEFT JOIN TBL_BRANCH fowdbr ON fowdbr.row_id = fwrd.bill_frm2branch
	LEFT JOIN TBL_BRANCH tobr ON tobr.row_id = fwrd.bill_to2branch
	LEFT JOIN TBL_CONTACT sdrct ON sdrct.row_id = fwrd.sender2contact
	LEFT JOIN TBL_CONTACT recvr ON recvr.row_id = fwrd.receiver2contact

	where cv.challen_id = @sBillNo


--    	  BILL SUBMISSION


	SELECT
		bs.row_id           AS submission_rowId,
		bs.bill_sub2branch AS bill_submission_branch_row_id,
		ISNULL(subBr.branch_name,'') AS bill_submission_branch_name,
		isnull(bs.submissionid,'')    AS submissionid,
		isnull(bs.[date],'')       AS [date],
		isnull(subBr.branch_name,'')    AS branch_name,
		isnull(subBc.cust_name ,'')    AS cust_name,
		isnull(subSenr.fname,'')  AS bill_submitted_sender,
		isnull(subResr.fname ,'')  AS bill_submitted_receiver,
		''    AS [user_name]

	FROM TBL_BILL_SUBMISSION bs	
	LEFT JOIn TBL_BILL_SUBM_REMARKS det ON bs.row_id = det.bill_sum_rem2bill_submission
	LEFT JOIn TBL_BRANCH subBr ON subBr.row_id = bs.bill_sub2branch
	LEFT JOIn TBL_BUS_CUST subBc ON subBc.row_id = bs.bill_sub2bus_cust
	LEFT JOIn TBL_CONTACT subSenr ON subSenr.row_id = bs.bill_sub_sender2contact
	LEFT JOIn TBL_CONTACT subResr ON subResr.row_id = bs.bill_sub_rcvr2contact
	LEFT JOIn tbl_challen_head_sales chs ON chs.row_id = det.bill_sum_rem2challen

	WHERE

		chs.challen_id = @sBillNo

	ORDER BY bs.row_id DESC;

--    	 RECEIPT	

	SELECT
		mr.row_id                       AS receipt_row_id,
		mr.bill_recfor2branch AS receipt_branch_row_id,
		ISNULL(br.branch_name,'') AS receipt_branch_name,
		isnull(mr.bill_number,'')    AS bill_number,
		isnull(mr.billdate,'')    AS billdate,
		isnull(br.branch_name,'')   AS branch_name,
		isnull(mr.chq_no,'')      AS chq_no,	
		isnull(mr.chq_dt,'')     AS chq_dt,
		isnull(mr.chq_bank,'')    AS chq_bank,
		isnull(usr.login_id,'')    AS login_id

	FROM TBL_BILL_RECEIPTS mr

	LEFT JOIN tbl_bill_challans_det d ON mr.row_id = d.bill_chal_det2bill_receipt
	LEFT JOIN tbl_challen_head_sales chal ON chal.row_id = d.bill_chal2challan
	LEFT JOIN TBL_BRANCH br ON br.row_id = mr.bill_recfor2branch
	LEFT JOIN TBL_USER usr ON usr.row_id = mr.bill_createdby2user

	where chal.challen_id = @sBillNo


	ORDER BY mr.row_id DESC;

END
GO
