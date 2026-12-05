-- Bảng role_permission (module E: Nhân sự và phân quyền). Chạy bằng user LAPSTORE.
SET DEFINE OFF
SET SQLBLANKLINES ON
CREATE TABLE role_permission (
  role_id NUMBER(19) NOT NULL,
  permission_id NUMBER(19) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  CONSTRAINT pk_role_permission PRIMARY KEY (role_id, permission_id)
);
