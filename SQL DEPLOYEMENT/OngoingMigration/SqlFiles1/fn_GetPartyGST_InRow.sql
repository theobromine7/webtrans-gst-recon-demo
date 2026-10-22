Alter FUNCTION [dbo].[fn_GetPartyGST_InRow]        
(        
 @nBilingpartyId Int,        
 @dDocDate Date        
 ,@nTransportMode int=null  
)         
RETURNS @ResultTable TABLE        
(         
 gm_row_id int,Effect_Date Date, Remark VARCHAR(250), CGST FLOAT,SGST FLOAT,IGST FLOAT,UGST FLOAT           
) AS BEGIN        
   INSERT INTO @ResultTable        
            select top 1 gm_row_id,cast(Effect_Date as date)Effect_Date,Remark,isnull(CGST,0),isnull(SGST,0),isnull(IGST,0),isnull(UGST,0)        
     from                 
     (            
   SELECT  lk.Effect_Date,gm.Remark,el.name,gd.Percentage,lk.GST_Per_Type2AppElm,lk.Party2Bus_Cust_row_id,gm.row_id as gm_row_id ,Gst_transmode2app_elm           
   FROM Tbl_GST_Master gm            
   inner join tbl_gst_DEtails gd on gd.GSTDet2GstHead_row_id=gm.row_Id                
   inner join tbl_App_list_elm el on gd.GstType2AppList=el.row_Id              
   inner join             
   (            
    select TBL_GST_TO_PARTY_LINKING.row_id ,Party2Bus_Cust_row_id ,Gst_row_id2GstMaster,Items ,GST_Per_Type2AppElm,Effect_Date ,isnull(TBL_GST_TO_PARTY_LINKING.Gst_transmode2app_elm,0)    Gst_transmode2app_elm        
    from TBL_GST_TO_PARTY_LINKING cross apply Split(GST_Per_Type2AppElm, ',')            
    WHERE TBL_GST_TO_PARTY_LINKING.Party2Bus_Cust_row_id=@nBilingpartyId        
 and (isnull(TBL_GST_TO_PARTY_LINKING.Gst_transmode2app_elm,0)=@nTransportMode or isnull(TBL_GST_TO_PARTY_LINKING.Gst_transmode2app_elm,0)=0)      
    and Effect_Date<=@dDocDate        
   ) lk on lk.Gst_row_id2GstMaster=gm.row_id  and el.row_id=lk.Items            
    ) up PIVOT (MAX(Percentage) FOR name IN ([CGST],[SGST],[IGST],[UGST])) AS pvt        
      order by Gst_transmode2app_elm desc,Effect_Date desc;                
RETURN        
END