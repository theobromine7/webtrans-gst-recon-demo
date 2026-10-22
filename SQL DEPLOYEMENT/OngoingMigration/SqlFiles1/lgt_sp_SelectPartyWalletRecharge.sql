if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectPartyWalletRecharge') and type = 'P')
	drop procedure lgt_sp_SelectPartyWalletRecharge;

go	
--select * from TBL_APP_LIST_ELM where  name like '%corp%'
--select * from TBL_BUS_CUST where  bc_type2app_elm=268435515 and  row_id  in (268964862,2563285)
--select * from TBL_BUS_CUST where cust_name like '%R N ROLLING SHUFTER%'

--lgt_sp_SelectParty 200,'%%','%%',''
CREATE procedure lgt_sp_SelectPartyWalletRecharge 
    @nTopRows INT   ,                                   -- limit number of rows
    @sUserSearchText VARCHAR(30) = NULL,                -- filter on cust_name
    @sUmbrellaSearchText VARCHAR(30) = NULL,            -- filter on billing party name
    @sExcludeRowIds VARCHAR(2000) = NULL               -- comma-separated row_ids to exclude
	 ,@LoginUserid int  
AS
BEGIN
IF (@nTopRows =200)
BEGIN
SET @nTopRows=999;
END;

    SET NOCOUNT ON;

    -- Split @sExcludeRowIds into a table variable (assumes SQL Server 2016+ STRING_SPLIT)
    DECLARE @ExcludedIds TABLE (row_id INT);
    IF @sExcludeRowIds IS NOT NULL AND @sExcludeRowIds <> ''
    BEGIN
        INSERT INTO @ExcludedIds (row_id)
        SELECT TRY_CAST(value AS INT) 
        FROM STRING_SPLIT(@sExcludeRowIds, ',')
        WHERE ISNUMERIC(value) = 1;
    END

    -- Main query
    SELECT 
	top ( @nTopRows ) 
         A.row_id as Code, 
        A.cust_name as Text, 
        A.bus_cust_id,   
        A.billing_station2branch,                 
        ISNULL(A.phone_nos, '') AS phone_nos, 
        ISNULL(A.cell_no, '') AS cell_no, 
        ISNULL(A.credit_period, '') AS credit_period,                  
        CASE A.is_sbp WHEN 1 THEN 'Yes' ELSE 'No' END AS Is_sbp,
        ISNULL(A.svc_tax_no,'') AS svc_tax_no,
        ISNULL(A.pan,'') AS pan,
        ISNULL(A.tan,'') AS tan,        
        ISNULL(A.is_contract,'') AS is_contract,
        ISNULL(A.iscreditallowed,'') AS iscreditallowed,
        ISNULL(A.cft, '') AS cft,
        ISNULL(A.bus_cust_insurance_by2app_elm, '') AS bus_cust_insurance_by2app_elm,         
        ISNULL(B.name, '') AS Bc_type_app_elm_NAME,                       
        C.name AS Bc_status_app_elm_NAME,                       
        A.bc_type2app_elm, 
        A.bc_status2app_elm,                       
        A.cust_belongs2bus_ac, 
        B.elm_ref, 
        ISNULL(A.sbillingparty2bus_cust, '') AS sbillingparty2bus_cust,         
        ISNULL(E.cust_name, '') AS billingparty2bus_cust,        
        ISNULL(F.name, '') AS Bus_cust_insurance_by,                       
        ISNULL(A.bc2primary_addr, '') AS bc2primary_addr,                          
        ISNULL(dbo.TBL_ADDRESS.row_id, '') AS Expr1,                       
        ISNULL(dbo.TBL_DISTRICT.district_name, '') AS district_name,                       
        ISNULL(primaryAddress.line1, '') AS Expr2, 
        ISNULL(primaryAddress.line2, '') AS Expr3,         
        ISNULL(primaryAddress.pincode, '') AS Expr4, 
        ISNULL(billingAddress.line1, '') AS line1,                       
        ISNULL(billingAddress.line2, '') AS line2, 
        ISNULL(billingAddress.pincode, '') AS pincode,               
        ROW_NUMBER() OVER (ORDER BY A.row_id) AS row_index,    
        CAST(billingAddress.line1 AS VARCHAR(20)) + 
        CAST(billingAddress.line2 AS VARCHAR(20)) + 
        CAST(billingAddress.pincode AS VARCHAR(20)) AS BillingAddr,                       
        CAST(primaryAddress.line1 AS VARCHAR(20)) + 
        CAST(primaryAddress.line2 AS VARCHAR(20)) + 
        CAST(primaryAddress.pincode AS VARCHAR(20)) AS PrimaryAddr,
        A.user_def_id

    FROM dbo.TBL_BUS_CUST AS A 
    LEFT OUTER JOIN dbo.TBL_ADDRESS AS primaryAddress 
        ON A.bc2primary_addr = primaryAddress.row_id 
    LEFT OUTER JOIN dbo.TBL_ADDRESS AS billingAddress 
        ON A.bc_billing2address = billingAddress.row_id                   
    LEFT OUTER JOIN dbo.TBL_APP_LIST_ELM AS B 
        ON A.bc_type2app_elm = B.row_id 
    LEFT OUTER JOIN dbo.TBL_APP_LIST_ELM AS C 
        ON A.bc_status2app_elm = C.row_id 
    LEFT OUTER JOIN dbo.TBL_ADDRESS 
        ON A.bc2primary_addr = dbo.TBL_ADDRESS.row_id 
    LEFT OUTER JOIN dbo.TBL_DISTRICT 
        ON dbo.TBL_ADDRESS.address2district = dbo.TBL_DISTRICT.row_id 
    LEFT OUTER JOIN dbo.TBL_BUS_CUST AS E 
        ON A.sbillingparty2bus_cust = E.row_id 
    LEFT OUTER JOIN dbo.TBL_APP_LIST_ELM AS F 
        ON A.bus_cust_insurance_by2app_elm = F.row_id 
  WHERE 
    (@sUserSearchText IS NULL OR A.cust_name LIKE @sUserSearchText + '%') AND
    (@sUmbrellaSearchText IS NULL OR ISNULL(E.cust_name,'') LIKE @sUmbrellaSearchText + '%') AND
    (NOT EXISTS (SELECT 1 FROM @ExcludedIds ex WHERE ex.row_id = A.row_id) OR @sExcludeRowIds IS NULL) AND
    --A.bc_type2app_elm = 268435514
	A.bc_type2app_elm = (
    SELECT row_id 
    FROM TBL_APP_LIST_ELM 
    WHERE elm_ref = 'FRANCHISE_AGENT'
)
AND A.row_id = (
    SELECT party2bus_cust 
    FROM TBL_USER 
    WHERE row_id = @LoginUserid
)
END
