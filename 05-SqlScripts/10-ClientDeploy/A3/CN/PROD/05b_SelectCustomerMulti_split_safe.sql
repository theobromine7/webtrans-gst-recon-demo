/* [A3-PROD] lgt_sp_SelectCustomerMulti - production-safe variant.

   Background: on A3 production dbo.Split is an inline TVF returning (ID, Data) and the legacy
   web app depends on it. The Angular/Ionic build of this SP (in 05) reads dbo.Split(...).items,
   which only exists on the app's own Split (returns Items). 05 is patched NOT to replace
   production's Split, so this SP must not depend on it.

   This variant uses dbo.fn_String_To_Table (byte-identical on A3 UAT and A3 production, returns
   [Val]) and plain CAST guarded by a digits-only test, so it is correct at compatibility level 100
   (no STRING_SPLIT, no TRY_CAST) and independent of whichever Split the database has.

   Run AFTER 05. Idempotent. Run with sqlcmd -I. */
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectCustomerMulti') is not null drop procedure dbo.[lgt_sp_SelectCustomerMulti];
go
CREATE procedure [dbo].[lgt_sp_SelectCustomerMulti]
(
 @nTopRows int,
 @sUserSearchText varchar(30),
 @sUmbrellaSearchText varchar(30),
 @sExcludeRowIds varchar(2000) ,
 @LoginUserRowId  int =0 ,
 @ExcludeCode VARCHAR(max) = ''
)
as
begin try
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
   declare @CustRowId int;
  select @CustRowId= row_id from TBL_APP_LIST_ELM where name like '%Corporate Customer%'
	  select  a.row_id as Code, a.cust_name as Text from tbl_bus_cust a
	  where  a.row_id in (select warehouse2bus_cust from tbl_warehouseStock) and a.bc_type2app_elm = @CustRowId
	      and (
            ISNULL(@ExcludeCode, '') = ''
            OR a.row_id NOT IN (
                -- [A3-PROD] was: SELECT TRY_CAST(items AS INT) FROM dbo.Split(@ExcludeCode, ',') WHERE ISNUMERIC(items)=1
                SELECT CAST(Val AS INT) FROM dbo.fn_String_To_Table(@ExcludeCode, ',', 1)
                WHERE Val <> '' AND Val NOT LIKE '%[^0-9]%'
            )
        )
        AND a.cust_name LIKE @sUserSearchText
    ORDER BY a.cust_name;

goto Normal_Exit;

Custom_Error_Exit:
 raiserror (@sCustomErrMsg, 0, 0) with nowait;

Normal_Exit:

end try
begin catch
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;
go
