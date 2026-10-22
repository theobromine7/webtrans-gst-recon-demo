if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_CheckDuplicateEmployee') and type = 'P')
begin
   drop procedure lgt_sp_CheckDuplicateEmployee;
end

go 
--lgt_sp_CheckDuplicateEmployee 'EMP093',5
CREATE OR ALTER PROCEDURE lgt_sp_CheckDuplicateEmployee
(
    @emp_no NVARCHAR(100),
    @row_id BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Check if the same RTO No exists in another record
    IF EXISTS (
        SELECT 1
        FROM tbl_employee_master WITH (NOLOCK)
        WHERE LTRIM(RTRIM(empl_no)) = LTRIM(RTRIM(@emp_no))
          AND row_id <> @row_id
    )
    BEGIN
        -- Return the duplicate RTO No
        SELECT empl_no AS DuplicateEmpNo
        FROM tbl_employee_master WITH (NOLOCK)
        WHERE LTRIM(RTRIM(empl_no)) = LTRIM(RTRIM(@emp_no))
          AND row_id <> @row_id;
    END
    ELSE
    BEGIN
        -- No duplicate found
        SELECT NULL AS DuplicateEmpNo;
    END
END;
GO
--select * from TBL_VEHICLE_MASTER

--select * from TBL_APP_LIST_ELM where name like'%link to lhs%'

--update TBL_APP_LIST_ELM set active=null where row_id=268435489
