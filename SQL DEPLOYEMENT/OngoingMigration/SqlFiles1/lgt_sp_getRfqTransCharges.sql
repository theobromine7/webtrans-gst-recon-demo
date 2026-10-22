

IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getRfqTransCharges') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_getRfqTransCharges;
END
GO

CREATE PROCEDURE lgt_sp_getRfqTransCharges
AS
BEGIN
    SET NOCOUNT ON;

    WITH cte AS (
        SELECT 
            ch.row_id AS Head_def_row_id,
            td.rank,
            CASE 
                WHEN ch.chrg_code = '@DET' THEN 'Detention charges'
                ELSE ch.title
            END AS title,
            ch.chrg_code
        FROM dbo.TBL_CHRG_HEAD ch
        INNER JOIN dbo.TBL_CHRG_TMPL_DET td ON ch.row_id = td.chrg_tmpl_det2chrg_head
        INNER JOIN dbo.TBL_CHRG_TMPL_DEF tf ON td.chrg_tmpl_det2chrg_tmpl_def = tf.row_id
        WHERE tf.tml_id = 'LHS' 
          AND ch.chrg_code NOT IN ('@ADV', '@BAL', '@FSC', '@ERC', '@CGS', '@SGS', '@IGS', '@UGS', '@DTC')
    )

    SELECT 
        (c.rank * -1) AS row_id, 
        CAST(0 AS FLOAT) AS amount, 
       -- CAST(0 AS FLOAT) AS transporter_amount,
        CAST(c.Head_def_row_id AS VARCHAR) AS Chrgead_Code, 
        c.title AS Chrgead_Text, 
		 -1 AS row_id2rfq_entry,
        NULL AS row_id2rfq_head,
        NULL AS row_id2bus_cust,
        SUBSTRING(c.chrg_code, 2, LEN(c.chrg_code)) AS ChargeCode,
        c.rank
    FROM cte c
    ORDER BY c.rank;

END
GO
