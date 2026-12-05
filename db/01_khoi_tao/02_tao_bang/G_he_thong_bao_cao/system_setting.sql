-- Bảng system_setting (module G: Hệ thống và báo cáo). Chạy bằng user LAPSTORE.
SET DEFINE OFF
SET SQLBLANKLINES ON
CREATE TABLE system_setting (
  setting_key VARCHAR2(80 CHAR) NOT NULL,
  setting_value VARCHAR2(500 CHAR) NOT NULL,
  value_type VARCHAR2(10 CHAR) NOT NULL,
  description VARCHAR2(255 CHAR),
  updated_by NUMBER(19),
  updated_at TIMESTAMP WITH TIME ZONE,
  CONSTRAINT pk_system_setting PRIMARY KEY (setting_key)
);
