-- Dữ liệu cho bảng audit_log (module G). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 093.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO audit_log (user_id, portal, action, entity_type, entity_id, old_value, new_value, ip_address)
SELECT u.id, m.portal, m.act, m.et, m.eid, m.ov, m.nv, m.ip
FROM (
    SELECT 'admin' AS un, 'ADMIN' AS portal, 'LOGIN' AS act, 'APP_USER' AS et, 1 AS eid, NULL AS ov, NULL AS nv, '192.168.1.10' AS ip FROM dual
    UNION ALL SELECT 'admin', 'ADMIN', 'APPROVE_PRICE', 'PRICE_HISTORY', 5, '{"status":"PENDING"}', '{"status":"APPROVED"}', '192.168.1.10' FROM dual
    UNION ALL SELECT 'kho01', 'WAREHOUSE', 'CREATE_RECEIPT', 'GOODS_RECEIPT', 4, NULL, '{"code":"PN2612-001"}', '192.168.1.21' FROM dual
    UNION ALL SELECT 'sales01', 'SALES', 'CONFIRM_ORDER', 'CUSTOMER_ORDER', 16, '{"status":"NEW"}', '{"status":"CONFIRMED"}', '192.168.1.31' FROM dual
    UNION ALL SELECT 'sales02', 'SALES', 'CANCEL_ORDER', 'CUSTOMER_ORDER', 19, '{"status":"NEW"}', '{"status":"CANCELLED"}', '192.168.1.32' FROM dual
    UNION ALL SELECT 'consult01', 'CONSULT', 'CLOSE_CHAT', 'CHAT_SESSION', 3, '{"status":"OPEN"}', '{"status":"CLOSED"}', '192.168.1.41' FROM dual
) m JOIN app_user u ON u.username = m.un;

