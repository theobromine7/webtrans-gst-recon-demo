TRACKING STORED PROCEDURES - CORRECTED PACKAGE

Deploy the seven SQL files in this folder to the target WebTrans database.
Each script drops and recreates only its named tracking procedure.

Included procedures:
1. lgt_sp_tracking
2. lgt_sp_BillTracking
3. lgt_sp_Lhs_Tracking
4. lgt_sp_Gdm_Tracking
5. lgt_sp_Lar_Tracking
6. lgt_sp_tracking_firstmile (file: lgt_sp_FirstMile_Tracking.sql)
7. lgt_sp_DRS_Tracking

Important corrections:
- LR tracking resolves Regular LHS through TBL_LHS_DET.
- LR tracking resolves FTL LHS through TBL_GDM_HEAD.gdm2lhs_headftl.
- GDM remains visible even when no LHS is linked.
- GDM hyperlink authorization uses gdm_create2branch (the GDM creation branch).
- LAR authorization uses lar_unloaded2branch (the unload/receive branch).
- Every hyperlink result includes document-specific branch row-id/name metadata.
- LHS rows expose lhs_type_ref so the UI opens Regular, FTL, or Fleet entry correctly.
- GDM tracking returns its related LAR result set.

DYNAMIC GRID COLUMN RULE
- Each tracking grid binds directly to its stored-procedure result set.
- The SELECT column order is the grid column order.
- Comment/remove a SELECT column to hide it from the grid.
- Use stable_field__Display Caption as the SQL alias when changing a caption
  without breaking hyperlinks. Example:
    lhs.lhs_no AS [lhs_no__LHS No]
    lhs.lhs_no AS [lhs_no__Lorry No]

Before production deployment, run the scripts in a test database and verify one
Regular LHS, one FTL LHS, and one cross-branch LAR example.
