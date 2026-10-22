
alter PROCEDURE [dbo].[lgt_gcpendingforpodReport] --[lgt_gcpendingforpodReport] '2026-03-03','2026-05-31';
    @FromDate DATE,
    @ToDate   DATE,
	@sFromBranches VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
	 DECLARE @Branch VARCHAR(MAX)                          
	SET @Branch= @sFromBranches  
    DECLARE @ToDateExclusive DATETIME2 = DATEADD(DAY, 1, @ToDate);
	 CREATE TABLE #branch (  branch_row_id INT PRIMARY KEY  );    
	INSERT INTO #branch SELECT CAST([val] AS INT) FROM dbo.fn_String_To_Table(@Branch, ',', 1);    
    -- Step 1: isolate PENDING LRs in the date range first.
    -- This is the selective filter, so do it before touching any lookup tables.
    IF OBJECT_ID('tempdb..#PendingLR') IS NOT NULL DROP TABLE #PendingLR;
	declare @opsstatus int;
	select @opsstatus=row_id from TBL_APP_LIST_ELM where elm_ref='BOOKING'
    SELECT
        LR.row_id,
        LR.lr_id,
        LR.creation_dt,
        LR.lr_cor2bc_cust,
        LR.lr_con2bc_cust,
        LR.lr_billingparty2bc_cust,
        LR.lr_frm2branch,
        LR.lr_to2branch,
        LR.billing_station2branch,
        LR.lr_vehicle2vehicle,
        LR.lr_vehicle_type2app_elm,
        LR.lr_payment_type2app_elm,
        LR.lr_type2app_elm,
        LR.lr_del_typ2app_elm,
        LR.lr_del_area2area,
        LR.lr_colled_at2area,
        LR.remarks
    INTO #PendingLR
    FROM dbo.TBL_LR_HEAD LR WITH (NOLOCK)
    WHERE LR.creation_dt >= @FromDate and isnull(LR.is_pod_created,0)=0
      AND LR.creation_dt <  @ToDateExclusive
      AND NOT EXISTS (
            SELECT 1
            FROM dbo.TBL_POD_DETAILS pod WITH (NOLOCK)
            WHERE pod.pod_lr2lr_head = LR.row_id
      )
	   and
    (
        ISNULL(@sFromBranches,'') = ''
		OR @sFromBranches = '-1'
        OR EXISTS
        (
            SELECT 1
            FROM #branch C
            WHERE C.branch_row_id = LR.lr_frm2branch
        )
    );

    -- index the temp table for the lookups that follow
    CREATE CLUSTERED INDEX IX_PendingLR_row_id ON #PendingLR (row_id);
    CREATE INDEX IX_PendingLR_con ON #PendingLR (lr_con2bc_cust);

    -- Step 2: dedupe consignee->city in its own step, instead of letting the join fan out
    IF OBJECT_ID('tempdb..#ConsigneeCity') IS NOT NULL DROP TABLE #ConsigneeCity;

    SELECT
        P.row_id,
        CA.city_name
    INTO #ConsigneeCity
    FROM #PendingLR P
    LEFT JOIN (
        SELECT
            a.address2bus_cust,
            ci.city_name,
            ROW_NUMBER() OVER (PARTITION BY a.address2bus_cust ORDER BY a.row_id) AS rn
        FROM dbo.TBL_ADDRESS a WITH (NOLOCK)
        LEFT JOIN dbo.TBL_AREA ar WITH (NOLOCK) ON ar.row_id = a.address2area
        LEFT JOIN dbo.TBL_CITY ci WITH (NOLOCK) ON ci.row_id = ar.area_belongs2city
    ) CA ON CA.address2bus_cust = P.lr_con2bc_cust AND CA.rn = 1;

    CREATE CLUSTERED INDEX IX_ConsigneeCity_row_id ON #ConsigneeCity (row_id);

    -- Step 3: join temp table to all lookups, only now resolving descriptive columns
    SELECT
        P.lr_id                                                     AS LRNO,
        P.creation_dt                                                AS LRDate,
        ISNULL(Consignor.cust_name, '')                              AS Consignor,
        ISNULL(Consignee.cust_name, '')                              AS Consignee,
        ISNULL(BillingParty.cust_name, '')                           AS BillingParty,
        ISNULL(FromBranch.branch_name, '')                           AS FromBranch,
        CASE WHEN DelType.name = 'GODOWN DELIVERY'
             THEN ISNULL(ToBranch.branch_name, '')
             ELSE ISNULL(CC.city_name, '') END                       AS ToBranch,
        ISNULL(vm.rto_no, '')                                        AS VehNo,
        CASE WHEN P.lr_type2app_elm = 268435540
             THEN '' ELSE ISNULL(vt.type_id, '') END                 AS VehicleType,
        ISNULL(DelType.name, '')                                     AS DelType,
        ISNULL(PayType.name, '')                                     AS PayType,
        ISNULL(DeliveryArea.name, '')                                AS DeliveryArea,
        ISNULL(LrType.name, '')                                      AS LoadType,
        ISNULL(BillBranch.branch_name, '')                           AS BillBranch,
        ISNULL(OriginArea.name, '')                                  AS OriginLoc,
        ISNULL(P.remarks, '')                                        AS Remark
    FROM #PendingLR P
    LEFT JOIN #ConsigneeCity CC               ON CC.row_id = P.row_id
    LEFT JOIN dbo.TBL_BUS_CUST Consignor    WITH (NOLOCK) ON P.lr_cor2bc_cust = Consignor.row_id
    LEFT JOIN dbo.TBL_BUS_CUST Consignee    WITH (NOLOCK) ON P.lr_con2bc_cust = Consignee.row_id
    LEFT JOIN dbo.TBL_BUS_CUST BillingParty WITH (NOLOCK) ON P.lr_billingparty2bc_cust = BillingParty.row_id
    LEFT JOIN dbo.TBL_BRANCH FromBranch      WITH (NOLOCK) ON P.lr_frm2branch = FromBranch.row_id
    LEFT JOIN dbo.TBL_BRANCH ToBranch        WITH (NOLOCK) ON P.lr_to2branch = ToBranch.row_id
    LEFT JOIN dbo.TBL_BRANCH BillBranch      WITH (NOLOCK) ON P.billing_station2branch = BillBranch.row_id
    LEFT JOIN dbo.TBL_VEHICLE_MASTER vm      WITH (NOLOCK) ON P.lr_vehicle2vehicle = vm.row_id
    LEFT JOIN dbo.TBL_VEHICLE_TYPE vt        WITH (NOLOCK) ON P.lr_vehicle_type2app_elm = vt.row_id
    LEFT JOIN dbo.TBL_APP_LIST_ELM PayType   WITH (NOLOCK) ON P.lr_payment_type2app_elm = PayType.row_id
    LEFT JOIN dbo.TBL_APP_LIST_ELM LrType    WITH (NOLOCK) ON P.lr_type2app_elm = LrType.row_id
    LEFT JOIN dbo.TBL_APP_LIST_ELM DelType   WITH (NOLOCK) ON P.lr_del_typ2app_elm = DelType.row_id
    LEFT JOIN dbo.TBL_AREA DeliveryArea      WITH (NOLOCK) ON P.lr_del_area2area = DeliveryArea.row_id
    LEFT JOIN dbo.TBL_AREA OriginArea        WITH (NOLOCK) ON P.lr_colled_at2area = OriginArea.row_id
    ORDER BY P.creation_dt;

    DROP TABLE #PendingLR;
    DROP TABLE #ConsigneeCity;
END;