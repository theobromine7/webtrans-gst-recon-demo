IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_getAdditionalChargeList')  --lgt_sp_getAdditionalChargeList '','','268436333',0,'%',1
    AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_getAdditionalChargeList;
END
GO

CREATE PROCEDURE lgt_sp_getAdditionalChargeList
 @FromDate DATE,                                                                                                                      
 @ToDate DATE , 
 @nLoginBranch INT , 
 @nLoginUser INT = 0, 
 @sUmbrellaSearchText VARCHAR(30) , 
 @lIsShowAdditionalChargesList BIT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  
        ach.row_id,
        ISNULL(ach.doc_no,'') AS DocNo,
        ach.doc_date AS [Doc Date],
        ISNULL(bc.cust_name,'') AS Vendor
        --ISNULL(ach.remark,'') AS Remark
    FROM tbl_additional_charge_head ach
    LEFT JOIN tbl_bus_cust bc ON ach.vendor2bus_cust = bc.row_id  
    WHERE 
		1 = CASE  
            WHEN  ach.doc_no LIKE @sUmbrellaSearchText THEN 1  
            WHEN bc.cust_name LIKE @sUmbrellaSearchText THEN 1  
            ELSE 0  
        END
        AND ach.branch2branch = @nLoginBranch
        AND ( ISNULL(NULLIF(@FromDate, ''), '') = '' OR ach.doc_date  >= CAST(@FromDate AS DATE))
AND (ISNULL(NULLIF(@ToDate, ''), '') = '' OR ach.doc_date  < DATEADD(DAY, 1, CAST(@ToDate AS DATE)))
        AND (
            (@lIsShowAdditionalChargesList = 1 AND ach.IsFinal = 0) OR
            (@lIsShowAdditionalChargesList = 0 AND ach.IsFinal = 1) OR
            (@lIsShowAdditionalChargesList IS NULL)
        )
    ORDER BY ach.row_id DESC;
END
GO



