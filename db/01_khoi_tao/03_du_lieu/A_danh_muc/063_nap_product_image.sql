-- Dữ liệu cho bảng product_image (module A). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 063.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO product_image (product_id, url, is_primary, sort_order)
SELECT x.id, 'data:image/svg+xml;utf8,<svg xmlns=''http://www.w3.org/2000/svg'' viewBox=''0 0 4 3''><rect width=''4'' height=''3'' fill=''%23e2e8f0''/></svg>', TRUE, 0
FROM (SELECT id, ROW_NUMBER() OVER (ORDER BY id) AS rn FROM product) x
WHERE x.rn <= 6;

