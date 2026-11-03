IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_getGRNEntityGraph') AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_getGRNEntityGraph; --lgt_sp_getGRNEntityGraph 2001
END
GO
CREATE PROCEDURE lgt_sp_getGRNEntityGraph 
(
    @nEntityRowId INT
)
AS
BEGIN
    -- GRN HEAD
    SELECT
        GH.row_id,       
        GH.grn_no,
        GH.bill_no,
        GH.bill_date,
        GH.grn_date,
        GH.remark,
        GH.isopening,
        GH.stock2bus_cust AS Supplier_Code, 
        BC.cust_name AS Supplier_Text,
        GH.stock2createdbranch AS CreatedBranchId_Code,
        BR.branch_name AS CreatedBranchId_Text,
        GH.Rounding_amount,
        GH.tyre_no,
        GH.supplier_contact2partyContact As Suppliercontactperson_Code,
		SC.NAME As Suppliercontactperson_Text,
        GH.ship_from_address,
        --PO.po_number,
		GH.row_id2po_head as PoNumber_Code,
		PO.po_number as PoNumber_Text,
        GH.stock_status2app_list_elm AS Stockstatus_Code,
        isnull(al1.name,'Initiated') AS Stockstatus_Text,
        GH.IsFinal,
		GH.tdsnature2party_tdscat AS TDSNature_Code,
        TN.tds_nature AS TDSNature_Text,
        GH.total_amount,
        GH.createdDate,                    
        GH.updatedDate,
        GH.createdBy,
        GH.updatedBy,
        GH.createdIp,
        GH.updatedIp,
        GH.createdBranch,
        GH.updatedBranch,
	    GH.state2state As State_Code,
		S.state_name As State_Text,
		GH.total_discount,
        GH.total_cgst,
        GH.total_sgst,
        GH.total_igst,
        GH.total_ugst,
        GH.grand_amount,
        GH.total_tds,
		GH.total_tcs,
	    GH.item_nature2app_elm AS  ItemNature_Code,
		gn.name AS ItemNature_Text,
		GH.gst_type2app_elm AS  GSTType_Code,
		gt.name AS GSTType_Text,
		GH.payment_mode2app_elm as PaymentMode_Code,
		pm.name as PaymentMode_Text,
		GH.chq_dt,
		GH.trans_no,
	    GH.chq_bank2ledgers as ChequeBankLedger_Code, (select sub_name from TBL_LEDGERS where row_id= GH.chq_bank2ledgers ) as ChequeBankLedger_Text,		

		case 
	       when GH.IsFinal=1 then 1 else 0 end 
	       as IsDisable,
		   GH.currency2cur as Currency_Code,
           isnull((select currency_code from tbl_currency c where c.row_id=GH.currency2cur),'') as Currency_Text,
		  GH.tdspercent,
		  GH.createdFinyr,
		  GH.createdAccount,
		  GH.createdDept

    FROM
        TBL_GRN_HEAD GH WITH (NOLOCK)
        LEFT JOIN TBL_BUS_CUST BC WITH (NOLOCK) ON BC.row_id = GH.stock2bus_cust
        LEFT JOIN tbl_branch BR WITH (NOLOCK) ON BR.row_id = GH.stock2createdbranch
        LEFT JOIN TBL_APP_LIST_ELM al1 WITH (NOLOCK) ON al1.row_id = GH.stock_status2app_list_elm
		LEFT JOIN TBL_PURCHASE_ORDER_HEAD PO WITH (NOLOCK) ON PO.row_id = GH.row_id2po_head
	    LEFT JOIN TBL_TDS_NATURE TN with (nolock) on TN.row_id = GH.tdsnature2party_tdscat
	    LEFT JOIN TBL_STATE S with (nolock) on S.row_id = GH.state2state
        LEFT JOIN PARTY_CONTACT SC with (nolock) on SC.row_id = GH.supplier_contact2partyContact
	    left JOIN TBL_APP_LIST_ELM gn with (nolock) on gn.row_id = GH.item_nature2app_elm
		left JOIN TBL_APP_LIST_ELM gt with (nolock) on gt.row_id = GH.gst_type2app_elm
		left JOIN TBL_APP_LIST_ELM pm with (nolock) on pm.row_id = GH.payment_mode2app_elm
		


   WHERE
        GH.row_id = @nEntityRowId;

    -- GRN DETAILS
    SELECT
        GD.row_id,
       -- GD.quantity,
		CAST(
    ISNULL( GD.quantity,0)
    AS FLOAT
) AS quantity,
		GD.row_id2po_details,
        isnull(PD.quantity ,0)AS Poqty,
        --GD.quantity - PD.quantity as BalancePoqty,

       cast(isnull((PD.quantity - ISNULL((
        SELECT SUM(GD.quantity)
        FROM Tbl_GRN_DETAIL GD
        WHERE GD.row_id2po_details = PD.row_id
        ), 0)
        ),0) as float ) AS BalancePoqty,

	
        GD.amount, 
        GD.rate,		
        GD.cgst,
        GD.sgst,
        GD.igst,
        GD.ugst,
        GD.discount,
        GD.stock_det2item_master AS StockDetailsItem_Code,
        im.ITEM_NAME AS StockDetailsItem_Text,
		GD.stock_det2stock_head,
        GD.stock_det2unitapp_list AS StockUnitDetails_Code,
        u.name AS StockUnitDetails_Text,
        GD.tyre_no,
        GD.tcs,
		--GD.cost_center,
		GD.cost_center2cost_centres as CostCenter_Code,
		CC.name as CostCenter_Text,
		 GD.perSGST,
         GD.perIGST,
         GD.perCGST,
         GD.perUGST,
         GD.hsn ,
         GD.taxable_Amount,
         GD.net_Amount
		 ,isnull(nature.name,'') as ItemNature
    FROM 
        Tbl_GRN_DETAIL GD WITH (NOLOCK)
       LEFT JOIN TBL_PURCHASE_ORDER_DETAILS PD WITH (NOLOCK)ON PD.row_id = GD.row_id2po_details
		LEFT JOIN TBL_GRN_HEAD GH WITH (NOLOCK) ON GH.row_id=GD.stock_det2stock_head
        LEFT JOIN TBL_ITEM_PURCHASE im WITH (NOLOCK) ON im.row_id = GD.stock_det2item_master
        LEFT JOIN TBL_APP_LIST_ELM u WITH (NOLOCK) ON u.row_id = GD.stock_det2unitapp_list
        LEFT JOIN TBL_APP_LIST_ELM nature WITH (NOLOCK) ON nature.row_id = im.ITEM_NATURE
        left join TBL_COST_CENTERS CC WITH (NOLOCK) ON GD.cost_center2cost_centres = CC.row_id
    WHERE 
        GD.stock_det2stock_head = @nEntityRowId;

    PRINT('Data fetched');
END
GO


