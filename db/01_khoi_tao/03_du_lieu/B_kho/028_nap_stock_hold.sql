-- Dữ liệu cho bảng stock_hold (module B). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 028.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Giữ theo số lượng cho đơn online chưa giao máy
INSERT INTO stock_hold (order_id, order_item_id, variant_id, branch_id, hold_type, quantity, status, held_by, held_at, expires_at)
SELECT o.id, oi.id, oi.variant_id, o.fulfill_branch_id, 'QUANTITY', oi.quantity, 'ACTIVE', NULL, SYSTIMESTAMP, SYSTIMESTAMP + NUMTODSINTERVAL(1, 'DAY')
FROM customer_order o JOIN order_item oi ON oi.order_id = o.id
WHERE o.order_code IN ('LS2611-0001', 'LS2611-0002', 'LS2611-0007');

-- Giữ theo serial (đơn quầy đang mở, đơn đang giao)
INSERT INTO stock_hold (order_id, order_item_id, variant_id, branch_id, hold_type, serial_id, quantity, status, held_by, held_at, expires_at)
SELECT o.id, oi.id, s.variant_id, s.branch_id, 'SERIAL', s.id, 1, 'ACTIVE', u.id, SYSTIMESTAMP, SYSTIMESTAMP + NUMTODSINTERVAL(1, 'DAY')
FROM (
    SELECT 'CT2611-0015' AS code, 'ROG-G16-I7-16-1T-002' AS sn, 'sales01' AS un FROM dual
    UNION ALL SELECT 'LS2611-0005', 'KATANA15-I7-16-512-001', 'sales01' FROM dual
) m JOIN customer_order o ON o.order_code = m.code JOIN order_item oi ON oi.order_id = o.id
JOIN serial_item s ON s.serial_number = m.sn JOIN app_user u ON u.username = m.un;

