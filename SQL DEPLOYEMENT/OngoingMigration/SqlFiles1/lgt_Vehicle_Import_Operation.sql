


     IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_Vehicle_Import_Operation') AND type = 'P')
     BEGIN
         DROP PROCEDURE lgt_Vehicle_Import_Operation;
     END
     GO
                    
     CREATE PROCEDURE lgt_Vehicle_Import_Operation
         @jsonData NVARCHAR(MAX)
     AS
     BEGIN
         SET NOCOUNT ON;
         
         DECLARE @DefaultVehicleStatus INT;  

		 select @DefaultVehicleStatus = row_id from TBL_APP_LIST_ELM where [name] = 'ACTIVE'		
     
         DECLARE @InsertTemp TABLE (
             VehicleNo NVARCHAR(100),
             VendorName NVARCHAR(100),
             VehicleType NVARCHAR(100),
             Nature NVARCHAR(100), 
             VehicleTypeID INT NULL, 
             VendorID INT NULL, 
             NatureID INT NULL,   
             Reason NVARCHAR(MAX) NULL
         );         
      
         INSERT INTO @InsertTemp (
             VehicleNo, VendorName, VehicleType, Nature
         )
         SELECT
             [Vehicle No], 
             [Vendor Name], 
             [Vehicle Type], 
             Nature
         FROM OPENJSON(@jsonData)
         WITH (
             "Vehicle No" NVARCHAR(100) N'$."Vehicle No"',
             "Vendor Name" NVARCHAR(100) N'$."Vendor Name"',
             "Vehicle Type" NVARCHAR(100) N'$."Vehicle Type"',
             Nature NVARCHAR(100) '$.Nature'
         )
         WHERE [Vehicle No] IS NOT NULL AND [Vehicle No] <> '';
         
         
         UPDATE @InsertTemp
         SET 
            VendorName = NULLIF(LTRIM(RTRIM(VendorName)), ''),
            VehicleType = NULLIF(LTRIM(RTRIM(VehicleType)), ''),
            Nature = NULLIF(LTRIM(RTRIM(Nature)), '');
         
        
         DECLARE @NewVehicleTypes TABLE (
             type_id NVARCHAR(100) UNIQUE
         );
         
         INSERT INTO @NewVehicleTypes (type_id)
         SELECT DISTINCT temp.VehicleType
         FROM @InsertTemp temp
         LEFT JOIN tbl_vehicle_type vtype ON temp.VehicleType = vtype.type_id
         WHERE temp.VehicleType IS NOT NULL 
         AND vtype.type_id IS NULL; 
         
         INSERT INTO tbl_vehicle_type (
             row_id,
             type_id,
             vehicle_status2app_elm
         )
         SELECT
             NEXT VALUE FOR seq_vehicle_type,
             type_id,
             @DefaultVehicleStatus
         FROM @NewVehicleTypes;
         

         -- A. Update VehicleTypeID

         UPDATE temp
         SET temp.VehicleTypeID = vtype.row_id
         FROM @InsertTemp temp
         INNER JOIN tbl_vehicle_type vtype ON temp.VehicleType = vtype.type_id
         WHERE temp.VehicleType IS NOT NULL; 
         
         -- B. Update VendorID and Validate Vendor Existence

         UPDATE temp
         SET temp.VendorID = bsc.row_id
         FROM @InsertTemp temp
         INNER JOIN tbl_bus_cust bsc ON temp.VendorName = bsc.cust_name
         WHERE temp.VendorName IS NOT NULL; 
         
         -- C. LOOKUP AND ASSIGN NatureID from tbl_app_list_elm

         UPDATE temp
         SET temp.NatureID = app.row_id
         FROM @InsertTemp temp
         INNER JOIN tbl_app_list_elm app ON temp.Nature = app.[name] 
         WHERE temp.Nature IS NOT NULL;		
         
         -- D. Check for Non-Existent Vendors AND NULL/Empty VendorName and mark as failure

         UPDATE temp
         SET 
             temp.Reason = ISNULL(temp.Reason, '') + 
                             CASE 
                                 WHEN temp.VendorName IS NULL THEN 'Vendor Name is empty or missing. '
                                 WHEN temp.VendorID IS NULL THEN 'Vendor Name (' + temp.VendorName + ') does not exists. '
                                 ELSE ''
                             END
         FROM @InsertTemp temp
         WHERE temp.VendorID IS NULL; 
         
         -- E. VALIDATION: Check for Non-Existent Nature in tbl_app_list_elm
         UPDATE temp
         SET 
             temp.Reason = ISNULL(temp.Reason, '') + 'Vehicle Nature (' + temp.Nature + ') does not exists. '
         FROM @InsertTemp temp
         WHERE temp.Nature IS NOT NULL
           AND temp.NatureID IS NULL; 
         
         -- F. Validation 1: VehicleNo already exists in tbl_vehicle_master
         UPDATE temp
         SET 
             temp.Reason = ISNULL(temp.Reason, '') + 'Vehicle No. (' + temp.VehicleNo + ') already exists. '
         FROM @InsertTemp temp
         INNER JOIN tbl_vehicle_master vm ON temp.VehicleNo = vm.rto_no
         WHERE temp.VehicleNo IS NOT NULL 
         AND temp.Reason IS NULL; 
         
         -- G. Validation 2: VehicleTypeID is NULL 
         UPDATE temp
         SET
             temp.Reason = ISNULL(temp.Reason, '') + 'Vehicle Type is empty or invalid. '
         FROM @InsertTemp temp
         WHERE temp.VehicleTypeID IS NULL; 
         
     
         INSERT INTO tbl_vehicle_master (
             row_id,
             rto_no,
             veh_vendor2account,
             vehicle2vehicle_type, 
             vehicle_ownership2app_elm, 
             createdate
         )
         SELECT
             NEXT VALUE FOR seq_VEHICLE, 
             VehicleNo,
             VendorID, 
             VehicleTypeID, 
             NatureID,
             GETDATE()
         FROM @InsertTemp
         WHERE Reason IS NULL; 
         
    
         SELECT 
             Reason, 
             VehicleNo,     
             VendorName,
			 Nature

         FROM @InsertTemp
         WHERE Reason IS NOT NULL;
     END;
     GO
     