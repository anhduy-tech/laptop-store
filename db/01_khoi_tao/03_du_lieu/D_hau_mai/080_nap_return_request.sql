-- Dữ liệu cho bảng return_request (module D). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 080.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO return_request (code, order_id, customer_id, request_type, reason, status, requested_at, approved_by, resolved_at, resolution_note)
SELECT m.code, o.id, o.customer_id, m.rt, m.rs, m.st, SYSTIMESTAMP - NUMTODSINTERVAL(m.ago, 'HOUR'),
       CASE WHEN m.st <> 'REQUESTED' THEN a.id END,
       CASE WHEN m.st IN ('COMPLETED', 'REJECTED') THEN SYSTIMESTAMP - NUMTODSINTERVAL(m.ago - 6, 'HOUR') END,
       m.note
FROM (
    SELECT 'RT2611-0002' AS code, 'CT2611-0001' AS ord, 'RETURN' AS rt, 'Máy nóng và quạt kêu to' AS rs, 'APPROVED' AS st, 72 AS ago, 'Đã duyệt, chờ khách gửi máy' AS note FROM dual
    UNION ALL SELECT 'RT2611-0003', 'CT2611-0002', 'EXCHANGE', 'Muốn đổi sang bản RAM 16 GB', 'COMPLETED', 96, 'Đã đổi máy, thu chênh lệch' FROM dual
    UNION ALL SELECT 'RT2611-0004', 'CT2611-0003', 'RETURN', 'Khách đổi ý sau 20 ngày', 'REJECTED', 60, 'Quá thời hạn đổi trả 7 ngày' FROM dual
    UNION ALL SELECT 'RT2611-0005', 'CT2611-0004', 'RETURN', 'Màn hình có điểm chết', 'RECEIVED', 48, 'Đã nhận máy, đang kiểm tra' FROM dual
) m
JOIN customer_order o ON o.order_code = m.ord
JOIN app_user a ON a.username = 'admin';

