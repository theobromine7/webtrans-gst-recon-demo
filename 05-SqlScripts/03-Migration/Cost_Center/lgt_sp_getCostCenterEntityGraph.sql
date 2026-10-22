--lgt_sp_getCostCenterEntityGraph 
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getCostCenterEntityGraph' and type = 'P')
begin
   drop procedure lgt_sp_getCostCenterEntityGraph;
end

go

--lgt_sp_getCostCenterEntityGraph 268435799
  create PROCEDURE lgt_sp_getCostCenterEntityGraph
    @nEntityRowId INT

AS
BEGIN
    
    SELECT 
        c.row_id,
		c.name,
		c.center2cost_category as CostCategory_Code,
		ct.category as CostCategory_Text
		

    FROM TBL_COST_CENTERS c
	left join TBL_COST_CATEGORY ct on ct.row_id = c.center2cost_category
    WHERE c.row_id = @nEntityRowId;

   
END;
GO








