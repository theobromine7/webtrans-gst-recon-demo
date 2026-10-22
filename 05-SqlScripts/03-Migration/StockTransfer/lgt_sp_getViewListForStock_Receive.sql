if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getViewListForStock_Receive') and type = 'P') ---lgt_sp_getViewListForStock_Receive '','','268436333',0,'%' ---GODOWN FURSUNGI
begin
 drop procedure lgt_sp_getViewListForStock_Receive;
end
go

CREATE PROCEDURE lgt_sp_getViewListForStock_Receive 
(   
    @FromDate datetime,
	@ToDate datetime,
	@nLoginBranch INT , 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText VARCHAR(30),
	@lIsShowOpenStockReceiveList BIT 

 --   @sUmbrellaSearchText VARCHAR(30) = '%',
	--@nUserLoginBranch int = null
)

AS
BEGIN
    SELECT
	   TH.row_id,
	   isnull(TH.transferno,'') AS 'TransferNO',
	   TH.transdate as 'Date',                                        
        tfb.branch_name AS FromBranch,
        ttb.branch_name AS ToBranch
	from TBL_TRANSFER_HEAD TH  
	   LEFT JOIN TBL_BRANCH tfb on tfb.row_id=TH.trans_from_1br2branch   
	   LEFT JOIN TBL_BRANCH ttb on ttb.row_id=TH.trans_to_br2branch  
	   LEFT JOIN TBL_BUS_ACC ba on ba.row_id=TH.trans_created2bus_acc  
 WHERE 

       1 = CASE  
            WHEN TH.transferno LIKE @sUmbrellaSearchText THEN 1  
           
            ELSE 0  
        END
	    and  TH.trans_to_br2branch=@nLoginBranch
		    AND TH.isFinal = 1   -- ✅ SHOW ONLY CLOSED STOCK

		AND ( ISNULL(NULLIF(@FromDate, ''), '') = '' OR TH.transdate >= CAST(@FromDate AS DATE))
        AND (ISNULL(NULLIF(@ToDate, ''), '') = '' OR TH.transdate < DATEADD(DAY, 1, CAST(@ToDate AS DATE)))
       
       AND (
        (@lIsShowOpenStockReceiveList = 1 AND ISNULL(TH.isReceived,0) = 0)  -- OPEN (not received)
     OR (@lIsShowOpenStockReceiveList = 0 AND ISNULL(TH.isReceived,0) = 1)  -- CLOSED (received)
     OR (@lIsShowOpenStockReceiveList IS NULL)
    )
    ORDER BY TH.row_id DESC;
	
    PRINT('Data fetched')
END


