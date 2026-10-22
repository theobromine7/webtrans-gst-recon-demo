  IF EXISTS (    SELECT 1     FROM sys.objects     WHERE LOWER(name) = 'lgt_sp_getBillReceiveList'     AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_getBillReceiveList;
END
GO
CREATE PROCEDURE lgt_sp_getBillReceiveList  
(  
    @nLoginBranch INT,   
    @nLoginUser INT = 0,   
    @sUmbrellaSearchText NVARCHAR(100) = NULL,   -- Search text (optional)  
    @bShowReceived BIT                           -- 0 = Not Received, 1 = Received  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    SELECT TOP (1000)   
        h.row_id AS RowId,  
        ISNULL(h.billfwd_no,'') AS BillFwdNo,  
        h.st_date AS StartDate,  
        h.forwarded AS Forwarded,  
        ISNULL(h.received, 0) AS Received,  
        ISNULL(h.ut_date,'') AS UpdatedDate,  
  
        fb.branch_name AS FromBranch,  
        tb.branch_name AS ToBranch,  
        (ISNULL(c1.fname,'') + ' ' + ISNULL(c1.mname,'')) AS Sender,  
        (ISNULL(c2.fname,'') + ' ' + ISNULL(c2.mname,'')) AS Receiver  
  
    FROM dbo.TBL_BILL_FORWARDED_HEAD h  
    LEFT JOIN dbo.tbl_branch fb ON fb.row_id = h.bill_frm2branch  
    LEFT JOIN dbo.tbl_branch tb ON tb.row_id = h.bill_to2branch  
    LEFT JOIN dbo.tbl_contact c1 ON c1.row_id = h.sender2contact  
    LEFT JOIN dbo.tbl_contact c2 ON c2.row_id = h.receiver2contact  
  
    WHERE   
        h.forwarded = 1  
        AND ISNULL(h.received, 0) = CASE WHEN @bShowReceived = 1 THEN 1 ELSE 0 END  
        AND (@sUmbrellaSearchText IS NULL  
             OR h.billfwd_no LIKE '%' + @sUmbrellaSearchText + '%'  
             OR fb.branch_name LIKE '%' + @sUmbrellaSearchText + '%'  
             OR tb.branch_name LIKE '%' + @sUmbrellaSearchText + '%')  
        AND h.bill_to2branch = @nLoginBranch  
  
    ORDER BY h.st_date DESC;  
END  