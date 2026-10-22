
  --select * from TBL_APP_LIST_ELM  where list_elm2app_list = 998435585
  --select * from TBL_APP_LIST where list_ref = 'DOCUMENT_TYPE',TN52E8267
   --select * from TBL_DOCUMENT_TYPES
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getFuelEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getFuelEntityGraph;
end

go 
-- lgt_sp_getFuelEntityGraph 2059   select * from tbl_fuel_details order by row_id desc
    
 

-- lgt_sp_getFuelEntityGraph 2059   select * from tbl_fuel_details order by row_id desc
Create procedure [dbo].[lgt_sp_getFuelEntityGraph] (                    
 @nEntityRowId int 
)                    
as                        
begin try                        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
         
 select 
 fd.row_id,
 fd.fuel_id,
fd.vehicle2vehicle as Vehicle_Code,
isnull((select rto_no from TBL_VEHICLE_MASTER vm where vm.row_id=fd.vehicle2vehicle),'') as Vehicle_Text,
fd.fuel_date,
fd.trip_id2trip_head,
fd.lhs_id2lhs_head,
fd.fuel_type2app_elm as FuelType_Code,
isnull((select name from TBL_APP_LIST_ELM al where al.row_id=fd.fuel_type2app_elm),'') as FuelType_Text,
fd.vendor2bus_cust as Vendor_Code,
isnull((select cust_name from TBL_BUS_CUST bc where bc.row_id=fd.vendor2bus_cust),'') as Vendor_Text,
fd.openodo_meter,
fd.closedoldodo_meter,
fd.vendor2bus_cust,
fd.liter,
fd.rate,
fd.total_amount,
fd.ref_no,
fd.payment_method2app_elm as  PaymentMethod_Code,
isnull((select name from TBL_APP_LIST_ELM alp where alp.row_id=fd.payment_method2app_elm),'') as PaymentMethod_Text,
fd.[ledger] as BankLedger_Code,
isnull((select sub_name from TBL_LEDGERS L where L.row_id = fd.[ledger]),'') as BankLedger_Text,
fd.cash_trans_no,
fd.cash_trans_date,
COALESCE(fd.Doc_Type2app_list, fd.doc_type2app_elm) as DocType_Code,
CASE
        WHEN lhs2.row_id IS NOT NULL THEN 'LHS'
        WHEN fm.row_id IS NOT NULL THEN 'FIRSTMILE'
        WHEN ts.row_id IS NOT NULL THEN 'DRS'
        ELSE ISNULL(COALESCE(appNew.name, app.name), '')
END as DocType_Text,
COALESCE(fd.Doc_Id, fd.doc_no) as DocNo_Code,

    CASE 
            WHEN lhs2.row_id IS NOT NULL THEN lhs2.lhs_no
            WHEN fm.row_id IS NOT NULL THEN fm.firstmile_no
            WHEN ts.row_id IS NOT NULL THEN ts.temposheet_no
            ELSE NULL
        END AS DocNo_Text,

  -- select * from tbl_driver_master
fd.driver2driver as Driver_Code,
ISNULL(COALESCE(emp.name, dr.[name], trip.driver_name), '') as Driver_Text,
fd.status2app_elm

 from tbl_fuel_details fd

 LEFT JOIN TBL_APP_LIST_ELM appNew ON appNew.row_id = fd.Doc_Type2app_list
 LEFT JOIN TBL_APP_LIST_ELM app  ON app.row_id = fd.doc_type2app_elm
 LEFT JOIN TBL_LHS_HEAD lhs2 ON lhs2.row_id = COALESCE(fd.Doc_Id, fd.doc_no)
 LEFT JOIN TBL_FIRSTMILE_HEAD fm ON fm.row_id = COALESCE(fd.Doc_Id, fd.doc_no)
 LEFT JOIN TBL_TEMPOSHEET_HEAD ts ON ts.row_id = COALESCE(fd.Doc_Id, fd.doc_no)
 LEFT JOIN tbl_employee_master emp ON emp.row_id = fd.driver2driver
 LEFT JOIN tbl_driver_master dr ON dr.row_id = fd.driver2driver
 LEFT JOIN tbl_trip trip ON trip.row_id = fd.trip_id2trip_head

  where         
     fd.row_id=   @nEntityRowId    

goto Normal_Exit;                    
                    
Custom_Error_Exit:                    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                    
                    
Normal_Exit:                    
                    
end try                        
begin catch                         
-- select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                    
-- raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                    
end catch;     

 
