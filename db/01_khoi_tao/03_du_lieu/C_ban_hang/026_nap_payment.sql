-- Dữ liệu cho bảng payment (module C). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 026.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Thanh toán đủ cho đơn hoàn tất
INSERT INTO payment (order_id, method, payment_type, amount, tendered_amount, change_amount, status, received_by, paid_at)
SELECT o.id, m.method, 'FULL', o.total_amount, o.total_amount, 0, 'PAID', o.handled_by, o.completed_at
FROM (
    SELECT 'CT2611-0001' AS code, 'CASH' AS method FROM dual
    UNION ALL SELECT 'CT2611-0002', 'CARD_POS' FROM dual
    UNION ALL SELECT 'CT2611-0003', 'BANK_TRANSFER' FROM dual
    UNION ALL SELECT 'CT2611-0004', 'CASH' FROM dual
    UNION ALL SELECT 'CT2611-0005', 'CARD_POS' FROM dual
    UNION ALL SELECT 'CT2611-0006', 'BANK_TRANSFER' FROM dual
    UNION ALL SELECT 'CT2611-0007', 'CASH' FROM dual
    UNION ALL SELECT 'CT2611-0008', 'CARD_POS' FROM dual
    UNION ALL SELECT 'CT2611-0009', 'BANK_TRANSFER' FROM dual
    UNION ALL SELECT 'CT2611-0010', 'CARD_POS' FROM dual
    UNION ALL SELECT 'CT2611-0011', 'CASH' FROM dual
    UNION ALL SELECT 'CT2611-0012', 'BANK_TRANSFER' FROM dual
    UNION ALL SELECT 'CT2611-0013', 'CARD_POS' FROM dual
    UNION ALL SELECT 'CT2611-0014', 'CASH' FROM dual
    UNION ALL SELECT 'LS2611-0003', 'BANK_TRANSFER' FROM dual
    UNION ALL SELECT 'LS2611-0006', 'COD' FROM dual
) m JOIN customer_order o ON o.order_code = m.code;

-- Đặt cọc đơn online đã xác nhận
INSERT INTO payment (order_id, method, payment_type, amount, status, reference_code, received_by, paid_at)
SELECT o.id, 'BANK_TRANSFER', 'DEPOSIT', 5000000, 'PAID', 'CK261105001', o.confirmed_by, o.confirmed_at
FROM customer_order o WHERE o.order_code = 'LS2611-0002';

