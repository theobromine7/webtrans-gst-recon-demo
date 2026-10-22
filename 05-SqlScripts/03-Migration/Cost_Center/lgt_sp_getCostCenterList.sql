--lgt_sp_getCostCenterList '','','','','',''
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getCostCenterList' and type = 'P')
begin
   drop procedure lgt_sp_getCostCenterList;
end

go
create PROCEDURE lgt_sp_getCostCenterList (
 @FromDate DATE = null,                                                                                                                        
 @ToDate DATE = null,   
 @nLoginBranch INT,  
 @nLoginUser int , 
 @sUmbrellaSearchText VARCHAR(30) ,   
 @lIsShowOpenReceiptList BIT = null
)
AS
BEGIN

  SELECT TOP 1000 
    c.row_id AS RowId,
	isnull(c.name,'') as Name, 
	isnull(ct.category ,'')as [Cost Center Category]


  FROM TBL_COST_CENTERS c
  left join TBL_COST_CATEGORY ct on ct.row_id = c.center2cost_category 

  WHERE (c.name LIKE '%' + @sUmbrellaSearchText + '%')


  -- Add more OR conditions for other searchable columns if needed
  ORDER BY c.row_id DESC;
END;
GO



