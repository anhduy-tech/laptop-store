-- Dữ liệu cho bảng app_user (module E). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 013.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Nhân viên (MERGE de sua ca du lieu UTF-8 da bi loi tu lan nap truoc)
MERGE INTO app_user x
USING (
    SELECT u.*, b.id AS branch_id
    FROM (
        SELECT 'admin' AS un, '$2b$10$GAJQx/wWX3SnrylQw8Mil.O8p3IdYbY6yLX//hWz6BGJLjI05.4ii' AS pw, 'Quản trị viên' AS fn, 'admin@lapstore.vn' AS em, '0900000001' AS ph, 'Kho tổng Long Biên' AS br FROM dual
        UNION ALL SELECT 'sales01', '$2b$10$/0kjrhfe6oNoJ5e9E22Ofei4ZXzRlrnLKw5/TW2yEM/SiOswAH/0K', 'Nguyễn Thị Lan', 'lan.nguyen@lapstore.vn', '0900000002', 'Lapstore Hà Đông' FROM dual
        UNION ALL SELECT 'sales02', '$2b$10$/0kjrhfe6oNoJ5e9E22Ofei4ZXzRlrnLKw5/TW2yEM/SiOswAH/0K', 'Trần Văn Hùng', 'hung.tran@lapstore.vn', '0900000003', 'Lapstore Cầu Giấy' FROM dual
        UNION ALL SELECT 'consult01', '$2b$10$/0kjrhfe6oNoJ5e9E22Ofei4ZXzRlrnLKw5/TW2yEM/SiOswAH/0K', 'Phạm Thu Trang', 'trang.pham@lapstore.vn', '0900000004', 'Lapstore Hà Đông' FROM dual
        UNION ALL SELECT 'kho01', '$2b$10$/0kjrhfe6oNoJ5e9E22Ofei4ZXzRlrnLKw5/TW2yEM/SiOswAH/0K', 'Lê Văn Nam', 'nam.le@lapstore.vn', '0900000005', 'Kho tổng Long Biên' FROM dual
    ) u
    LEFT JOIN branch b ON b.name = u.br
) u
ON (x.username = u.un)
WHEN MATCHED THEN UPDATE SET
  x.full_name = u.fn,
  x.email = u.em,
  x.phone = u.ph,
  x.branch_id = u.branch_id
WHEN NOT MATCHED THEN INSERT
  (username, password_hash, full_name, email, phone, branch_id, auth_provider)
VALUES
  (u.un, u.pw, u.fn, u.em, u.ph, u.branch_id, 'LOCAL');

