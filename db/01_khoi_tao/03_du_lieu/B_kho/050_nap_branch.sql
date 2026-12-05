-- Dữ liệu cho bảng branch (module B). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 050.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- ---------- Danh mục nền ----------
INSERT INTO branch (name, address, phone, branch_type)
SELECT 'Lapstore Thanh Xuân', '210 Nguyễn Trãi, Thanh Xuân, Hà Nội', '0243 111 0004', 'STORE' FROM dual
    UNION ALL SELECT 'Lapstore Đống Đa', '55 Tây Sơn, Đống Đa, Hà Nội', '0243 111 0005', 'STORE' FROM dual;

