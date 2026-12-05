-- Dữ liệu cho bảng supplier (module B). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 051.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO supplier (name, tax_code, contact_name, phone, address)
SELECT 'HACOM', '0100000004', 'Phạm Minh Đức', '0243110004', 'Hà Nội' FROM dual
    UNION ALL SELECT 'Phong Vũ', '0100000005', 'Đỗ Thu Trang', '0281110005', 'TP. Hồ Chí Minh' FROM dual;

