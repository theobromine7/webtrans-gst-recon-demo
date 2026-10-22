IF EXISTS (SELECT 1 FROM sys.objects WHERE lower(name) = lower('lgt_sp_getEntityGraphMathadi_Contract') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getEntityGraphMathadi_Contract;
END
GO

--     lgt_sp_getEntityGraphMathadi_Contract 3

CREATE PROCEDURE lgt_sp_getEntityGraphMathadi_Contract
(
    @nEntityRowId INT 
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        m.row_id,
		m.mathadidelbranch2branch AS Branch_Code,
		( SELECT branch_name FROM TBL_BRANCH b WITH (NOLOCK) WHERE b.row_id = m.mathadidelbranch2branch) AS Branch_Text,
		m.create_date	

    FROM TBL_MATHADICNTRHEAD m WITH (NOLOCK) 
    WHERE m.row_id = @nEntityRowId;

 
    SELECT 
        det.row_id,
		det.mathadicntrdtl2mathadihead,
		det.mathadichrghead2chrg_head AS ChargeHead_Code,
		( SELECT title FROM TBL_CHRG_HEAD c WITH (NOLOCK) WHERE c.row_id = det.mathadichrghead2chrg_head) AS ChargeHead_Text,
		det.mathadiunit2app_elm AS Unit_Code,
		( SELECT [name] FROM TBL_APP_LIST_ELM elm WITH (NOLOCK) WHERE elm.row_id = det.mathadiunit2app_elm) AS Unit_Text,
		det.amount
	
      
    FROM TBL_MATHADICNTRDETAIL det WITH (NOLOCK)
    WHERE det.mathadicntrdtl2mathadihead = @nEntityRowId;    
   

END
GO





