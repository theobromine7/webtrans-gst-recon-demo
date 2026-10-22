if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_getTripAdvances_ReadModel') and type = 'P')
	drop procedure lgt_sp_getTripAdvances_ReadModel;	
	
go
create   PROCEDURE dbo.lgt_sp_getTripAdvances_ReadModel    
(    
    @TripId INT    
)    
AS    
-- lgt_sp_getTripAdvances_ReadModel  14989    
BEGIN    
    SET NOCOUNT ON;    
     	declare @nVehTypeRowIdown int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_OWNER_TYPE','OWNED')
		--select @nVehTypeRowIdown
    DECLARE @VehicleId INT;    
    
    SELECT @VehicleId = t.vehicle_no    
    FROM dbo.tbl_trip t WITH (NOLOCK)    
    WHERE t.row_id = @TripId;    
    
        
    SELECT    
        la.row_id,    
        la.amount,    
        la.remark,    
      lhs.lhs_veh_owner_type2app_elm,
        la.pay_mode2app_list_elm AS PayMode_Code,    
        pm.name AS PayMode_Text,    
    
        la.payable_at2branch AS PayableAtBranch_Code,    
        br.branch_name AS PayableAtBranch_Text,    
    
        la.bank_name2ledger AS BankName_Code,    
        led.sub_name AS BankName_Text,    
    
        --la.pay_date,    
        --la.cheque_or_trans_id,    
        --la.cheque_or_trans_date,    
   --la.pay_date,      
        la.cheque_or_trans_id,      
        --la.cheque_or_trans_date,      
   format(la.pay_date, 'yyyy/MM/dd') as PayDate_SqlValue,     
  format(la.cheque_or_trans_date, 'yyyy/MM/dd') as ChequeOrTransactionDate_SqlValue,    
    
        999539052 AS DocType_Code,    
        'LHS' AS DocType_Text,    
    ----lhs_advance2lhs_head
--	CASE WHEN la.lhs_advance2lhs_head IS NULL OR la.lhs_advance2lhs_head = -1 
--     THEN -1 
--     ELSE 999539052 
--END AS DocType_Code,

--CASE WHEN la.lhs_advance2lhs_head IS NULL OR la.lhs_advance2lhs_head = -1 
--     THEN '' 
--     ELSE 'LHS' 
--END AS DocType_Text,
--lhs_advance2lhs_head
        NULLIF(la.lhs_advance2lhs_head, -1) AS DocNo_Code,    
        isnull(lhs.lhs_no,'') AS DocNo_Text,    
  
        la.lhs_advance2lhs_head,    
        la.triprow_id,    
        la.IsExcluded,    
        la.isFinal    
    FROM dbo.tbl_lhs_advance la WITH (NOLOCK)    
    LEFT JOIN dbo.tbl_lhs_head lhs WITH (NOLOCK) ON lhs.row_id = la.lhs_advance2lhs_head    
    LEFT JOIN dbo.tbl_app_list_elm pm WITH (NOLOCK) ON pm.row_id = la.pay_mode2app_list_elm    
    LEFT JOIN dbo.tbl_branch br WITH (NOLOCK) ON br.row_id = la.payable_at2branch    
    LEFT JOIN dbo.TBL_LEDGERS led WITH (NOLOCK) ON led.row_id = la.bank_name2ledger    
 --   WHERE    
	--isnull(lhs.lhs_veh_owner_type2app_elm,0) = @nVehTypeRowIdown 
	--and 
 --       la.triprow_id = @TripId    
 --       OR (    
 --           ISNULL(la.lhs_advance2lhs_head, -1) <> -1    
 --           AND (    
 --               lhs.lhs_head2trip = @TripId    
 --               OR (    
 --                   ISNULL(lhs.lhs_head2trip, -1) IN (-1, 0)    
 --                   AND lhs.veh_no2vehicle_master = @VehicleId    
 --               )    
 --           )    
 --       );  
 --WHERE 
 --   isnull(lhs.lhs_veh_owner_type2app_elm,0) = @nVehTypeRowIdown 
 --   AND (
 --       la.triprow_id = @TripId    
 --       OR (    
 --           ISNULL(la.lhs_advance2lhs_head, -1) <> -1    
 --           AND (    
 --               lhs.lhs_head2trip = @TripId    
 --               OR (    
 --                   ISNULL(lhs.lhs_head2trip, -1) IN (-1, 0)    
 --                   AND lhs.veh_no2vehicle_master = @VehicleId    
 --               )    
 --           )    
 --       )
 --   );
 WHERE 
     (
        (
            isnull(la.lhs_advance2lhs_head,0) in  (0,-1) 
            AND la.triprow_id = @TripId
        )
        OR
        (
            isnull(lhs.lhs_veh_owner_type2app_elm,0) = @nVehTypeRowIdown
            AND (
                la.triprow_id = @TripId    
                OR (    
                    ISNULL(la.lhs_advance2lhs_head, -1) <> -1    
                    AND (    
                        lhs.lhs_head2trip = @TripId    
                        OR (    
                            ISNULL(lhs.lhs_head2trip, -1) IN (-1, 0)    
                            AND lhs.veh_no2vehicle_master = @VehicleId    
                        )    
                    )    
                )
            )
        )
    );
    
    /*    
        Result set 2: FirstMile charge rows.    
        The API model saves fm_purchase_* columns; legacy data may still have ts_purchase_*.    
    */    
    SELECT    
        fmch.row_id,    
        fmch.amount,    
    
        999539053 AS DocType_Code,    
        'FIRSTMILE' AS DocType_Text,    
    
        fm.row_id AS DocNo_Code,    
        fm.firstmile_no AS DocNo_Text,    
    
        fmch.fm_purchase_chrg2fm_head,    
        fmch.fm_purchase_chrg2chrg_head,    
        fmch.IsExcluded,    
    
        'FIRSTMILE_CHARGE' AS SourceEntity    
    FROM dbo.TBL_FIRSTMILE_CHARGES fmch WITH (NOLOCK)    
    INNER JOIN dbo.TBL_FIRSTMILE_HEAD fm WITH (NOLOCK)    
        ON fm.row_id = fmch.fm_purchase_chrg2fm_head    
    WHERE (    
            fm.fm_head2trip = @TripId    
            OR (    
                ISNULL(fm.fm_head2trip, -1) IN (-1, 0)    
                AND fm.fm_vehicle2vehicle = @VehicleId    
            )    
          )    
      AND fmch.fm_purchase_chrg2chrg_head = 268435588;    
    
    /*    
        Result set 3: DRS charge rows.    
    */    
    SELECT    
        tsch.row_id,    
        tsch.amount,    
    
        999539092 AS DocType_Code,    
        'DRS' AS DocType_Text,    
     format(ts.tdate, 'yyyy/MM/dd') as PayDate_SqlValue,  
        ts.row_id AS DocNo_Code,    
        ts.temposheet_no AS DocNo_Text,    
    
        tsch.ts_purchase_chrg2ts_head,    
        tsch.ts_purchase_chrg2chrg_head,    
        tsch.IsExcluded,    
    
        'DRS_CHARGE' AS SourceEntity    
    FROM dbo.TBL_TS_PURCHASE_CHARGES tsch WITH (NOLOCK)    
    INNER JOIN dbo.TBL_TEMPOSHEET_HEAD ts WITH (NOLOCK)    
        ON ts.row_id = tsch.ts_purchase_chrg2ts_head  
		inner join TBL_CHRG_HEAD ch on ch.row_id=tsch.ts_purchase_chrg2chrg_head
    WHERE (    
            ts.ts_head2trip = @TripId    
            OR (    
                ISNULL(ts.ts_head2trip, -1) IN (-1, 0)    
                AND ts.ts_vehicle2vehicle = @VehicleId    
            )    
          )    
      AND ch.chrg_code = '@ADV';    
END;  

