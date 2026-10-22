if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_PendingForManifest') and type = 'P')
begin
   drop procedure lgt_sp_PendingForManifest;
end

go                
--lgt_sp_PendingForManifest '','268437320'
CREATE PROCEDURE [dbo].[lgt_sp_PendingForManifest]
  @sUmbrellaSearchText VARCHAR(max) = '',
    @nLoginBranch int

AS
BEGIN
    SELECT 
        isnull(h.lr_id, '') As [LR No],
        --h.creation_dt As Date, 
		CASE WHEN h.creation_dt IS NULL OR h.creation_dt = '1900-01-01 00:00:00.000' THEN '' ELSE FORMAT(h.creation_dt, 'dd-MM-yyyy') END AS [ Date],
        isnull(c.cust_name, '') AS [Customer Name],
		isnull(d.cust_name, '') As Consignor
    FROM 
        Tbl_lr_head h
		LEFT JOIN  TBL_BUS_CUST c   ON h.lr_billingparty2bc_cust = c.row_id
		LEFT JOIN TBL_BUS_CUST d on h.lr_cor2bc_cust =d.row_id
		left join TBL_GDM_DETAILS e on e.lr_dispatched2lr_head = h.row_id
    WHERE 
       e.lr_dispatched2lr_head is null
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