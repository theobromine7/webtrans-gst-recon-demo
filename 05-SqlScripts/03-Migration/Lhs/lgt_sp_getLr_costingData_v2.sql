USE [WEBTRANS_CAPER];
GO

ALTER PROCEDURE dbo.lgt_sp_getLr_costingData_v2

(

    @LoginBranch BIGINT,

    @sUmbrellaSearchText VARCHAR(MAX),

    @FromDate DATETIME = NULL,

    @ToDate DATETIME = NULL,

    @FromBranch INT = -1,

    @ToBranch INT = -1,

    @Vendor INT = -1,

    @Party INT = -1,

    @dept INT = -1,

    @CostingFilter VARCHAR(20) = 'All'

)

AS

BEGIN

    SET NOCOUNT ON;



    IF @FromDate < '2025-08-01'

        SET @FromDate = '2025-08-01';



    DECLARE @ClosedLhsStatus INT;

    DECLARE @SearchIsAll BIT = CASE

        WHEN @sUmbrellaSearchText IS NULL OR LTRIM(RTRIM(@sUmbrellaSearchText)) IN ('', '%', '%%') THEN 1

        ELSE 0

    END;

    DECLARE @CostingFilterValue VARCHAR(20) = ISNULL(NULLIF(LTRIM(RTRIM(@CostingFilter)), ''), 'All');



    DECLARE @SearchValues TABLE (SearchValue VARCHAR(100) NOT NULL PRIMARY KEY);

    DECLARE @CandidateLrs TABLE (LrRowId INT NOT NULL PRIMARY KEY);



    SELECT TOP 1 @ClosedLhsStatus = row_id

    FROM tbl_app_list_elm WITH (NOLOCK)

    WHERE elm_ref = 'LHS_STATUS_CLOSED';



    IF @SearchIsAll = 0

    BEGIN

        INSERT INTO @SearchValues (SearchValue)

        SELECT DISTINCT LTRIM(RTRIM(value))

        FROM STRING_SPLIT(@sUmbrellaSearchText, ',')

        WHERE LTRIM(RTRIM(value)) <> '';



        INSERT INTO @CandidateLrs (LrRowId)

        SELECT DISTINCT LR.row_id

        FROM tbl_lr_head LR WITH (NOLOCK)

        INNER JOIN @SearchValues SV

            ON SV.SearchValue = CAST(LR.lr_id AS VARCHAR(50));



        INSERT INTO @CandidateLrs (LrRowId)

        SELECT DISTINCT GD.lr_dispatched2lr_head

        FROM tbl_gdm_details GD WITH (NOLOCK)

        INNER JOIN tbl_lhs_det LD WITH (NOLOCK)

            ON LD.lhs_gdm2gdm_head = GD.gdm_det2gdm_head

        INNER JOIN tbl_lhs_head LH WITH (NOLOCK)

            ON LH.row_id = LD.lhs_det2lhs_head

        INNER JOIN @SearchValues SV

            ON SV.SearchValue = CAST(LH.lhs_no AS VARCHAR(50))

        WHERE GD.lr_dispatched2lr_head IS NOT NULL

          AND NOT EXISTS

          (

              SELECT 1

              FROM @CandidateLrs CL

              WHERE CL.LrRowId = GD.lr_dispatched2lr_head

          );

    END;



    CREATE TABLE #BaseLr

    (

        LrRowId INT NOT NULL PRIMARY KEY,

        DocketNo VARCHAR(100) NULL,

        ReferenceNo VARCHAR(100) NULL,

        DocketDate VARCHAR(30) NULL,

        manualDocketNo VARCHAR(100) NULL,

        LrFromCity VARCHAR(200) NULL,

        LrToCity VARCHAR(200) NULL,

        TotalAmount FLOAT NULL,

        TotalWeight FLOAT NULL,

        CurrentBranchRowId INT NULL,

        ToBranchRowId INT NULL,

        CurrentLocation VARCHAR(200) NULL,

        LrStatus VARCHAR(200) NULL,

        LrFromBranch VARCHAR(200) NULL,

        LrDepartment VARCHAR(200) NULL,

        LrCustomer VARCHAR(300) NULL

    );



    INSERT INTO #BaseLr

    (

        LrRowId, DocketNo, ReferenceNo, DocketDate, manualDocketNo, LrFromCity, LrToCity,

        TotalAmount, TotalWeight, CurrentBranchRowId, ToBranchRowId,

        CurrentLocation, LrStatus, LrFromBranch, LrDepartment, LrCustomer

    )

    SELECT

        LR.row_id AS LrRowId,

        CAST(LR.lr_id AS VARCHAR(100)) AS DocketNo,

        ISNULL(LR.reference_no, '') AS ReferenceNo,

        CONVERT(VARCHAR(10), LR.creation_dt, 110) AS DocketDate,

        ISNULL(LR.cust_lr_id, '') AS manualDocketNo,

        ISNULL(CT1.city_name, '') AS LrFromCity,

        ISNULL(CT2.city_name, '') AS LrToCity,

        ISNULL(REV.RevenueWithoutGst, 0) AS TotalAmount,

        LR.lr_total_weight AS TotalWeight,

        LR.lr_current_br2site AS CurrentBranchRowId,

        LR.lr_to2branch AS ToBranchRowId,

        ISNULL(CURRBR.branch_name, '') AS CurrentLocation,

        ISNULL(LRSTATUS.name, '') AS LrStatus,

        ISNULL(LrB1.branch_name, '') AS LrFromBranch,

        ISNULL(LrDt.name, '') AS LrDepartment,

        ISNULL(LrCust.cust_name, '') AS LrCustomer

    FROM tbl_lr_head LR WITH (NOLOCK)

    OUTER APPLY

    (

        SELECT

            ROUND

            (

                SUM

                (

                    CASE

                        WHEN UPPER(ISNULL(CH.title, '')) IN ('UGST', 'IGST', 'CGST', 'SGST')

                          OR UPPER(ISNULL(CH.chrg_code, '')) IN ('UGST', 'IGST', 'CGST', 'SGST', '@UGS', '@IGS', '@CGS', '@SGS')

                            THEN 0

                        ELSE ISNULL(LC.amount, 0)

                    END

                ),

                2

            ) AS RevenueWithoutGst

        FROM TBL_LR_CHARGES LC WITH (NOLOCK)

        LEFT JOIN TBL_CHRG_HEAD CH WITH (NOLOCK)

            ON CH.row_id = LC.lr_chrg_hd2chrg_hd

        WHERE LC.lr_chrg_item2lr_head = LR.row_id

    ) REV

    LEFT JOIN tbl_area A1 WITH (NOLOCK)

        ON LR.lr_colled_at2area = A1.row_id

    LEFT JOIN tbl_city CT1 WITH (NOLOCK)

        ON A1.area_belongs2city = CT1.row_id

    LEFT JOIN tbl_city CT2 WITH (NOLOCK)

        ON CT2.row_id = LR.lr_tocity

    LEFT JOIN tbl_branch LrB1 WITH (NOLOCK)

        ON LrB1.row_id = LR.lr_frm2branch

    LEFT JOIN tbl_branch CURRBR WITH (NOLOCK)

        ON CURRBR.row_id = LR.lr_current_br2site

    LEFT JOIN TBL_APP_LIST_ELM LRSTATUS WITH (NOLOCK)

        ON LRSTATUS.row_id = LR.lr_ops_status2app_elm

    LEFT JOIN TBL_BUS_DEPT LrDt WITH (NOLOCK)

        ON LrDt.row_id = LR.lr_created2bus_dept

    LEFT JOIN TBL_BUS_CUST LrCust WITH (NOLOCK)

        ON LrCust.row_id = LR.lr_billingparty2bc_cust

    WHERE

        (@FromDate IS NULL OR LR.creation_dt >= CAST(CAST(@FromDate AS DATE) AS DATETIME))

        AND (@ToDate IS NULL OR LR.creation_dt < DATEADD(DAY, 1, CAST(CAST(@ToDate AS DATE) AS DATETIME)))

        AND

        (

            @SearchIsAll = 1

            OR EXISTS

            (

                SELECT 1

                FROM @CandidateLrs CL

                WHERE CL.LrRowId = LR.row_id

            )

        )

        AND 1 = CASE

            WHEN @FromBranch = -1 THEN 1

            WHEN LR.lr_created_at2branch = @FromBranch THEN 1

            ELSE 0

        END

        AND 1 = CASE

            WHEN @ToBranch = -1 THEN 1

            WHEN LR.lr_to2branch = @ToBranch THEN 1

            ELSE 0

        END

        AND 1 = CASE

            WHEN @Party = -1 THEN 1

            WHEN LR.lr_billingparty2bc_cust = @Party THEN 1

            ELSE 0

        END

        AND 1 = CASE

            WHEN @dept = -1 THEN 1

            WHEN LR.lr_created2bus_dept = @dept THEN 1

            ELSE 0

        END;



    CREATE TABLE #AllRows

    (

        LrRowId INT NULL,

        DocketNo VARCHAR(100) NULL,

        ReferenceNo VARCHAR(100) NULL,

        DocketDate VARCHAR(30) NULL,

        manualDocketNo VARCHAR(100) NULL,

        LrFromCity VARCHAR(200) NULL,

        LrToCity VARCHAR(200) NULL,

        TotalAmount FLOAT NULL,

        TotalWeight FLOAT NULL,

        CurrentBranchRowId INT NULL,

        ToBranchRowId INT NULL,

        CurrentLocation VARCHAR(200) NULL,

        LrStatus VARCHAR(200) NULL,

        LrFromBranch VARCHAR(200) NULL,

        LrDepartment VARCHAR(200) NULL,

        LrCustomer VARCHAR(300) NULL,

        LHSNo VARCHAR(100) NULL,

        TripDate VARCHAR(30) NULL,

        VendorName VARCHAR(300) NULL,

        FromBranch VARCHAR(200) NULL,

        ToBranch VARCHAR(200) NULL,

        Costing FLOAT NULL,

        TripNo INT NULL,

        IsProvisional BIT NULL

    );




    CREATE TABLE #LhsAllocation
    (
        LhsRowId INT NOT NULL,
        LrRowId INT NOT NULL,
        Costing DECIMAL(18, 2) NOT NULL,
        PRIMARY KEY (LhsRowId, LrRowId)
    );

    ;WITH RelevantLhs AS
    (
        SELECT DISTINCT LH.row_id AS LhsRowId
        FROM #BaseLr BL
        INNER JOIN dbo.tbl_gdm_details GD WITH (NOLOCK)
            ON GD.lr_dispatched2lr_head = BL.LrRowId
        INNER JOIN dbo.tbl_lhs_det LD WITH (NOLOCK)
            ON LD.lhs_gdm2gdm_head = GD.gdm_det2gdm_head

      INNER JOIN dbo.tbl_lhs_head LH WITH (NOLOCK)
            ON LH.row_id = LD.lhs_det2lhs_head
    ),
    LinkedLr AS
    (
        SELECT DISTINCT
            RL.LhsRowId,
            LR.row_id AS LrRowId,
            CAST(ISNULL(LR.lr_total_weight, 0
) AS DECIMAL(18, 6)) AS LrWeight
        FROM RelevantLhs RL
        INNER JOIN dbo.tbl_lhs_det LD WITH (NOLOCK)
            ON LD.lhs_det2lhs_head = RL.LhsRowId
        INNER JOIN dbo.tbl_gdm_details GD WITH (NOLOCK)
            ON GD.gdm_det2gdm_head =
LD.lhs_gdm2gdm_head
        INNER JOIN dbo.tbl_lr_head LR WITH (NOLOCK)
            ON LR.row_id = GD.lr_dispatched2lr_head
    ),
    WeightTotals AS
    (
        SELECT
            LhsRowId,
            SUM(LrWeight) AS TotalLinkedWeight,
            MAX(LrRowId) AS ResidualLrRowId
        FROM LinkedLr
        GROUP BY LhsRowId
    ),
    ChargeTotals AS
    (
        SELECT
            RL.LhsRowId,
            CAST(ISNULL(SUM(ISNULL(LC.amount, 0)), 0) AS DECIMAL(18, 2)) AS TotalLhsCost
        FROM RelevantLhs RL
        LEFT JOIN dbo.tbl_lhs_charges LC WITH (NOLOCK)
            ON LC.lhs_chrg_det2lhs_head = RL.LhsRowId
           AND LC.lhs_chrg_hd2chrg_hd NOT IN (268435588, 268435597)
        GROUP BY RL.LhsRowId
    ),
    RoundedAllocation AS

 (
        SELECT
            LL.LhsRowId,
            LL.LrRowId,
            WT.ResidualLrRowId,
            CT.TotalLhsCost,
            CAST
            (
                CASE
                    WHEN ISNULL(WT.TotalLinkedWeight, 0) = 0 THEN 0

             ELSE ROUND(CT.TotalLhsCost * LL.LrWeight / WT.TotalLinkedWeight, 2)
                END
                AS DECIMAL(18, 2)
            ) AS RoundedCost
        FROM LinkedLr LL
        INNER JOIN WeightTotals WT
            ON WT.LhsRowId = LL
.LhsRowId
        INNER JOIN ChargeTotals CT
            ON CT.LhsRowId = LL.LhsRowId
    ),
    FinalAllocation AS
    (
        SELECT
            LhsRowId,
            LrRowId,
            CAST
            (
                CASE
                    WHEN LrRowId = ResidualLrRowId
                        THEN RoundedCost + TotalLhsCost
                             - SUM(RoundedCost) OVER (PARTITION BY LhsRowId)
                    ELSE RoundedCost
                END
                AS DECIMAL(18, 2)

         ) AS Costing
        FROM RoundedAllocation
    )
    INSERT INTO #LhsAllocation (LhsRowId, LrRowId, Costing)
    SELECT LhsRowId, LrRowId, Costing
    FROM FinalAllocation;

    ;WITH ActualSource AS

    (

        SELECT DISTINCT

            BL.LrRowId,

            BL.DocketNo,

            BL.ReferenceNo,

            BL.DocketDate,

            BL.manualDocketNo,

            BL.LrFromCity,

            BL.LrToCity,

            BL.TotalAmount,

            BL.TotalWeight,

            BL.CurrentBranchRowId,

            BL.ToBranchRowId,

            BL.CurrentLocation,

            BL.LrStatus,

            BL.LrFromBranch,

            BL.LrDepartment,

            BL.LrCustomer,

            LH.row_id AS LhsRowId,

            CAST(LH.lhs_no AS VARCHAR(100)) AS LHSNo,

            CONVERT(VARCHAR(10), LH.create_dt, 110) AS TripDate,

            ISNULL(VC.cust_name, '') AS VendorName,

            ISNULL(B1.branch_name, '') AS FromBranch,

            ISNULL(B2.branch_name, '') AS ToBranch,

            ISNULL(LA.Costing, 0) AS Costing

        FROM #BaseLr BL

        INNER JOIN tbl_gdm_details GD WITH (NOLOCK)

            ON GD.lr_dispatched2lr_head = BL.LrRowId

        INNER JOIN tbl_lhs_det LD WITH (NOLOCK)

            ON LD.lhs_gdm2gdm_head = GD.gdm_det2gdm_head

        INNER JOIN tbl_lhs_head LH WITH (NOLOCK)

            ON LH.row_id = LD.lhs_det2lhs_head

        LEFT JOIN tbl_bus_cust VC WITH (NOLOCK)

            ON VC.row_id = LH.lhs_veh_vendor2bus_cust

        INNER JOIN tbl_branch B1 WITH (NOLOCK)

            ON B1.row_id = LH.lhs_org_br2branch

        INNER JOIN tbl_branch B2 WITH (NOLOCK)

            ON B2.row_id = LH.lhs_final_br2branch

        INNER JOIN #LhsAllocation LA
            ON LA.LhsRowId = LH.row_id
           AND LA.LrRowId = BL.LrRowId
        WHERE 1 = CASE

            WHEN @Vendor = -1 THEN 1

            WHEN LH.lhs_veh_vendor2bus_cust = @Vendor THEN 1

            ELSE 0

        END

    )

    INSERT INTO #AllRows

    (

        LrRowId, DocketNo, ReferenceNo, DocketDate, manualDocketNo, LrFromCity, LrToCity,

        TotalAmount, TotalWeight, CurrentBranchRowId, ToBranchRowId,

        CurrentLocation, LrStatus, LrFromBranch, LrDepartment, LrCustomer,

        LHSNo, TripDate, VendorName, FromBranch, ToBranch, Costing, TripNo, IsProvisional

    )

    SELECT

        LrRowId, DocketNo, ReferenceNo, DocketDate, manualDocketNo, LrFromCity, LrToCity,

        TotalAmount, TotalWeight, CurrentBranchRowId, ToBranchRowId,

        CurrentLocation, LrStatus, LrFromBranch, LrDepartment, LrCustomer,

        LHSNo, TripDate, VendorName, FromBranch, ToBranch, Costing,

        ROW_NUMBER() OVER (PARTITION BY LrRowId ORDER BY LHSNo, LhsRowId) AS TripNo,

        CAST(0 AS BIT) AS IsProvisional

    FROM ActualSource;



    IF @Vendor = -1

    BEGIN

        CREATE TABLE #ProvRate

        (

            CurrentBranchRowId INT NOT NULL,

            ToBranchRowId INT NOT NULL,

            AvgRatePerKg DECIMAL(18, 6) NULL,

            PRIMARY KEY (CurrentBranchRowId, ToBranchRowId)

        );



        INSERT INTO #ProvRate (CurrentBranchRowId, ToBranchRowId, AvgRatePerKg)

        SELECT

            P.CurrentBranchRowId,

            P.ToBranchRowId,

            PROV.AvgRatePerKg

        FROM

        (

            SELECT DISTINCT CurrentBranchRowId, ToBranchRowId

            FROM #BaseLr

            WHERE ISNULL(CurrentBranchRowId, -1) <> ISNULL(ToBranchRowId, -1)

              AND ISNULL(CurrentBranchRowId, 0) <> 0

              AND ISNULL(ToBranchRowId, 0) <> 0

        ) P

        OUTER APPLY

        (

            SELECT AVG(CAST(Hist.rate_per_kg AS DECIMAL(18, 6))) AS AvgRatePerKg

            FROM

            (

                SELECT TOP 10 LH2.rate_per_kg

                FROM tbl_lhs_head LH2 WITH (NOLOCK)

                WHERE LH2.lhs_org_br2branch = P.CurrentBranchRowId

                  AND LH2.lhs_final_br2branch = P.ToBranchRowId

                  AND (@ClosedLhsStatus IS NULL OR LH2.lhs_status2app_elm = @ClosedLhsStatus)

                  AND ISNULL(LH2.rate_per_kg, 0) > 0

                ORDER BY ISNULL(LH2.entry_date, '1900-01-01') DESC, LH2.row_id DESC

            ) Hist

        ) PROV;



        INSERT INTO #AllRows

        (

            LrRowId, DocketNo, ReferenceNo, DocketDate, manualDocketNo, LrFromCity, LrToCity,

            TotalAmount, TotalWeight, CurrentBranchRowId, ToBranchRowId,

            CurrentLocation, LrStatus, LrFromBranch, LrDepartment, LrCustomer,

            LHSNo, TripDate, VendorName, FromBranch, ToBranch, Costing, TripNo, IsProvisional

        )

        SELECT

            BL.LrRowId,

            BL.DocketNo,

            BL.ReferenceNo,

            BL.DocketDate,

            BL.manualDocketNo,

            BL.LrFromCity,

            BL.LrToCity,

            BL.TotalAmount,

            BL.TotalWeight,

            BL.CurrentBranchRowId,

            BL.ToBranchRowId,

            BL.CurrentLocation,

            BL.LrStatus,

            BL.LrFromBranch,

            BL.LrDepartment,

            BL.LrCustomer,

            'Provisional' AS LHSNo,

            '' AS TripDate,

            '' AS VendorName,

            '' AS FromBranch,

            '' AS ToBranch,

            ROUND((ISNULL(PR.AvgRatePerKg, 0) * ISNULL(BL.TotalWeight, 0)), 2) AS Costing,

            ISNULL(ARC.ActualTripCount, 0) + 1 AS TripNo,

            CAST(1 AS BIT) AS IsProvisional

        FROM #BaseLr BL

        LEFT JOIN

        (

            SELECT LrRowId, COUNT(1) AS ActualTripCount

            FROM #AllRows

            WHERE IsProvisional = 0

            GROUP BY LrRowId

        ) ARC

            ON ARC.LrRowId = BL.LrRowId

        LEFT JOIN #ProvRate PR

            ON PR.CurrentBranchRowId = BL.CurrentBranchRowId

           AND PR.ToBranchRowId = BL.ToBranchRowId

        WHERE ISNULL(BL.CurrentBranchRowId, -1) <> ISNULL(BL.ToBranchRowId, -1)

          AND ISNULL(BL.CurrentBranchRowId, 0) <> 0

          AND ISNULL(BL.ToBranchRowId, 0) <> 0;

    END;



    ;WITH DocketTotals AS

    (

        SELECT

            DocketNo,

            MAX(TotalAmount) AS RevenueAmount,

            SUM(CASE WHEN IsProvisional = 0 THEN ISNULL(Costing, 0) ELSE 0 END) AS TotalCost

        FROM #AllRows

        GROUP BY DocketNo

    )

    SELECT

        R.DocketNo,

        R.ReferenceNo,

        R.DocketDate,

        R.manualDocketNo,

        R.TotalWeight,

        R.TripNo,

        R.LHSNo,

        R.TripDate,

        R.VendorName,

        R.FromBranch,

        R.ToBranch,

        R.Costing,

        R.TotalAmount,

        R.LrFromCity,

        R.LrToCity,

        R.LrFromBranch,

        R.LrDepartment,

        R.LrCustomer,

        R.LrStatus,

        R.CurrentLocation,

        R.IsProvisional

    FROM #AllRows R

    INNER JOIN DocketTotals DT

        ON DT.DocketNo = R.DocketNo

    WHERE

        @CostingFilterValue = 'All'

        OR (@CostingFilterValue = 'Positive' AND (DT.RevenueAmount - DT.TotalCost) >= 0)

        OR (@CostingFilterValue = 'Negative' AND (DT.RevenueAmount - DT.TotalCost) < 0)

    ORDER BY R.DocketNo, R.TripNo;

END
GO

