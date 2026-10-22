

IF NOT EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'tbl_city'
      AND COLUMN_NAME = 'city2state'
)
BEGIN
    ALTER TABLE tbl_city
    ADD city2state int;
END
