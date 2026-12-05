-- Dữ liệu cho bảng chat_session (module F). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 037.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Phiên chat
INSERT INTO chat_session (session_token, chat_type, guest_name, guest_phone, assigned_staff_id, status, closed_at)
SELECT c.tok, c.ct, c.gn, c.gp, u.id, c.st, CASE WHEN c.st = 'CLOSED' THEN SYSTIMESTAMP - NUMTODSINTERVAL(20, 'HOUR') END
FROM (
    SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9001' AS tok, 'HUMAN' AS ct, 'Khách Hoàng' AS gn, '0905551111' AS gp, 'consult01' AS staff, 'OPEN' AS st FROM dual
    UNION ALL SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9002', 'AI', 'Khách Mai', '0905552222', '-', 'WAITING' FROM dual
    UNION ALL SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9003', 'HUMAN', 'Khách Tùng', '0905553333', 'consult01', 'CLOSED' FROM dual
) c LEFT JOIN app_user u ON u.username = NULLIF(c.staff, '-');

