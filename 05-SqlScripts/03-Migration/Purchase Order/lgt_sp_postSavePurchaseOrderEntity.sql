IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_postSavePurchaseOrderEntity') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_postSavePurchaseOrderEntity;
END
GO

CREATE PROC lgt_sp_postSavePurchaseOrderEntity
(
    @nRowId INT,    
    @lIsNewEntry BIT,    
    @nLoginBranchRowId INT,    
    @sFinancialYear VARCHAR(4),    
    @sAddedRowIds VARCHAR(3000),    
    @sDeletedRowIds VARCHAR(3000),    
    @sJsonEntity VARCHAR(MAX) 
)
AS    
BEGIN    
    DECLARE @sCustomErrMsg VARCHAR(500) = '',
            @sPOSaveFailedMsg VARCHAR(500) = '';    
    DECLARE @sNewPoNo VARCHAR(30) = ''; -- will store generated series number

    -- Variables to extract from JSON
    DECLARE @DepartmentRowId INT,
            @BranchRowId INT,
            @State INT,
            @TripCategory INT ;

    -- Parse JSON to get dynamic values
    SELECT
        @DepartmentRowId = JSON_VALUE(@sJsonEntity, '$.DepartmentRowId'),
        @BranchRowId     = JSON_VALUE(@sJsonEntity, '$.BranchRowId'),
        @State           = JSON_VALUE(@sJsonEntity, '$.State'),
        @TripCategory    = JSON_VALUE(@sJsonEntity, '$.TripCategory');
			declare @postatusfrompage int 
	select @postatusfrompage=po_status2app_list_elm from TBL_PURCHASE_ORDER_HEAD where row_id = @nRowId;
			
    -- Only generate series number if this is a new entry
    IF @lIsNewEntry = 1
    BEGIN
        EXEC lgt_sp_generate_doc_SeriesNumber
             @DepartmentRowId = @DepartmentRowId,
             @BranchRowId     = @nLoginBranchRowId,
             @State           = @State,
             @TripCategory    = @TripCategory,
             @ComponentName   = 'PO',
             @GeneratedSeriesNumber = @sNewPONo OUTPUT;

        -- Update the purchase order with the generated series number
        UPDATE TBL_PURCHASE_ORDER_HEAD
        SET po_number = @sNewPoNo
        WHERE row_id = @nRowId;

	
		 declare @OrderedStatus  int = dbo.rwf_fn_getAppListElmRowId('PARTS_REQUIRED','ORDERED');
		UPDATE rd
		SET rd.reqdet_status2app_list_elm = @OrderedStatus
		FROM Tbl_REQUISITION_HEAD r 
		INNER JOIN TBL_REQUISITION_DETAILS rd ON rd.req_det2req_head = r.row_id 
		INNER JOIN TBL_PURCHASE_ORDER_HEAD ph ON ph.req_no = r.req_no 
		INNER JOIN TBL_PURCHASE_ORDER_DETAILS po ON po.row_id2purchase_order_head = ph.row_id 
		and req_detailrow_id2purchase_det=rd.row_id
		WHERE ph.row_id = @nRowId
		UPDATE rd
		SET 
		rd.po_status2app_list_elm =@postatusfrompage,
		rd.po_number = ph.po_number
		FROM TBL_REQUISITION_DETAILS rd
		INNER JOIN TBL_PURCHASE_ORDER_DETAILS pod
		ON pod.req_detailrow_id2purchase_det = rd.row_id
		INNER JOIN TBL_PURCHASE_ORDER_HEAD ph
		ON ph.row_id = pod.row_id2purchase_order_head
		WHERE ph.row_id = @nRowId;
    END

    -- Return the row_id and new PO number
    SELECT row_id, po_number
    FROM TBL_PURCHASE_ORDER_HEAD
    WHERE row_id = @nRowId;

GOTO Normal_Exit;    
    
Custom_Error_Exit:    
    THROW 50001, @sCustomErrMsg, 0; 

Normal_Exit:    
    RETURN;     
END;


