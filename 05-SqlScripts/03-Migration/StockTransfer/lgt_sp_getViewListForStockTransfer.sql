if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getViewListForStockTransfer') and type = 'P') ---lgt_sp_getViewListForStockTransfer '','','268436333',0,'%',1 ---GODOWN FURSUNGI
begin
 drop procedure lgt_sp_getViewListForStockTransfer;
end
go

CREATE PROCEDURE lgt_sp_getViewListForStockTransfer 
(   
    @FromDate datetime,
	@ToDate datetime,
	@nLoginBranch INT , 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText VARCHAR(30),
	@lIsShowOpenStockTransferList BIT 
 --   @sUmbrellaSearchText VARCHAR(30) = '%',
	--@nUserLoginBranch int = null
)

AS
BEGIN
    SELECT
	   TH.row_id,
	   isnull(TH.transferno,'') AS 'TransferNO',
	   TH.transdate as 'Date',                                        
        --TH.trans_from_1br2branch AS FromBranch_Code,
        tfb.branch_name AS FromBranch,
       -- TH.trans_to_br2branch AS ToBranch_Code,
        ttb.branch_name AS ToBranch
		--TH.trans_created2bus_acc AS Company_Code,
        --ba.name AS Company
	from TBL_TRANSFER_HEAD TH  
	   LEFT JOIN TBL_BRANCH tfb on tfb.row_id=TH.trans_from_1br2branch   
	   LEFT JOIN TBL_BRANCH ttb on ttb.row_id=TH.trans_to_br2branch  
	   LEFT JOIN TBL_BUS_ACC ba on ba.row_id=TH.trans_created2bus_acc  
 WHERE 

       1 = CASE  
            WHEN TH.transferno LIKE @sUmbrellaSearchText THEN 1  
           
            ELSE 0  
        END
	    and  TH.trans_from_1br2branch=@nLoginBranch

		AND ( ISNULL(NULLIF(@FromDate, ''), '') = '' OR TH.transdate >= CAST(@FromDate AS DATE))
AND (ISNULL(NULLIF(@ToDate, ''), '') = '' OR TH.transdate < DATEADD(DAY, 1, CAST(@ToDate AS DATE)))
AND (
            (@lIsShowOpenStockTransferList = 1 AND TH.isFinal = 0) OR
            (@lIsShowOpenStockTransferList = 0 AND TH.isFinal = 1) OR
            (@lIsShowOpenStockTransferList IS NULL)
        )
       
    ORDER BY TH.row_id DESC;
	
    PRINT('Data fetched')
END

