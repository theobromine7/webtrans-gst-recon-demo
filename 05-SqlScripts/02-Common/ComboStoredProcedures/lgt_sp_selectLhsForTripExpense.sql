/* Trip Expense LHS picker: return only LHS documents visible in the current trip DOC tab. */
CREATE OR ALTER PROCEDURE dbo.lgt_sp_selectLhsForTripExpense
    @nTopRows INT = 10,
    @sUserSearchText VARCHAR(30) = '',
    @sUmbrellaSearchText VARCHAR(30) = '',
    @sExcludeRowIds VARCHAR(2000) = NULL,
    @sLoginBranchRowId INT = 0,
    @rtoNo VARCHAR(2000) = '',
    @TripId VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @VehicleIdInt INT = NULL;
    DECLARE @TripIdInt INT = TRY_CAST(NULLIF(@TripId, '') AS INT);
    DECLARE @TripCreateDate DATETIME = NULL;
    DECLARE @IsCurrentOpenTrip BIT = 0;

    SELECT @VehicleIdInt = vm.row_id
    FROM dbo.TBL_VEHICLE_MASTER vm WITH (NOLOCK)
    WHERE vm.rto_no = NULLIF(@rtoNo, '');

    IF @TripIdInt IS NOT NULL
    BEGIN
        SELECT @VehicleIdInt = ISNULL(@VehicleIdInt, t.vehicle_no), @TripCreateDate = t.createDate
        FROM dbo.tbl_trip t WITH (NOLOCK)
        WHERE t.row_id = @TripIdInt;

        IF EXISTS
        (
            SELECT 1 FROM dbo.tbl_vehicle_master v WITH (NOLOCK)
            WHERE v.row_id = @VehicleIdInt AND v.row_id2trip = @TripIdInt
        ) SET @IsCurrentOpenTrip = 1;
    END;

    SELECT TOP (@nTopRows)
        CAST(lhs.row_id AS VARCHAR(50)) AS Code,
        lhs.lhs_no AS Text
    FROM dbo.TBL_LHS_HEAD lhs WITH (NOLOCK)
    WHERE lhs.lhs_no LIKE ISNULL(NULLIF(@sUserSearchText, ''), '%')
      AND ISNULL(lhs.IsExcluded, 0) = 0
      AND (@VehicleIdInt IS NULL OR lhs.veh_no2vehicle_master = @VehicleIdInt)
      AND (@TripIdInt IS NULL OR lhs.lhs_head2trip = @TripIdInt OR
          (@IsCurrentOpenTrip = 1 AND ISNULL(lhs.lhs_head2trip, -1) IN (-1, 0)
           AND COALESCE(lhs.create_dt, lhs.entry_date, @TripCreateDate) >= ISNULL(@TripCreateDate, COALESCE(lhs.create_dt, lhs.entry_date, @TripCreateDate))))
    ORDER BY lhs.row_id;
END;
GO
