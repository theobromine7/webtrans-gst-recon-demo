CREATE proc [dbo].[USP_getrefagnstvoucher]            
@VdtlRow_Id varchar(max)        
AS            
SELECT     dbo.[TBL_REFERENCE ].amount, dbo.[TBL_REFERENCE ].referenceid, dbo.[TBL_REFERENCE ].referencedate,             
                      dbo.[TBL_REFERENCE ].ref_vch_no2voucherdetail, dbo.TBL_VOUCHER_DETAIL.voucherdetail2ledgers, dbo.[TBL_REFERENCE ].row_id,             
                      dbo.[TBL_REFERENCE ].amt_type2app_elm, TBL_APP_LIST_ELM_1.elm_ref, dbo.[TBL_REFERENCE ].ref_type2app_elm,             
                      dbo.TBL_APP_LIST_ELM.name ,TBL_VOUCHER_DETAIL.voucherdetail2vmaster            
FROM         dbo.TBL_VOUCHER_DETAIL INNER JOIN            
                      dbo.[TBL_REFERENCE ] ON dbo.TBL_VOUCHER_DETAIL.row_id = dbo.[TBL_REFERENCE ].ref_vch_no2voucherdetail LEFT OUTER JOIN            
                      dbo.TBL_APP_LIST_ELM AS TBL_APP_LIST_ELM_1 ON dbo.[TBL_REFERENCE ].amt_type2app_elm = TBL_APP_LIST_ELM_1.row_id LEFT OUTER JOIN            
                      dbo.TBL_APP_LIST_ELM ON dbo.[TBL_REFERENCE ].ref_type2app_elm = dbo.TBL_APP_LIST_ELM.row_id          
                      where ref_vch_no2voucherdetail=@VdtlRow_Id