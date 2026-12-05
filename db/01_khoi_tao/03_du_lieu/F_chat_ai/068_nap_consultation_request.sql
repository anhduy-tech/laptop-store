-- Dữ liệu cho bảng consultation_request (module F). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 068.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO consultation_request (customer_name, phone, variant_id, question, status, assigned_to)
SELECT m.cn, m.ph, v.id, m.q, m.st, u.id
FROM (
    SELECT 'Khách Phúc' AS cn, '0905554444' AS ph, 'LAT5450-U5-16-512' AS sku, 'Cần máy văn phòng bền, bảo hành tại nhà.' AS q, 'ASSIGNED' AS st, 'consult01' AS staff FROM dual
    UNION ALL SELECT 'Khách Quỳnh', '0905555555', 'MBA13-M3-8-256', 'Sinh viên thiết kế, máy này có đủ dùng không?', 'NEW', '-' FROM dual
    UNION ALL SELECT 'Khách Sơn', '0905556666', 'ROG-G16-I7-16-512', 'Có trả góp 0% cho máy gaming không?', 'CLOSED', 'consult01' FROM dual
) m
JOIN product_variant v ON v.sku = m.sku
LEFT JOIN app_user u ON u.username = NULLIF(m.staff, '-');

