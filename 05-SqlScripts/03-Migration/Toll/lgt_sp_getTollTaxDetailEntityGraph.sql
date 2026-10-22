--exec lgt_sp_getTollTaxDetailEntityGraph 2043

IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = 'lgt_sp_getTollTaxDetailEntityGraph'
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_getTollTaxDetailEntityGraph;
END
GO
CREATE PROCEDURE lgt_sp_getTollTaxDetailEntityGraph 
  @nEntityRowId INT = NULL
AS  
BEGIN  
    SET NOCOUNT ON;  
  
  SELECT     
        t.row_id,    
        t.reference_no,    
        t.fastag_date,    
        t.amount,    
        t.place,    
        t.remark,    
        t.create_branch2branch,    
        t.dept2dept,    
        t.bus_acc2acc,    
        t.fin_year2fin_year,    
        t.create_date,    
        t.create_user,    
        t.modify_date,    
        t.modify_user,

        t.bankledger2ledger as BankName_Code,
		isnull((select sub_name from TBL_LEDGERS where row_id= t.bankledger2ledger ),'')
		as BankName_Code,

        t.payment_mode2app_elm as PaymentMode_Code,
		isnull((select name from TBL_APP_LIST_ELM where row_id= t.payment_mode2app_elm),'')
		as PaymentMode_Text,

        t.transaction_id,
        t.transaction_date,


        -- DocNo code
        t.Doc_Id AS DocNo_Code,

        -- Correct: only ONE DocNo_Text column
        CASE 
            WHEN app.name = 'LHS' THEN lhs2.lhs_no
            WHEN app.name = 'FIRSTMILE' THEN fm.firstmile_no
            ELSE NULL
        END AS DocNo_Text,

        t.Doc_Type2app_list AS DocType_Code,
        app.name AS DocType_Text,

        t.tax_type2app_elm,
        CAST(app1.row_id AS VARCHAR) AS TaxType2AppElm_Code,
        app1.name AS TaxType2AppElm_Text,

        t.vehicle2vehicle_master,
        CAST(v.row_id AS VARCHAR) AS Vehicle2VehicleMaster_Code,
        v.rto_no AS Vehicle2VehicleMaster_Text,

        t.lhs_id2lhs_head,
        CAST(lhs.row_id AS VARCHAR) AS LhsId2LhsHead_Code,
        lhs.lhs_no AS LhsId2LhsHead_Text,

        t.trip_id2trip_head,
        CAST(trip.row_id AS VARCHAR) AS TripId2TripHead_Code,
        trip.trip_id AS TripId2TripHead_Text,

        t.trip2trip,
        t.place,
        ar.name AS Place_Text,
        t.place AS Place_Code,
		
        t.status2app_elm,
        CAST(app2.row_id AS VARCHAR) AS Status2AppElm_Code,
        app2.name AS Status2AppElm_Text

FROM tbl_toll_tax_detail t
LEFT JOIN TBL_APP_LIST_ELM app1 ON app1.row_id = t.tax_type2app_elm
LEFT JOIN TBL_APP_LIST_ELM app  ON app.row_id = t.Doc_Type2app_list
LEFT JOIN TBL_LHS_HEAD lhs2 ON lhs2.row_id = t.Doc_Id
LEFT JOIN TBL_FIRSTMILE_HEAD fm ON fm.row_id = t.Doc_Id
LEFT JOIN tbl_vehicle_master v ON v.row_id = t.vehicle2vehicle_master
LEFT JOIN tbl_lhs_head lhs ON lhs.row_id = t.lhs_id2lhs_head
LEFT JOIN tbl_trip trip ON trip.row_id = t.trip_id2trip_head
LEFT JOIN tbl_app_list_elm app2 ON app2.row_id = t.status2app_elm
LEFT JOIN tbl_area ar ON ar.row_id = t.place



WHERE t.row_id = @nEntityRowId;
END;
--select * from tbl_trip
--select * from tbl_toll_tax_detail
--left join tbl_trip t on t.row_id=trip_id2trip_head;

--lgt_sp_getTollTaxDetailEntityGraph 26



--delete from tbl_toll_tax_detail