SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE dbo.lgt_tsp_diesel_det
    @tripid VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    SET @tripid = NULLIF(LTRIM(RTRIM(@tripid)), '');

    IF @tripid IS NULL
        THROW 50011, 'Trip ID is required.', 1;

    IF (SELECT COUNT_BIG(1) FROM dbo.tbl_trip WHERE trip_id = @tripid) > 1
        THROW 50012, 'Trip ID is not unique in dbo.tbl_trip.', 1;

    DECLARE @TripRowId INT;
    DECLARE @VehicleId INT;
    DECLARE @VehicleCurrentTripId INT;
    DECLARE @TripCreateDate DATETIME;
    DECLARE @IsFinalClose BIT;
    DECLARE @OwnedVehicleType INT;

    SELECT
        @TripRowId = t.row_id,
        @VehicleId = TRY_CONVERT(INT, t.vehicle_no),
        @TripCreateDate = t.createDate,
        @IsFinalClose = t.is_final_close
    FROM dbo.tbl_trip AS t
    WHERE t.trip_id = @tripid;

    IF @TripRowId IS NULL
        THROW 50013, 'Trip ID was not found in dbo.tbl_trip.', 1;

    SELECT @VehicleCurrentTripId = vm.row_id2trip
    FROM dbo.tbl_vehicle_master AS vm
    WHERE vm.row_id = @VehicleId;

    SET @OwnedVehicleType = dbo.rwf_fn_getAppListElmRowId('VEHICLE_OWNER_TYPE', 'OWNED');

    ;WITH LhsScope AS
    (
        SELECT
            lhs.row_id,
            lhs.lhs_no,
            lhs.lhs_head2trip,
            lhs.veh_no2vehicle_master,
            lhs.lhs_veh_owner_type2app_elm
        FROM dbo.tbl_lhs_head AS lhs
        WHERE ISNULL(lhs.IsExcluded, 0) = 0
          AND
          (
              lhs.lhs_head2trip = @TripRowId
              OR
              (
                  ISNULL(lhs.lhs_head2trip, -1) IN (-1, 0)
                  AND lhs.veh_no2vehicle_master = @VehicleId
                  AND
                  (
                      ISNULL(@IsFinalClose, 0) = 1
                      OR
                      (
                          @VehicleCurrentTripId = @TripRowId
                          AND COALESCE(lhs.create_dt, lhs.entry_date, @TripCreateDate)
                              >= ISNULL(@TripCreateDate, COALESCE(lhs.create_dt, lhs.entry_date, @TripCreateDate))
                      )
                  )
              )
          )
    )
    SELECT
        fuel.row_id AS doc_row_id,
        CAST(COALESCE(NULLIF(fuel.ref_no, ''), fuel.fuel_id, '') AS VARCHAR(200)) AS ref_no,
        TRY_CONVERT(INT, COALESCE(NULLIF(fuel.Doc_Id, ''), NULLIF(fuel.doc_no, ''))) AS chllen,
        ISNULL(fuel.total_amount, 0) AS disel_amt,
        CAST(0 AS FLOAT) AS cash,
        fuel.vehicle2vehicle AS vehicle_row_id,
        fuel.fuel_date AS billdate,
        COALESCE(vendor.cust_name, '') AS Routename,
        vehicle.rto_no,
        ISNULL(fuel.liter, 0) AS qty,
        COALESCE(vendor.cust_name, '') AS branch_pump,
        CASE
            WHEN lhs_document.row_id IS NOT NULL THEN 'LHS'
            WHEN firstmile_document.row_id IS NOT NULL THEN 'FIRSTMILE'
            WHEN drs_document.row_id IS NOT NULL THEN 'TEMPHOSHEET'
            ELSE COALESCE(fuel_document_type.name, fuel_document_type_old.name, fuel_type.name, '')
        END AS Doc_type,
        CAST(COALESCE(fuel.ref_no, '') AS VARCHAR(500)) AS bill_remarks
    FROM dbo.tbl_fuel_details AS fuel
    LEFT JOIN dbo.tbl_vehicle_master AS vehicle
        ON vehicle.row_id = fuel.vehicle2vehicle
    LEFT JOIN dbo.tbl_bus_cust AS vendor
        ON vendor.row_id = fuel.vendor2bus_cust
    LEFT JOIN dbo.tbl_app_list_elm AS fuel_type
        ON fuel_type.row_id = fuel.fuel_type2app_elm
    LEFT JOIN dbo.tbl_app_list_elm AS fuel_document_type
        ON fuel_document_type.row_id = fuel.Doc_Type2app_list
    LEFT JOIN dbo.tbl_app_list_elm AS fuel_document_type_old
        ON fuel_document_type_old.row_id = fuel.doc_type2app_elm
    LEFT JOIN dbo.tbl_lhs_head AS lhs_document
        ON lhs_document.row_id = TRY_CONVERT(INT, COALESCE(NULLIF(fuel.Doc_Id, ''), NULLIF(fuel.doc_no, '')))
    LEFT JOIN dbo.TBL_FIRSTMILE_HEAD AS firstmile_document
        ON firstmile_document.row_id = TRY_CONVERT(INT, COALESCE(NULLIF(fuel.Doc_Id, ''), NULLIF(fuel.doc_no, '')))
    LEFT JOIN dbo.TBL_TEMPOSHEET_HEAD AS drs_document
        ON drs_document.row_id = TRY_CONVERT(INT, COALESCE(NULLIF(fuel.Doc_Id, ''), NULLIF(fuel.doc_no, '')))
    WHERE fuel.trip_id2trip_head = @TripRowId
      AND ISNULL(fuel.IsExcluded, 0) = 0

    UNION ALL

    SELECT
        advance.row_id AS doc_row_id,
        CAST(COALESCE(advance.cheque_or_trans_id, '') AS VARCHAR(200)) AS ref_no,
        advance.lhs_advance2lhs_head AS chllen,
        CAST(0 AS FLOAT) AS disel_amt,
        ISNULL(advance.amount, 0) AS cash,
        @VehicleId AS vehicle_row_id,
        advance.pay_date AS billdate,
        COALESCE(branch.branch_name, '') AS Routename,
        vehicle.rto_no,
        CAST(0 AS FLOAT) AS qty,
        COALESCE(branch.branch_name, '') AS branch_pump,
        CAST('LHS' AS VARCHAR(20)) AS Doc_type,
        CAST(COALESCE(CONVERT(VARCHAR(500), advance.remark), '') AS VARCHAR(500)) AS bill_remarks
    FROM dbo.tbl_lhs_advance AS advance
    LEFT JOIN LhsScope AS lhs
        ON lhs.row_id = advance.lhs_advance2lhs_head
    LEFT JOIN dbo.tbl_branch AS branch
        ON branch.row_id = advance.payable_at2branch
    LEFT JOIN dbo.tbl_vehicle_master AS vehicle
        ON vehicle.row_id = @VehicleId
    WHERE ISNULL(advance.IsExcluded, 0) = 0
      AND
      (
          (
              ISNULL(advance.lhs_advance2lhs_head, 0) IN (0, -1)
              AND advance.triprow_id = @TripRowId
          )
          OR
          (
              ISNULL(lhs.lhs_veh_owner_type2app_elm, 0) = @OwnedVehicleType
              AND
              (
                  advance.triprow_id = @TripRowId
                  OR
                  (
                      ISNULL(advance.lhs_advance2lhs_head, -1) <> -1
                      AND lhs.row_id IS NOT NULL
                  )
              )
          )
      )

    UNION ALL

    SELECT
        charge.row_id AS doc_row_id,
        CAST(COALESCE(firstmile.firstmile_no, '') AS VARCHAR(200)) AS ref_no,
        firstmile.row_id AS chllen,
        CAST(0 AS FLOAT) AS disel_amt,
        ISNULL(charge.amount, 0) AS cash,
        @VehicleId AS vehicle_row_id,
        COALESCE(firstmile.fmdate, firstmile.tdate) AS billdate,
        COALESCE(branch.branch_name, '') AS Routename,
        vehicle.rto_no,
        CAST(0 AS FLOAT) AS qty,
        COALESCE(branch.branch_name, '') AS branch_pump,
        CAST('FIRSTMILE' AS VARCHAR(20)) AS Doc_type,
        CAST(COALESCE(CONVERT(VARCHAR(500), charge.remark), '') AS VARCHAR(500)) AS bill_remarks
    FROM dbo.TBL_FIRSTMILE_CHARGES AS charge
    INNER JOIN dbo.TBL_FIRSTMILE_HEAD AS firstmile
        ON firstmile.row_id = charge.fm_purchase_chrg2fm_head
    LEFT JOIN dbo.tbl_branch AS branch
        ON branch.row_id = firstmile.fm_from2branch
    LEFT JOIN dbo.tbl_vehicle_master AS vehicle
        ON vehicle.row_id = @VehicleId
    WHERE charge.fm_purchase_chrg2chrg_head = 268435588
      AND ISNULL(charge.IsExcluded, 0) = 0
      AND
      (
          firstmile.fm_head2trip = @TripRowId
          OR
          (
              ISNULL(firstmile.fm_head2trip, -1) IN (-1, 0)
              AND firstmile.fm_vehicle2vehicle = @VehicleId
          )
      )

    UNION ALL

    SELECT
        charge.row_id AS doc_row_id,
        CAST(COALESCE(drs.temposheet_no, '') AS VARCHAR(200)) AS ref_no,
        drs.row_id AS chllen,
        CAST(0 AS FLOAT) AS disel_amt,
        ISNULL(charge.amount, 0) AS cash,
        @VehicleId AS vehicle_row_id,
        drs.tdate AS billdate,
        COALESCE(branch.branch_name, '') AS Routename,
        vehicle.rto_no,
        CAST(0 AS FLOAT) AS qty,
        COALESCE(branch.branch_name, '') AS branch_pump,
        CAST('TEMPHOSHEET' AS VARCHAR(20)) AS Doc_type,
        CAST(COALESCE(CONVERT(VARCHAR(500), charge.remark), '') AS VARCHAR(500)) AS bill_remarks
    FROM dbo.TBL_TS_PURCHASE_CHARGES AS charge
    INNER JOIN dbo.TBL_TEMPOSHEET_HEAD AS drs
        ON drs.row_id = charge.ts_purchase_chrg2ts_head
    INNER JOIN dbo.TBL_CHRG_HEAD AS charge_head
        ON charge_head.row_id = charge.ts_purchase_chrg2chrg_head
    LEFT JOIN dbo.tbl_branch AS branch
        ON branch.row_id = drs.ts_from2branch
    LEFT JOIN dbo.tbl_vehicle_master AS vehicle
        ON vehicle.row_id = @VehicleId
    WHERE charge_head.chrg_code = '@ADV'
      AND ISNULL(charge.IsExcluded, 0) = 0
      AND ISNULL(drs.IsExcluded, 0) = 0
      AND
      (
          drs.ts_head2trip = @TripRowId
          OR
          (
              ISNULL(drs.ts_head2trip, -1) IN (-1, 0)
              AND drs.ts_vehicle2vehicle = @VehicleId
          )
      )
    ORDER BY billdate, doc_row_id;
END
GO
