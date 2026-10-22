if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_PendingForArrival') and type = 'P')
begin
   drop procedure lgt_sp_PendingForArrival;
end

go                
--lgt_sp_PendingForArrival '','268437325'
CREATE PROCEDURE [dbo].[lgt_sp_PendingForArrival]
  @sUmbrellaSearchText VARCHAR(max) = '',
    @nLoginBranch int

AS
BEGIN
    SELECT 
        isnull(h.LHS_AIRWAYBILLNO, '') As [AIRWAYBILLNO],
        --h.create_dt As Date, 
		CASE WHEN h.create_dt IS NULL OR h.create_dt = '1900-01-01 00:00:00.000' THEN '' ELSE FORMAT(h.create_dt, 'dd-MM-yyyy') END AS [ Date],
        isnull(c.branch_name, '') AS Branch
    FROM 
        tbl_lhs_head h
    LEFT JOIN 
        TBL_BRANCH c 
        ON h.lhs_org_br2branch = c.row_id

    WHERE 
       
        h.row_id in (select lhs_det2lhs_head from tbl_lhs_det where lhs_gdm2gdm_head not in (select lar_details2gdm_head from tbl_lar_details))
		and   h.lhs_final_br2branch = @nLoginBranch
		AND (
            @sUmbrellaSearchText = '' OR
            EXISTS (
                SELECT 1 FROM dbo.Split(@sUmbrellaSearchText, ',') s
                WHERE 
                   h.lhs_no LIKE '%' + RTRIM(LTRIM(s.items)) + '%' OR
                    c.branch_name LIKE '%' + RTRIM(LTRIM(s.items)) + '%'
            )
        )
	--	AND 1 = (
 --   CASE 
 --       WHEN @sUmbrellaSearchText = '' THEN 1
 --       WHEN @sUmbrellaSearchText = '0' THEN 1
 --       WHEN @sUmbrellaSearchText <> '' AND (
 --           EXISTS (
 --               SELECT 1 FROM dbo.Split(@sUmbrellaSearchText, ',') 
 --               WHERE RTRIM(LTRIM(items)) = h.lhs_no
 --           ) 
 --           OR 
 --           EXISTS (
 --               SELECT 1 FROM dbo.Split(@sUmbrellaSearchText, ',') 
 --               WHERE RTRIM(LTRIM(items)) = c.branch_name
 --           )
 --       ) THEN 1
 --       ELSE 0
 --   END
	--)
       
END
GO
