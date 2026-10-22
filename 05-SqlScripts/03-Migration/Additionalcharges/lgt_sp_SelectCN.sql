IF EXISTS (SELECT 1 FROM sys.objects WHERE name = 'lgt_sp_SelectCN' AND type = 'P')
    DROP PROCEDURE lgt_sp_SelectCN;
GO

-- lgt_sp_SelectCN 268436333,'DRS',1122334470
CREATE PROCEDURE lgt_sp_SelectCN
    @nLoginBranch INT,
    @sDocType VARCHAR(10),
    @nSelectedLHSRowId Int 
AS
BEGIN
    SET NOCOUNT ON;
	IF UPPER(@sDocType) = 'LHS'
	BEGIN
	select
	        lrh.row_id AS Code,
            lrh.lr_id AS Text,
			lrh.lr_cor2bc_cust AS Consignor_Code,
            (SELECT bc_cust.cust_name FROM TBL_BUS_CUST bc_cust WITH (NOLOCK) WHERE bc_cust.row_id = lrh.lr_cor2bc_cust) AS Consignor_Text,
           lrh.lr_con2bc_cust AS Consignee_Code,
            (SELECT bc_cust.cust_name FROM TBL_BUS_CUST bc_cust WITH (NOLOCK) WHERE bc_cust.row_id = lrh.lr_con2bc_cust) AS Consignee_Text
			FROM TBL_GDM_HEAD gdmh
			inner join tbl_gdm_details gdmd on gdmd.gdm_det2gdm_head = gdmh.row_id
			inner join tbl_lr_head lrh on lrh.row_id = gdmd.lr_dispatched2lr_head
			inner join TBL_LHS_DET lhsd ON lhsd.lhs_gdm2gdm_head = gdmh.row_id
            inner join TBL_LHS_HEAD lhsh ON lhsh.row_id = lhsd.lhs_det2lhs_head
			WHERE lhsh.row_id= @nSelectedLHSRowId
            AND gdmh.gdm_create2branch = @nLoginBranch
            ORDER BY gdmh.gdm_id;
    END;

	else if upper (@sDocType) = 'DRS'
	begin 
	select 
	lrh.row_id as Code,
	lrh.lr_id as Text,
	lrh.lr_cor2bc_cust AS Consignor_Code,
    (SELECT bc_cust.cust_name FROM TBL_BUS_CUST bc_cust WITH (NOLOCK) WHERE bc_cust.row_id = lrh.lr_cor2bc_cust) AS Consignor_Text,
    lrh.lr_con2bc_cust AS Consignee_Code,
    (SELECT bc_cust.cust_name FROM TBL_BUS_CUST bc_cust WITH (NOLOCK) WHERE bc_cust.row_id = lrh.lr_con2bc_cust) AS Consignee_Text
	from TBL_LR_HEAD lrh
	left join TBL_TEMPOSHEET_DET tdet On tdet.ts_det2lr_head = lrh.row_id
	where 
	 tdet.ts_det2ts_head = @nSelectedLHSRowId
	  and lrh.lr_created_at2branch = @nLoginBranch
	END;

	end
GO