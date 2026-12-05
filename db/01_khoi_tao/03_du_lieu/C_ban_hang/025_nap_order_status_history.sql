-- Dữ liệu cho bảng order_status_history (module C). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 025.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Lịch sử đơn: tạo
INSERT INTO order_status_history (order_id, from_status, to_status, changed_by, changed_at, reason)
SELECT o.id, NULL, CASE WHEN o.channel = 'COUNTER' THEN 'DRAFT' ELSE 'NEW' END, o.handled_by, o.placed_at, NULL
FROM customer_order o;

-- Lịch sử đơn: xác nhận
INSERT INTO order_status_history (order_id, from_status, to_status, changed_by, changed_at, reason)
SELECT o.id, CASE WHEN o.channel = 'COUNTER' THEN 'DRAFT' ELSE 'NEW' END, 'CONFIRMED', o.confirmed_by, o.confirmed_at, NULL
FROM customer_order o WHERE o.confirmed_at IS NOT NULL;

-- Lịch sử đơn: hoàn tất
INSERT INTO order_status_history (order_id, from_status, to_status, changed_by, changed_at, reason)
SELECT o.id, 'CONFIRMED', 'COMPLETED', o.handled_by, o.completed_at, NULL
FROM customer_order o WHERE o.status = 'COMPLETED';

-- Lịch sử đơn: hủy
INSERT INTO order_status_history (order_id, from_status, to_status, changed_by, changed_at, reason)
SELECT o.id, 'NEW', 'CANCELLED', o.handled_by, o.placed_at + NUMTODSINTERVAL(1, 'HOUR'), o.cancel_reason
FROM customer_order o WHERE o.status = 'CANCELLED';

