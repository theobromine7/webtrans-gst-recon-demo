 IF OBJECT_ID('dbo.jwf_vw_address', 'V') IS NOT NULL
BEGIN
    DROP VIEW dbo.jwf_vw_address;
END
GO


/*
create view jwf_vw_address as
   select a.row_id, a.pincode, 
      c.row_id as area_row_id, c.name as area_name, 
      c.area_belongs2city as city_row_id,
      d.row_id as district_row_id, d.district_name, 
      b.row_id as state_row_id, b.state_name,      
      a.line1 + ', ' + a.line2 + ', ' + a.pincode + ', ' + b.state_name as address 
   from tbl_address a tbl_state b, tbl_area c, tbl_district d
   where a.address2state = b.row_id
   and   a.address2area = c.row_id 
   and   a.address2district = d.row_id


   
create view [dbo].[jwf_vw_address] as
   select a.row_id as , a.pincode, 
      c.row_id as area_row_id, c.name as area_name, 
      c.area_belongs2city as city_row_id,
      d.row_id as district_row_id, d.district_name, 
      b.row_id as state_row_id, b.state_name,      
      a.line1 + ', ' + a.line2 + ', ' + a.pincode + ', ' + b.state_name as address 
   from tbl_address a 
   	inner join tbl_state b on a.address2state = b.row_id
   	left outer join tbl_area c on a.address2area = c.row_id
   	left outer join tbl_district d on a.address2district = d.row_id
*/

create view [dbo].[jwf_vw_address] as
   select a.row_id as row_id, a.address2bus_cust as Busrow_id,
      a.gst_no,  a.pincode, 
      c.row_id as area_row_id, c.name as area_name, 
      c.area_belongs2city as city_row_id,
      d.row_id as district_row_id, d.district_name, 
      b.row_id as state_row_id, b.state_name,      
	   isnull(a.line1,'') + ', ' + isnull(a.line2,'') + ', ' + isnull(a.pincode,'') + ', ' + isnull(b.state_name,'') as address 
   from tbl_address a 
   	inner join tbl_state b on a.address2state = b.row_id
   	left outer join tbl_area c on a.address2area = c.row_id
   	left outer join tbl_district d on a.address2district = d.row_id
	 
GO


