-- Dữ liệu cho bảng user_role (module E). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 015.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Gán vai trò (bỏ qua nếu đã có)
INSERT INTO user_role (user_id, role_id, granted_at)
SELECT u.id, r.id, SYSTIMESTAMP
FROM (
    SELECT 'admin' AS un, 'ADMIN' AS rc FROM dual
    UNION ALL SELECT 'sales01', 'SALES' FROM dual
    UNION ALL SELECT 'sales02', 'SALES' FROM dual
    UNION ALL SELECT 'consult01', 'CONSULTANT' FROM dual
    UNION ALL SELECT 'kho01', 'WAREHOUSE_PROMO' FROM dual
) m JOIN app_user u ON u.username = m.un JOIN role r ON r.code = m.rc
WHERE NOT EXISTS (SELECT 1 FROM user_role x WHERE x.user_id = u.id AND x.role_id = r.id);

