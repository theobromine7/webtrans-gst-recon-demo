exec sp_helptext lgt_sp_SelectDocumentType


--select * from tbl_temposheet_head
--select * from TBL_TRIP_EXPENSE_DETAILS

--select * from tbl_trip
--select * from tbl_trip

--alter table tbl
--drop column IsExcluded

update tbl_trip 
set trip_id=17713
where row_id=64183



select * from tbl_temposheet_head where temposheet_no='1658000229'

update tbl_temposheet_head 
set ts_head2trip=64183
where row_id=268498067
select * from tbl_lhs_head where lhs_no = '1569000245'

update tbl_lhs_head  
set isFinal=0,lhs_head2trip=64183
where row_id=268437505

update tbl_trip
set trip_id=17721
where row_id=64188
CREATE OR ALTER PROCEDURE lgt_sp_postSaveTripClosingEntity
(
    @TripId INT,

    @ExcLhsHead    NVARCHAR(MAX) = NULL,
    @ExcDrsHead    NVARCHAR(MAX) = NULL,
    @ExcToll       NVARCHAR(MAX) = NULL,
    @ExcFuel       NVARCHAR(MAX) = NULL,
    @ExcAdvance    NVARCHAR(MAX) = NULL,
    @ExcEmptyRun   NVARCHAR(MAX) = NULL,
	@ExcTripExpense NVARCHAR(MAX) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @VehicleId INT;
        DECLARE @NewTripId INT = NULL;

        /*============================================================
          0. BUILD TEMP TABLES
        ============================================================*/
        CREATE TABLE #ExcLhsHead  (RowId INT PRIMARY KEY);
        CREATE TABLE #ExcDrsHead  (RowId INT PRIMARY KEY);
        CREATE TABLE #ExcToll     (RowId INT PRIMARY KEY);
        CREATE TABLE #ExcFuel     (RowId INT PRIMARY KEY);
        CREATE TABLE #ExcAdvance  (RowId INT PRIMARY KEY);
        CREATE TABLE #ExcEmptyRun (RowId INT PRIMARY KEY);
		CREATE TABLE #ExcTripExpense (RowId INT PRIMARY KEY);


        INSERT INTO #ExcLhsHead
        SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@ExcLhsHead, ',') WHERE value <> '';

        INSERT INTO #ExcDrsHead
        SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@ExcDrsHead, ',') WHERE value <> '';

        INSERT INTO #ExcToll
        SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@ExcToll, ',') WHERE value <> '';

        INSERT INTO #ExcFuel
        SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@ExcFuel, ',') WHERE value <> '';

        INSERT INTO #ExcAdvance
        SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@ExcAdvance, ',') WHERE value <> '';

        INSERT INTO #ExcEmptyRun
        SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@ExcEmptyRun, ',') WHERE value <> '';

		

		INSERT INTO #ExcTripExpense
        SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@ExcTripExpense, ',') WHERE value <> '';


        /*============================================================
          1. GET VEHICLE
        ============================================================*/
        SELECT @VehicleId = vehicle_no
        FROM tbl_trip
        WHERE row_id = @TripId;

        /*============================================================
          2. CREATE NEW TRIP ONLY IF ANY EXCLUSION EXISTS
        ============================================================*/
        --IF EXISTS (
        --    SELECT 1 FROM #ExcLhsHead
        --    UNION ALL SELECT 1 FROM #ExcDrsHead
        --    UNION ALL SELECT 1 FROM #ExcToll
        --    UNION ALL SELECT 1 FROM #ExcFuel
        --    UNION ALL SELECT 1 FROM #ExcAdvance
        --    UNION ALL SELECT 1 FROM #ExcEmptyRun
        --)
        BEGIN
            SET @NewTripId = NEXT VALUE FOR seq_trip;

            INSERT INTO tbl_trip (row_id, vehicle_no, is_final_close)
            VALUES (@NewTripId, @VehicleId, 0);
        END

        /*============================================================
          3. MOVE EXCLUDED HEADS (RE-PARENT)
        ============================================================*/

        -- LHS
        UPDATE lh
        SET lhs_head2trip = @NewTripId
        FROM tbl_lhs_head lh
        JOIN #ExcLhsHead e ON e.RowId = lh.row_id;

        -- DRS-
        UPDATE dh
        SET ts_head2trip = @NewTripId
        FROM TBL_TEMPOSHEET_HEAD dh
        JOIN #ExcDrsHead e ON e.RowId = dh.row_id;

        /*============================================================
          4. NORMALIZE CHILD ENTITIES OF MOVED LHS
        ============================================================*/

       --  Fuel under moved LHS
       --Fuel under moved LHS (FK OR DocType)
UPDATE fd
SET fd.trip_id2trip_head = @NewTripId,
    fd.vehicle2vehicle   = @VehicleId
FROM tbl_fuel_details fd
JOIN tbl_lhs_head lh
  ON (
        fd.lhs_id2lhs_head = lh.row_id
     OR (fd.Doc_Type2app_list = 999539052 AND fd.Doc_Id = lh.row_id)
     )
WHERE lh.lhs_head2trip = @NewTripId;
UPDATE fd
SET fd.trip_id2trip_head = @NewTripId,
    fd.vehicle2vehicle   = @VehicleId
FROM tbl_fuel_details fd
JOIN tbl_temposheet_head ts
  ON 
        
     fd.Doc_Type2app_list = 999539092 AND fd.Doc_Id = ts.row_id
     
WHERE ts.ts_head2trip = @NewTripId;


--        -- Toll under moved LHS
--      -- Toll under moved LHS (FK OR DocType)
UPDATE tt
SET tt.trip_id2trip_head      = @NewTripId,
    tt.trip2trip              = @NewTripId,
    tt.vehicle2vehicle_master = @VehicleId
FROM tbl_toll_tax_detail tt
JOIN tbl_lhs_head lh
  ON (
        tt.lhs_id2lhs_head = lh.row_id
     OR (tt.Doc_Type2app_list = 999539052 AND tt.Doc_Id = lh.row_id)
     )
WHERE lh.lhs_head2trip = @NewTripId;


UPDATE tt
SET tt.trip_id2trip_head = @NewTripId,
tt.trip2trip = @NewTripId,
    tt.vehicle2vehicle_master   = @VehicleId
FROM tbl_toll_tax_detail tt
JOIN tbl_temposheet_head ts
  ON (
        
     tt.Doc_Type2app_list = 999539092 AND tt.Doc_Id = ts.row_id)
     
WHERE ts.ts_head2trip = @NewTripId;


UPDATE te
SET te.trip_id2trip_head      = @NewTripId,
              
    te.vehicle2vehicle_master = @VehicleId
FROM TBL_TRIP_EXPENSE_DETAILS te
JOIN tbl_lhs_head lh
  ON (
        te.lhs_id2lhs_head = lh.row_id
    
     )
WHERE lh.lhs_head2trip = @NewTripId;


--select * from tbl_toll_tax_detail

--        -- LHS Advance under moved LHS
        UPDATE la
        SET la.triprow_id = @NewTripId
        FROM tbl_lhs_advance la
		join tbl_lhs_head lhs on lhs.row_id=la.lhs_advance2lhs_head
      where lhs.lhs_head2trip=@NewTripId

        /*============================================================
          5. MOVE INDEPENDENT EXCLUSIONS
        ============================================================*/

        -- Toll
        UPDATE tt
        SET tt.trip_id2trip_head      = @NewTripId,
            tt.trip2trip              = @NewTripId,
            tt.vehicle2vehicle_master = @VehicleId
        FROM tbl_toll_tax_detail tt
        JOIN #ExcToll e ON e.RowId = tt.row_id;

        -- Fuel
        UPDATE fd
        SET fd.trip_id2trip_head = @NewTripId,
            fd.vehicle2vehicle   = @VehicleId
        FROM tbl_fuel_details fd
        JOIN #ExcFuel e ON e.RowId = fd.row_id;

        -- Trip Advance
        UPDATE ta
        SET ta.trip2trip = @NewTripId
        FROM tbl_trip_advance ta
        JOIN #ExcAdvance e ON e.RowId = ta.row_id;

		UPDATE la
		set la.triprow_id=@NewTripId
		FROM tbl_lhs_advance la
		JOIN #ExcAdvance e ON e.RowId= la.row_id;

        -- Empty Run
        UPDATE er
        SET er.trip2trip = @NewTripId
        FROM tbl_trip_empty_run er
        JOIN #ExcEmptyRun e ON e.RowId = er.row_id;

		UPDATE te
		set te.trip_id2trip_head =@NewTripId
		from TBL_TRIP_EXPENSE_DETAILS te
		join #ExcTripExpense e ON e.RowId=te.row_id;

        /*============================================================
          6. FINALIZE REMAINING DATA (OLD TRIP ONLY)
        ============================================================*/

        UPDATE tbl_lhs_head
        SET isFinal = 1
        WHERE lhs_head2trip = @TripId;

        --UPDATE tbl_tempo_head
        --SET isFinal = 1
        --WHERE drs_head2trip = @TripId;

        UPDATE tbl_fuel_details
        SET isFinal = 1
        WHERE trip_id2trip_head = @TripId;

        UPDATE tbl_toll_tax_detail
        SET isFinal = 1,
            status2app_elm = 1
        WHERE trip_id2trip_head = @TripId;

        UPDATE tbl_lhs_advance
        SET isFinal = 1
        WHERE triprow_id = @TripId;

        UPDATE tbl_trip_empty_run
        SET isFinal = 1
        WHERE trip2trip = @TripId;

		--UPDATE TBL_TRIP_EXPENSE_DETAILS
		--SET isFinal = 1
		--WHERE trip_id2trip_head = @TripId;

        /*============================================================
          7. CLOSE OLD TRIP
        ============================================================*/
        UPDATE tbl_trip
        SET is_final_close = 1
        WHERE row_id = @TripId;

        COMMIT;
    END TRY
    BEGIN CATCH
        ROLLBACK;
        THROW;
    END CATCH
END;
GO
