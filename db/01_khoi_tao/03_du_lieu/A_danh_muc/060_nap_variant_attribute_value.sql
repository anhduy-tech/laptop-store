-- Dữ liệu cho bảng variant_attribute_value (module A). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 060.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO variant_attribute_value (variant_id, attribute_id, value_number)
SELECT v.id, d.id, v.ram_gb FROM product_variant v JOIN attribute_definition d ON d.code = 'ram' WHERE v.ram_gb IS NOT NULL;

INSERT INTO variant_attribute_value (variant_id, attribute_id, value_number)
SELECT v.id, d.id, v.storage_gb FROM product_variant v JOIN attribute_definition d ON d.code = 'storage' WHERE v.storage_gb IS NOT NULL;

INSERT INTO variant_attribute_value (variant_id, attribute_id, value_text)
SELECT v.id, d.id, v.cpu FROM product_variant v JOIN attribute_definition d ON d.code = 'cpu' WHERE v.cpu IS NOT NULL;

