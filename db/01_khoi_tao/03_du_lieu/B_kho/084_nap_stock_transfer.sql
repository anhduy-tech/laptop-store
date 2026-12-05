-- Dữ liệu cho bảng stock_transfer (module B). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 084.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- ---------- Chuyển kho, kiểm kê ----------
INSERT INTO stock_transfer (code, from_branch_id, to_branch_id, status, shipped_by, received_by, shipped_at, received_at, note)
SELECT m.code, f.id, t.id, m.st,
       CASE WHEN m.st IN ('IN_TRANSIT', 'RECEIVED') THEN k.id END,
       CASE WHEN m.st = 'RECEIVED' THEN s.id END,
       CASE WHEN m.st IN ('IN_TRANSIT', 'RECEIVED') THEN SYSTIMESTAMP - NUMTODSINTERVAL(30, 'HOUR') END,
       CASE WHEN m.st = 'RECEIVED' THEN SYSTIMESTAMP - NUMTODSINTERVAL(6, 'HOUR') END,
       m.note
FROM (
    SELECT 'CK2611-001' AS code, 'Lapstore Hà Đông' AS dest, 'DRAFT' AS st, 'Phiếu nháp bổ sung hàng gaming' AS note FROM dual
    UNION ALL SELECT 'CK2611-002', 'Lapstore Cầu Giấy', 'IN_TRANSIT', 'Đang vận chuyển lô văn phòng' FROM dual
    UNION ALL SELECT 'CK2611-003', 'Lapstore Thanh Xuân', 'RECEIVED', 'Đã nhận đủ hàng' FROM dual
    UNION ALL SELECT 'CK2611-004', 'Lapstore Đống Đa', 'RECEIVED', 'Đã nhận đủ hàng' FROM dual
    UNION ALL SELECT 'CK2611-005', 'Lapstore Hà Đông', 'CANCELLED', 'Hủy do trùng phiếu' FROM dual
) m
JOIN branch f ON f.name = 'Kho tổng Long Biên'
JOIN branch t ON t.name = m.dest
JOIN app_user k ON k.username = 'kho01'
JOIN app_user s ON s.username = 'sales01';

