-- Dữ liệu cho bảng campaign (module C). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 031.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Campaign Back to School
INSERT INTO campaign (code, name, discount_type, discount_value, max_discount, min_order_value, priority, is_stackable, status, start_at, end_at, approved_by)
VALUES ('BTS2611', 'Back to School', 'PERCENT', 8, 2000000, 10000000, 10, FALSE, 'ACTIVE', SYSTIMESTAMP - NUMTODSINTERVAL(10, 'DAY'), SYSTIMESTAMP + NUMTODSINTERVAL(20, 'DAY'), (SELECT a.id FROM app_user a WHERE a.username = 'admin'));

-- Campaign Black Friday
INSERT INTO campaign (code, name, discount_type, discount_value, max_discount, min_order_value, priority, is_stackable, status, start_at, end_at)
VALUES ('BF2611', 'Black Friday', 'AMOUNT', 1000000, NULL, 15000000, 20, TRUE, 'SCHEDULED', SYSTIMESTAMP + NUMTODSINTERVAL(17, 'DAY'), SYSTIMESTAMP + NUMTODSINTERVAL(20, 'DAY'));

-- Campaign đã kết thúc
INSERT INTO campaign (code, name, discount_type, discount_value, max_discount, min_order_value, priority, is_stackable, status, start_at, end_at, approved_by)
VALUES ('SUMMER26', 'Hè rực rỡ', 'PERCENT', 5, 1500000, 8000000, 5, FALSE, 'ENDED', SYSTIMESTAMP - NUMTODSINTERVAL(120, 'DAY'), SYSTIMESTAMP - NUMTODSINTERVAL(60, 'DAY'), (SELECT a.id FROM app_user a WHERE a.username = 'admin'));

