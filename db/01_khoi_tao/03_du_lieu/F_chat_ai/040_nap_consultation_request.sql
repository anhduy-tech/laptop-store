-- Dữ liệu cho bảng consultation_request (module F). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 040.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Yêu cầu tư vấn
INSERT INTO consultation_request (customer_name, phone, variant_id, question, status, assigned_to)
SELECT 'Khách Hoàng', '0905551111', v.id, 'Cần laptop lập trình, ngân sách khoảng 20 triệu.', 'ASSIGNED', u.id
FROM product_variant v, app_user u WHERE v.sku = 'SWIFTGO14-I5-16-512' AND u.username = 'consult01'
UNION ALL
SELECT 'Khách Mai', '0905552222', v.id, 'MacBook Air M3 bản 16GB còn hàng không?', 'NEW', NULL FROM product_variant v WHERE v.sku = 'MBA13-M3-16-512';

