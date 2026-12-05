-- Dữ liệu cho bảng delivery (module C). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 027.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Giao hàng
INSERT INTO delivery (order_id, carrier_code, tracking_code, status, receiver_name, receiver_phone, receiver_address, shipping_fee, shipping_fee_source, cod_amount, expected_delivery_at, shipped_at, delivered_at, handled_by)
SELECT o.id, 'GHN', CASE o.order_code WHEN 'LS2611-0005' THEN 'GHN2611005' ELSE 'GHN2611006' END,
       CASE o.status WHEN 'COMPLETED' THEN 'DELIVERED' ELSE 'SHIPPING' END,
       o.customer_name, o.customer_phone, o.ship_address_line, o.shipping_fee, 'MANUAL', o.total_amount,
       CASE o.status WHEN 'COMPLETED' THEN o.completed_at ELSE SYSTIMESTAMP + NUMTODSINTERVAL(2, 'DAY') END,
       o.placed_at + NUMTODSINTERVAL(2, 'HOUR'),
       CASE o.status WHEN 'COMPLETED' THEN o.completed_at END,
       o.handled_by
FROM customer_order o WHERE o.order_code IN ('LS2611-0005', 'LS2611-0006');

