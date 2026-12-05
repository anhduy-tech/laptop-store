-- Dữ liệu cho bảng product_group_item (module A). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 062.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO product_group_item (group_id, product_id)
SELECT g.id, p.id
FROM (
    SELECT 'Laptop gaming' AS gname, 'laptop-gaming' AS slug FROM dual
    UNION ALL SELECT 'Mỏng nhẹ', 'laptop-mong-nhe' FROM dual
    UNION ALL SELECT 'Văn phòng - doanh nhân', 'laptop-van-phong' FROM dual
    UNION ALL SELECT 'Đồ họa - kỹ thuật', 'laptop-do-hoa' FROM dual
) m
JOIN product_group g ON g.name = m.gname
JOIN category c ON c.slug = m.slug
JOIN product p ON p.category_id = c.id;

INSERT INTO product_group_item (group_id, product_id)
SELECT g.id, p.id
FROM product_group g JOIN brand b ON b.name = 'ASUS' JOIN product p ON p.brand_id = b.id
WHERE g.name = 'Thương hiệu ASUS';

