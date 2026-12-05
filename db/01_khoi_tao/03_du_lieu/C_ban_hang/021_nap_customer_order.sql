-- Dữ liệu cho bảng customer_order (module C). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 021.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Đơn hàng
INSERT INTO customer_order (order_code, channel, status, customer_id, customer_name, customer_phone, customer_email, fulfillment_method, ship_address_line, fulfill_branch_id, handled_by, confirmed_by, confirmed_at, subtotal, discount_total, shipping_fee, total_amount, payment_status, placed_at, completed_at, cancel_reason)
SELECT o.code, o.ch, o.st, c.id, c.full_name, c.phone, c.email, o.fm, NULLIF(o.addr, '-'), b.id, h.id, cf.id,
       CASE WHEN o.conf <> '-' THEN SYSTIMESTAMP - NUMTODSINTERVAL(GREATEST(o.ago - 1, 0), 'HOUR') END,
       o.sub, o.disc, o.ship, o.total, o.pst,
       SYSTIMESTAMP - NUMTODSINTERVAL(o.ago, 'HOUR'),
       CASE WHEN o.st = 'COMPLETED' THEN SYSTIMESTAMP - NUMTODSINTERVAL(o.done, 'HOUR') END,
       NULLIF(o.cancel, '-')
FROM (
    SELECT 'CT2611-0001' AS code, 'COUNTER' AS ch, 'COMPLETED' AS st, '0901234567' AS phone, 'PICKUP' AS fm, 'Lapstore Hà Đông' AS br, 'sales01' AS handler, 'sales01' AS conf, 150 AS ago, 150 AS done, 38990000 AS sub, 0 AS disc, 0 AS ship, 38990000 AS total, 'PAID' AS pst, '-' AS addr, '-' AS cancel FROM dual
    UNION ALL SELECT 'CT2611-0002', 'COUNTER', 'COMPLETED', '0912345678', 'PICKUP', 'Lapstore Cầu Giấy', 'sales02', 'sales02', 140, 140, 27990000, 0, 0, 27990000, 'PAID', '-', '-' FROM dual
    UNION ALL SELECT 'CT2611-0003', 'COUNTER', 'COMPLETED', '0933456789', 'PICKUP', 'Lapstore Hà Đông', 'sales01', 'sales01', 126, 126, 19990000, 0, 0, 19990000, 'PAID', '-', '-' FROM dual
    UNION ALL SELECT 'CT2611-0004', 'COUNTER', 'COMPLETED', '0944567890', 'PICKUP', 'Lapstore Cầu Giấy', 'sales02', 'sales02', 110, 110, 18490000, 0, 0, 18490000, 'PAID', '-', '-' FROM dual
    UNION ALL SELECT 'CT2611-0005', 'COUNTER', 'COMPLETED', '0955678901', 'PICKUP', 'Lapstore Hà Đông', 'sales01', 'sales01', 98, 98, 20990000, 0, 0, 20990000, 'PAID', '-', '-' FROM dual
    UNION ALL SELECT 'CT2611-0006', 'COUNTER', 'COMPLETED', '0966789012', 'PICKUP', 'Lapstore Cầu Giấy', 'sales02', 'sales02', 86, 86, 32500000, 0, 0, 32500000, 'PAID', '-', '-' FROM dual
    UNION ALL SELECT 'CT2611-0007', 'COUNTER', 'COMPLETED', '0977890123', 'PICKUP', 'Lapstore Hà Đông', 'sales01', 'sales01', 72, 72, 43980000, 0, 0, 43980000, 'PAID', '-', '-' FROM dual
    UNION ALL SELECT 'CT2611-0008', 'COUNTER', 'COMPLETED', '0988901234', 'PICKUP', 'Lapstore Cầu Giấy', 'sales02', 'sales02', 60, 60, 21990000, 0, 0, 21990000, 'PAID', '-', '-' FROM dual
    UNION ALL SELECT 'CT2611-0009', 'COUNTER', 'COMPLETED', '0901234567', 'PICKUP', 'Lapstore Hà Đông', 'sales01', 'sales01', 48, 48, 36900000, 0, 0, 36900000, 'PAID', '-', '-' FROM dual
    UNION ALL SELECT 'CT2611-0010', 'COUNTER', 'COMPLETED', '0912345678', 'PICKUP', 'Lapstore Cầu Giấy', 'sales02', 'sales02', 36, 36, 35990000, 0, 0, 35990000, 'PAID', '-', '-' FROM dual
    UNION ALL SELECT 'CT2611-0011', 'COUNTER', 'COMPLETED', '0933456789', 'PICKUP', 'Lapstore Hà Đông', 'sales01', 'sales01', 26, 26, 33990000, 0, 0, 33990000, 'PAID', '-', '-' FROM dual
    UNION ALL SELECT 'CT2611-0012', 'COUNTER', 'COMPLETED', '0944567890', 'PICKUP', 'Lapstore Cầu Giấy', 'sales02', 'sales02', 14, 14, 36900000, 0, 0, 36900000, 'PAID', '-', '-' FROM dual
    UNION ALL SELECT 'CT2611-0013', 'COUNTER', 'COMPLETED', '0955678901', 'PICKUP', 'Lapstore Hà Đông', 'sales01', 'sales01', 6, 6, 27500000, 0, 0, 27500000, 'PAID', '-', '-' FROM dual
    UNION ALL SELECT 'CT2611-0014', 'COUNTER', 'COMPLETED', '0966789012', 'PICKUP', 'Lapstore Cầu Giấy', 'sales02', 'sales02', 3, 3, 23490000, 0, 0, 23490000, 'PAID', '-', '-' FROM dual
    UNION ALL SELECT 'CT2611-0015', 'COUNTER', 'DRAFT', '0977890123', 'PICKUP', 'Lapstore Hà Đông', 'sales01', '-', 1, 0, 38990000, 0, 0, 38990000, 'UNPAID', '-', '-' FROM dual
    UNION ALL SELECT 'LS2611-0001', 'ONLINE', 'NEW', '0901234567', 'DELIVERY', 'Lapstore Hà Đông', '-', '-', 2, 0, 38990000, 0, 0, 38990000, 'UNPAID', '12 Nguyễn Trãi, Hà Đông, Hà Nội', '-' FROM dual
    UNION ALL SELECT 'LS2611-0002', 'ONLINE', 'CONFIRMED', '0933456789', 'PICKUP', 'Lapstore Cầu Giấy', 'sales02', 'sales02', 20, 0, 32500000, 0, 0, 32500000, 'PARTIAL', '-', '-' FROM dual
    UNION ALL SELECT 'LS2611-0003', 'ONLINE', 'COMPLETED', '0955678901', 'PICKUP', 'Lapstore Hà Đông', 'sales01', 'sales01', 100, 96, 20990000, 2099000, 0, 18891000, 'PAID', '-', '-' FROM dual
    UNION ALL SELECT 'LS2611-0004', 'ONLINE', 'CANCELLED', '0944567890', 'DELIVERY', 'Lapstore Cầu Giấy', 'sales02', '-', 70, 0, 23490000, 0, 30000, 23520000, 'UNPAID', '25 Láng Hạ, Đống Đa, Hà Nội', 'Khách đổi ý, đặt lại cấu hình khác' FROM dual
    UNION ALL SELECT 'LS2611-0005', 'ONLINE', 'SHIPPING', '0966789012', 'DELIVERY', 'Lapstore Hà Đông', 'sales01', 'sales01', 30, 0, 26990000, 0, 30000, 27020000, 'UNPAID', '5 Phạm Hùng, Nam Từ Liêm, Hà Nội', '-' FROM dual
    UNION ALL SELECT 'LS2611-0006', 'ONLINE', 'COMPLETED', '0977890123', 'DELIVERY', 'Lapstore Hà Đông', 'sales01', 'sales01', 120, 116, 33990000, 3000000, 30000, 31020000, 'PAID', '99 Trần Duy Hưng, Cầu Giấy, Hà Nội', '-' FROM dual
    UNION ALL SELECT 'LS2611-0007', 'ONLINE', 'NEW', '0988901234', 'DELIVERY', 'Lapstore Cầu Giấy', '-', '-', 1, 0, 35990000, 0, 30000, 36020000, 'UNPAID', '7 Hoàng Quốc Việt, Cầu Giấy, Hà Nội', '-' FROM dual
) o
JOIN customer c ON c.phone = o.phone
JOIN branch b ON b.name = o.br
LEFT JOIN app_user h ON h.username = NULLIF(o.handler, '-')
LEFT JOIN app_user cf ON cf.username = NULLIF(o.conf, '-');

