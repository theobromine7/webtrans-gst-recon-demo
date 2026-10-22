  
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectChallenNo') and type = 'P')
begin
   drop procedure lgt_sp_SelectChallenNo;
end
go

create PROCEDURE lgt_sp_SelectChallenNo       
(      
    @nTopRows INT = 200,                   -- default to 200 rows (not used for OFFSET)      
    @sUserSearchText VARCHAR(30) = '%',    -- default: match all      
    @sUmbrellaSearchText VARCHAR(30) = NULL,      
    @sExcludeRowIds VARCHAR(2000) = NULL ,  
 @LoginBranch  int,  
 @ExcludeChallen VARCHAR(MAX) = NULL  
)   
  
AS      
BEGIN TRY      
    SELECT      
        row_id AS Code,      
        challen_id AS Text ,  
  --cast(create_dt as datetime2) AS InvoiceDate,  
  CONVERT(varchar(33), create_dt, 126) AS InvoiceDate,
  chal_for2bus_cust AS BillingParty_Code,  
  (Select cust_name from tbl_bus_cust where row_id = chal_for2bus_cust) as BillingParty_Text,  
  total_amount AS InvoiceValue,  
  CONVERT(varchar(10), create_dt, 105) AS LrCreatedDate  
    
    FROM  tbl_challen_head_sales     
    WHERE  chal_sale_sub_type = 'CR' and (challen_id LIKE @sUserSearchText + '%' ) and  
 --bill_fwd_status2app_list is NULL  
      -- (@sExcludeRowIds IS NULL OR row_id NOT IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@sExcludeRowIds, ',')))    
    --and bill_fwd_status2app_list IS NULL          --AND (         --    @sExcludeRowIds IS NULL          --    OR row_id NOT IN (         --        SELECT TRY_CAST(value AS INT)          --        FROM STRING_SPLIT(@sExcludeRowIds, ',')         --    ) 
        --)  
    (             ISNULL(@ExcludeChallen, '') = ''             OR row_id NOT IN (                 SELECT TRY_CAST(value AS INT)                 FROM STRING_SPLIT(@ExcludeChallen, ',')             )         )  
  --and @LoginBranch = bill_currunt_branch  
    ORDER BY challen_id  ;    
   -- return next 15 rows (26–40)    
END TRY      
BEGIN CATCH      
    DECLARE @ErrMsg NVARCHAR(1000), @ErrSeverity SMALLINT, @ErrState SMALLINT;      
    SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY(), @ErrState = ERROR_STATE();      
    RAISERROR (@ErrMsg, @ErrSeverity, @ErrState) WITH NOWAIT;      
END CATCH    
  
  