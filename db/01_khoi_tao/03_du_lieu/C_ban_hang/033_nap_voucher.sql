-- Dữ liệu cho bảng voucher (module C). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 033.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Voucher LAP10
INSERT INTO voucher (code, name, audience, discount_type, discount_value, max_discount, min_order, total_limit, per_customer_limit, used_count, reserved_count, stackable_with_campaign, start_at, end_at, status)
VALUES ('LAP10', 'Giảm 10% khi mua laptop', 'PUBLIC', 'PERCENT', 10, 3000000, 10000000, 100, 1, 2, 0, FALSE, SYSTIMESTAMP - NUMTODSINTERVAL(30, 'DAY'), SYSTIMESTAMP + NUMTODSINTERVAL(60, 'DAY'), 'ACTIVE');

-- Voucher NEWUSER
INSERT INTO voucher (code, name, audience, discount_type, discount_value, max_discount, min_order, total_limit, per_customer_limit, used_count, reserved_count, stackable_with_campaign, start_at, end_at, status)
VALUES ('NEWUSER', 'Khách mới giảm 500.000đ', 'PUBLIC', 'AMOUNT', 500000, NULL, 8000000, 50, 1, 0, 0, TRUE, SYSTIMESTAMP - NUMTODSINTERVAL(30, 'DAY'), SYSTIMESTAMP + NUMTODSINTERVAL(60, 'DAY'), 'ACTIVE');

-- Voucher đã hết lượt
INSERT INTO voucher (code, name, audience, discount_type, discount_value, max_discount, min_order, total_limit, per_customer_limit, used_count, reserved_count, stackable_with_campaign, start_at, end_at, status)
VALUES ('WELCOME200', 'Chào mừng giảm 200.000đ', 'PUBLIC', 'AMOUNT', 200000, NULL, 5000000, 30, 1, 30, 0, TRUE, SYSTIMESTAMP - NUMTODSINTERVAL(60, 'DAY'), SYSTIMESTAMP - NUMTODSINTERVAL(5, 'DAY'), 'CLOSED');

