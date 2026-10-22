
--lgt_sp_Category_list '','','','','',''
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_Category_list' and type = 'P')
begin
   drop procedure lgt_sp_Category_list;
end

go
create procedure lgt_sp_Category_list (
 @FromDate DATE = null,                                                                                                                        
 @ToDate DATE = null,   
 @nLoginBranch INT,  
 @nLoginUser int , 
 @sUmbrellaSearchText VARCHAR(30) ,   
 @lIsShowOpenReceiptList BIT = null)
 as 
 begin
 select top 1000
 ca.row_id as RowId,
 ISNULL(ca.category_name,'') as [Category Name],
 --ISNULL(ca.category2ledger,'')as Ledger,
 ISNULL((select sub_name from TBL_LEDGERS l where l.row_id=ca.category2ledger),'') as Ledger,
 ISNULL(ca.description,'') as Discription
 --ISNULL(ca.category2busproc_app_list_elm,'')as  [Business purpose ]

 from TBL_CATEGORY_MASTER ca    
 
  WHERE (ca.category_name LIKE '%' + @sUmbrellaSearchText + '%') ORDER BY ca.row_id DESC 
   RETURN; 
 end;
 go