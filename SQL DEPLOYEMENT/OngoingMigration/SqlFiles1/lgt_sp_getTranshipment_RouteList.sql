IF EXISTS(SELECT 1 FROM sys.objects WHERE lower(name) = lower('lgt_sp_getTranshipment_RouteList') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getTranshipment_RouteList;
END
GO

  --   lgt_sp_getTranshipment_RouteList ''

CREATE PROCEDURE lgt_sp_getTranshipment_RouteList (

    @sUmbrellaSearchText VARCHAR(50)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1000 
        c.row_id,
        isnull(frmb.branch_name, '') as GdmFromBranch,
        isnull(tob.branch_name, '') as GdmToBranch


    FROM tbl_route_file_gdm_master c WITH (NOLOCK)
	left join TBL_BRANCH frmb on frmb.row_id = c.gdm_from_branch_id
	left join TBL_BRANCH tob on tob.row_id = c.gdm_to_branch_id
    WHERE 
        ISNULL(@sUmbrellaSearchText, '') = '' 
        OR frmb.branch_name LIKE '%' + @sUmbrellaSearchText + '%'
    ORDER BY c.row_id DESC;
END;
GO




