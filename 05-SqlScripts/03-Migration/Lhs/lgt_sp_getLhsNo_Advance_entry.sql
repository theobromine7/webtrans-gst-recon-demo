--select * from TBL_LHS_HEAD where lhs_no='LHPV2760000569'  
--select * from [TBL_REFERENCE ] where referenceid='LHPV2760000569'  
--lgt_sp_getLhsNo_Advance_entry 1,'LHPV2760000569',1  
IF EXISTS (SELECT 1 FROM sys.objects WHERE name = 'lgt_sp_getLhsNo_Advance_entry')
DROP PROCEDURE lgt_sp_getLhsNo_Advance_entry;
GO

create PROCEDURE lgt_sp_getLhsNo_Advance_entry     
(     
    @nLoginBranch INT,       
    @sUmbrellaSearchText VARCHAR(MAX) = '',       
    @nLoginUser INT = NULL   
)
AS             
BEGIN      
    SET NOCOUNT ON;     

    SELECT TOP 200       
        a.row_id AS RowId,               
        a.lhs_no AS LhsNo, 
        a.create_dt AS LhsCreatedate, 

      
        ISNULL(Freight.FreightAmount, 0) AS FREIGHTAMOUNT,

       
        ISNULL(Adv.ExistingAdvance, 0) AS ExistingAdvance,           

        ISNULL(AR.amount, 0) AS TotalAmount,         
        ISNULL(AR.row_id, 0) AS MainReferenceRowid,         

        ISNULL(AR.amount, 0) - ISNULL(Debit.TotalDebit, 0) AS PendingAmount,   

        RefAdv.AdvanceReferenceRowId,
        RefAdv.AdvanceDetailRowId,
        RefAdv.AdvanceVmasterRowId

    FROM TBL_LHS_HEAD a WITH (NOLOCK)     

    LEFT JOIN [TBL_REFERENCE ] AR WITH (NOLOCK)         
        ON AR.referenceid = a.lhs_no      
        AND AR.ref_type2app_elm = 268435682      
        AND AR.Ref_FromDocument = 'LHS'        

    
    LEFT JOIN (
        SELECT referenceid, SUM(amount) AS TotalDebit      
        FROM [TBL_REFERENCE ] WITH (NOLOCK)        
        WHERE ref_type2app_elm = 268435683        
        GROUP BY referenceid     
    ) Debit  
        ON Debit.referenceid = AR.referenceid 

    
    OUTER APPLY (
        SELECT SUM(amount) AS FreightAmount
        FROM TBL_LHS_CHARGES WITH (NOLOCK)
        WHERE lhs_chrg_det2lhs_head = a.row_id
          AND lhs_chrg_hd2chrg_hd = 268435583
    ) Freight

   
    OUTER APPLY (
        SELECT SUM(amount) AS ExistingAdvance
        FROM TBL_LHS_ADVANCE WITH (NOLOCK)
        WHERE lhs_advance2lhs_head = a.row_id
    ) Adv

   
    OUTER APPLY (
        SELECT TOP 1
            r.row_id AS AdvanceReferenceRowId,
            r.ref_vch_no2voucherdetail AS AdvanceDetailRowId,
            vd.voucherdetail2vmaster AS AdvanceVmasterRowId
        FROM [TBL_REFERENCE ] r WITH (NOLOCK)
        LEFT JOIN TBL_VOUCHER_DETAIL vd WITH (NOLOCK)
            ON vd.row_id = r.ref_vch_no2voucherdetail
        WHERE 
            r.parent_ref2Reference = AR.row_id
            AND r.Ref_FromDocument = 'LHS'
            AND r.ref_type2app_elm = 268435683
        ORDER BY r.row_id DESC
    ) RefAdv

    WHERE         
        a.lhs_no =   ISNULL(@sUmbrellaSearchText, '') 
		and isnull(AR.is_not_allow,0)<>1
        AND (ISNULL(AR.amount, 0) - ISNULL(Debit.TotalDebit, 0)) > 0     

    ORDER BY      
        a.row_id DESC;  


		select isnull(br.branch_name,'') as PayableBranch,isnull(lhsad.amount,0) as Amount,isnull(el.name,'') as PayMode,
		lhsad.pay_date as PayDate,
		NULLIF(lhsad.cheque_or_trans_date, '1900-01-01') AS ChqDate
		,isnull(lg.sub_name,'') as bankName,isnull(lhsad.cheque_or_trans_id,'') as TransactionId
		
		from TBL_LHS_HEAD lh 
	left join tbl_lhs_advance lhsad on lhsad.lhs_advance2lhs_head=lh.row_id
	left join tbl_branch br on lhsad.payable_at2branch=br.row_id
	left join TBL_APP_LIST_ELM el on lhsad.pay_mode2app_list_elm=el.row_id
	left join TBL_LEDGERS lg on lhsad.bank_name2ledger=lg.row_id

	where 
	        lh.lhs_no =   ISNULL(@sUmbrellaSearchText, '') 


END