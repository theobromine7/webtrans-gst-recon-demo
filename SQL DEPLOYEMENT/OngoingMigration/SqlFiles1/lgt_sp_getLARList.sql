if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getLARList') and type = 'P')
begin
   drop procedure lgt_sp_getLARList;
end

go

          
  -- [lgt_sp_getLARList] '268436477'   , '%', 1
CREATE proc [dbo].[lgt_sp_getLARList]              
( @nLoginBranch int,                    
 @sUmbrellaSearchText varchar(30),                    
 @lIsShowOpenLARList bit)              
as              
begin              
              
select top 1000 TH.row_id as RowId,TH.lar_numer as LARNo,TH.create_dt as CreateDate,        
isnull(UNL.fname+' '+UNL.lname,'Not Available')   as Unloader, GH.gdm_id as GDMNo,        
isnull(TBC.cust_name,'Not Available')   as Supervisor ,
(select Lhs_no from TBL_LHS_HEAD where row_id = th.lar_lhs2lhs_head) LhsNo,
(select rto_no from TBL_VEHICLE_MASTER where row_id = gh.gdm_vehicle2vehicle) VehicleNo
from TBL_LAR_HEAD TH with(nolock)   

inner join TBL_GDM_HEAD GH on GH.row_id=TH.lar_gdm2gdm        
   left outer join TBL_CONTACT UNL with(nolock) on TH.lar_unloader2contact=UNL.row_id           
left outer join TBL_BUS_CUST TBC with(nolock) on TH.lar_unloader2bus_cust=TBC.row_id            
where  isnull(savethrangularpage,0) =1  and TH.lar_created2branch=@nLoginBranch            
and  1 = case                    
   when @sUmbrellaSearchText ='%' then 1                    
   when TH.lar_numer like @sUmbrellaSearchText then 1                    
   else 0                    
  end              
   order by TH.create_dt desc;               
end 

go
if exists(select 1 from sys.objects where lower(name) = lower('vw_lar_head') and type = 'V')
begin
   drop VIEW vw_lar_head;
end

go
  
create view [dbo].[vw_lar_head]    
AS    
SELECT     A.row_id,convert(varchar(10),A.create_dt,120) as create_dt, A.lar_numer,      
A.gdm_eta, A.actual_eta, A.diff_eta, A.lar_stationary_num,      
B.login_id AS Lar_created_user_LOGIN_ID,     
                      G.row_id AS BRANCH_row_id, C.name AS      
Lar_created_bus_acc_NAME, D.name AS      
Lar_created_bus_dept_NAME,     
                      E.lhs_no AS Lar_lhs_lhs_head_LHS_NO,      
F.gdm_id AS Lar_gdm_gdm_GDM_ID, G.branch_name AS      
Lar_created_branch_BRANCH_NAME,     
                      A.lar_created2user, A.lar_created2bus_acc,      
A.lar_created2bus_dept, A.lar_lhs2lhs_head,      
A.lar_gdm2gdm, A.lar_created2branch,     
                      B.login_id AS Lar_user, H.fname AS      
Lar_unloader, A.reason AS Lar_not_ok    
FROM         dbo.TBL_LAR_HEAD AS A with (nolock) LEFT OUTER      
JOIN    
                      dbo.TBL_CONTACT AS H with (nolock)  ON      
A.lar_unloader2contact = H.row_id   LEFT OUTER JOIN    
                      dbo.TBL_USER AS B  with (nolock) ON      
A.lar_created2user = B.row_id LEFT OUTER JOIN    
                      dbo.TBL_BUS_ACC AS C with (nolock)  ON      
A.lar_created2bus_acc = C.row_id LEFT OUTER JOIN    
                      dbo.TBL_BUS_DEPT AS D  with (nolock) ON      
A.lar_created2bus_dept = D.row_id LEFT OUTER JOIN    
                      dbo.TBL_LHS_HEAD AS E  with (nolock) ON      
A.lar_lhs2lhs_head = E.row_id LEFT OUTER JOIN    
                      dbo.TBL_GDM_HEAD AS F  with (nolock) ON      
A.lar_gdm2gdm = F.row_id LEFT OUTER JOIN    
                      dbo.TBL_BRANCH AS G with (nolock)  ON      
A.lar_created2branch = G.row_id  
where isnull(a.savethrAngularpage,0)=0
  

  go


   
  

if exists(select 1 from sys.objects where lower(name) = lower('SP_LAR_List') and type = 'P')
begin
   drop procedure SP_LAR_List;
end
go
CREATE PROCEDURE [dbo].[SP_LAR_List]   
  @whereSql nvarchar(max)  
AS      
BEGIN    
EXEC('  
SELECT    
   A.row_id AS row_id,  
   A.create_dt AS Create_dt,  
   A.lar_numer AS Lar_numer ,              
   A.gdm_eta AS Gdm_eta,   
   A.actual_eta AS Actual_eta,   
   A.diff_eta AS Diff_eta,   
   A.lar_stationary_num,              
   B.login_id AS Lar_created_user_LOGIN_ID,             
            G.row_id AS BRANCH_row_id, C.name AS              
   Lar_created_bus_acc_NAME, D.name AS              
   Lar_created_bus_dept_NAME,             
   E.lhs_no AS Lar_lhs_lhs_head_LHS_NO,              
   F.gdm_id AS Lar_gdm_gdm_GDM_ID,   
   G.branch_name AS Lar_created_branch_BRANCH_NAME,             
   A.lar_created2user, A.lar_created2bus_acc,              
   A.lar_created2bus_dept,  
   A.lar_lhs2lhs_head,              
   A.lar_gdm2gdm,  
   A.lar_created2branch,  
   B.login_id AS Lar_user, H.fname AS Lar_unloader,   
   A.reason AS Lar_not_ok,   
   Replace(A.reason,space(1),''''),  
   Replace(H.fname,space(1),''''),  
   Replace(B.login_id,space(1),''''),  
   Replace(G.branch_name,space(1),''''),  
   ROW_NUMBER() OVER (ORDER BY A.row_id) AS row_index   
          
FROM  
  dbo.TBL_LAR_HEAD AS A  with (nolock) LEFT OUTER JOIN            
  dbo.TBL_CONTACT AS H  with (nolock) ON A.lar_unloader2contact = H.row_id LEFT OUTER JOIN            
  dbo.TBL_USER AS B  with (nolock) ON A.lar_created2user = B.row_id LEFT OUTER JOIN            
  dbo.TBL_BUS_ACC AS C  with (nolock) ON A.lar_created2bus_acc = C.row_id LEFT OUTER JOIN            
  dbo.TBL_BUS_DEPT AS D  with (nolock) ON A.lar_created2bus_dept = D.row_id LEFT OUTER JOIN            
  dbo.TBL_LHS_HEAD AS E  with (nolock) ON A.lar_lhs2lhs_head = E.row_id LEFT OUTER JOIN            
  dbo.TBL_GDM_HEAD AS F with (nolock)  ON A.lar_gdm2gdm = F.row_id LEFT OUTER JOIN            
  dbo.TBL_BRANCH AS G  with (nolock)  ON A.lar_created2branch = G.row_id   
  WHERE '+@whereSql+' and isnull(a.savethrAngularpage,0)=0 ORDER BY Create_dt DESC  ' )  
END  

go
