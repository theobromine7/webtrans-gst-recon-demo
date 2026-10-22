/* 
	Date			: 06-06-2024
	SP Name		: lgt_sp_saveNewVehicle
	Description	: Save new vehicle from transaction pages (tactical save SP ORM save not rushed up as of now)
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_saveNewVehicle' and type = 'P')
begin
   drop procedure lgt_sp_saveNewVehicle;
end

go
create PROCEDURE lgt_sp_saveNewVehicle(
    @sVehiclePocoAsJson nvarchar(max),
    @sNewVehicleObject varchar(500) output,
    @sNewVehicleData varchar(500) output
)	
AS
BEGIN TRY
    DECLARE @sErrMsg VARCHAR(1000), 
            @nErrServ SMALLINT, 
            @nErrState SMALLINT, 
            @sCustomErrMsg VARCHAR(255) = '';   
    DECLARE @oTable TABLE (new_row_id INT); 
    DECLARE @nNewRowId INT = 0, 
            @nRtoNoCount INT = 0, 
            @nActiveRowId INT = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'); 
    DECLARE @nVehicleReadyRowId INT = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','READYFORLOADING');
    DECLARE @sRtnNo VARCHAR(15) = UPPER(CAST(JSON_VALUE(@sVehiclePocoAsJson,'$.RtoNo') AS VARCHAR));	
    DECLARE @sRcNo VARCHAR(100) = CAST(JSON_VALUE(@sVehiclePocoAsJson,'$.RcNo') AS VARCHAR);
    DECLARE @sPanNo VARCHAR(100) = CAST(JSON_VALUE(@sVehiclePocoAsJson,'$.PanNo') AS VARCHAR);
	
    SELECT @nRtoNoCount = COUNT(*) FROM tbl_vehicle_master WHERE UPPER(rto_no) = @sRtnNo;  
    IF (@nRtoNoCount > 0) 
    BEGIN
        SET @sCustomErrMsg = REPLACE('Vehicle with Rto No ''{0}'' alredy exists. New vehicle not saved.','{0}', @sRtnNo);
        SET @nNewRowId = -1;
        GOTO Custom_Error_Exit;
    END;
	
    BEGIN TRANSACTION;
	
    INSERT @oTable(new_row_id) EXEC dbo.jwf_sp_getNewRowId @sObject = 'vehicle_master';
    SELECT TOP 1 @nNewRowId = new_row_id + 1 FROM @oTable;
	
    --INSERT INTO tbl_vehicle_master (
    --    row_id, rto_no, rc_no, pan_no,
    --    vehicle2vehicle_type, vehicle_ownership2app_elm, veh_vendor2account, veh_cond_status2app_elm, 
    --    veh_status2app_list_elm, createdate
    --) VALUES (
    --    @nNewRowId, @sRtnNo, @sRcNo, @sPanNo,
    --    JSON_VALUE(@sVehiclePocoAsJson,'$.VehicleType.Code'),
    --    JSON_VALUE(@sVehiclePocoAsJson,'$.VehicleNature.Code'),
    --    JSON_VALUE(@sVehiclePocoAsJson,'$.VehicleVendor.Code'),
    --    @nActiveRowId, @nVehicleReadyRowId,
    --    GETDATE()
    --);						
	INSERT INTO tbl_vehicle_master (  
        row_id, rto_no, rc_no, pan_no,  
        vehicle2vehicle_type, vehicle_ownership2app_elm, veh_vendor2account, veh_cond_status2app_elm,   
        veh_status2app_list_elm, createdate ,start_reading ,reading_cycle
    ) VALUES (  
        @nNewRowId, @sRtnNo, @sRcNo, @sPanNo,  
        JSON_VALUE(@sVehiclePocoAsJson,'$.VehicleType.Code'),  
        JSON_VALUE(@sVehiclePocoAsJson,'$.VehicleNature.Code'),  
        JSON_VALUE(@sVehiclePocoAsJson,'$.VehicleVendor.Code'),  
        @nActiveRowId, @nVehicleReadyRowId,  
        GETDATE()  
		,0,0
    );   
    COMMIT TRANSACTION;
    GOTO Normal_Exit;

    Custom_Error_Exit:
        SET @sNewVehicleObject = CONCAT(CAST(@nNewRowId AS VARCHAR), ',', @sCustomErrMsg); 			

    Normal_Exit:	
        SELECT @sNewVehicleObject = CONCAT(CAST(row_id AS VARCHAR), ',', rto_no) 
        FROM tbl_vehicle_master WHERE row_id = @nNewRowId;		
		
        SELECT @sNewVehicleData = CONCAT(CAST(b.row_id AS VARCHAR), ',', b.type_id, ',', CAST(c.row_id AS VARCHAR), ',', c.cust_name)		
        FROM tbl_vehicle_master a
        JOIN TBL_VEHICLE_TYPE b ON a.vehicle2vehicle_type = b.row_id 
        JOIN tbl_bus_cust c ON a.veh_vendor2account = c.row_id
        WHERE a.row_id = @nNewRowId;
END TRY
BEGIN CATCH
    SELECT @sErrMsg = CONCAT('SQL error in Vehicle Save SP lgt_sp_saveNewVehicle : ', ERROR_MESSAGE()), 
           @nErrServ = ERROR_SEVERITY(), 
           @nErrState = ERROR_STATE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SET @sNewVehicleObject = CONCAT(CAST(-2 AS VARCHAR), ',', @sErrMsg);
END CATCH;
GO

--create procedure lgt_sp_saveNewVehicle(
--	@sVehiclePocoAsJson nvarchar(max),
--	@sNewVehicleObject varchar(500) output,
--	@sNewVehicleData varchar(500) output
--)	
--as
--begin try
--	declare @sErrMsg as varchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';   
--	declare @oTable table (new_row_id int); 
--	declare @nNewRowId int = 0, @nRtoNoCount int = 0, @nActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'); 
--	declare @nVehicleReadyRowId int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','READYFORLOADING');
--	declare @sRtnNo varchar(15) = upper( cast(json_value(@sVehiclePocoAsJson,'$.RtoNo') as varchar) );	
	
--	select @nRtoNoCount = count(*) from tbl_vehicle_master where upper(rto_no) = @sRtnNo;  
--   if (@nRtoNoCount > 0) begin
--      set @sCustomErrMsg = replace('Vehicle with Rto No ''{0}'' alredy exists. New vehicle not saved.','{0}', @sRtnNo);
--      set @nNewRowId = -1;
--      goto Custom_Error_Exit;
--   end;
	
--	begin transaction;
	
--	insert @oTable(new_row_id) exec dbo.jwf_sp_getNewRowId @sObject = 'vehicle_master';
--	select top 1 @nNewRowId = new_row_id + 1 from @oTable;
	
--	insert into tbl_vehicle_master (
--		row_id,	rto_no, 
--		vehicle2vehicle_type, vehicle_ownership2app_elm, veh_vendor2account, veh_cond_status2app_elm, 
--		veh_status2app_list_elm, createdate
--	) values	(
--		@nNewRowId, @sRtnNo,
--		json_value(@sVehiclePocoAsJson,'$.VehicleType.Code'),
--		json_value(@sVehiclePocoAsJson,'$.VehicleNature.Code'),
--		json_value(@sVehiclePocoAsJson,'$.VehicleVendor.Code'),
--		@nActiveRowId, @nVehicleReadyRowId,
--		getdate()
--	);						
	
--	commit transaction;
	
--	goto Normal_Exit;

--	Custom_Error_Exit:
--		set @sNewVehicleObject = concat(cast(@nNewRowId as varchar), ',', @sCustomErrMsg); 			

--	Normal_Exit:	
--		select @sNewVehicleObject = concat(cast(row_id as varchar), ',', rto_no) from tbl_vehicle_master where row_id = @nNewRowId;		
		
--		select @sNewVehicleData = concat(cast(b.row_id as varchar), ',', b.type_id, ',', cast(c.row_id as varchar), ',', c.cust_name)		
--		from tbl_vehicle_master a, TBL_VEHICLE_TYPE b, tbl_bus_cust c
--		where a.vehicle2vehicle_type = b.row_id 
--		and   a.veh_vendor2account = c.row_id
--		and   a.row_id = @nNewRowId;
--end try
--begin catch
--	 select @sErrMsg = concat('SQL error in Vehicle Save SP lgt_sp_saveNewVehicle : ', error_message()), @nErrServ = error_severity(), @nErrState = error_state();
--	 if @@trancount > 0 rollback transaction;
--	 set @sNewVehicleObject = concat(cast(-2 as varchar), ',', @sErrMsg);
--end catch;   

--go

/*
declare @sResult varchar(100) = '';

exec lgt_sp_saveNewVehicle @sVehiclePocoAsJson = '
{
   "RowId":0,
   "RtoNo":"MH12HN5678",
   "VehicleType":{
      "Code":"9",
      "Text":""
   },
   "VehicleNature":{
      "Code":"268435527",
      "Text":""
   },
   "VehicleVendor":{
      "Code":"368720764",
      "Text":""
   },
   "DataState":{
      "DBAction":0,
      "Valid":false,
      "Filtered":false
   }
}', @sNewVehicleObject = @sResult out;

select @sResult;

go
*/
