IF EXISTS (
    SELECT 1 
    FROM TBL_STATE 
    WHERE STATE_ALFA_CODE IS NULL
)
BEGIN
    UPDATE TBL_STATE
    SET STATE_ALFA_CODE = CASE state_name
        WHEN 'MAHARASHTRA' THEN 'MH'
        WHEN 'GUJARAT' THEN 'GJ'
        WHEN 'KARNATAKA' THEN 'KA'
        WHEN 'GOA' THEN 'GA'
        WHEN 'DAMAN & DIU' THEN 'DD'
        WHEN 'Delhi' THEN 'DL'
        WHEN 'Madhya Pradesh' THEN 'MP'
        WHEN 'DADRA NAGAR HVELI' THEN 'DN'
        WHEN 'Haryana' THEN 'HR'
        WHEN 'RAJASTHAN' THEN 'RJ'
        WHEN 'Uttar Pradesh' THEN 'UP'
        WHEN 'Bahaduragh' THEN 'BH'
    END
    WHERE STATE_ALFA_CODE IS NULL;
END

