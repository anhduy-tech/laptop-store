-- Dữ liệu cho bảng category (module A). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 010.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Danh mục gốc
INSERT INTO category (parent_id, name, slug, sort_order)
SELECT NULL, 'Laptop', 'laptop', 1 FROM dual;

-- Danh mục con
INSERT INTO category (parent_id, name, slug, sort_order)
SELECT p.id, c.n, c.s, c.o FROM category p JOIN (
    SELECT 'Gaming' AS n, 'laptop-gaming' AS s, 1 AS o FROM dual
    UNION ALL SELECT 'Văn phòng', 'laptop-van-phong', 2 FROM dual
    UNION ALL SELECT 'Mỏng nhẹ', 'laptop-mong-nhe', 3 FROM dual
    UNION ALL SELECT 'Đồ họa', 'laptop-do-hoa', 4 FROM dual
) c ON 1 = 1 WHERE p.slug = 'laptop';

