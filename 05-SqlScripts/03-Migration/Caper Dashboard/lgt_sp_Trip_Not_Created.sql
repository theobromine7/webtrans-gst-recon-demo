--EXEC lgt_sp_Trip_Not_Created 268435584,268436345,'','-1';  
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_Trip_Not_Created') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_Trip_Not_Created;
END;
GO


create PROCEDURE [dbo].[lgt_sp_Trip_Not_Created]
    @iLoginUserRowId int,
    @iLoginBranchRowId int,
    @sUmbrellaSearchText varchar(max) = '',
    @BranchId varchar(max)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @AdminRowId int;
    SELECT @AdminRowId = row_id
    FROM dbo.tbl_access_class
    WHERE title LIKE '%Admin%';

    SELECT
        ISNULL(l.lr_id, '') AS [Docket No],
        ISNULL(l.creation_dt, '') AS [Date],
        CASE
            WHEN UPPER(LTRIM(RTRIM(ISNULL(fbr.branch_name, '')))) = 'DEFAULT'
             AND UPPER(LTRIM(RTRIM(ISNULL(tobr.branch_name, '')))) = 'DEFAULT'
            THEN ISNULL(fromCity.city_name, ISNULL(fbr.branch_name, ''))
            ELSE ISNULL(fbr.branch_name, '')
        END AS FromBranch,
        CASE
            WHEN UPPER(LTRIM(RTRIM(ISNULL(fbr.branch_name, '')))) = 'DEFAULT'
             AND UPPER(LTRIM(RTRIM(ISNULL(tobr.branch_name, '')))) = 'DEFAULT'
            THEN ISNULL(toCity.city_name, ISNULL(tobr.branch_name, ''))
            ELSE ISNULL(tobr.branch_name, '')
        END AS ToBranch,
        ISNULL(bc.cust_name, '') AS BillingParty,
        ISNULL(bd.name, '') AS Segment,
        ISNULL(l.reference_no, '') AS ManualDockNo,
        ISNULL(l.user_id, '') AS CreatedByUser,
        ISNULL(l.mode, '') AS mode
    FROM dbo.tbl_lr_head l
    INNER JOIN dbo.tbl_branch fbr
        ON l.lr_frm2branch = fbr.row_id
    LEFT JOIN dbo.tbl_branch tobr
        ON l.lr_to2branch = tobr.row_id
    LEFT JOIN dbo.TBL_AREA fromArea
        ON fromArea.row_id = l.lr_del_area2area
    LEFT JOIN dbo.TBL_CITY fromCity
        ON fromCity.row_id = fromArea.area_belongs2city
    LEFT JOIN dbo.TBL_AREA toArea
        ON toArea.row_id = l.lr_colled_at2area
    LEFT JOIN dbo.TBL_CITY toCity
        ON toCity.row_id = toArea.area_belongs2city
    LEFT JOIN dbo.tbl_bus_cust bc
        ON l.lr_billingparty2bc_cust = bc.row_id
    LEFT JOIN dbo.tbl_bus_dept bd
        ON l.lr_created2bus_dept = bd.row_id
    WHERE
        (
            (SELECT user2access_cls FROM dbo.tbl_user WHERE row_id = @iLoginUserRowId) = @AdminRowId
            OR l.lr_created_at2branch IN
            (
                SELECT wrk_branch2branch
                FROM dbo.TBL_CNTCT_WRKNG_BRNCH
                WHERE wrkng_cntact2contact IN
                (
                    SELECT row_id
                    FROM dbo.tbl_contact
                    WHERE contact_user2user = @iLoginUserRowId
                )
            )
        )
        AND CAST(l.creation_dt AS date) >= '2026-04-01'
        AND 1 =
        (
            CASE
                WHEN @sUmbrellaSearchText = '' THEN 1
                WHEN @sUmbrellaSearchText = '0' THEN 1
                WHEN EXISTS
                (
                    SELECT 1
                    FROM dbo.Split(@sUmbrellaSearchText, ',') t
                    WHERE RTRIM(LTRIM(t.items)) = RTRIM(LTRIM(l.lr_id))
                       OR RTRIM(LTRIM(t.items)) = RTRIM(LTRIM(fbr.branch_name))
                ) THEN 1
                ELSE 0
            END
        )
        AND 1 =
        (
            CASE
                WHEN @BranchId = '' OR @BranchId = '-1' OR @BranchId = '0' THEN 1
                WHEN EXISTS
                (
                    SELECT 1
                    FROM dbo.Split(@BranchId, ',')
                    WHERE items = CAST(fbr.row_id AS varchar)
                ) THEN 1
                ELSE 0
            END
        )
        AND l.row_id NOT IN
        (
            SELECT lr_dispatched2lr_head
            FROM dbo.tbl_gdm_details
        );
END;