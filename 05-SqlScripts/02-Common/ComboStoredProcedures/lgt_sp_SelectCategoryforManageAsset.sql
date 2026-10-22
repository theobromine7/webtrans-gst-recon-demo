

 
 -- lgt_sp_SelectCategoryforManageAsset 200,'%','%','','',''
 if exists(select 1 from s_combo_dialog_config where lower(id) = lower('lgt_sp_SelectCategoryforManageAsset') and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) =  lower('lgt_sp_SelectCategoryforManageAsset') and version = 0;
end

go
Create procedure lgt_sp_SelectCategoryforManageAsset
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
   FROM dbo.Split(@ExcludeCode, ',')WHERE ISNUMERIC(items) = 1))
   and
   (@sUserSearchText = '%' OR   
    cm.category_name like @sUserSearchText
 )  
 order by cm.row_id desc;        
end;  
GO


