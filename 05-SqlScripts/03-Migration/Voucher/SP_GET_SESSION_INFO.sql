alter proc SP_GET_SESSION_INFO --'7AE6437F-1D21-4FC5-A093-9FF859A5696D'
@legacySessionId nvarchar(1000)
as
begin
SELECT
    JSON_VALUE(legacy_session_data, '$.LoginBranch.Code')            AS LoginBranchCode,
    JSON_VALUE(legacy_session_data, '$.LoginBranch.Text')            AS LoginBranchText,

    JSON_VALUE(legacy_session_data, '$.LoginAccount.Code')           AS LoginAccountCode,
    JSON_VALUE(legacy_session_data, '$.LoginAccount.Text')           AS LoginAccountText,

    JSON_VALUE(legacy_session_data, '$.LoginDept.Code')              AS LoginDeptCode,
    JSON_VALUE(legacy_session_data, '$.LoginDept.Text')              AS LoginDeptText,

    JSON_VALUE(legacy_session_data, '$.LoginUser.Code')              AS LoginUserCode,
    JSON_VALUE(legacy_session_data, '$.LoginUser.Text')              AS LoginUserText,

    isnull((select top 1 user2access_cls from tbl_user where row_id=JSON_VALUE(legacy_session_data, '$.LoginUser.Code') ),268435456)  AS LoginUserAccessClassCode,
    JSON_VALUE(legacy_session_data, '$.LoginUserAccessClass.Text')   AS LoginUserAccessClassText,

    JSON_VALUE(legacy_session_data, '$.LoginGodown.Code')            AS LoginGodownCode,
    JSON_VALUE(legacy_session_data, '$.LoginGodown.Text')            AS LoginGodownText,

    JSON_VALUE(legacy_session_data, '$.FinancialYear')               AS FinancialYear,

    JSON_VALUE(legacy_session_data, '$.FinancialYearObj.Code')       AS FinancialYearObjCode,
    JSON_VALUE(legacy_session_data, '$.FinancialYearObj.Text')       AS FinancialYearObjText,
	(select top 1 row_id from tbl_contact where contact_user2user=JSON_VALUE(legacy_session_data, '$.LoginUser.Code')) as LoginContactCode
from s_legacy_session_data  where legacy_session_id=@legacySessionId

end