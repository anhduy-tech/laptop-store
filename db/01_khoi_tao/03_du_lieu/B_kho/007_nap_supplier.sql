-- Dữ liệu cho bảng supplier (module B). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 007.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Nhà cung cấp
INSERT INTO supplier (name, tax_code, contact_name, phone, address)
SELECT 'FPT Trading', '0100000001', 'Nguyễn Hoài Nam', '0281110001', 'Hà Nội' FROM dual
    UNION ALL SELECT 'Synnex FPT', '0100000002', 'Trần Thu Hằng', '0281110002', 'TP. Hồ Chí Minh' FROM dual
    UNION ALL SELECT 'Digiworld', '0100000003', 'Lê Quang Huy', '0281110003', 'TP. Hồ Chí Minh' FROM dual;

