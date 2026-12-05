-- Dữ liệu cho bảng delivery (module C). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 076.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- ---------- Giao hàng, nhập kho ----------
INSERT INTO delivery (order_id, carrier_code, tracking_code, status, receiver_name, receiver_phone, receiver_address, shipping_fee, shipping_fee_source, cod_amount, expected_delivery_at, handled_by)
SELECT o.id, m.carrier, m.trk, m.st, o.customer_name, o.customer_phone, o.ship_address_line, o.shipping_fee, 'MANUAL', o.total_amount,
       SYSTIMESTAMP + NUMTODSINTERVAL(3, 'DAY'), a.id
FROM (
    SELECT 'LS2611-0001' AS code, 'GHN' AS carrier, 'GHN2612001' AS trk, 'PREPARING' AS st FROM dual
    UNION ALL SELECT 'LS2611-0004', 'GHTK', 'GHTK2612004', 'CANCELLED' FROM dual
    UNION ALL SELECT 'LS2611-0007', 'GHN', 'GHN2612007', 'PREPARING' FROM dual
) m
JOIN customer_order o ON o.order_code = m.code
JOIN app_user a ON a.username = 'sales01';

