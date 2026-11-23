CREATE TABLE tbl_container_head (
    row_id         int Not Null,
    img_extension  varchar(max)  NULL,
    img_name       varchar(max) NULL,
    attachmentid   varchar(max) NULL,
    filename       varchar(max) NULL,
	create_dt datetime  null
);
CREATE TABLE tbl_container_details (
    row_id                        int Not Null,
    containerdocument2_container  int      Null,
    lr_no2lr_head                 int      Null,
    container_no                  varchar(max)  Null,
    driver_mobile_no              varchar(max)  Null,
);
CREATE TABLE tbl_container_attachments (
    row_id                              INT          NOT NULL ,
    containerattachment2container_head  INT          NULL,
    attachmentid                        VARCHAR(max) NULL,
    img_name                            VARCHAR(max) NULL,
    img_extension                       VARCHAR(max)  NULL,
    filename                            VARCHAR(max) NULL
);
Alter table tbl_container_head 
Add remarks varchar(max) Null;
Alter table tbl_container_head 
Add validity_date date Null;
Alter table tbl_container_head 
Add create_dt datetime Null;