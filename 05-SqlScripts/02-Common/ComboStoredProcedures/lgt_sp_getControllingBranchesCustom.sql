if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getControllingBranchesCustom') and type = 'P')
begin
   drop procedure lgt_sp_getControllingBranchesCustom;
end
go
Create PROCEDURE lgt_sp_getControllingBranchesCustom
(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30),
    @sUmbrellaSearchText VARCHAR(30),
    @sExcludeRowIds VARCHAR(2000),
    @sDivision VARCHAR(2000) = '0',
    @sZone VARCHAR(2000) = '0'
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @nBranchActiveRowId INT =
        dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'),
        @nControllingBranchTypeRowId INT =
        dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','CONTROLLING_BRANCH');

     SELECT
	 distinct
        CAST(cb.row_id AS VARCHAR) AS Code,
        cb.branch_name AS Text,
        cb.branch_id AS BranchId,
		1 as ActiveStatus,
		
		dept.row_id as DivisionCode,
		dept.name as DivisionText,
		reg.row_id as ZoneCode,
		reg.regionname as ZoneText
   from TBL_BUS_DEPT  DEPT  INNER JOIN 
TBL_M2M_M2M_BRNCH2DEPT M2MD WITH (NOLOCK)  ON M2MD.row_id_102 = DEPT.row_id INNER JOIN 
tbl_branch  b  WITH (NOLOCK)  ON b.row_id = M2MD.row_id_12 inner join 
tbl_branch cb WITH (NOLOCK) ON  cb.row_id=b.rep_branch2branch  inner join 

TBL_REGION Reg with (nolock) on Reg.row_id = b.branch_region2region 

    WHERE  cb.branch_type2app_elm=268435519 and
	(@sZone='0' or
              EXISTS (
                    SELECT 1
                    FROM fn_String_To_Table(@sZone, ',', 1)
                    WHERE val = Reg.row_id
                )
            )

        -- Division Filter
        AND (@sDivision='0' or
                EXISTS (
                    SELECT 1
                    FROM fn_String_To_Table(@sDivision, ',', 1)
                    WHERE val = DEPT.row_id
                )
            )

   
END
