
 -- lgt_sp_getEntityGraphForTaskMaster 2003
--exec lgt_sp_getEntityGraphForTaskMaster  @nEntityRowId=-1

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphForTaskMaster') and type = 'P')
begin
   drop procedure lgt_sp_getEntityGraphForTaskMaster;
end

go
create PROCEDURE lgt_sp_getEntityGraphForTaskMaster 
(
    @nEntityRowId INT
)
AS
BEGIN
   SELECT	
	    
	TM.row_id ,	 
	TM.title,
	TM.[description],
	TM.[hours],
	TM.cost

 FROM TBL_TASK_MASTER TM

    WHERE TM.row_id = @nEntityRowId

 SELECT	
	    
	ST.row_id ,	 
	ST.sub2taskMaster,
	ST.[description],
	ST.[hours],
	ST.cost

 FROM TBL_SUB_TASK ST

    WHERE ST.sub2taskMaster = @nEntityRowId

	 PRINT('Data fetched')
END


