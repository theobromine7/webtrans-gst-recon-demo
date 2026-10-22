if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getVouchertList' and type = 'P')
begin
   drop procedure lgt_sp_getVouchertList;
end

go
CREATE procedure lgt_sp_getVouchertList          
 @FromDate DATE ,                                                                                                                          
    @ToDate DATE,     
 @nLoginBranch INT = 0,     
 @nLoginUser INT = 0,     
 @sUmbrellaSearchText VARCHAR(30),      
 @lIsShowOpenReceiptList BIT          
as          
begin     
 select top 200     
    a.row_id as RowId       
      ,isnull(a.doc_num,'') as [Doccument Number]  
     ,isnull(ap.name,'') as [Voucher Type]
	 ,isnull(us.login_id ,'')as [Created User]
	 ,isnull(br.branch_name,'') as [Created Branch]
 from  TBL_VMASTER  a    
 left join TBL_APP_LIST_ELM ap on ap.row_id=a.vmaster2vouchertype 
 left join tbl_user us on us.row_id=a.vch_createdby2user
 left join TBL_BRANCH br on br.row_id=a.vmaster2branch
   
 where     
   (@sUmbrellaSearchText = '%' OR     
    a.doc_num like @sUmbrellaSearchText
 )    
 order by a.row_id desc;          
end;    
    