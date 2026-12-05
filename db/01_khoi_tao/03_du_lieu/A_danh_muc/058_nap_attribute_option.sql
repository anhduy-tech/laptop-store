-- Dữ liệu cho bảng attribute_option (module A). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 058.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO attribute_option (attribute_id, value, display_name)
SELECT d.id, x.cpu, x.cpu
FROM (SELECT DISTINCT cpu FROM product_variant WHERE cpu IS NOT NULL) x
JOIN attribute_definition d ON d.code = 'cpu';

INSERT INTO attribute_option (attribute_id, value, display_name)
SELECT d.id, x.gpu, x.gpu
FROM (SELECT DISTINCT gpu FROM product_variant WHERE gpu IS NOT NULL) x
JOIN attribute_definition d ON d.code = 'gpu';

INSERT INTO attribute_option (attribute_id, value, display_name, sort_order)
SELECT d.id, x.ram_gb || '', x.ram_gb || ' GB', x.ram_gb
FROM (SELECT DISTINCT ram_gb FROM product_variant WHERE ram_gb IS NOT NULL) x
JOIN attribute_definition d ON d.code = 'ram';

INSERT INTO attribute_option (attribute_id, value, display_name, sort_order)
SELECT d.id, x.storage_gb || '',
       CASE WHEN x.storage_gb >= 1024 THEN (x.storage_gb / 1024) || ' TB' ELSE x.storage_gb || ' GB' END,
       x.storage_gb
FROM (SELECT DISTINCT storage_gb FROM product_variant WHERE storage_gb IS NOT NULL) x
JOIN attribute_definition d ON d.code = 'storage';

