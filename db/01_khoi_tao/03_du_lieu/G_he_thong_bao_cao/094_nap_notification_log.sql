-- Dữ liệu cho bảng notification_log (module G). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 094.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO notification_log (channel, recipient, template_code, ref_type, ref_id, status, retry_count, error_message, sent_at)
SELECT m.ch, m.rcp, m.tpl, m.rt, m.rid, m.st, m.rc, m.err, CASE WHEN m.st = 'SENT' THEN SYSTIMESTAMP - NUMTODSINTERVAL(5, 'HOUR') END
FROM (
    SELECT 'EMAIL' AS ch, 'an.nguyen@example.com' AS rcp, 'ORDER_CONFIRMED' AS tpl, 'ORDER' AS rt, 16 AS rid, 'SENT' AS st, 0 AS rc, CAST(NULL AS VARCHAR2(10)) AS err FROM dual
    UNION ALL SELECT 'SMS', '0912345678', 'OTP_CODE', 'OTP', 1, 'SENT', 0, NULL FROM dual
    UNION ALL SELECT 'IN_APP', 'sales01', 'NEW_ONLINE_ORDER', 'ORDER', 22, 'SENT', 0, NULL FROM dual
    UNION ALL SELECT 'EMAIL', 'linh.dang@example.com', 'ORDER_SHIPPED', 'ORDER', 20, 'FAILED', 3, 'Hộp thư đầy' FROM dual
    UNION ALL SELECT 'SMS', '0988901234', 'DELIVERY_REMINDER', 'ORDER', 22, 'PENDING', 0, NULL FROM dual
) m;

