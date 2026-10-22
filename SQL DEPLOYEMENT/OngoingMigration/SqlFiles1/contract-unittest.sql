--Geo Scope
select * from TBL_APP_LIST_ELM a join TBL_APP_LIST b on a.list_elm2app_list=b.row_id  where list_ref='CONTRACT_GEOGRAPHY'

--Charge Apply
select * from TBL_APP_LIST_ELM a join TBL_APP_LIST b on a.list_elm2app_list=b.row_id  where list_ref='CONTRACT_CHARGE_APPLY'

--Gen Unit
select * from TBL_APP_LIST_ELM a join TBL_APP_LIST b on a.list_elm2app_list=b.row_id  where list_ref='GEN_UNITS'

-- Transport Mode
select * from TBL_APP_LIST_ELM a join TBL_APP_LIST b on a.list_elm2app_list=b.row_id  where list_ref='TRANSPORT_MODE'


--Contract StatusS
select * from TBL_APP_LIST_ELM a join TBL_APP_LIST b on a.list_elm2app_list=b.row_id  where list_ref='CONTRACT_STATUS'
