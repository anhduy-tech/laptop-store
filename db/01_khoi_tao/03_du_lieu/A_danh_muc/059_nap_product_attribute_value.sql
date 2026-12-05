-- Dữ liệu cho bảng product_attribute_value (module A). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 059.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO product_attribute_value (product_id, attribute_id, value_number)
SELECT p.id, d.id,
       CASE WHEN p.name LIKE '%16%' THEN 16 WHEN p.name LIKE '%15%' THEN 15.6
            WHEN p.name LIKE '%13%' THEN 13.6 ELSE 14 END
FROM product p JOIN attribute_definition d ON d.code = 'screen_size';

INSERT INTO product_attribute_value (product_id, attribute_id, value_text)
SELECT p.id, d.id, CASE WHEN p.name LIKE 'MacBook%' THEN 'macOS' ELSE 'Windows 11' END
FROM product p JOIN attribute_definition d ON d.code = 'os';

