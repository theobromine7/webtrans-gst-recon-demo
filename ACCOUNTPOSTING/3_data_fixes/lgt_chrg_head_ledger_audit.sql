/*==============================================================================
  Charge head -> ledger audit and repair.

  WHY THIS EXISTS
  ---------------
  lgt_sp_post_voucher refuses a voucher line whose ledger_id is not a row in
  tbl_ledgers:

      lgt_sp_post_voucher: line <n> points at ledger <id>,
      which does not exist in tbl_ledgers.

  Every posting procedure feeds it ledger ids taken from master data.  For an
  LHS the expense lines come from TBL_CHRG_HEAD.chrg_expenses2ledger, for an
  LR / bill the income lines come from TBL_CHRG_HEAD.chrg_income2ledger.

  row_id values are per DATABASE (lgt_sp_CreateRowID = 2^28 * site + offset),
  so a charge-head master copied from another client's database brings ledger
  ids that mean nothing here.  That is what the audit below finds: the charge
  head still carries the source database's ledger id, and no such ledger was
  ever created in this one.

  Nothing in the application code is wrong.  The fix is to point each charge
  head at a real ledger of THIS database (Master -> Charge Head in the web app,
  or the UPDATE template at the bottom).
==============================================================================*/

/*------------------------------------------------------------------ 1. audit
  Every charge head whose expense or income ledger does not exist here.
---------------------------------------------------------------------------*/
SELECT  c.row_id,
        c.chrg_code,
        c.title,
        c.chrg_expenses2ledger                              AS expense_ledger_id,
        CASE WHEN ISNULL(c.chrg_expenses2ledger,0) = 0 THEN 'not set'
             WHEN le.row_id IS NULL                    THEN 'MISSING'
             ELSE le.sub_name END                           AS expense_ledger,
        c.chrg_income2ledger                                AS income_ledger_id,
        CASE WHEN ISNULL(c.chrg_income2ledger,0) = 0  THEN 'not set'
             WHEN li.row_id IS NULL                    THEN 'MISSING'
             ELSE li.sub_name END                           AS income_ledger
FROM    dbo.TBL_CHRG_HEAD c
LEFT JOIN dbo.TBL_LEDGERS le ON le.row_id = c.chrg_expenses2ledger
LEFT JOIN dbo.TBL_LEDGERS li ON li.row_id = c.chrg_income2ledger
WHERE  (ISNULL(c.chrg_expenses2ledger,0) <> 0 AND le.row_id IS NULL)
    OR (ISNULL(c.chrg_income2ledger,0)   <> 0 AND li.row_id IS NULL)
ORDER BY c.chrg_code;


/*--------------------------------------------------- 2. the LHS screen only
  The charge heads the LHS entry / LHS approval screen actually offers - the
  bus-acc LHS charge template.  A non-zero amount on any row marked MISSING
  below aborts the LHS save.  @ADV and @BAL never post, so they are listed for
  completeness only.
---------------------------------------------------------------------------*/
SELECT  c.chrg_code,
        c.title,
        c.chrg_expenses2ledger                              AS expense_ledger_id,
        CASE WHEN ISNULL(c.chrg_expenses2ledger,0) = 0 THEN 'not set'
             WHEN l.row_id IS NULL                     THEN 'MISSING'
             ELSE l.sub_name END                            AS expense_ledger,
        CASE WHEN c.chrg_code IN ('@ADV','@BAL')          THEN 'not posted'
             WHEN c.chrg_code IN ('@MUN','@BILTY','@TDS') THEN 'own voucher'
             ELSE 'freight voucher' END                     AS posting
FROM    dbo.TBL_CHRG_TMPL_DET d
JOIN    dbo.TBL_CHRG_HEAD     c ON c.row_id = d.chrg_tmpl_det2chrg_head
LEFT JOIN dbo.TBL_LEDGERS     l ON l.row_id = c.chrg_expenses2ledger
WHERE   d.chrg_tmpl_det2chrg_tmpl_def IN (SELECT lhs_charges2chrg_tmpl FROM dbo.TBL_BUS_ACC)
ORDER BY c.chrg_expenses2ledger;


/*------------------------------------------------- 3. pick the right ledgers
  Expense ledgers available in this database, to choose from.
---------------------------------------------------------------------------*/
SELECT row_id, sub_name, groupname
FROM   dbo.TBL_LEDGERS
WHERE  groupname LIKE '%EXPEN%' OR groupname LIKE '%Overhead%'
ORDER BY groupname, sub_name;


/*-------------------------------------------------------- 4. repair template
  Fill in the ledger row_id chosen for each head and run.  Do this through
  Master -> Charge Head in the web app if you would rather not touch SQL -
  it writes the same column.

  The five heads below are the ones the LHS screen offers with a missing
  expense ledger.  @DDR (DOOR DEL) is the one the mobile LHS approval save
  tripped over: it still carries 268435491, which is not a ledger here.
---------------------------------------------------------------------------*/
/*
UPDATE dbo.TBL_CHRG_HEAD SET chrg_expenses2ledger = <ledger_row_id> WHERE chrg_code = '@DDR';  -- DOOR DEL,       now 268435491
UPDATE dbo.TBL_CHRG_HEAD SET chrg_expenses2ledger = <ledger_row_id> WHERE chrg_code = '@CCL';  -- COLLECTION,     now 268435495
UPDATE dbo.TBL_CHRG_HEAD SET chrg_expenses2ledger = <ledger_row_id> WHERE chrg_code = '@OTH';  -- OTHERS,         now 268435496
UPDATE dbo.TBL_CHRG_HEAD SET chrg_expenses2ledger = <ledger_row_id> WHERE chrg_code = '@LTD';  -- LTD CO CHARGES, now 268444262
UPDATE dbo.TBL_CHRG_HEAD SET chrg_expenses2ledger = <ledger_row_id> WHERE chrg_code = '@TOC';  -- Toll charges,   now 268444833
*/

/*----------------------------------------------------------- 5. verification
  Re-run section 2.  Nothing on the LHS template should read MISSING.
---------------------------------------------------------------------------*/
