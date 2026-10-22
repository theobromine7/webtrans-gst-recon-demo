
-- lgt_sp_SelectPendingforbillingPartybulk 200,'%%','%%',''
CREATE or Alter procedure lgt_sp_SelectPendingforbillingPartybulk
    @nTopRows INT   ,                               
    @sUserSearchText VARCHAR(30) = NULL,                 
    @sUmbrellaSearchText VARCHAR(30) = NULL,             
    @sExcludeRowIds VARCHAR(2000) = NULL
	,@sLoginBranchRowId int =null
	AS  
BEGIN  
IF (@nTopRows =200)  
BEGIN  
SET @nTopRows=1000;  
END; 


SET NOCOUNT ON;
DECLARE @ExcludedIds TABLE (row_id INT);  
    IF @sExcludeRowIds IS NOT NULL AND @sExcludeRowIds <> ''  
    BEGIN  
        INSERT INTO @ExcludedIds (row_id)  
        SELECT TRY_CAST(value AS INT)   
        FROM STRING_SPLIT(@sExcludeRowIds, ',')  
        WHERE ISNUMERIC(value) = 1;  
    End  

		select  top 200
		bcst.row_id as Code,
		bcst.cust_name as Text
		from 
		TBL_BUS_CUST bcst
		where 
		(@sUserSearchText IS NULL OR bcst.cust_name LIKE @sUserSearchText + '%') AND  
        (@sUmbrellaSearchText IS NULL OR bcst.cust_name LIKE @sUmbrellaSearchText + '%') And
		(bcst.row_id NOT IN (SELECT row_id FROM @ExcludedIds))
		End


go