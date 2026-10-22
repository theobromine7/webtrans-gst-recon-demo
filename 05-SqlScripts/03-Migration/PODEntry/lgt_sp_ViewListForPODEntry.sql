--select * from tbl_ds_head order by row_id desc
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_ViewListForPODEntry' AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_ViewListForPODEntry;
END
GO

CREATE PROCEDURE lgt_sp_ViewListForPODEntry  
    @FromDate DATE,                                                                                                                      
    @ToDate DATE, 
	@nLoginBranch INT , 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText NVARCHAR(100) = NULL,    -- search text (optional)
    @bShowReceived BIT                      -- 0 = show not received, 1 = show received
    --@nTopRows INT = 1000     
AS  
BEGIN  
    SET NOCOUNT ON;  
    
   SELECT TOP(200)
    h.row_id,  
    h.ds_id AS 'POD Entry Id',  
    h.ds_date AS 'POD Entry Date',

    MAX(ISNULL(d.is_settled,0)) AS 'Is Acknoldged',
    MAX(ISNULL(s.[name],'')) AS 'LR Status'

FROM dbo.TBL_DS_HEAD h  

LEFT JOIN TBL_POD_DETAILS d 
    ON h.row_id = d.pod_details2ds_head

LEFT JOIN tbl_app_list_elm s 
    ON s.row_id = d.pod_status2app_elm  

WHERE
    (@sUmbrellaSearchText IS NULL
     OR h.ds_id LIKE '%' + @sUmbrellaSearchText + '%')

    AND h.ds_date >= CAST(@FromDate AS DATE)
    AND h.ds_date < DATEADD(DAY, 1, CAST(@ToDate AS DATE))

	AND h.ds_head2branch = @nLoginBranch

GROUP BY 
    h.row_id,  
    h.ds_id,  
    h.ds_date

ORDER BY h.row_id DESC;
END
Go