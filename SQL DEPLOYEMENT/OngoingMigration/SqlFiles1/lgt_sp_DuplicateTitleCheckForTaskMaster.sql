
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_DuplicateTitleCheckForTaskMaster') and type = 'P')
begin
 drop procedure lgt_sp_DuplicateTitleCheckForTaskMaster;
end
go

CREATE PROCEDURE [dbo].[lgt_sp_DuplicateTitleCheckForTaskMaster]
(   
   @Title  VARCHAR(50),
   @RowId INT
)
AS
BEGIN

   SELECT COUNT(1)
    FROM TBL_TASK_MASTER
    WHERE title = @Title
      AND row_id <> ISNULL(@RowId, -1)

  
END

GO