 
 IF EXISTS (select 1 from sys.objects where LOWER(name) = LOWER('lgt_sp_selectDriverForFuel') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_selectDriverForFuel;
End
GO
 
 -- lgt_sp_selectDriverForVehicleInspection 100,'%%','%%','',268436333
Create PROCEDURE lgt_sp_selectDriverForFuel   
(  
    @nTopRows INT = 10,                      
    @sUserSearchText VARCHAR(30) = '',                      
    @sUmbrellAsearchText VARCHAR(30) = '',                      
    @sExcludeRowIds VARCHAR(2000) = NULL,                 
    @sLoginBranchRowId INT = 0               
)                      
As                          
BEGIN TRY      
    -- Declare error handling variables  
    DECLARE @sErrMsg NVARCHAR(1000),   
            @nErrServ SMALLINT,   
            @nErrState SMALLINT;  
  
    -- Validate input  
    IF @nTopRows <= 0  
    BEGIN  
       set @nTopRows =500  
    End;  

	--DECLARE 
 --       @nDrivingLicenseRowId INT,
 --       @nPAssportRowId INT;

 --   select @nDrivingLicenseRowId = row_id
 --   from tbl_app_list_elm
 --   where elm_ref = 'DRIVING LICENSE';

 --   select @nPAssportRowId = row_id
 --   from tbl_app_list_elm
 --   where elm_ref = 'PASSPORT';
     SELECT TOP (@nTopRows)
    epm.row_id AS Code,
    epm.name AS Text,
    epm.mobile AS DriverNumber

    --MAX(CASE WHEN ed.doctype2applist = @nDrivingLicenseRowId THEN ed.Doc_No END) AS DrivingLicenseNo,
    --MAX(CASE WHEN ed.doctype2applist = @nPAssportRowId THEN ed.Doc_No END) AS PassportNo,

    --ISNULL(dsa.TotalDShortAmount, 0)
    ---
    --ISNULL(lhs.TotalLhsShortage, 0)
    --AS OpeningAmount

FROM tbl_employee_master epm

LEFT JOIN tbl_employee_documents ed
    ON ed.rowid2employee_mAster = epm.row_id

--LEFT JOIN
--(
--    SELECT driver2drivermaster, SUM(dshortamount) AS TotalDShortAmount
--    FROM tbl_dshort_amount
--    GROUP BY driver2drivermaster
--) dsa
--    ON dsa.driver2drivermaster = epm.row_id

--LEFT JOIN
--(
--    SELECT driver2drivermaster, SUM(d_shortage_amt) AS TotalLhsShortage
--    FROM tbl_lhs_head
--    GROUP BY driver2drivermaster
--) lhs
--    ON lhs.driver2drivermaster = epm.row_id

WHERE epm.name LIKE '%' + @sUserSearchText + '%'
GROUP BY
    epm.row_id,
    epm.name,
    epm.mobile
    --dsa.TotalDShortAmount,
    --lhs.TotalLhsShortage
ORDER BY epm.name;

End TRY                          
BEGIN CATCH                           
    -- Handle errors  
    select @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();  
    THROW @nErrServ, @sErrMsg, @nErrState;  
End CATCH;  