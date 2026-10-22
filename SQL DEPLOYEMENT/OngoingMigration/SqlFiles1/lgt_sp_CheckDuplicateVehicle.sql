if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_CheckDuplicateVehicle') and type = 'P')
begin
   drop procedure lgt_sp_CheckDuplicateVehicle;
end

go 
--lgt_sp_CheckDuplicateVehicle 'mh14tyv4750',805308993
CREATE OR ALTER PROCEDURE lgt_sp_CheckDuplicateVehicle
(
    @rto_no NVARCHAR(100),
    @row_id BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Check if the same RTO No exists in another record
    IF EXISTS (
        SELECT 1
        FROM TBL_VEHICLE_MASTER WITH (NOLOCK)
        WHERE LTRIM(RTRIM(rto_no)) = LTRIM(RTRIM(@rto_no))
          AND row_id <> @row_id
    )
    BEGIN
        -- Return the duplicate RTO No
        SELECT rto_no AS DuplicateRtoNo
        FROM TBL_VEHICLE_MASTER WITH (NOLOCK)
        WHERE LTRIM(RTRIM(rto_no)) = LTRIM(RTRIM(@rto_no))
          AND row_id <> @row_id;
    END
    ELSE
    BEGIN
        -- No duplicate found
        SELECT NULL AS DuplicateRtoNo;
    END
END;
GO
--select * from TBL_VEHICLE_MASTER

--select * from TBL_APP_LIST_ELM where name like'%link to lhs%'

--update TBL_APP_LIST_ELM set active=null where row_id=268435489
