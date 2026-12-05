-- Dữ liệu cho bảng branch (module B). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 006.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Chi nhánh
INSERT INTO branch (name, address, phone, branch_type)
SELECT 'Lapstore Hà Đông', '12 Nguyễn Trãi, Hà Đông, Hà Nội', '0243 111 0001', 'STORE' FROM dual
    UNION ALL SELECT 'Lapstore Cầu Giấy', '88 Cầu Giấy, Cầu Giấy, Hà Nội', '0243 111 0002', 'STORE' FROM dual
    UNION ALL SELECT 'Kho tổng Long Biên', 'KCN Sài Đồng, Long Biên, Hà Nội', '0243 111 0003', 'WAREHOUSE' FROM dual;

