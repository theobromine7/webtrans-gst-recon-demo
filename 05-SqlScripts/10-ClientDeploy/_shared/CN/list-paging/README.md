# CN List / Short GC List: Open tab without date range, loaded page by page (2026-10-27)

## Behaviour (app, all clients)

- **Open tab:** on load it ignores the date range and shows the newest 200 open CNs (the SP's existing
  2023-01-01 floor still applies). Scrolling to the end loads the next 200, until a page comes back short.
  The date card reads "All dates" with an **All** chip selected. If the user picks a range or a chip
  (Today / 7 Days / 30 Days) on Open, Open is filtered by it; **All** goes back to the undated list.
- **Closed tab:** always filtered by the date range (default 7 days), as before; also pages on scroll.
- Search works with both. Tab counts follow the same rule (and still show "200+" for a full page).

Open "all dates" is large on some DBs, which is why it is paged: open CNs at the busiest branch are
Swayambhu Bhiwandi 122,511 (25,117 since 2023), Onkar Chakan 74,707 (10,520), A3 Pune 2,975,
NCC Ranjangaon 957, CTS Surat Saroli 673. Most are old legacy LRs that never reached a closed status.

## SP `lgt_sp_lr_getSearchBrowseResult` (all 5 DBs; applied 2026-10-27)

`<CLIENT>_lr_getSearchBrowseResult_paging.sql` is generated from that DB's live definition. Changes only:
- `@dFromDate` / `@dToDate` default to null (the app leaves them out on the undated Open tab).
- `@nBeforeRowId int = null` (new): only rows with a smaller row_id, i.e. the next page; the app passes
  the smallest RowId it has (rows are row_id desc).
- `@nPageSize int = 200` (new, 1..1000) replaces the fixed `TOP 200`; the `#T_LR_ID` row-id pre-select
  takes one page too (it already ordered by row_id desc).

Called without the new parameters (dates passed, as every existing caller does) it returns the same rows
as before: verified on each DB before applying (Open and Closed, 30-day range, same row ids), and the
Open paging returned page 1 = 200, page 2 = 200, no overlap.

## App files

- `shared/list-date-range.component.ts` - `allMode` ("All dates") and `showAll` (All chip)
- `shared/list-filter-bar.component.ts`, `shared/list-header.component.ts` - pass `dateAll` / `dateShowAll`
- `CN/cnlist/cnlist.page.ts|html`, `ShortGC/short-gclist/short-gclist.page.ts|html` - Open date rule,
  `ion-infinite-scroll` + `onLoadMore` (nBeforeRowId), `nPageSize`
