-- Dữ liệu cho bảng price_history (module A). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 016.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Giá niêm yết đang áp dụng (APPROVED)
INSERT INTO price_history (variant_id, price, effective_from, status, reason, approved_by, created_by)
SELECT v.id, v.current_price, SYSTIMESTAMP - NUMTODSINTERVAL(60, 'DAY'), 'APPROVED', 'Giá niêm yết ban đầu', a.id, a.id
FROM product_variant v JOIN app_user a ON a.username = 'admin';

-- Đề xuất giá chờ duyệt (PENDING)
INSERT INTO price_history (variant_id, price, effective_from, status, reason, created_by)
SELECT v.id, p.price, SYSTIMESTAMP + NUMTODSINTERVAL(p.days_ahead, 'DAY'), 'PENDING', p.reason, k.id
FROM (
    SELECT 'ROG-G16-I7-16-1T' AS sku, 36990000 AS price, 3 AS days_ahead, 'Cạnh tranh giá với đối thủ' AS reason FROM dual
    UNION ALL SELECT 'MBA13-M3-8-256', 26490000, 8, 'Chương trình Back to School' FROM dual
    UNION ALL SELECT 'XPS13-U7-16-512', 31500000, 5, 'Điều chỉnh theo giá nhập mới' FROM dual
) p JOIN product_variant v ON v.sku = p.sku JOIN app_user k ON k.username = 'kho01';

