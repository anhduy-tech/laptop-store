-- Dữ liệu cho bảng customer_address (module C). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 066.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO customer_address (customer_id, receiver_name, receiver_phone, province_code, district_code, ward_code, address_line, is_default)
SELECT c.id, c.full_name, c.phone, '01', '268', '09709', 'Số ' || c.id || ' ngõ 12 đường Láng, Hà Nội', TRUE
FROM customer c;

