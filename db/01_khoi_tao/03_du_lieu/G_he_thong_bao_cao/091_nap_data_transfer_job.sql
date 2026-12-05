-- Dữ liệu cho bảng data_transfer_job (module G). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 091.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- ---------- Nhập/xuất dữ liệu, nhật ký, thông báo, OTP ----------
INSERT INTO data_transfer_job (job_type, entity_type, file_name, status, total_rows, success_rows, error_rows, branch_id, finished_at, created_by)
SELECT m.jt, m.et, m.fn, m.st, m.tot, m.ok, m.err, b.id, SYSTIMESTAMP - NUMTODSINTERVAL(m.ago, 'HOUR'), ad.id
FROM (
    SELECT 'IMPORT' AS jt, 'PRODUCT' AS et, 'san_pham_thang_11.xlsx' AS fn, 'DONE' AS st, 20 AS tot, 20 AS ok, 0 AS err, 'Kho tổng Long Biên' AS br, 200 AS ago FROM dual
    UNION ALL SELECT 'IMPORT', 'STOCK', 'ton_kho_cau_giay.xlsx', 'PARTIAL', 10, 8, 2, 'Lapstore Cầu Giấy', 150 FROM dual
    UNION ALL SELECT 'EXPORT', 'ORDER', 'don_hang_thang_11.xlsx', 'DONE', 22, 22, 0, 'Lapstore Hà Đông', 100 FROM dual
    UNION ALL SELECT 'IMPORT', 'CUSTOMER', 'khach_hang.csv', 'FAILED', 5, 0, 5, 'Lapstore Hà Đông', 60 FROM dual
    UNION ALL SELECT 'EXPORT', 'REPORT', 'doanh_thu_ngay.xlsx', 'DONE', 14, 14, 0, 'Lapstore Cầu Giấy', 10 FROM dual
) m JOIN branch b ON b.name = m.br
JOIN app_user ad ON ad.username = 'admin';

