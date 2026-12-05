-- Dữ liệu cho bảng stocktake (module B). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 086.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO stocktake (code, branch_id, status, scope, started_by, closed_by, started_at, closed_at)
SELECT m.code, b.id, m.st, m.scope, u.id,
       CASE WHEN m.st = 'CLOSED' THEN u.id END,
       SYSTIMESTAMP - NUMTODSINTERVAL(m.ago, 'HOUR'),
       CASE WHEN m.st = 'CLOSED' THEN SYSTIMESTAMP - NUMTODSINTERVAL(m.ago - 2, 'HOUR') END
FROM (
    SELECT 'KK2611-001' AS code, 'Kho tổng Long Biên' AS br, 'CLOSED' AS st, 'Toàn kho' AS scope, 120 AS ago FROM dual
    UNION ALL SELECT 'KK2611-002', 'Lapstore Hà Đông', 'CLOSED', 'Máy gaming', 96 FROM dual
    UNION ALL SELECT 'KK2611-003', 'Lapstore Cầu Giấy', 'CLOSED', 'Toàn cửa hàng', 72 FROM dual
    UNION ALL SELECT 'KK2611-004', 'Lapstore Thanh Xuân', 'OPEN', 'Máy mỏng nhẹ', 24 FROM dual
    UNION ALL SELECT 'KK2611-005', 'Lapstore Đống Đa', 'CANCELLED', 'Toàn cửa hàng', 12 FROM dual
) m
JOIN branch b ON b.name = m.br
JOIN app_user u ON u.username = 'kho01';

