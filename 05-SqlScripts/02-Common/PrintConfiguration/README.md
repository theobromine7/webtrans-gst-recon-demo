# Print configuration SQL deployment

Run the scripts in this order:

1. `Table/TBl_PRINT_CONFIGURATION.sql`
2. `StoredProcedures/lgt_sp_getPrintConfigurationList.sql`
3. `StoredProcedures/lgt_sp_getPrintConfiguration.sql`
4. `StoredProcedures/lgt_sp_getActivePrintConfiguration.sql`
5. `StoredProcedures/lgt_sp_savePrintConfiguration.sql`
6. `Seed/LGT_LHS_PRINT_DEFAULT.sql`

The table script creates `TBl_PRINT_CONFIGURATION` and upgrades the earlier table names / `client_row_id` design without losing saved templates. Client names are stored in uppercase. `DEFAULT` is the fallback configuration.

The unique index allows these rows together:

- `LGT_LHS_PRINT / CTS / all branches`
- `LGT_LHS_PRINT / SNGT / all branches`

It rejects a second row for the same component, client, and branch scope.
