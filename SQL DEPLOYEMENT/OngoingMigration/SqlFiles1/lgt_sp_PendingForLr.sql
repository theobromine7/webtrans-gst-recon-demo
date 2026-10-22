if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_PendingForLr') and type = 'P')
begin
   drop procedure lgt_sp_PendingForLr;
end

go                
 --lgt_sp_PendingForLr '','268437317'
CREATE PROCEDURE [dbo].[lgt_sp_PendingForLr]
  @sUmbrellaSearchText VARCHAR(max) = '',
  @nLoginBranch int

AS
BEGIN
    SELECT 
        isnull(h.lr_id, '') As [Order No],
		isnull(h.reference_no, '') As [Indent No],
       -- h.creation_dt As Date, 
	   CASE WHEN h.creation_dt IS NULL OR h.creation_dt = '1900-01-01 00:00:00.000' THEN '' ELSE FORMAT(h.creation_dt, 'dd-MM-yyyy') END AS [ Date],
        isnull(c.cust_name, '') AS [Billing Party],
		isnull(d.cust_name, '') As Consignor
    FROM 
        TBL_INDENT_HEAD h
    LEFT JOIN  TBL_BUS_CUST c  ON h.lr_billingparty2bc_cust = c.row_id
	left join TBL_BUS_CUST d on h.lr_cor2bc_cust =d.row_id
    WHERE 
        h.row_id NOT IN (
            SELECT indentid2indent_head 
            FROM TBL_LR_HEAD
        )
		and h.row_id in (select  coll_lnk2lr_head FROM TBL_COLL_DIRECT_DETAILS)
		and   h.lr_created_at2branch = @nLoginBranch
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