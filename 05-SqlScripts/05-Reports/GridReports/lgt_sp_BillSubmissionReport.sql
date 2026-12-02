SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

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
        sh.row_id                                  AS Submission_Row_Id,
        sh.submissionid                            AS Submission_No,
        sh.date                                    AS Submission_Date,
        ISNULL(br.branch_name, '')                 AS Branch_Name,
        ISNULL(bc.row_id, 0)                       AS Party_Row_Id,
        ISNULL(bc.cust_name, '')                   AS Party_Name,
        ISNULL(LTRIM(RTRIM(ch.challen_id)), '')    AS Bill_No,
        ch.create_dt                               AS Bill_Date,
        ISNULL(ch.grand_Total, 0)                  AS Bill_Amount,
        ISNULL(sc.fname, '')                       AS Sender,
        ISNULL(sh.receivername, '')                AS Receiver,
        ISNULL(sd.remark, '')                      AS Bill_Remark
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
           ON br.row_id = ch.chal_createdby2branch
    WHERE CONVERT(date, sh.date) BETWEEN CAST(@FromDate AS date) AND CAST(@ToDate AS date)
      AND (@sBranchList = ''
           OR ',' + @sBranchList + ',' LIKE '%,' + CAST(ch.chal_createdby2branch AS varchar(20)) + ',%')
      AND (@sPartyList = ''
           OR ',' + @sPartyList + ',' LIKE '%,' + CAST(ch.chal_for2bus_cust AS varchar(20)) + ',%')
    ORDER BY sh.date, sh.submissionid, sd.row_id;
END;
GO
