CREATE TABLE tbl_container_head (
    row_id         int Not Null,
    img_extension  varchar(max)  NULL,
    img_name       varchar(max) NULL,
    attachmentid   varchar(max) NULL,
    filename       varchar(max) NULL
);
CREATE TABLE tbl_container_document (
    row_id                        int Not Null,
    containerdocument2_container  int      Null,
    lr_no2lr_head                 int      Null,
    container_no                  varchar(max)  Null,
    driver_mobile_no              varchar(max)  Null,
);

Alter table tbl_container_head 
Add remarks varchar(max) Null;
Alter table tbl_container_head 
Add validity_date date Null;