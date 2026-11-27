# A3-PROD diagnostics — capture the ORM "Ambiguous column name" query

Extended Events session that records the **exact statement** behind any
`Ambiguous column name` (209) or `Invalid column name` (207) error in `WEBTRANS_A3`,
so we can see the real ORM-generated query ("Error in 'Base'") and decide remove-column vs. qualify.

Status: **created, running, armed, ring buffer cleared** (set up 2026-11-26 on 103.91.246.109).

| Script | Use |
|---|---|
| `xe_capture_setup.sql` | create + start the session (already done; re-run to reset) |
| `xe_capture_read.sql` | dump what's been captured (time, error_number, message, app, user, host, spid, **sql_text**) |
| `xe_capture_teardown.sql` | stop + drop the session when finished |

Proven working: a deliberate `SELECT row_id FROM tbl_address a CROSS JOIN tbl_bus_cust b` was captured
verbatim with its `Ambiguous column name 'row_id'` error.

## How to get the real failing query

The error only fires when the backend is deployed **and** the app runs the ORM load **and** the
ambiguous column exists on both tables. So:

1. Keep this session running.
2. Do a controlled app test against `WEBTRANS_A3` that reproduces the CN load. Two ways:
   - **Fixed package** (recommended): deploy `01→13` (with the 6 bus_cust columns skipped) and test the
     CN pages. If nothing is captured, the ambiguity is resolved. If a *new* 207/209 appears, read it.
   - **Force the original failure** for root-cause: deploy, then re-add the column
     (`alter table tbl_bus_cust add address2state int null;`), run the CN load once, read the capture,
     then revert. This shows the exact ORM join/SELECT that goes ambiguous.
3. Run `xe_capture_read.sql` and copy the `sql_text` of the captured 209 — that is the ORM query to fix.
4. When done, run `xe_capture_teardown.sql` (the session is a permanent server object until dropped).

Note: `startup_state = on`, so it survives a SQL Server restart — remember the teardown.
