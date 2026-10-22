 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getCityEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getCityEntityGraph;
end

go  
CREATE PROCEDURE lgt_sp_getCityEntityGraph(  --lgt_sp_getCityEntityGraph 306388999  
    @nEntityRowId INT  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
      
    -- Fetch Area Head Details  
   SELECT   
    l.row_id,  
    l.city_name, 
    l.city2state as State_Code,  
    st.state_name as State_Text  
  
FROM TBL_CITY l  
LEFT JOIN TBL_STATE st ON l.city2state = st.row_id  
  
  
WHERE l.row_id = @nEntityRowId;  
  
  
    SET NOCOUNT OFF;  
END;  
  
  
  