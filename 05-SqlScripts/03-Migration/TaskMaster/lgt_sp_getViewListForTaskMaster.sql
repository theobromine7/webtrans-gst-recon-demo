
--  select * from TBL_TASK_MASTER
--  EXEC lgt_sp_getViewListForTaskMaster   '','',268436333,268435552,'%%'
--  EXEC lgt_sp_getViewListForTaskMaster  '2025-11-19','2025-11-26',268436333,268435552,'%%'


if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getViewListForTaskMaster') and type = 'P')
begin
 drop procedure lgt_sp_getViewListForTaskMaster;
end
go

CREATE PROCEDURE [dbo].[lgt_sp_getViewListForTaskMaster]
(   
   -- @FromDate datetime,
	--@ToDate datetime,
	@nLoginBranch INT , 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText VARCHAR(30)
)

AS
BEGIN
   SELECT	
	    
	TM.row_id ,	 
	isnull(TM.title,'') as 'Title',
	ISNULL(TM.[description],'') AS [Description],
	ISNULL(TM.[hours],'') AS [Hours],
	ISNULL(TM.cost,'') AS Cost
	--ISNULL(ST.[description],'') AS [Description],
	--ISNULL(ST.[hours],'') AS [Hours],
	--ISNULL(ST.cost,'') AS Cost

 FROM TBL_TASK_MASTER TM
	
	--LEFT JOIN TBL_SUB_TASK ST with (nolock) ON ST.sub2taskMaster = TM.row_id
	  WHERE 
 
   1 = CASE  
            WHEN TM.title LIKE  @sUmbrellaSearchText THEN 1  
            
            ELSE 0  
        END
		and  TM.createdby_branch = @nLoginBranch
       --AND (@FromDate IS NULL   OR  TM.create_date >= @FromDate)
       -- AND (@ToDate IS NULL  OR  TM.create_date < DATEADD(DAY, 1, @ToDate))
    ORDER BY TM.row_id DESC;

     
    PRINT('Data fetched')
END

