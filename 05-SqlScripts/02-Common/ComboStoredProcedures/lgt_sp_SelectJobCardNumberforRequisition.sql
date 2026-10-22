
  
CREATE or Alter PROCEDURE lgt_sp_SelectJobCardNumberforRequisition 
(  
    @nTopRows INT,  
    @sUserSearchText VARCHAR(30),  
    @sUmbrellaSearchText VARCHAR(30),  
    @sExcludeRowIds VARCHAR(2000)
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    SELECT DISTINCT TOP (@nTopRows)  
         
        JH.row_id               AS Code,  
        JH.job_no            AS Text  
  
      
  
    FROM TBL_JOBCARD_HEAD JH WITH (NOLOCK)  
    LEFT JOIN TBL_APP_LIST_ELM GT     WITH (NOLOCK) ON GT.row_id = JH.ops_status2app_elm  
  
    WHERE  
      -- JH.ops_status2app_elm  = 999539051  
       
       
       -- AND 
		(  
            @sUserSearchText = ''  
            OR JH.job_no LIKE '%' + @sUserSearchText + '%'  
        )  
  order by JH.row_id desc
   
END;  