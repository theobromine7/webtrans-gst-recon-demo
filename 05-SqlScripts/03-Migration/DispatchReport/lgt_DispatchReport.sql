alter PROCEDURE [dbo].[lgt_DispatchReport] --lgt_DispatchReport '1879177193,1879177190,1879177184,1879177183,1879177182,1879177181,1879177180,1879177179,1879177178,1879177177,1879177172,1879177171,1879177170,1879177169,1879177168,1879177167,1879177166,1879177165,1879177161,1879177160,1879177159,1879177158,1879177157,1879177156,1879177155,1879177154,1879177153,1879177150,1879177149,1879177148,1879177146,1879177145,1879177144,1879177143,1879177142,1879177141,1879177140,1879177139,1879177138,1879177122,269150844,269150843,269150842,269150841,269150839','2026-03-03','2026-05-31';
    @CustomerIds  NVARCHAR(MAX)='1879177139',   
    @FromDate     DATE,
    @ToDate       DATE
AS
BEGIN
    SET NOCOUNT ON;
    CREATE TABLE #CustomerList (cust_id INT);

    INSERT INTO #CustomerList (cust_id)
    SELECT CAST(LTRIM(RTRIM(value)) AS INT)
    FROM   STRING_SPLIT(@CustomerIds, ',')
    WHERE  LTRIM(RTRIM(value)) <> '';

    DECLARE @CustomerCount INT = (SELECT COUNT(*) FROM #CustomerList);

    DECLARE @SingleCustName NVARCHAR(255) = NULL;

    IF @CustomerCount = 1
        SELECT @SingleCustName = UPPER(LTRIM(RTRIM(c.cust_name)))
        FROM   TBL_BUS_CUST c
        JOIN   #CustomerList cl ON cl.cust_id = c.row_id;

    IF @SingleCustName LIKE '%RELIANCE IND%'
    BEGIN
        SELECT
            LH.creation_dt                          AS [Date],
            isnull(vm.rto_no,'')                               AS [Vehicle No],
            isnull(LH.driver_mobile_no,'')                     AS [Driver No],
            isnull(Vt.type_id,'')                              AS [Type Vehicle],
            isnull(OriginArea.name,'')                         AS [From],
            isnull(DeliveryArea.name,'')                       AS [Destination],
            isnull(LH.lr_id,'')                                AS [LR No],
            isnull(LH.container_no,'')                         AS [Container No],
            isnull(LH.po_no,'')                                AS [P.O. No],
            isnull(LH.scn_no,'')                               AS [SCN No.],
            isnull(LH.job_no,'')                               AS [JOB NO.],
            LH.lr_total_qty                         AS [ITEM OTY],
            isnull(LH.boe_no,'')                               AS [BOE NO],
            CAST(NULL AS DATE)                      AS [BOE DATE],
            isnull(consr.cust_name,'')                         AS [CONSIGNOR],
            isnull(cons.cust_name,'')                          AS [CONSIGNEE]
        FROM TBL_LR_HEAD LH
        LEFT JOIN TBL_BUS_CUST      cons      WITH (NOLOCK) ON cons.row_id      = LH.lr_con2bc_cust
        LEFT JOIN TBL_BUS_CUST      consr     WITH (NOLOCK) ON consr.row_id     = LH.lr_cor2bc_cust
        LEFT JOIN tbl_vehicle_master vm        WITH (NOLOCK) ON vm.row_id        = LH.lr_vehicle2vehicle
        LEFT JOIN tbl_vehicle_type  Vt        WITH (NOLOCK) ON Vt.row_id        = vm.vehicle2vehicle_type
        LEFT JOIN dbo.TBL_AREA      DeliveryArea WITH (NOLOCK) ON LH.lr_del_area2area   = DeliveryArea.row_id
        LEFT JOIN dbo.TBL_AREA      OriginArea   WITH (NOLOCK) ON LH.lr_colled_at2area  = OriginArea.row_id
        WHERE LH.lr_billingparty2bc_cust IN (SELECT cust_id FROM #CustomerList)
          AND CAST(LH.creation_dt AS DATE) BETWEEN @FromDate AND @ToDate
        ORDER BY LH.creation_dt;
    END

    ELSE IF @SingleCustName LIKE '%RELIANCE RETAIL%'
    BEGIN
        SELECT
            LH.creation_dt                          AS [Date],
            isnull(vm.rto_no,'')                               AS [Vehicle No],
            isnull(LH.driver_mobile_no,'')                     AS [Driver No],
            isnull(Vt.type_id,'')                              AS [Type Vehicle],
            isnull(OriginArea.name,'')                         AS [From],
            isnull(DeliveryArea.name,'')                       AS [Destination],
            isnull(LH.lr_id,'')                                AS [LR No],
            isnull(LH.container_no,'')                         AS [Container No],
            isnull(LH.po_no,'')                                AS [P.O. No],
            isnull(LH.scn_no,'')                               AS [SCN No.],
            isnull(LH.tcn_no,'')                               AS [TCN No],
            isnull(LH.indent_no,'')                            AS [INDENT NO.],
            isnull(LH.job_no,'')                               AS [JOB NO.],
            ''                                      AS [RRL NO],
            LH.lr_total_qty                         AS [ITEM OTY],
            isnull(LH.boe_no,'')                               AS [BOE NO],
            CAST(NULL AS DATE)                      AS [BOE DATE],
            isnull(consr.cust_name,'')                         AS [CONSIGNOR],
            isnull(cons.cust_name,'')                          AS [CONSIGNEE]
        FROM TBL_LR_HEAD LH
        LEFT JOIN TBL_BUS_CUST      cons      WITH (NOLOCK) ON cons.row_id      = LH.lr_con2bc_cust
        LEFT JOIN TBL_BUS_CUST      consr     WITH (NOLOCK) ON consr.row_id     = LH.lr_cor2bc_cust
        LEFT JOIN tbl_vehicle_master vm        WITH (NOLOCK) ON vm.row_id        = LH.lr_vehicle2vehicle
        LEFT JOIN tbl_vehicle_type  Vt        WITH (NOLOCK) ON Vt.row_id        = vm.vehicle2vehicle_type
        LEFT JOIN dbo.TBL_AREA      DeliveryArea WITH (NOLOCK) ON LH.lr_del_area2area   = DeliveryArea.row_id
        LEFT JOIN dbo.TBL_AREA      OriginArea   WITH (NOLOCK) ON LH.lr_colled_at2area  = OriginArea.row_id
        WHERE LH.lr_billingparty2bc_cust IN (SELECT cust_id FROM #CustomerList)
          AND CAST(LH.creation_dt AS DATE) BETWEEN @FromDate AND @ToDate
        ORDER BY LH.creation_dt;
    END

    ELSE IF @SingleCustName LIKE '%AM/NS%'
          OR @SingleCustName LIKE '%AMNS%'
    BEGIN
        SELECT
            LH.creation_dt                          AS [Date],
            ''                                      AS [LOADING DT],
            isnull(LH.driver_mobile_no,'')                     AS [DRIVER NO.],
            isnull(vm.rto_no,'')                               AS [VEHICLE NO.],
            isnull(Vt.type_id,'')                              AS [Type Vehicle],
            isnull(OriginArea.name,'')                         AS [From],
            isnull(DeliveryArea.name,'')                      AS [Destination],
            isnull(LH.lr_id ,'')                               AS [LR NO.],
            isnull(LH.container_no,'')                         AS [Container No],
            isnull(LH.po_no,'')                                AS [PO NO],
            isnull(LH.job_no,'')                               AS [Job No.],
            LH.lr_total_qty                         AS [ITEM OTY],
            LH.lr_total_weight                      AS [Weight],
            isnull(LH.boe_no,'')                               AS [BOE NO],
            CAST(NULL AS DATE)                      AS [BOE DATE],
            ''                                      AS [Empty container return validity date],
            isnull(consr.cust_name,'')                         AS [CONSIGNOR],
            isnull(cons.cust_name,'')                          AS [CONSIGNEE]
        FROM TBL_LR_HEAD LH
        LEFT JOIN TBL_BUS_CUST      cons      WITH (NOLOCK) ON cons.row_id      = LH.lr_con2bc_cust
        LEFT JOIN TBL_BUS_CUST      consr     WITH (NOLOCK) ON consr.row_id     = LH.lr_cor2bc_cust
        LEFT JOIN tbl_vehicle_master vm        WITH (NOLOCK) ON vm.row_id        = LH.lr_vehicle2vehicle
        LEFT JOIN tbl_vehicle_type  Vt        WITH (NOLOCK) ON Vt.row_id        = vm.vehicle2vehicle_type
        LEFT JOIN dbo.TBL_AREA      DeliveryArea WITH (NOLOCK) ON LH.lr_del_area2area   = DeliveryArea.row_id
        LEFT JOIN dbo.TBL_AREA      OriginArea   WITH (NOLOCK) ON LH.lr_colled_at2area  = OriginArea.row_id
        WHERE LH.lr_billingparty2bc_cust IN (SELECT cust_id FROM #CustomerList)
          AND CAST(LH.creation_dt AS DATE) BETWEEN @FromDate AND @ToDate
        ORDER BY LH.creation_dt;
    END
    ELSE IF @SingleCustName LIKE '%L&T%'
          OR @SingleCustName LIKE '%L AND T%'
          OR @SingleCustName LIKE '%LARSEN%'
    BEGIN
        SELECT
            LH.creation_dt                          AS [Date],
            isnull(vm.rto_no,'')                                AS [Vehicle No],
            isnull(LH.driver_mobile_no,'')                      AS [Driver No.],
            isnull(Vt.type_id,'')                               AS [Type Vehicle],
            isnull(OriginArea.name,'')                          AS [From],
            isnull(DeliveryArea.name ,'')                       AS [Destination],
            isnull(LH.lr_id,'')                                 AS [LR NO],
            isnull(LH.container_no,'')                          AS [CONT. NO.],
            LH.lr_total_qty                        AS [ITEM OTY],
            isnull(LH.job_no ,'')                               AS [JOB NO /IC NO],
            isnull(LH.boe_no,'')                                AS [BOE NO],
            CAST(NULL AS DATE)                      AS [BOE DATE],
            isnull(consr.cust_name,'')                          AS [CONSIGNOR],
            isnull(cons.cust_name,'')                           AS [CONSIGNEE]
        FROM TBL_LR_HEAD LH
        LEFT JOIN TBL_BUS_CUST      cons      WITH (NOLOCK) ON cons.row_id      = LH.lr_con2bc_cust
        LEFT JOIN TBL_BUS_CUST      consr     WITH (NOLOCK) ON consr.row_id     = LH.lr_cor2bc_cust
        LEFT JOIN tbl_vehicle_master vm        WITH (NOLOCK) ON vm.row_id        = LH.lr_vehicle2vehicle
        LEFT JOIN tbl_vehicle_type  Vt        WITH (NOLOCK) ON Vt.row_id        = vm.vehicle2vehicle_type
        LEFT JOIN dbo.TBL_AREA      DeliveryArea WITH (NOLOCK) ON LH.lr_del_area2area   = DeliveryArea.row_id
        LEFT JOIN dbo.TBL_AREA      OriginArea   WITH (NOLOCK) ON LH.lr_colled_at2area  = OriginArea.row_id
        WHERE LH.lr_billingparty2bc_cust IN (SELECT cust_id FROM #CustomerList)
          AND CAST(LH.creation_dt AS DATE) BETWEEN @FromDate AND @ToDate
        ORDER BY LH.creation_dt;
    END
    ELSE
    BEGIN
        SELECT
            LH.creation_dt                          AS [Date],
            isnull(vm.rto_no,'')                               AS [Vehicle No],
            isnull(LH.driver_mobile_no,'')                      AS [DRIVER NO.],
            isnull(Vt.type_id,'')                               AS [Type Vehicle],
            isnull(OriginArea.name,'')                          AS [From],
            isnull(DeliveryArea.name,'')                        AS [Destination],
            isnull(LH.container_no,'')                          AS [CONTAINER NO],
            isnull(LH.lr_id,'')                                 AS [LR No],
            LH.lr_total_qty                         AS [ITEM OTY],
            isnull(LH.job_no,'')                                AS [JOB NO],
            isnull(LH.po_no,'')                                 AS [PO NO],
            isnull(LH.boe_no,'')                                AS [BOE NO],
            CAST(NULL AS DATE)                      AS [BOE DATE],
            isnull(consr.cust_name,'')                          AS [CONSIGNOR],
            isnull(cons.cust_name,'')                           AS [CONSIGNEE]
        FROM TBL_LR_HEAD LH
        LEFT JOIN TBL_BUS_CUST      cons      WITH (NOLOCK) ON cons.row_id      = LH.lr_con2bc_cust
        LEFT JOIN TBL_BUS_CUST      consr     WITH (NOLOCK) ON consr.row_id     = LH.lr_cor2bc_cust
        LEFT JOIN tbl_vehicle_master vm        WITH (NOLOCK) ON vm.row_id        = LH.lr_vehicle2vehicle
        LEFT JOIN tbl_vehicle_type  Vt        WITH (NOLOCK) ON Vt.row_id        = vm.vehicle2vehicle_type
        LEFT JOIN dbo.TBL_AREA      DeliveryArea WITH (NOLOCK) ON LH.lr_del_area2area   = DeliveryArea.row_id
        LEFT JOIN dbo.TBL_AREA      OriginArea   WITH (NOLOCK) ON LH.lr_colled_at2area  = OriginArea.row_id
        WHERE (
                @CustomerCount = 0  
                OR LH.lr_billingparty2bc_cust IN (SELECT cust_id FROM #CustomerList)
              )
          AND CAST(LH.creation_dt AS DATE) BETWEEN @FromDate AND @ToDate
        ORDER BY LH.creation_dt;
    END

    DROP TABLE #CustomerList;
END;
GO