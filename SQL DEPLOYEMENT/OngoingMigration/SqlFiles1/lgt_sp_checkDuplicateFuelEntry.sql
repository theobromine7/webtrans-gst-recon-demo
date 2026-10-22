

IF EXISTS ( SELECT 1  FROM sys.objects  WHERE name = 'lgt_sp_checkDuplicateFuelEntry' AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_checkDuplicateFuelEntry;
END
GO

CREATE PROCEDURE lgt_sp_checkDuplicateFuelEntry
(   
    @RowId   INT,
    @OdoMeterOpening    INT ,
    @OdoMeterClosing  INT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT COUNT(1)
    FROM tbl_fuel_details FD 

	WHERE
	  -- Duplicate validation
       FD.openodo_meter = @OdoMeterOpening
        AND FD.closedoldodo_meter = @OdoMeterClosing
		 AND  (@RowId = -1 OR FD.row_id <> @RowId);
END
GO


------------Opening Odo = Previous Closing Odo
--IF EXISTS ( SELECT 1  
--            FROM sys.objects  
--            WHERE name = 'lgt_sp_checkDuplicateFuelEntry' 
--              AND type = 'P')
--BEGIN
--    DROP PROCEDURE lgt_sp_checkDuplicateFuelEntry;
--END
--GO

--CREATE PROCEDURE lgt_sp_checkDuplicateFuelEntry
--(   
--    @RowId INT,
--    @VehicleId INT,
--    @OdoMeterOpening INT,
--    @OdoMeterClosing INT
--)
--AS
--BEGIN
--    SET NOCOUNT ON;

--    DECLARE @LastClosingOdo INT;

--    -- Get previous closing odo for same vehicle
--    SELECT TOP 1 
--        @LastClosingOdo = closedoldodo_meter
--    FROM tbl_fuel_details
--    WHERE vehicle_id = @VehicleId
--          AND (@RowId = -1 OR row_id <> @RowId)
--    ORDER BY row_id DESC;  -- or fuel_date DESC (better if available)

--    -- If no previous record exists (first entry)
--    IF @LastClosingOdo IS NULL
--    BEGIN
--        SELECT 0 AS Status;  -- Allow first entry
--        RETURN;
--    END

--    -- Validation: Opening must match previous closing
--    IF @OdoMeterOpening <> @LastClosingOdo
--    BEGIN
--        SELECT -1 AS Status; -- Opening mismatch
--        RETURN;
--    END

--    -- Validation: Closing must be greater than Opening
--    IF @OdoMeterClosing <= @OdoMeterOpening
--    BEGIN
--        SELECT -2 AS Status; -- Invalid range
--        RETURN;
--    END

--    SELECT 1 AS Status; -- Valid
--END
--GO
