if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_PendingForPickup') and type = 'P')
begin
   drop procedure lgt_sp_PendingForPickup;
end

go                
--lgt_sp_PendingForPickup '','268437285'
CREATE PROCEDURE [dbo].[lgt_sp_PendingForPickup]
  @sUmbrellaSearchText VARCHAR(max) = '',
       @nLoginBranch int


AS
BEGIN
    SELECT 
        isnull(h.lr_id,'') AS [Indent No],
       -- ISNULL(CONVERT(date, h.creation_dt), '') AS Date,
		CASE WHEN h.creation_dt IS NULL OR h.creation_dt = '1900-01-01 00:00:00.000' THEN '' ELSE FORMAT(h.creation_dt, 'dd-MM-yyyy') END AS [ Date],
        isnull(c.cust_name, '') AS [Billing Party],
		isnull(d.cust_name, '') As Consignor
    FROM 
        TBL_INDENT_HEAD h
		LEFT JOIN        TBL_BUS_CUST c         ON h.lr_billingparty2bc_cust = c.row_id
		left join TBL_BUS_CUST d 		on h.lr_cor2bc_cust =d.row_id
    WHERE 
        h.row_id NOT IN (
            SELECT coll_lnk2lr_head 
            FROM TBL_COLL_DIRECT_DETAILS
        )
		and	h.lr_created_at2branch = @nLoginBranch

--		AND 1 = (
--    CASE 
--        WHEN @sUmbrellaSearchText = '' THEN 1
--        WHEN @sUmbrellaSearchText = '0' THEN 1
--        WHEN @sUmbrellaSearchText <> '' AND (
--            EXISTS (
--                SELECT 1 FROM dbo.Split(@sUmbrellaSearchText, ',') 
--                WHERE RTRIM(LTRIM(items)) = h.lr_id
--            ) 
--            OR 
--            EXISTS (
--                SELECT 1 FROM dbo.Split(@sUmbrellaSearchText, ',') 
--                WHERE RTRIM(LTRIM(items)) = c.cust_name
--            )
--        ) THEN 1
--        ELSE 0
--    END
--)

		AND (
            @sUmbrellaSearchText = '' OR
            EXISTS (
                SELECT 1 FROM dbo.Split(@sUmbrellaSearchText, ',') s
                WHERE 
                    h.lr_id LIKE '%' + RTRIM(LTRIM(s.items)) + '%' OR
                    c.cust_name LIKE '%' + RTRIM(LTRIM(s.items)) + '%'
            )
        )
END
GO