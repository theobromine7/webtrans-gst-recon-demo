if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_PendingForDelivery') and type = 'P')
begin
   drop procedure lgt_sp_PendingForDelivery;
end
go                
--lgt_sp_PendingForDelivery '','268437317'
CREATE PROCEDURE [dbo].[lgt_sp_PendingForDelivery]
  @sUmbrellaSearchText VARCHAR(max) = '',
  @nLoginBranch int
AS
BEGIN
    SELECT 
        isnull(h.lr_id, '') As [LR No],
        --h.creation_dt As Date, 
		CASE WHEN h.creation_dt IS NULL OR h.creation_dt = '1900-01-01 00:00:00.000' THEN '' ELSE FORMAT(h.creation_dt, 'dd-MM-yyyy') END AS [ Date],
        isnull(c.cust_name, '') AS [Billing Party],
		isnull(d.cust_name, '') As Consignee
    FROM 
        Tbl_lr_head h
    LEFT JOIN TBL_BUS_CUST c ON h.lr_billingparty2bc_cust = c.row_id
	LEFT JOIN TBL_BUS_CUST d on h.lr_con2bc_cust =d.row_id
    WHERE 
        --h.row_id  in (select lr_dispatched2lr_head from tbl_gdm_details where gdm_det2gdm_head  in (select lar_details2gdm_head from tbl_lar_details )) 
		 h.row_id  in (select ldm_delv2lr_head from tbl_ldm_det ) 
		and isnull(h.DeliveryDate, '') = ''
			and	h.lr_to2branch = @nLoginBranch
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