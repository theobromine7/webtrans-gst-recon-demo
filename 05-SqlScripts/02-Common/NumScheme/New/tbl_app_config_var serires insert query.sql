INSERT INTO tbl_app_config_var
(
    
    row_id,
    var_name,
	datatype ,
	scope,
	var_type ,
    def_value,
	datatypes2app_elm,
	scope2app_elm ,   
	var_type2app_elm ,
    remark,
    createdate,
    updatedate,
    used_in_pgname
)
SELECT
    NEXT VALUE FOR seq_APP_CONFIG_VAR AS row_id,
    v.var_name,
	v.datatype ,
	v.scope ,   
	v.var_type, 
    v.def_value,
	v.datatypes2app_elm,
	v.scope2app_elm ,   
	v.var_type2app_elm ,
    v.remark,
    GETDATE(),
    NULL,
    v.used_in_pgname
FROM
(
    VALUES
  --  (805306701, 'LGT_NUM_SCHEME_INDENT', 0,
  --   'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)'),
          ('LGT_NUM_SCHEME_INDENT',0,0,0, 0,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'INDENT'),


  --  (805306702, 'LGT_NUM_SCHEME_LR', 1,
  --   'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)'),
        ('LGT_NUM_SCHEME_LR',0,0,0, 1,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'LR'),


  --  (805306703, 'LGT_NUM_SCHEME_LHS', 2,
  --   'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)'),
      ('LGT_NUM_SCHEME_LHS',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'LHS'),


  --  (805306704, 'LGT_NUM_SCHEME_LAR', 0,
  --   'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)'),
    ('LGT_NUM_SCHEME_LAR',0,0,0, 0,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'LAR'),

  --  (805306705, 'LGT_NUM_SCHEME_TRIP', 0,
  --   'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)'),
  ('LGT_NUM_SCHEME_TRIP',0,0,0, 0,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'TRIP'),

	 --(805306706, 'LGT_NUM_SCHEME_PO', 2,
  --   'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)'),
  	 ('LGT_NUM_SCHEME_PO',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'PO'),
	 

	 ---GRN
	 ('LGT_NUM_SCHEME_GRN',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'GRN'),


	 ---BILL FWD
	 	 ('LGT_NUM_SCHEME_BILLFWD',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'BILLFWD'),


	 ---POD FWD
	 	 ('LGT_NUM_SCHEME_PODFWD',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'PODFWD'),
      ---JOBCARD
	   ('LGT_NUM_SCHEME_JOBCARD',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'JC'),
     ----REQ
	   ('LGT_NUM_SCHEME_REQUISITION',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'REQ'),
	   -- AssetTransfer
	('TBL_NUM_SCHEME_AssetTransfer',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'AT'),
	('TBL_NUM_SCHEME_AssetAllocation',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'ASA'),

	---POD SUBMISSION
		('LGT_NUM_SCHEME_PODSUB',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'PODSUB'),
		---tyre
		(' LGT_NUM_SCHEME_TYRE',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'TYRE'),

		 ---STOCKTRANSFER

	 ('LGT_NUM_SCHEME_STOCKTRANSFER',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'STOCKTRANSFER'),


	 ('TBL_NUM_SCHEME_AssetRepairReceive',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'ARR'),


	 	---Battery
		('LGT_NUM_SCHEME_BATTERY',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'BATTERY'),

		---Entry
		('LGT_NUM_SCHEME_PODENTRY',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'PODENTRY'),



		 ---OTCINWARD

	 ('LGT_NUM_SCHEME_OTCINWARD',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'OTCINWARD'),
	
	---BILLFWD

	 ('LGT_NUM_SCHEME_BILLFWD',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'BILLFWD'),


	  ---ADDITIONALCHARGES
	 ('TBL_NUM_SCHEME_ADDITIONALCHARGES',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'ADDITIONALCHARGES'),


	 -- Mathadi Entry
	
	 ('LGT_NUM_SCHEME_MATHADI',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'MATHADI'),

	 ---Repair ReceiveEntry
		('LGT_NUM_SCHEME_REPAIRRECEIVE',0,0,0, 2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'REPAIRRECEIVE'),

		 ('LGT_NUM_SCHEME_FIRSTMILE',0,0,0,2,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'REPAIRRECEIVE'),
		  ('LGT_NUM_SCHEME_TRIPCLOSING',0,0,0, 0,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'TRIPCLOSING'),
		   ('LGT_NUM_SCHEME_TRIPEXPENSE',0,0,0, 0,'values for doc no series generation (note : 0 = company , 1 = department, 2 = branch , 3 = state, 4 = TRIP category)',268435605,268435612,268435611, 'TRIPEXPENSE')

	 



) AS v (var_name,datatype,scope ,var_type, def_value, remark,datatypes2app_elm,	scope2app_elm, var_type2app_elm , used_in_pgname)
WHERE NOT EXISTS     
(				  
    SELECT 1
    FROM tbl_app_config_var t
    WHERE t.var_name = v.var_name
);


--select * from tbl_app_config_var order by row_id desc