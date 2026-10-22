IF EXISTS(SELECT 1 FROM sys.objects 
          WHERE lower(name) = 'lgt_sp_checkGdmExistsInLhsRouteForGdm' AND type='P')
BEGIN
    DROP PROCEDURE lgt_sp_checkGdmExistsInLhsRouteForGdm;
END
GO
--lgt_sp_checkGdmExistsInLhsRouteForGdm 268436378,500005347

CREATE PROCEDURE lgt_sp_checkGdmExistsInLhsRouteForGdm
(
    @GdmToBranchId INT,   -- Only the branch id you want to check
    @lhsRowId INT         -- Selected LHS route ID
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @IsCheckRouteSequence INT;  
    SELECT @IsCheckRouteSequence = ISNULL(def_value, 0) 
    FROM TBL_APP_CONFIG_VAR 
    WHERE var_name = 'LGT_IS_GDM_ROUTE_SEQ';

    --------------------------------------------------------
 
    --------------------------------------------------------
    IF @IsCheckRouteSequence = 0
    BEGIN
        SELECT NULL AS ToBranchId, NULL AS ErrorMessage;
        RETURN;
    END

    --------------------------------------------------------
    -- Check if GDM To Branch exists in LHS route sequence
    --------------------------------------------------------
    IF NOT EXISTS
    (
        SELECT 1
        FROM TBL_LHS_ROUTE_SEQ
        WHERE lhs_route2lhs_head = @lhsRowId
          AND lhs_via_br_2branches = @GdmToBranchId
    )
    BEGIN
        SELECT  
           --(select branch_name from tbl_branch where row_id= @GdmToBranchId) AS ToBranchId,
           -- 'GDM to branch is not present in LHS route sequence' AS ErrorMessage;
		   @GdmToBranchId AS ToBranchRowIdd,
            (SELECT branch_name FROM tbl_branch WHERE row_id = @GdmToBranchId) AS ToBranchId,
            'GDM to branch is not present in LHS route sequence' AS ErrorMessage;
        RETURN;
    END

    --------------------------------------------------------
    -- If present then simply return no error
    --------------------------------------------------------
    SELECT NULL AS ToBranchId, NULL AS ErrorMessage;
END
GO

 -- select * from tbl_lhs_head where row_id in ( select lhs_det2lhs_head from tbl_lhs_det where lhs_gdm2gdm_head=  (select row_id from tbl_gdm_head where gdm_id='2505500139'))