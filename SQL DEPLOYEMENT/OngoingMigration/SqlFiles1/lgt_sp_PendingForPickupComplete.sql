if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_PendingForPickupComplete') and type = 'P')
begin
   drop procedure lgt_sp_PendingForPickupComplete;
end

go                
 --lgt_sp_PendingForPickupComplete '','268437317''268437317'
CREATE PROCEDURE [dbo].[lgt_sp_PendingForPickupComplete]
  @sUmbrellaSearchText VARCHAR(max) = '',
     @nLoginBranch int

AS
BEGIN
 SELECT distinct 
        isnull(i.lr_id, '') As [Indent No], 
		--ch.create_dt As Date, 
		CASE WHEN ch.create_dt IS NULL OR ch.create_dt = '1900-01-01 00:00:00.000' THEN '' ELSE FORMAT(ch.create_dt, 'dd-MM-yyyy') END AS [ Date],
		 isnull(c.cust_name, '') AS [Billing Party],
		 isnull(d.cust_name, '') As Consignor
    FROM 
        TBL_COLL_HEAD ch
    inner JOIN  TBL_COLL_DIRECT_DETAILS cd ON cd.coll_details2coll_head = ch.row_id
    inner JOIN  TBL_INDENT_HEAD i ON i.row_id = cd.coll_lnk2lr_head
    inner JOIN  TBL_BUS_CUST c  ON i.lr_billingparty2bc_cust = c.row_id
	inner join TBL_BUS_CUST d on i.lr_cor2bc_cust =d.row_id
    WHERE 
		--ch.coll_from_br2site = @nLoginBranch
	  	i.lr_created_at2branch = @nLoginBranch
		 --and ch.arrival_date_time IS NOT NULL
   --     or ch.arrival_date_time <> '1900-01-01 00:00:00.000'
   AND (
        ch.arrival_date_time IS NOT NULL
        Or ch.arrival_date_time <> '1900-01-01 00:00:00.000'
    )

   AND (
            @sUmbrellaSearchText = '' OR
            EXISTS (
                SELECT 1 FROM dbo.Split(@sUmbrellaSearchText, ',') s
                WHERE 
                    i.lr_id LIKE '%' + RTRIM(LTRIM(s.items)) + '%' OR
                    c.cust_name LIKE '%' + RTRIM(LTRIM(s.items)) + '%'
            )
        );
      
	
END
GO