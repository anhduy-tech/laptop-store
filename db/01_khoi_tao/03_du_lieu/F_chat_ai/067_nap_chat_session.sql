-- Dữ liệu cho bảng chat_session (module F). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 067.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- ---------- Chat, tư vấn, AI ----------
INSERT INTO chat_session (session_token, chat_type, guest_name, guest_phone, assigned_staff_id, status)
SELECT c.tok, c.ct, c.gn, c.gp, u.id, c.st
FROM (
    SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9004' AS tok, 'HUMAN' AS ct, 'Khách Phúc' AS gn, '0905554444' AS gp, 'consult01' AS staff, 'OPEN' AS st FROM dual
    UNION ALL SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9005', 'AI', 'Khách Quỳnh', '0905555555', '-', 'WAITING' FROM dual
) c LEFT JOIN app_user u ON u.username = NULLIF(c.staff, '-');

