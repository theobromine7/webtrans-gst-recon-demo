IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_OTC_InwardViewlist') AND type = 'P'  --lgt_sp_OTC_InwardViewlist '','','268436333',0,'%',0
)
BEGIN
    DROP PROCEDURE lgt_sp_OTC_InwardViewlist;
END
GO

CREATE PROCEDURE lgt_sp_OTC_InwardViewlist
 @FromDate DATE ,                                                                                                                      
 @ToDate DATE, 
 @nLoginBranch INT , 
 @nLoginUser INT = 0, 
 @sUmbrellaSearchText VARCHAR(30),  
 @lIsShowOpenOTCInwardList BIT  
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        OT.row_id,
        ISNULL(OT.inward_id, '') AS [Inward Id],
        ISNULL(OT.inward_date, '') AS [Inward Date],
        ISNULL(BC.cust_name, '') AS [Agency Name],
		ISNULL(OT.agency_doc_no,'')as [Agency Doc No],
		ISNULL(OT.agency_doc_date,'')[Agency Doc Date]
    FROM OTC_Inward_head OT
    LEFT JOIN TBL_BUS_CUST BC ON BC.row_id = OT.agency2bus_cust
    WHERE 
       1 = CASE  
            WHEN OT.inward_id LIKE @sUmbrellaSearchText THEN 1  
            WHEN BC.cust_name LIKE @sUmbrellaSearchText THEN 1  
            ELSE 0  
        END
		and OT.created_branch2branch=@nLoginBranch
		AND ( ISNULL(NULLIF(@FromDate, ''), '') = '' OR OT.inward_date >= CAST(@FromDate AS DATE))
AND (ISNULL(NULLIF(@ToDate, ''), '') = '' OR OT.inward_date < DATEADD(DAY, 1, CAST(@ToDate AS DATE)))

  AND (
            (@lIsShowOpenOTCInwardList = 1 AND OT.IsFinal = 0) OR
            (@lIsShowOpenOTCInwardList = 0 AND OT.IsFinal = 1) OR
            (@lIsShowOpenOTCInwardList IS NULL)
        )

    ORDER BY OT.row_id DESC;
END
GO
