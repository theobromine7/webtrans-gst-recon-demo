

 -- lgt_sp_getcategoryforPartMaster 200,'%','%','','',''
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getcategoryforPartMaster' and type = 'P')
begin
   drop procedure lgt_sp_getcategoryforPartMaster;
end

go
Create procedure lgt_sp_getcategoryforPartMaster
(
  @nTopRows INT,
  @sUserSearchText VARCHAR(30) = '%',  
  @sUmbrellaSearchText VARCHAR(30) = '',   
  @sExcludeRowIds varchar(2000) ,   
  @sLoginBranchRowId INT = 0 , 
  @ExcludeCode VARCHAR(max) = ''
)
as        
begin   
 select top (@nTopRows) 
    cm.row_id as Code,
	cm.category_name as Text
 from  TBL_CATEGORY_MASTER  cm    
 where  
   ( ISNULL(@ExcludeCode, '') = ''
   OR row_id NOT IN (SELECT TRY_CAST(items AS INT) 
   FROM dbo.Split_01(@ExcludeCode, ',')WHERE ISNUMERIC(items) = 1))
   and
   (@sUserSearchText = '%' OR   
    cm.category_name like @sUserSearchText
 )  
 order by cm.row_id desc;        
end;  
GO


