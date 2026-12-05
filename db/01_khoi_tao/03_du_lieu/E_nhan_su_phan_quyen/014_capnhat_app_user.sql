-- Dữ liệu cho bảng app_user (module E). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 014.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Gán chi nhánh cho nhân viên đã có sẵn
UPDATE app_user u SET u.branch_id = (SELECT b.id FROM branch b WHERE b.name = CASE u.username WHEN 'admin' THEN 'Kho tổng Long Biên' WHEN 'sales01' THEN 'Lapstore Hà Đông' WHEN 'sales02' THEN 'Lapstore Cầu Giấy' WHEN 'consult01' THEN 'Lapstore Hà Đông' WHEN 'kho01' THEN 'Kho tổng Long Biên' END)
WHERE u.username IN ('admin','sales01','sales02','consult01','kho01') AND u.branch_id IS NULL;

