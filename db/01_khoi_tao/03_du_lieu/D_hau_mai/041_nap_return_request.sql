-- Dữ liệu cho bảng return_request (module D). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 041.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Yêu cầu đổi trả
INSERT INTO return_request (code, order_id, customer_id, request_type, reason, status, requested_at)
SELECT 'RT2611-0001', o.id, o.customer_id, 'RETURN', 'Máy bị lỗi màn hình sau 3 ngày sử dụng', 'REQUESTED', SYSTIMESTAMP - NUMTODSINTERVAL(24, 'HOUR')
FROM customer_order o WHERE o.order_code = 'LS2611-0006';

