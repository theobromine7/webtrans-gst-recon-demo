SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_getTripSettlementReportData
    @TripRowId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF ISNULL(@TripRowId, 0) <= 0
        THROW 50021, 'A saved Trip Closing row is required.', 1;

    DECLARE @VehicleId INT;
    DECLARE @VehicleCurrentTripId INT;
    DECLARE @TripCreateDate DATETIME;
    DECLARE @IsFinalClose BIT;
    DECLARE @ReportJson NVARCHAR(MAX);
    DECLARE @OwnedVehicleType INT;

    SET @OwnedVehicleType = dbo.rwf_fn_getAppListElmRowId('VEHICLE_OWNER_TYPE', 'OWNED');

    SELECT
        @VehicleId = TRY_CONVERT(INT, trip.vehicle_no),
        @TripCreateDate = trip.createDate,
        @IsFinalClose = trip.is_final_close
    FROM dbo.tbl_trip AS trip
    WHERE trip.row_id = @TripRowId;

    IF @@ROWCOUNT = 0
        THROW 50022, 'Trip Closing data was not found.', 1;

    SELECT @VehicleCurrentTripId = vehicle.row_id2trip
    FROM dbo.tbl_vehicle_master AS vehicle
    WHERE vehicle.row_id = @VehicleId;

    ;WITH MovementRows AS
    (
        SELECT
            CAST('LHS' AS VARCHAR(20)) AS DocumentType,
            lhs.row_id AS DocumentRowId,
            CAST(lhs.lhs_no AS NVARCHAR(100)) AS LoadingReport,
            COALESCE(lhs.entry_date, lhs.create_dt) AS LDate,
            COALESCE(vendor.cust_name, '') AS PartyName,
            COALESCE
            (
                NULLIF(LTRIM(RTRIM(lhs_route.route_name)), ''),
                CASE
                    WHEN NULLIF(LTRIM(RTRIM(from_area.name)), '') IS NULL
                     AND NULLIF(LTRIM(RTRIM(to_area.name)), '') IS NULL
                        THEN ''
                    ELSE CONCAT(
                        COALESCE(NULLIF(LTRIM(RTRIM(from_area.name)), ''), ''),
                        ' - ',
                        COALESCE(NULLIF(LTRIM(RTRIM(to_area.name)), ''), '')
                    )
                END
            ) AS Route,
            CAST(NULL AS DECIMAL(18, 2)) AS KM,
            CAST(NULL AS DATETIME) AS RptUDate,
            CAST(NULL AS DATETIME) AS UnloadDate,
            CASE
                WHEN @TripCreateDate IS NOT NULL AND trip.close_date IS NOT NULL
                    THEN DATEDIFF(DAY, @TripCreateDate, trip.close_date)
                ELSE NULL
            END AS TripDays,
            TRY_CONVERT(DECIMAL(18, 2), freight.Amount) AS BasicFreight,
            CAST(NULL AS DECIMAL(18, 2)) AS Loading,
            CAST(NULL AS DECIMAL(18, 2)) AS Unloading,
            CAST(NULL AS DECIMAL(18, 2)) AS Detention,
            CAST(NULL AS DECIMAL(18, 2)) AS Dala,
            TRY_CONVERT(DECIMAL(18, 2), lhs.lhs_weight) AS GoodsWt,
            CAST(lhs.lhs_no AS NVARCHAR(100)) AS ChallanNo,
            COALESCE(CONVERT(NVARCHAR(500), lhs.remarks), '') AS Remark
        FROM dbo.tbl_lhs_head AS lhs
        INNER JOIN dbo.tbl_trip AS trip
            ON trip.row_id = @TripRowId
        LEFT JOIN dbo.tbl_bus_cust AS vendor
            ON vendor.row_id = lhs.lhs_veh_vendor2bus_cust
        LEFT JOIN dbo.tbl_area AS from_area
            ON from_area.row_id = lhs.lhs_from_area2area
        LEFT JOIN dbo.tbl_area AS to_area
            ON to_area.row_id = lhs.lhs_to_area2area
        LEFT JOIN dbo.TBL_ROUTE_MASTER AS lhs_route
            ON lhs_route.row_id = lhs.route2routemaster
        OUTER APPLY
        (
            SELECT SUM(charge.amount) AS Amount
            FROM dbo.TBL_LHS_CHARGES AS charge
            INNER JOIN dbo.TBL_CHRG_HEAD AS charge_head
                ON charge_head.row_id = charge.lhs_chrg_hd2chrg_hd
            WHERE charge.lhs_chrg_det2lhs_head = lhs.row_id
              AND charge_head.chrg_code = '@FRT'
        ) AS freight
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

        UNION ALL

        SELECT
            CAST('DRS' AS VARCHAR(20)),
            drs.row_id,
            CAST(drs.temposheet_no AS NVARCHAR(100)),
            COALESCE(drs.tdate, drs.createdatetime),
            COALESCE(vendor.cust_name, ''),
            CASE
                WHEN NULLIF(LTRIM(RTRIM(from_area.name)), '') IS NULL
                 AND NULLIF(LTRIM(RTRIM(to_area.name)), '') IS NULL
                    THEN ''
                ELSE CONCAT(
                    COALESCE(NULLIF(LTRIM(RTRIM(from_area.name)), ''), ''),
                    ' - ',
                    COALESCE(NULLIF(LTRIM(RTRIM(to_area.name)), ''), '')
                )
            END,
            CAST(NULL AS DECIMAL(18, 2)),
            CAST(NULL AS DATETIME),
            CAST(NULL AS DATETIME),
            CASE
                WHEN @TripCreateDate IS NOT NULL AND trip.close_date IS NOT NULL
                    THEN DATEDIFF(DAY, @TripCreateDate, trip.close_date)
                ELSE NULL
            END,
            TRY_CONVERT(DECIMAL(18, 2), freight.amount),
            CAST(NULL AS DECIMAL(18, 2)),
            CAST(NULL AS DECIMAL(18, 2)),
            CAST(NULL AS DECIMAL(18, 2)),
            CAST(NULL AS DECIMAL(18, 2)),
            CAST(NULL AS DECIMAL(18, 2)),
            CAST(drs.temposheet_no AS NVARCHAR(100)),
            COALESCE(CONVERT(NVARCHAR(500), drs.remarks), '')
        FROM dbo.TBL_TEMPOSHEET_HEAD AS drs
        INNER JOIN dbo.tbl_trip AS trip
            ON trip.row_id = @TripRowId
        LEFT JOIN dbo.tbl_bus_cust AS vendor
            ON vendor.row_id = drs.vendor2bus_Cust
        LEFT JOIN dbo.tbl_area AS from_area
            ON from_area.row_id = drs.temofrom2area
        LEFT JOIN dbo.tbl_area AS to_area
            ON to_area.row_id = drs.tempoto2area
        OUTER APPLY
        (
            SELECT SUM(charge.amount) AS amount
            FROM dbo.TBL_TS_PURCHASE_CHARGES AS charge
            INNER JOIN dbo.TBL_CHRG_HEAD AS charge_head
                ON charge_head.row_id = charge.ts_purchase_chrg2chrg_head
            WHERE charge.ts_purchase_chrg2ts_head = drs.row_id
              AND charge_head.chrg_code = '@FRT'
              AND ISNULL(charge.IsExcluded, 0) = 0
        ) AS freight
        WHERE ISNULL(drs.IsExcluded, 0) = 0
          AND
          (
              drs.ts_head2trip = @TripRowId
              OR
              (
                  ISNULL(drs.ts_head2trip, -1) IN (-1, 0)
                  AND drs.ts_vehicle2vehicle = @VehicleId
                  AND
                  (
                      ISNULL(@IsFinalClose, 0) = 1
                      OR
                      (
                          @VehicleCurrentTripId = @TripRowId
                          AND COALESCE(drs.createdatetime, drs.tdate, @TripCreateDate)
                              >= ISNULL(@TripCreateDate, COALESCE(drs.createdatetime, drs.tdate, @TripCreateDate))
                      )
                  )
              )
          )
    ),
    AdvanceRows AS
    (
        SELECT
            advance.row_id AS RowId,
            advance.pay_date AS [Date],
            CAST(COALESCE(advance.cheque_or_trans_id, '') AS NVARCHAR(200)) AS RefNo,
            COALESCE(branch.branch_name, '') AS BranchPump,
            CAST(COALESCE(CONVERT(NVARCHAR(500), advance.remark), '') AS NVARCHAR(500)) AS Remark,
            CAST(0 AS DECIMAL(18, 2)) AS Qty,
            TRY_CONVERT(DECIMAL(18, 2), advance.amount) AS Cash,
            CAST(0 AS DECIMAL(18, 2)) AS DiscountRate,
            CAST(0 AS DECIMAL(18, 2)) AS Diesel,
            TRY_CONVERT(DECIMAL(18, 2), advance.amount) AS Amount
        FROM dbo.tbl_lhs_advance AS advance
        LEFT JOIN dbo.tbl_lhs_head AS advance_lhs
            ON advance_lhs.row_id = advance.lhs_advance2lhs_head
        LEFT JOIN dbo.tbl_branch AS branch
            ON branch.row_id = advance.payable_at2branch
        WHERE ISNULL(advance.IsExcluded, 0) = 0
          AND
          (
              (
                  ISNULL(advance.lhs_advance2lhs_head, 0) IN (0, -1)
                  AND advance.triprow_id = @TripRowId
              )
              OR
              (
                  ISNULL(advance_lhs.lhs_veh_owner_type2app_elm, 0) = @OwnedVehicleType
                  AND
                  (
                      advance.triprow_id = @TripRowId
                      OR
                      (
                          ISNULL(advance.lhs_advance2lhs_head, -1) <> -1
                          AND
                          (
                              advance_lhs.lhs_head2trip = @TripRowId
                              OR
                              (
                                  ISNULL(advance_lhs.lhs_head2trip, -1) IN (-1, 0)
                                  AND advance_lhs.veh_no2vehicle_master = @VehicleId
                              )
                          )
                      )
                  )
              )
          )

        UNION ALL

        SELECT
            charge.row_id,
            COALESCE(firstmile.fmdate, firstmile.tdate),
            CAST(COALESCE(firstmile.firstmile_no, '') AS NVARCHAR(200)),
            COALESCE(branch.branch_name, ''),
            CAST(COALESCE(CONVERT(NVARCHAR(500), charge.remark), '') AS NVARCHAR(500)),
            CAST(0 AS DECIMAL(18, 2)),
            TRY_CONVERT(DECIMAL(18, 2), charge.amount),
            CAST(0 AS DECIMAL(18, 2)),
            CAST(0 AS DECIMAL(18, 2)),
            TRY_CONVERT(DECIMAL(18, 2), charge.amount)
        FROM dbo.TBL_FIRSTMILE_CHARGES AS charge
        INNER JOIN dbo.TBL_FIRSTMILE_HEAD AS firstmile
            ON firstmile.row_id = charge.fm_purchase_chrg2fm_head
        LEFT JOIN dbo.tbl_branch AS branch
            ON branch.row_id = firstmile.fm_from2branch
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
            charge.row_id,
            drs.tdate,
            CAST(COALESCE(drs.temposheet_no, '') AS NVARCHAR(200)),
            COALESCE(branch.branch_name, ''),
            CAST(COALESCE(CONVERT(NVARCHAR(500), charge.remark), '') AS NVARCHAR(500)),
            CAST(0 AS DECIMAL(18, 2)),
            TRY_CONVERT(DECIMAL(18, 2), charge.amount),
            CAST(0 AS DECIMAL(18, 2)),
            CAST(0 AS DECIMAL(18, 2)),
            TRY_CONVERT(DECIMAL(18, 2), charge.amount)
        FROM dbo.TBL_TS_PURCHASE_CHARGES AS charge
        INNER JOIN dbo.TBL_TEMPOSHEET_HEAD AS drs
            ON drs.row_id = charge.ts_purchase_chrg2ts_head
        INNER JOIN dbo.TBL_CHRG_HEAD AS charge_head
            ON charge_head.row_id = charge.ts_purchase_chrg2chrg_head
        LEFT JOIN dbo.tbl_branch AS branch
            ON branch.row_id = drs.ts_from2branch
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
    ),
    FuelRows AS
    (
        SELECT
            fuel.row_id AS RowId,
            fuel.fuel_date AS [Date],
            CAST(COALESCE(NULLIF(fuel.ref_no, ''), fuel.fuel_id, '') AS NVARCHAR(200)) AS RefNo,
            COALESCE(vendor.cust_name, '') AS Vendor,
            TRY_CONVERT(DECIMAL(18, 2), fuel.liter) AS Qty,
            TRY_CONVERT(DECIMAL(18, 2), fuel.rate) AS Rate,
            TRY_CONVERT(DECIMAL(18, 2), fuel.total_amount) AS Amount,
            COALESCE(payment_mode.name, '') AS PaymentMode
        FROM dbo.tbl_fuel_details AS fuel
        LEFT JOIN dbo.tbl_bus_cust AS vendor
            ON vendor.row_id = fuel.vendor2bus_cust
        LEFT JOIN dbo.tbl_app_list_elm AS payment_mode
            ON payment_mode.row_id = fuel.payment_method2app_elm
        WHERE fuel.trip_id2trip_head = @TripRowId
          AND ISNULL(fuel.IsExcluded, 0) = 0
    ),
    ExpenseRows AS
    (
        SELECT
            expense.row_id AS RowId,
            COALESCE(charge_head.title, '') AS ChargeHead,
            COALESCE(NULLIF(expense.remark, ''), expense.description, '') AS Remark,
            TRY_CONVERT(DECIMAL(18, 2), expense.amount) AS Amount,
            COALESCE(payment_mode.name, '') AS PaymentMode
        FROM dbo.TBL_TRIP_EXPENSE_DETAILS AS expense
        LEFT JOIN dbo.TBL_CHRG_HEAD AS charge_head
            ON charge_head.row_id = expense.charge2charge_head
        LEFT JOIN dbo.tbl_app_list_elm AS payment_mode
            ON payment_mode.row_id = expense.payment_mode2app_elm
        WHERE expense.trip_id2trip_head = @TripRowId
          AND ISNULL(expense.IsExcluded, 0) = 0

        UNION ALL

        SELECT
            fuel.RowId,
            'Fuel / Diesel',
            CONCAT
            (
                NULLIF(fuel.Vendor, ''),
                CASE WHEN NULLIF(fuel.RefNo, '') IS NOT NULL THEN CONCAT(' · Ref ', fuel.RefNo) ELSE '' END,
                CASE WHEN fuel.Qty IS NOT NULL THEN CONCAT(' · ', FORMAT(fuel.Qty, '0.##'), ' L') ELSE '' END,
                CASE WHEN fuel.Rate IS NOT NULL THEN CONCAT(' @ ', FORMAT(fuel.Rate, '0.00')) ELSE '' END
            ),
            fuel.Amount,
            fuel.PaymentMode
        FROM FuelRows AS fuel
    ),
    TollRows AS
    (
        SELECT
            toll.row_id AS RowId,
            toll.fastag_date AS [Date],
            CAST(COALESCE(toll.reference_no, '') AS NVARCHAR(200)) AS RefNo,
            COALESCE(place.name, '') AS Place,
            COALESCE(toll.remark, '') AS Remark,
            TRY_CONVERT(DECIMAL(18, 2), toll.amount) AS Amount
        FROM dbo.tbl_toll_tax_detail AS toll
        LEFT JOIN dbo.tbl_area AS place
            ON place.row_id = toll.place
        WHERE toll.trip2trip = @TripRowId
          AND ISNULL(toll.IsExcluded, 0) = 0
    )
    SELECT @ReportJson =
    (
        SELECT
            JSON_QUERY
            (
                (
                    SELECT
                        COALESCE(closing.trip_closing_id, '') AS TripCloseId,
                        COALESCE(vehicle.rto_no, CONVERT(NVARCHAR(50), trip.vehicle_no), '') AS VehicleNo,
                        trip.createDate AS FromDate,
                        trip.close_date AS ToDate,
                        trip.close_date AS SettledDate,
                        COALESCE(NULLIF(trip.driver_name, ''), employee_driver.name, '') AS Driver1,
                        COALESCE(driver2.name, '') AS Driver2,
                        trip.start_km AS StartKm,
                        trip.close_km AS EndKm,
                        CASE WHEN trip.close_km >= trip.start_km THEN trip.close_km - trip.start_km ELSE 0 END AS KmRun,
                        CAST('' AS NVARCHAR(200)) AS Cleaner,
                        COALESCE
                        (
                            NULLIF
                            (
                                (
                                    SELECT TOP (1) movement.Route
                                    FROM MovementRows AS movement
                                    WHERE movement.DocumentType = 'LHS'
                                      AND NULLIF(LTRIM(RTRIM(movement.Route)), '') IS NOT NULL
                                    ORDER BY movement.LDate, movement.DocumentRowId
                                ),
                                ''
                            ),
                            route_master.RouteName,
                            ''
                        ) AS Route,
                        CAST('' AS NVARCHAR(500)) AS Description,
                        COALESCE(created_user.login_id, legacy_created_user.login_id, '') AS TripUser,
                        COALESCE(closing_branch.branch_name, '') AS ClosingBranch,
                        COALESCE(created_user.login_id, legacy_created_user.login_id, '') AS CreatedBy,
                        COALESCE(trip_branch.branch_name, '') AS CreatedBranch,
                        COALESCE(closed_user.login_id, updated_user.login_id, '') AS ClosedBy,
                        COALESCE(closing_branch.branch_name, updated_branch.branch_name, '') AS ClosedBranch
                    FROM dbo.tbl_trip AS trip
                    LEFT JOIN dbo.tbl_vehicle_master AS vehicle
                        ON vehicle.row_id = @VehicleId
                    LEFT JOIN dbo.tbl_employee_master AS employee_driver
                        ON employee_driver.row_id = trip.driver2employee
                    LEFT JOIN dbo.tbl_driver_master AS driver2
                        ON driver2.row_id = trip.driver2driver
                    LEFT JOIN dbo.tbl_user AS created_user
                        ON created_user.row_id = trip.trip_create2user
                    LEFT JOIN dbo.tbl_user AS legacy_created_user
                        ON legacy_created_user.row_id = trip.createdBy
                    LEFT JOIN dbo.tbl_user AS updated_user
                        ON updated_user.row_id = trip.updatedBy
                    LEFT JOIN dbo.tbl_branch AS trip_branch
                        ON trip_branch.row_id = trip.trip_create2branch
                    OUTER APPLY
                    (
                        SELECT TOP (1)
                            close_head.trip_closing_id,
                            close_head.trip_close2branch,
                            close_head.trip_close2user
                        FROM dbo.TBL_TRIP_CLOSING_DET AS close_detail
                        INNER JOIN dbo.TBL_TRIP_CLOSING AS close_head
                            ON close_head.row_id = close_detail.trip_closing_det2trip_close
                        WHERE close_detail.trip_closing_det2trip_head = trip.row_id
                        ORDER BY close_head.closing_dt DESC, close_head.row_id DESC
                    ) AS closing
                    LEFT JOIN dbo.tbl_branch AS closing_branch
                        ON closing_branch.row_id = closing.trip_close2branch
                    LEFT JOIN dbo.tbl_branch AS updated_branch
                        ON updated_branch.row_id = trip.trip_update2branch
                    LEFT JOIN dbo.tbl_user AS closed_user
                        ON closed_user.row_id = closing.trip_close2user
                    OUTER APPLY
                    (
                        SELECT TOP (1)
                            NULLIF(LTRIM(RTRIM(route.route_name)), '') AS RouteName
                        FROM dbo.TBL_ROUTE_MASTER AS route
                        WHERE route.frombr2site = trip.trip_create2branch
                          AND route.tobr2site = COALESCE(closing.trip_close2branch, trip.trip_update2branch)
                        ORDER BY route.row_id
                    ) AS route_master
                    WHERE trip.row_id = @TripRowId
                    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
                )
            ) AS Header,
            JSON_QUERY
            (
                COALESCE
                (
                    (
                    SELECT
                        movement.DocumentType,
                        movement.LoadingReport,
                        movement.LDate,
                        movement.PartyName,
                        movement.Route,
                        movement.KM,
                        movement.RptUDate,
                        movement.UnloadDate,
                        movement.TripDays,
                        movement.BasicFreight,
                        movement.Loading,
                        movement.Unloading,
                        movement.Detention,
                        movement.Dala,
                        movement.GoodsWt,
                        movement.ChallanNo,
                        movement.Remark
                    FROM MovementRows AS movement
                    ORDER BY movement.LDate, movement.DocumentRowId
                    FOR JSON PATH, INCLUDE_NULL_VALUES
                    ),
                    N'[]'
                )
            ) AS Movements,
            JSON_QUERY
            (
                COALESCE
                (
                    (
                    SELECT
                        advance.[Date],
                        advance.RefNo,
                        advance.BranchPump,
                        advance.Remark,
                        advance.Amount
                    FROM AdvanceRows AS advance
                    ORDER BY advance.[Date], advance.RowId
                    FOR JSON PATH, INCLUDE_NULL_VALUES
                    ),
                    N'[]'
                )
            ) AS Advances,
            JSON_QUERY
            (
                COALESCE
                (
                    (
                    SELECT expense.ChargeHead, expense.Remark, expense.Amount, expense.PaymentMode
                    FROM ExpenseRows AS expense
                    ORDER BY expense.RowId
                    FOR JSON PATH, INCLUDE_NULL_VALUES
                    ),
                    N'[]'
                )
            ) AS Expenses,
            JSON_QUERY
            (
                COALESCE
                (
                    (
                    SELECT toll.[Date], toll.RefNo, toll.Place, toll.Remark, toll.Amount
                    FROM TollRows AS toll
                    ORDER BY toll.[Date], toll.RowId
                    FOR JSON PATH, INCLUDE_NULL_VALUES
                    ),
                    N'[]'
                )
            ) AS Tolls,
            JSON_QUERY
            (
                (
                    SELECT
                        totals.BookingAmount,
                        totals.Advance,
                        totals.Expense,
                        totals.EToll,
                        totals.TotalExpenses,
                        totals.TripDifference,
                        CASE WHEN totals.TripDifference > 0 THEN totals.TripDifference ELSE 0 END AS DriverPayment,
                        totals.GrossProfit,
                        totals.ExpensePercent,
                        totals.KmRun,
                        totals.TripDays,
                        totals.KmPerDay,
                        totals.FreightPerKm,
                        totals.CostPerKm,
                        totals.IncomePerKm,
                        totals.KmPerLitre,
                        totals.ContributionPerDay
                    FROM
                    (
                        SELECT
                            COALESCE((SELECT SUM(movement.BasicFreight) FROM MovementRows AS movement), 0) AS BookingAmount,
                            COALESCE((SELECT SUM(advance.Amount) FROM AdvanceRows AS advance), 0) AS Advance,
                            COALESCE((SELECT SUM(expense.Amount) FROM ExpenseRows AS expense), 0) AS Expense,
                            COALESCE((SELECT SUM(toll.Amount) FROM TollRows AS toll), 0) AS EToll,
                            COALESCE((SELECT SUM(expense.Amount) FROM ExpenseRows AS expense), 0)
                                + COALESCE((SELECT SUM(toll.Amount) FROM TollRows AS toll), 0) AS TotalExpenses,
                            COALESCE((SELECT SUM(advance.Amount) FROM AdvanceRows AS advance), 0)
                                - COALESCE
                                (
                                    (
                                        SELECT SUM(expense.Amount)
                                        FROM ExpenseRows AS expense
                                        WHERE UPPER(LTRIM(RTRIM(expense.PaymentMode))) = 'CASH'
                                    ),
                                    0
                                ) AS TripDifference,
                            COALESCE((SELECT SUM(movement.BasicFreight) FROM MovementRows AS movement), 0)
                                - COALESCE((SELECT SUM(expense.Amount) FROM ExpenseRows AS expense), 0)
                                - COALESCE((SELECT SUM(toll.Amount) FROM TollRows AS toll), 0) AS GrossProfit,
                            CASE
                                WHEN COALESCE((SELECT SUM(movement.BasicFreight) FROM MovementRows AS movement), 0) = 0 THEN NULL
                                ELSE
                                    (
                                        COALESCE((SELECT SUM(expense.Amount) FROM ExpenseRows AS expense), 0)
                                        + COALESCE((SELECT SUM(toll.Amount) FROM TollRows AS toll), 0)
                                    ) * 100.0
                                    / (SELECT SUM(movement.BasicFreight) FROM MovementRows AS movement)
                            END AS ExpensePercent,
                            trip_distance.KmRun,
                            trip_days.TripDays,
                            CASE WHEN trip_days.TripDays > 0 THEN trip_distance.KmRun / trip_days.TripDays END AS KmPerDay,
                            CASE WHEN trip_distance.KmRun > 0
                                THEN COALESCE((SELECT SUM(movement.BasicFreight) FROM MovementRows AS movement), 0) / trip_distance.KmRun
                            END AS FreightPerKm,
                            CASE WHEN trip_distance.KmRun > 0
                                THEN
                                    (
                                        COALESCE((SELECT SUM(expense.Amount) FROM ExpenseRows AS expense), 0)
                                        + COALESCE((SELECT SUM(toll.Amount) FROM TollRows AS toll), 0)
                                    ) / trip_distance.KmRun
                            END AS CostPerKm,
                            CASE WHEN trip_distance.KmRun > 0
                                THEN
                                    (
                                        COALESCE((SELECT SUM(movement.BasicFreight) FROM MovementRows AS movement), 0)
                                        - COALESCE((SELECT SUM(expense.Amount) FROM ExpenseRows AS expense), 0)
                                        - COALESCE((SELECT SUM(toll.Amount) FROM TollRows AS toll), 0)
                                    ) / trip_distance.KmRun
                            END AS IncomePerKm,
                            CASE
                                WHEN COALESCE((SELECT SUM(fuel.Qty) FROM FuelRows AS fuel), 0) > 0
                                    THEN trip_distance.KmRun / (SELECT SUM(fuel.Qty) FROM FuelRows AS fuel)
                            END AS KmPerLitre,
                            CASE WHEN trip_days.TripDays > 0
                                THEN
                                    (
                                        COALESCE((SELECT SUM(movement.BasicFreight) FROM MovementRows AS movement), 0)
                                        - COALESCE((SELECT SUM(expense.Amount) FROM ExpenseRows AS expense), 0)
                                        - COALESCE((SELECT SUM(toll.Amount) FROM TollRows AS toll), 0)
                                    ) / trip_days.TripDays
                            END AS ContributionPerDay
                        FROM dbo.tbl_trip AS trip
                        CROSS APPLY
                        (
                            SELECT
                                CASE WHEN trip.close_km >= trip.start_km THEN trip.close_km - trip.start_km ELSE 0 END AS KmRun
                        ) AS trip_distance
                        CROSS APPLY
                        (
                            SELECT CASE
                                WHEN trip.createDate IS NOT NULL AND trip.close_date IS NOT NULL
                                    THEN CASE WHEN DATEDIFF(DAY, trip.createDate, trip.close_date) + 1 > 0
                                        THEN DATEDIFF(DAY, trip.createDate, trip.close_date) + 1 ELSE 1 END
                                ELSE NULL
                            END AS TripDays
                        ) AS trip_days
                        WHERE trip.row_id = @TripRowId
                    ) AS totals
                    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
                )
            ) AS Summary
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
    );

    SELECT @ReportJson AS ReportData;
END
GO
