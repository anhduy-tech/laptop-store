-- Bảng variant_attribute_value (module A: Danh mục, thông số và giá). Chạy bằng user LAPSTORE.
SET DEFINE OFF
SET SQLBLANKLINES ON
CREATE TABLE variant_attribute_value (
  variant_id NUMBER(19) NOT NULL,
  attribute_id NUMBER(19) NOT NULL,
  value_text VARCHAR2(255 CHAR),
  value_number NUMBER(12,3),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  CONSTRAINT pk_variant_attribute_value PRIMARY KEY (variant_id, attribute_id),
  CONSTRAINT ck_variant_attribute_value_1 CHECK ((value_text IS NOT NULL AND value_number IS NULL) OR (value_text IS NULL AND value_number IS NOT NULL))
);
