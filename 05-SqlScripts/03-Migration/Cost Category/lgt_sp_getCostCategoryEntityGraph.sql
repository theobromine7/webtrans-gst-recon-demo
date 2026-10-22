--lgt_sp_getCostCategoryEntityGraph  268435462
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getCostCategoryEntityGraph' and type = 'P')
begin
   drop procedure lgt_sp_getCostCategoryEntityGraph;
end

go

  create PROCEDURE lgt_sp_getCostCategoryEntityGraph
    @nEntityRowId INT

AS
BEGIN
   
    SELECT 
        c.row_id,
		c.category
		

    FROM TBL_COST_CATEGORY c
    WHERE c.row_id = @nEntityRowId;

   
END;
GO








