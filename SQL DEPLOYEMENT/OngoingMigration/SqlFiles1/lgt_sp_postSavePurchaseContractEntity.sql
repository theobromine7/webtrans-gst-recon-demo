--IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_postSaveSalesContractEntity' AND type = 'P')
----BEGIN
--    DROP Procedure lgt_sp_postSavePurchaseContractEntity;
----END
--GO
-- -- lgt_sp_postSavePurchaseContractEntity 2002,1,268437317,'2024-2025','1','','{"salescontracthead":{"RowId":2002,"ContractId":"SC-1001","Customer":{"Code":"269171670","Text":"Aar Cee Engineering Works"},"Description":"Local City Delivery","StartDate":"2025-09-01T07:40:00","EndDate":"2025-09-10T19:40:00","Status":{"Code":"268435660","Text":"New"},"CreateDate":"2025-09-11T18:38:45.1051636+05:30","UpdateDate":null,"CreatedBy":null,"UpdatedBy":null,"CreatedByBranch":{"Code":"-1","Text":null},"DataState":{"DBAction":0,"Valid":false,"Filtered":false}},"salescontractDetail":[{"RowId":2002,"ParentRowId":0,"GeoScope":{"Code":"805309812","Text":"CITY_TO_CITY"},"FromLocation":{"Code":"268435534","Text":" Ganganagar"},"ToLocation":{"Code":"115704","Text":"Addakal"},"TransportMode":{"Code":"268436535","Text":"Air-Normal"},"ChargeHead":{"Code":"268435586","Text":"DOOR COLL"},"FromKm":10,"ToKm":345,"UnitStart":1,"UnitEnd":10,"ChargeUnit":{"Code":"268435587","Text":"Kg"},"ChargeType":{"Code":"268435599","Text":"Per Unit"},"RateAmount":9045.9,"Consignor":{"Code":"269172329","Text":" Formatic Engineering Works"},"Consignee":{"Code":"269172191","Text":" Seven Star Polymers pvt ltd"},"DataState":{"DBAction":0,"Valid":false,"Filtered":false}}]}'
--create Procedure lgt_sp_postSavePurchaseContractEntity
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_postSavePurchaseContractEntity') AND type = 'P')
    DROP PROCEDURE lgt_sp_postSavePurchaseContractEntity;
GO

CREATE PROCEDURE lgt_sp_postSavePurchaseContractEntity
(
    @nPurchaseContractHeadRowId INT,
    @lIsNewEntry BIT,   
    @nLoginBranchRowId INT,  
    @sFinancialYear VARCHAR(4),   
    @sAddedRowIds VARCHAR(3000),  
    @sDeletedRowIds VARCHAR(3000),
    @sJsonEntity VARCHAR(MAX)
)  
AS
Begin 
    Declare 
        @sCustomErrMsg VARCHAR(500) = '', 
        @sLhsSaveFailedMsg VARCHAR(500) = '',
        @sNewSalesContractNo VARCHAR(20) = '';

    select row_id 
    from tbl_contract_head_purchase 
    where row_id = @nPurchaseContractHeadRowId;

	GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 
Normal_Exit:    
    RETURN;    
END;
