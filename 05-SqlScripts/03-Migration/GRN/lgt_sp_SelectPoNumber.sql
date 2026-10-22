IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'lgt_sp_SelectPoNumber' --lgt_sp_SelectPoNumber 200,'%%','%%',1

      AND type = 'P'
)
DROP PROCEDURE lgt_sp_SelectPoNumber;
GO

  
CREATE PROCEDURE lgt_sp_SelectPoNumber  
(  
    @nTopRows INT,  
    @sUserSearchText VARCHAR(30),  
    @sUmbrellaSearchText VARCHAR(30),  
    @sExcludeRowIds VARCHAR(2000),  
    @nPoHeadRowId INT = NULL  
)  
AS  
BEGIN  
    SET NOCOUNT ON;   
 declare @AssetType int = dbo.rwf_fn_getAppListElmRowId('ITEM_NATURE','ASSET');  
  declare @GoodsType int = dbo.rwf_fn_getAppListElmRowId('ITEM_NATURE','GOODS');  
     declare @GrnApprove int = dbo.rwf_fn_getAppListElmRowId('PO_STATUS','APPROVED');  
  
    SELECT DISTINCT TOP (@nTopRows)  
         
        PH.row_id               AS Code,  
        PH.po_number            AS Text,  
  
        PH.row_id2supplier      AS SupplierId_Code,  
        BC.cust_name            AS SupplierId_Text,  
  
        PH.supplier_contact2partyContact AS SupplierContactPersonId_Code,  
        PC.name                 AS SupplierContactPersonId_Text,  
  
        PH.ship_from_address    AS ShipFromAddress,  
  
        PH.state_2state         AS State_Code,  
        ST.state_name           AS State_Text,  
  
        PH.tdsnature2tds_detail AS TDSNature_Code,  
        TN.tds_nature           AS TDSNature_Text,  
  
        PH.gst_type2app_elm     AS GSTType_Code,  
        GT.name                 AS GSTType_Text,  
  

        
  
        PH.sup_bill_no          AS BillNo,  
       -- PH.sup_bill_date        AS BillDate,  
       CONVERT(varchar(10), PH.sup_bill_date, 23) AS BillDate,  
        PH.remarks              AS Remark,  
  
        PH.po_status2app_list_elm,  
        PH.item_nature2app_elm ,
        PH.tdspercent as TdsPercentage

     
  
    FROM TBL_PURCHASE_ORDER_HEAD PH WITH (NOLOCK)  
  
    LEFT JOIN TBL_BUS_CUST BC        WITH (NOLOCK) ON BC.row_id = PH.row_id2supplier  
    LEFT JOIN PARTY_CONTACT PC       WITH (NOLOCK) ON PC.row_id = PH.supplier_contact2partyContact  
    LEFT JOIN TBL_STATE ST            WITH (NOLOCK) ON ST.row_id = PH.state_2state  
    LEFT JOIN TBL_TDS_NATURE TN       WITH (NOLOCK) ON TN.row_id = PH.tdsnature2tds_detail  
    LEFT JOIN TBL_APP_LIST_ELM GT     WITH (NOLOCK) ON GT.row_id = PH.gst_type2app_elm  

  
    WHERE  
        PH.po_status2app_list_elm = @GrnApprove  
        AND PH.item_nature2app_elm IN (@AssetType ,@GoodsType) -- Goods & Capital  
        AND (@nPoHeadRowId IS NULL OR PH.row_id = @nPoHeadRowId)  
        AND (  
            @sUserSearchText = ''  
            OR PH.po_number LIKE '%' + @sUserSearchText + '%'  
        )  
  --select po_status2app_list_elm,item_nature2app_elm,* from TBL_PURCHASE_ORDER_HEAD order by row_id desc  
    -- New condition: Only include PO headers with remaining POQuantity  
        AND EXISTS  
        (  
            SELECT 1  
            FROM Tbl_Purchase_Order_Details PD  
            LEFT JOIN  
            (  
                SELECT  
                    sm.row_id2po_head,  
                    sd.stock_det2item_master,  
                    sd.stock_det2unitapp_list,  
                    SUM(sd.quantity) AS stock_quantity  
                FROM TBL_GRN_HEAD sm  
                --INNER JOIN TBL_GRN_DETAIL sd  
                --    ON sd.stock_det2stock_head = sm.row_id  
                --WHERE sm.stock_status2app_list_elm <> 999539049  

				 INNER JOIN TBL_GRN_DETAIL sd
        ON sd.stock_det2stock_head = sm.row_id
    INNER JOIN TBL_APP_LIST_ELM STATUS
        ON STATUS.row_id = sm.stock_status2app_list_elm
    WHERE STATUS.elm_ref <> 'REJECTED'
                GROUP BY  
                    sm.row_id2po_head,  
                    sd.stock_det2item_master,  
                    sd.stock_det2unitapp_list  
            ) G  
                ON G.row_id2po_head = PH.row_id  
               AND G.stock_det2item_master = PD.row_id2item_master  
               AND G.stock_det2unitapp_list = PD.unit2app_list_elm  
            WHERE PD.row_id2purchase_order_head = PH.row_id  
              AND (ISNULL(PD.quantity,0) - ISNULL(G.stock_quantity,0)) > 0  
        )  
  
    ORDER BY PH.po_number DESC;  
END;  
go
