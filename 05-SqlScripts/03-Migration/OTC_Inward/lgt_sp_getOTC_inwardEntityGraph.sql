IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_getOTC_inwardEntityGraph') AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_getOTC_inwardEntityGraph; --lgt_sp_getOTC_inwardEntityGraph 
END
GO
CREATE PROCEDURE lgt_sp_getOTC_inwardEntityGraph 
(
    @nEntityRowId INT
)
AS
BEGIN
    -- Otc_inward HEAD
    SELECT
        OT.row_id,       
        OT.inward_id,
        OT.inward_date,
        OT.agency2bus_cust as Agency_Code,
		BC.cust_name as Agency_Text,
		OT.agency_doc_no,
		OT.agency_doc_date,
		OT.vehicle_number,
		OT.total_docket_count,
		OT.entered_docket_count,
		OT.remark,
		OT.total_commission,
		OT.advance,
		OT.created_branch2branch as Branch_Code,
	    BR.branch_name AS Branch_Text,
		OT.dept2bus_dept as Dept_Code,
		bd.name as Dept_Text,
		OT.acc2bus_acc  as Account_Code,
		ba.name as Account_Text,
		OT.finance_year2finance_year as Year_Code,
        CAST(YEAR(y.year1) AS VARCHAR(4)) + '-' + CAST(YEAR(y.year2) AS VARCHAR(4)) AS Year_Text,
		OT.create_date,
		OT.create_use2user as User_Code,
		u.login_id as User_Text,
		OT.modify_date,
		OT.modify_user2user as ModifyUser_Code,
		mu.login_id as ModifyUser_Text,
		OT.IsFinal,
		OT.driver_name,
		OT.pending_docket_cnt,
		OT.total_qty,
		OT.total_chrgweight,
		OT.total_actualweight,
		OT.total_topayamt,
		OT.total_paidamt,
		OT.total_tbbamt,
		OT.total_amt,
		case 
	       when OT.IsFinal=1 then 1 else 0 end 
	       as IsDisable
    FROM
        OTC_Inward_head OT WITH (NOLOCK)
        LEFT JOIN TBL_BUS_CUST BC WITH (NOLOCK) ON BC.row_id = OT.agency2bus_cust
        LEFT JOIN tbl_branch BR WITH (NOLOCK) ON BR.row_id = OT.created_branch2branch
		left JOIN  TBL_BUS_DEPT bd   with (nolock) on bd.row_id = OT.dept2bus_dept 
		left join TBL_BUS_ACC ba  with (nolock) on ba.row_id = OT.acc2bus_acc
		left join TBL_FIN_YEAR y with (nolock) on y.row_id=	OT.finance_year2finance_year
		left join tbl_user u with (nolock) on u.row_id=OT.create_use2user
		left join tbl_user mu with (nolock) on mu.row_id=OT.modify_user2user
   WHERE
        OT.row_id = @nEntityRowId;
    PRINT('Data fetched');

	declare @lr_row_id int ;
	select @lr_row_id = row_id from tbl_lr_head where  inward_id2inward_head = @nEntityRowId;
	exec lgt_sp_getLrEntityGraph @lr_row_id
END
GO


