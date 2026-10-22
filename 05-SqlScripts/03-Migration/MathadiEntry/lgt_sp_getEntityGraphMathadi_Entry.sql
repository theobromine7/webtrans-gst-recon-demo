IF EXISTS (SELECT 1 FROM sys.objects WHERE lower(name) = lower('lgt_sp_getEntityGraphMathadi_Entry') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getEntityGraphMathadi_Entry;
END
GO

--     lgt_sp_getEntityGraphMathadi_Entry 3

CREATE PROCEDURE lgt_sp_getEntityGraphMathadi_Entry
(
    @nEntityRowId INT 
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        m.row_id,
		m.mathadi_id,	
		m.create_date,
		m.extraweight,
		m.extradelamount,
		isnull(m.mathadihead2bus_cust, '') AS Vendor_Code,
		( SELECT cust_name FROM TBL_BUS_CUST cust WITH (NOLOCK) WHERE cust.row_id = m.mathadihead2bus_cust) AS Vendor_Text,
		m.fromdate,
		m.todate,
		m.IsFinal

    FROM TBL_MATHADIHEAD m WITH (NOLOCK) 
    WHERE m.row_id = @nEntityRowId;

    SELECT 
        det.row_id,
		det.mathadidetail2mathadihead,
		det.lr_id,
		det.mathadidetail2lr_head,
		det.[type],
		det.doc_no,
		det.doc_row_id,
		det.doc_date,
		det.vehicle_no,
		det.vehicle_no_row_id,
		det.mweight,
		det.amount,
		det.rate
	
      
    FROM TBL_MATHADIDETAILS det WITH (NOLOCK)
    WHERE det.mathadidetail2mathadihead = @nEntityRowId;    
   

END
GO