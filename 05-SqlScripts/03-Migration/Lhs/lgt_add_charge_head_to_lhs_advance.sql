/*==============================================================================
  lgt_add_charge_head_to_lhs_advance.sql

  Adds the charge-head column TBL_LHS_ADVANCE is missing.

  The LHS Advance tab (web ftllhsentry, and the LHS Approval page on the phone)
  lets the user pick an Advance Charge Head from the LHSADVANCE charge template,
  and the ORM maps it to this column:

      LhsFtlDataModel.cs, class LhsAdvance
          [DBColumn("charge2charge_head")]
          public ObjectReference? ChargeHead { get; set; }

  The column was never created. It is absent from WEBTRANS_NCCGROUPANGULAR (live)
  and was absent from WEBTRANS_NCCGROUPTEST, which is why saving an advance fails
  with "Invalid column name 'charge2charge_head'" and why tbl_lhs_advance holds no
  rows in either database. Every client database needs this.

  int NULL, no foreign key - the same shape as every other charge-head column in
  the schema (TBL_TRIP_EXPENSE_DETAILS, tbl_contract_details_purchase, ...), none
  of which carries an FK to TBL_CHRG_HEAD.

  Safe to re-run.
==============================================================================*/

SET NOCOUNT ON;

IF COL_LENGTH('dbo.tbl_lhs_advance', 'charge2charge_head') IS NOT NULL
BEGIN
    PRINT 'tbl_lhs_advance.charge2charge_head already present - nothing to do.';
    RETURN;
END

ALTER TABLE dbo.tbl_lhs_advance ADD charge2charge_head int NULL;

PRINT 'Added tbl_lhs_advance.charge2charge_head.';
