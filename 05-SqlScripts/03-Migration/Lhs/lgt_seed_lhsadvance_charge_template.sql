/*==============================================================================
  lgt_seed_lhsadvance_charge_template.sql

  Creates the LHSADVANCE charge template, which drives the charge-head list of
  the Advance tab on the FTL LHS entry screen (web) and of the advance rows on
  the LHS Approval page (mobile).

  The API reads it by template id:
      LHSFTLDataAcces.getChargeHeadsForTemplate("LHSADVANCE", true)
  and returns it to both clients as DataOutPackets["LhsAdvanceChargeHeads"].
  There is no TBL_BUS_ACC link for this template - the tml_id IS the link - so
  seeding these two tables is all that is required.

  Mirrors the live NCC definition (WEBTRANS_NCCGROUPANGULAR), including its
  row_ids, so the same template carries the same keys in every database:

      DEF 268437574  LHSADVANCE
      DET 268437782  rank 1  DOOR DEL         @DDR
      DET 268437787  rank 2  ADVANCE          @ADV
      DET 268437783  rank 3  MUNSHIYANA       @MUN
      DET 268437784  rank 4  OTHERS           @OTH
      DET 268437785  rank 5  LTD CO CHARGES   @LTD
      DET 268437786  rank 6  COLLECTION       @CCL

  Charge heads are resolved by chrg_code, not by row_id, because row_ids are
  per-database. The script aborts if any head is missing or if any of the
  row_ids above is already taken by something else.

  Safe to re-run: it does nothing once the template exists.
==============================================================================*/

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @nTemplateRowId int = 268437574;

IF EXISTS (SELECT 1 FROM dbo.TBL_CHRG_TMPL_DEF WHERE UPPER(tml_id) = 'LHSADVANCE')
BEGIN
    PRINT 'LHSADVANCE template already present - nothing to do.';
    RETURN;
END

/*---------------------------------------------------------------- 1. heads  */
DECLARE @oHeads TABLE
(
    rank_no   int          NOT NULL,
    det_id    int          NOT NULL,
    code      varchar(20)  NOT NULL,
    head_id   int          NULL
);

INSERT INTO @oHeads (rank_no, det_id, code)
VALUES (1, 268437782, '@DDR'),
       (2, 268437787, '@ADV'),
       (3, 268437783, '@MUN'),
       (4, 268437784, '@OTH'),
       (5, 268437785, '@LTD'),
       (6, 268437786, '@CCL');

UPDATE  h
SET     h.head_id = c.row_id
FROM    @oHeads h
JOIN    dbo.TBL_CHRG_HEAD c
     ON UPPER(LTRIM(RTRIM(c.chrg_code))) = h.code;

DECLARE @sMissing varchar(400);

SELECT  @sMissing = STUFF((SELECT ', ' + code FROM @oHeads WHERE head_id IS NULL
                           ORDER BY rank_no FOR XML PATH('')), 1, 2, '');

IF @sMissing IS NOT NULL
BEGIN
    RAISERROR ('These charge heads do not exist in this database, so the LHSADVANCE template cannot be created: %s. Add them to TBL_CHRG_HEAD first.', 16, 1, @sMissing);
    RETURN;
END

/*------------------------------------------------------- 2. row_ids are free */
IF EXISTS (SELECT 1 FROM dbo.TBL_CHRG_TMPL_DEF WHERE row_id = @nTemplateRowId)
BEGIN
    RAISERROR ('row_id %d is already used by another charge template. Edit this script to pick a free id before running it.', 16, 1, @nTemplateRowId);
    RETURN;
END

IF EXISTS (SELECT 1 FROM dbo.TBL_CHRG_TMPL_DET d JOIN @oHeads h ON h.det_id = d.row_id)
BEGIN
    RAISERROR ('One of the detail row_ids this script uses is already taken. Edit the det_id values before running it.', 16, 1);
    RETURN;
END

/*------------------------------------------------------------- 3. insert it  */
DECLARE @nRoundTypeList int;

SELECT TOP (1) @nRoundTypeList = chrg_tmpl_def_round_type2app_list
FROM   dbo.TBL_CHRG_TMPL_DEF
WHERE  UPPER(tml_id) = 'LHS';

BEGIN TRANSACTION;

    INSERT INTO dbo.TBL_CHRG_TMPL_DEF
          (row_id,           tml_id,       creation_dt, chg_total_rnd, gt_formula, chrg_tmpl_def_round_type2app_list)
    VALUES(@nTemplateRowId, 'LHSADVANCE', GETDATE(),    NULL,          NULL,       @nRoundTypeList);

    INSERT INTO dbo.TBL_CHRG_TMPL_DET
          (row_id, entry_type, formula, rounding, [rank],    chrg_tmpl_det2chrg_tmpl_def, chrg_tmpl_det2chrg_head, need_to_settle, applychrge_unit2app_elm)
    SELECT h.det_id, 'Manual',  NULL,    NULL,     h.rank_no, @nTemplateRowId,             h.head_id,               0,              NULL
    FROM   @oHeads h;

COMMIT TRANSACTION;

/*----------------------------------------------------------------- 4. verify */
SELECT  f.tml_id                      AS template,
        d.[rank]                      AS rank_no,
        c.chrg_code                   AS code,
        c.title                       AS charge_head,
        d.entry_type,
        d.need_to_settle
FROM    dbo.TBL_CHRG_TMPL_DET d
JOIN    dbo.TBL_CHRG_TMPL_DEF f ON f.row_id = d.chrg_tmpl_det2chrg_tmpl_def
JOIN    dbo.TBL_CHRG_HEAD     c ON c.row_id = d.chrg_tmpl_det2chrg_head
WHERE   UPPER(f.tml_id) = 'LHSADVANCE'
ORDER BY d.[rank];
