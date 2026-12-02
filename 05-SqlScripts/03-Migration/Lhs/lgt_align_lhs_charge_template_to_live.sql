/*==============================================================================
  lgt_align_lhs_charge_template_to_live.sql

  Trims the LHS charge template down to the four heads live NCC keeps on it, so
  that the LHS charge grid and the Advance tab stop showing the same heads.

  Run lgt_seed_lhsadvance_charge_template.sql FIRST. That script moves the six
  advance heads onto their own LHSADVANCE template; this one takes them (and the
  two heads live does not carry at all) off the LHS template.

  Live NCC LHS template          This database before            After
  -----------------------        --------------------            -----
  1 FREIGHT         @FRT         FREIGHT         @FRT            kept
  2 ADVANCE         @ADV         ADVANCE         @ADV            kept
  4 TDS             @TDS         TDS             @TDS            kept
  5 BALANCE         @BAL         BALANCE         @BAL            kept
                                 DOOR DEL        @DDR            -> LHSADVANCE
                                 OTHERS          @OTH            -> LHSADVANCE
                                 LTD CO CHARGES  @LTD            -> LHSADVANCE
                                 MUNSHIYANA      @MUN            -> LHSADVANCE
                                 COLLECTION      @CCL            -> LHSADVANCE
                                 DIESEL ADVANCE  @ADL            removed
                                 Toll charges    @TOC            removed

  Deleting a template detail row does not touch charges already saved against an
  LHS: TBL_LHS_CHARGES points at TBL_CHRG_HEAD directly. It only changes which
  rows a NEW LHS starts with.

  Two things worth knowing before running it:

  * @ADL (DIESEL ADVANCE) and @TOC (Toll charges) end up on no LHS template at
    all, which is how live is set up. The LHS rate master in both databases does
    carry a @ADL rate, and that rate currently has nowhere to land - in live it
    is dropped the same way. If DIESEL ADVANCE should behave as an advance here,
    add it to the LHSADVANCE template instead of leaving it off.
  * The BALANCE formula keeps referring to @CCL, @DDR, @OTH, @LTD, @MUN and @ADL
    even though those are no longer LHS rows. That is exactly how live stores it,
    and both clients compute the balance themselves (expense - advance - TDS)
    rather than from this formula.

  Safe to re-run.
==============================================================================*/

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @nLhsTemplate int;

SELECT TOP (1) @nLhsTemplate = row_id
FROM   dbo.TBL_CHRG_TMPL_DEF
WHERE  UPPER(tml_id) = 'LHS';

IF @nLhsTemplate IS NULL
BEGIN
    RAISERROR ('There is no LHS charge template in this database.', 16, 1);
    RETURN;
END

IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CHRG_TMPL_DEF WHERE UPPER(tml_id) = 'LHSADVANCE')
BEGIN
    RAISERROR ('The LHSADVANCE template does not exist yet. Run lgt_seed_lhsadvance_charge_template.sql first, otherwise these heads would be removed with nowhere to go.', 16, 1);
    RETURN;
END

BEGIN TRANSACTION;

    DELETE  d
    FROM    dbo.TBL_CHRG_TMPL_DET d
    JOIN    dbo.TBL_CHRG_HEAD     c ON c.row_id = d.chrg_tmpl_det2chrg_head
    WHERE   d.chrg_tmpl_det2chrg_tmpl_def = @nLhsTemplate
      AND   UPPER(LTRIM(RTRIM(c.chrg_code))) IN ('@DDR', '@OTH', '@LTD', '@MUN', '@CCL', '@ADL', '@TOC');

    PRINT CONCAT('Removed ', @@ROWCOUNT, ' head(s) from the LHS template.');

    /* Re-rank the four survivors the way live ranks them. */
    UPDATE  d
    SET     d.[rank] = CASE UPPER(LTRIM(RTRIM(c.chrg_code)))
                            WHEN '@FRT' THEN 1
                            WHEN '@ADV' THEN 2
                            WHEN '@TDS' THEN 4
                            WHEN '@BAL' THEN 5
                       END
    FROM    dbo.TBL_CHRG_TMPL_DET d
    JOIN    dbo.TBL_CHRG_HEAD     c ON c.row_id = d.chrg_tmpl_det2chrg_head
    WHERE   d.chrg_tmpl_det2chrg_tmpl_def = @nLhsTemplate
      AND   UPPER(LTRIM(RTRIM(c.chrg_code))) IN ('@FRT', '@ADV', '@TDS', '@BAL');

COMMIT TRANSACTION;

/*----------------------------------------------------------------- verify   */
SELECT  f.tml_id      AS template,
        d.[rank]      AS rank_no,
        c.chrg_code   AS code,
        c.title       AS charge_head,
        d.entry_type,
        ISNULL(d.formula, '') AS formula
FROM    dbo.TBL_CHRG_TMPL_DET d
JOIN    dbo.TBL_CHRG_TMPL_DEF f ON f.row_id = d.chrg_tmpl_det2chrg_tmpl_def
JOIN    dbo.TBL_CHRG_HEAD     c ON c.row_id = d.chrg_tmpl_det2chrg_head
WHERE   UPPER(f.tml_id) IN ('LHS', 'LHSADVANCE')
ORDER BY f.tml_id, d.[rank];
