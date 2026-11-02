SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

/* ---------------------------------------------------------------------------
   lgt_sp_BillSubmissionReport
   Returns one row per bill inside a bill submission. The page groups these rows
   into the "Bill Submission Register" layout (submission header + bill rows).

   Filters:
     @sBranchRowIds : comma separated branch row ids, '' = all
     @sPartyRowIds  : comma separated billing party row ids, '' = all
     @FromDate / @ToDate : submission date range

   Test:
     EXEC lgt_sp_BillSubmissionReport '', '', '2026-10-01', '2026-10-14'
     EXEC lgt_sp_BillSubmissionReport '268437244', '268440001,268440002', '2026-10-01', '2026-10-14'

   !! Lines marked  -- VERIFY  use column names I could not see. Fix them here only:
   !!   sh.create_dt              -> submission date column of TBL_BILL_SUBMISSION
   !!   ch.chal_createdby2branch  -> branch column of TBL_CHALLEN_HEAD_SALES
--------------------------------------------------------------------------- */
CREATE OR ALTER PROCEDURE dbo.lgt_sp_BillSubmissionReport
    @sBranchRowIds varchar(max) = '',
    @sPartyRowIds  varchar(max) = '',
    @FromDate      datetime,
    @ToDate        datetime,
    @nLoginBranch  int = NULL,
    @nLoginUser    int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sBranchList varchar(max) = REPLACE(ISNULL(@sBranchRowIds, ''), ' ', '');
    DECLARE @sPartyList  varchar(max) = REPLACE(ISNULL(@sPartyRowIds,  ''), ' ', '');

    SELECT
        sh.row_id                         AS Submission_Row_Id,
        sh.submissionid                   AS Submission_No,
        sh.date                      AS Submission_Date,            -- VERIFY
        ISNULL(br.branch_name, '')        AS Branch_Name,
        ISNULL(bc.row_id, 0)              AS Party_Row_Id,
        ISNULL(bc.cust_name, '')          AS Party_Name,
        ISNULL(ch.challen_id, '')         AS Bill_No,
        ch.create_dt                      AS Bill_Date,
        ISNULL(ch.grand_Total, 0)         AS Bill_Amount,
        ISNULL(sc.fname, '')              AS Sender,
        ISNULL(sh.receivername, '')       AS Receiver
    FROM TBL_BILL_SUBMISSION sh WITH (NOLOCK)
    LEFT JOIN TBL_BILL_SUBM_REMARKS sd WITH (NOLOCK)
           ON sd.bill_sum_rem2bill_submission = sh.row_id
    LEFT JOIN TBL_CHALLEN_HEAD_SALES ch WITH (NOLOCK)
           ON ch.row_id = sd.bill_sum_rem2challen
    LEFT JOIN TBL_CONTACT sc WITH (NOLOCK)
           ON sc.row_id = sh.bill_sub_sender2contact
    LEFT JOIN TBL_BUS_CUST bc WITH (NOLOCK)
           ON bc.row_id = ch.chal_for2bus_cust
    LEFT JOIN tbl_branch br WITH (NOLOCK)
           ON br.row_id = ch.chal_createdby2branch                       -- VERIFY
    WHERE CONVERT(date, sh.date) BETWEEN CAST(@FromDate AS date) AND CAST(@ToDate AS date)   -- VERIFY
      AND ( @sBranchList = ''
            OR ',' + @sBranchList + ','
               LIKE '%,' + CAST(ch.chal_createdby2branch AS varchar(20)) + ',%' )                 -- VERIFY
      AND ( @sPartyList = ''
            OR ',' + @sPartyList + ','
               LIKE '%,' + CAST(ch.chal_for2bus_cust AS varchar(20)) + ',%' )
			   and isnull(sh.isFinal,0)=1
    ORDER BY sh.date, sh.submissionid, sd.row_id;
END;
GO