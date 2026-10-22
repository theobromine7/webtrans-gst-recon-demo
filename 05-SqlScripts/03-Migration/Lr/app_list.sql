-- Payable By--
select * from TBL_APP_LIST_ELM appLst 
join TBL_APP_LIST app on appLst.list_elm2app_list=app.row_id  where list_ref='GC_PAYABLE_BY'

-- Delivery Type--
select * from TBL_APP_LIST_ELM appLst 
join TBL_APP_LIST app on appLst.list_elm2app_list=app.row_id  where list_ref='DELIVERY_TYPE'

--Collection Type--
select * from TBL_APP_LIST_ELM appLst 
join TBL_APP_LIST app on appLst.list_elm2app_list=app.row_id  where list_ref='COLLECTION_TYPE'

--Transport Mode--
select * from TBL_APP_LIST_ELM appLst 
join TBL_APP_LIST app on appLst.list_elm2app_list=app.row_id  where list_ref='TRANSPORT_MODE'

--Service Tax Payable By--
select * from TBL_APP_LIST_ELM appLst 
join TBL_APP_LIST app on appLst.list_elm2app_list=app.row_id  where list_ref='TAX_PAYING_PARTY'

--Gen Unit--
select * from TBL_APP_LIST_ELM a join TBL_APP_LIST b on a.list_elm2app_list=b.row_id  where list_ref='GEN_UNITS'