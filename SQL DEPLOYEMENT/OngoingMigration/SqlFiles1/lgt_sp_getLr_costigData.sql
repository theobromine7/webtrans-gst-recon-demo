
---- lgt_sp_getLr_costigData 1,'%%','2025-07-10','2025-10-10'   lhs_veh_vendor2bus_cust
IF EXISTS (SELECT 1 FROM sys.objects WHERE name = 'lgt_sp_getLr_costigData' AND type = 'P')
DROP PROCEDURE lgt_sp_getLr_costigData;
GO

--CREATE PROCEDURE lgt_sp_getLr_costigData
--(
-- @LoginBranch BIGINT,
-- @sUmbrellaSearchText VARCHAR(30),
-- @FromDate DATETIME = NULL,
-- @ToDate DATETIME = NULL
--)
--AS
--BEGIN
--    SET NOCOUNT ON;

--    ;WITH CTE AS
--    (
--        SELECT 
--            LR.lr_id AS [Docket No],
--            LR.lr_total_weight AS TotalWeight,
--            LH.lhs_no AS LHS_No,
--            VC.cust_name AS VendorName,
--            B1.branch_name AS FromLocation,
--            B2.branch_name AS ToLocation,
--            (ISNULL(LH.rate_per_kg,0) * ISNULL(LR.lr_total_weight,0)) AS Costing,
--            ROW_NUMBER() OVER (PARTITION BY LR.row_id ORDER BY LH.lhs_no) AS Rn
--        FROM tbl_lr_head LR
--        INNER JOIN TBL_GDM_DETAILS GD
--            ON GD.lr_dispatched2lr_head = LR.row_id
--        INNER JOIN tbl_lhs_det LD
--            ON LD.lhs_gdm2gdm_head = GD.gdm_det2gdm_head
--        INNER JOIN tbl_lhs_head LH
--            ON LH.row_id = LD.lhs_det2lhs_head
--        LEFT JOIN tbl_bus_cust VC
--            ON VC.row_id = LH.lhs_veh_vendor2bus_cust
--        INNER JOIN tbl_branch B1
--            ON B1.row_id = LH.lhs_org_br2branch      
--        INNER JOIN tbl_branch B2
--            ON B2.row_id = LH.lhs_final_br2branch    
--        WHERE 
--            (@FromDate IS NULL OR CAST(LR.creation_dt AS DATE) >= CAST(@FromDate AS DATE))
--        AND (@ToDate IS NULL OR CAST(LR.creation_dt AS DATE) <= CAST(@ToDate AS DATE))
--        AND 1 = CASE
--                WHEN @sUmbrellaSearchText = '%' THEN 1
--                WHEN LR.lr_id LIKE @sUmbrellaSearchText THEN 1
--                WHEN LH.lhs_no LIKE @sUmbrellaSearchText THEN 1
--                ELSE 0
--            END
--    )

--    SELECT 
--        [Docket No],
--        TotalWeight,

--        ISNULL(MAX(CASE WHEN Rn = 1 THEN LHS_No END), '') AS [First Trip No],
--        ISNULL(MAX(CASE WHEN Rn = 1 THEN VendorName END), '') AS [First Trip Vendor],
--        ISNULL(MAX(CASE WHEN Rn = 1 THEN FromLocation END), '') AS [First From Location],
--        ISNULL(MAX(CASE WHEN Rn = 1 THEN ToLocation END), '') AS [First To Location],
--        ISNULL(MAX(CASE WHEN Rn = 1 THEN Costing END), '') AS [First Trip Cost],

--        ISNULL(MAX(CASE WHEN Rn = 2 THEN LHS_No END), '') AS [Second Trip No],
--        ISNULL(MAX(CASE WHEN Rn = 2 THEN VendorName END), '') AS [Second Trip Vendor],
--        ISNULL(MAX(CASE WHEN Rn = 2 THEN FromLocation END), '') AS [Second From Location],
--        ISNULL(MAX(CASE WHEN Rn = 2 THEN ToLocation END), '') AS [Second To Location],
--        ISNULL(MAX(CASE WHEN Rn = 2 THEN Costing END), '') AS [Second Trip Cost],

--        ISNULL(MAX(CASE WHEN Rn = 3 THEN LHS_No END), '') AS [Third Trip No],
--        ISNULL(MAX(CASE WHEN Rn = 3 THEN VendorName END), '') AS [Third Trip Vendor],
--        ISNULL(MAX(CASE WHEN Rn = 3 THEN FromLocation END), '') AS [Third From Location],
--        ISNULL(MAX(CASE WHEN Rn = 3 THEN ToLocation END), '') AS [Third To Location],
--        ISNULL(MAX(CASE WHEN Rn = 3 THEN Costing END), '') AS [Third Trip Cost],

--        ISNULL(MAX(CASE WHEN Rn = 1 THEN Costing END),0)
--      + ISNULL(MAX(CASE WHEN Rn = 2 THEN Costing END),0)
--      + ISNULL(MAX(CASE WHEN Rn = 3 THEN Costing END),0) AS [Total Cost]

--    FROM CTE
--    GROUP BY [Docket No], TotalWeight
--    ORDER BY [Docket No];
--END
--GO
CREATE PROCEDURE lgt_sp_getLr_costigData    
(    
    @LoginBranch BIGINT,    
    @sUmbrellaSearchText VARCHAR(30),    
    @FromDate DATETIME = NULL,    
    @ToDate DATETIME = NULL    
)    
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    ;WITH CTE AS    
    (    
        SELECT     
    LR.lr_id AS [Docket No],    
    LR.lr_total_weight AS TotalWeight,    
    LH.lhs_no AS LHS_No,    
    VC.cust_name AS VendorName,    
    B1.branch_name AS FromLocation,    
    B2.branch_name AS ToLocation,    
    (ISNULL(LH.rate_per_kg,0) * ISNULL(LR.lr_total_weight,0)) AS Costing,    
    ROW_NUMBER() OVER (PARTITION BY LR.row_id ORDER BY LH.lhs_no) AS Rn    
FROM tbl_lr_head LR    

INNER JOIN (
    SELECT DISTINCT lr_dispatched2lr_head, gdm_det2gdm_head
    FROM TBL_GDM_DETAILS
) GD
    ON GD.lr_dispatched2lr_head = LR.row_id    

INNER JOIN (
    SELECT DISTINCT lhs_gdm2gdm_head, lhs_det2lhs_head
    FROM tbl_lhs_det
) LD
    ON LD.lhs_gdm2gdm_head = GD.gdm_det2gdm_head    

INNER JOIN tbl_lhs_head LH    
    ON LH.row_id = LD.lhs_det2lhs_head    
LEFT JOIN tbl_bus_cust VC    
    ON VC.row_id = LH.lhs_veh_vendor2bus_cust    
INNER JOIN tbl_branch B1    
    ON B1.row_id = LH.lhs_org_br2branch          
INNER JOIN tbl_branch B2    
    ON B2.row_id = LH.lhs_final_br2branch  
	where
            (@FromDate IS NULL OR CAST(LR.creation_dt AS DATE) >= CAST(@FromDate AS DATE))    
        AND (@ToDate IS NULL OR CAST(LR.creation_dt AS DATE) <= CAST(@ToDate AS DATE))    
        AND 1 = CASE    
                WHEN @sUmbrellaSearchText = '%' THEN 1    
                WHEN LR.lr_id LIKE @sUmbrellaSearchText THEN 1    
                WHEN LH.lhs_no LIKE @sUmbrellaSearchText THEN 1    
                ELSE 0    
            END    
    )    
    
    SELECT     
        [Docket No],    
        TotalWeight,    
    
        ISNULL(MAX(CASE WHEN Rn = 1 THEN LHS_No END), '') AS [First Trip No],    
        ISNULL(MAX(CASE WHEN Rn = 1 THEN VendorName END), '') AS [First Trip Vendor],    
        ISNULL(MAX(CASE WHEN Rn = 1 THEN FromLocation END), '') AS [First From Location],    
        ISNULL(MAX(CASE WHEN Rn = 1 THEN ToLocation END), '') AS [First To Location],    
        ISNULL(MAX(CASE WHEN Rn = 1 THEN Costing END), '') AS [First Trip Cost],    
    
        ISNULL(MAX(CASE WHEN Rn = 2 THEN LHS_No END), '') AS [Second Trip No],    
        ISNULL(MAX(CASE WHEN Rn = 2 THEN VendorName END), '') AS [Second Trip Vendor],    
        ISNULL(MAX(CASE WHEN Rn = 2 THEN FromLocation END), '') AS [Second From Location],    
        ISNULL(MAX(CASE WHEN Rn = 2 THEN ToLocation END), '') AS [Second To Location],    
        ISNULL(MAX(CASE WHEN Rn = 2 THEN Costing END), '') AS [Second Trip Cost],    
    
        ISNULL(MAX(CASE WHEN Rn = 3 THEN LHS_No END), '') AS [Third Trip No],    
        ISNULL(MAX(CASE WHEN Rn = 3 THEN VendorName END), '') AS [Third Trip Vendor],    
        ISNULL(MAX(CASE WHEN Rn = 3 THEN FromLocation END), '') AS [Third From Location],    
        ISNULL(MAX(CASE WHEN Rn = 3 THEN ToLocation END), '') AS [Third To Location],    
        ISNULL(MAX(CASE WHEN Rn = 3 THEN Costing END), '') AS [Third Trip Cost],    
    
        /* Total Cost = SUM of all individual trip wise costing */
        ISNULL(MAX(CASE WHEN Rn = 1 THEN Costing END),0)    
      + ISNULL(MAX(CASE WHEN Rn = 2 THEN Costing END),0)    
      + ISNULL(MAX(CASE WHEN Rn = 3 THEN Costing END),0) AS [Total Cost]    
    
    FROM CTE    
    GROUP BY [Docket No], TotalWeight    
    ORDER BY [Docket No];    
END
go
