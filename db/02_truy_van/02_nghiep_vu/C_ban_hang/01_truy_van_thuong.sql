-- Module C - Bán hàng, giảm giá, thanh toán, giao hàng | TRUY VAN THUONG (mot bang, loc, sap xep, gom nhom) | De thi muc 3
-- Chay bang LAPSTORE (hoac user co quyen doc). Moi cau co PAUSE de chuyen slide / chup anh.
SET ECHO ON
SET LINESIZE 230 PAGESIZE 60 WRAP OFF FEEDBACK ON VERIFY OFF SQLBLANKLINES ON
COL name FORMAT A30
COL san_pham FORMAT A34
COL thuong_hieu FORMAT A14
COL chi_nhanh FORMAT A22
COL full_name FORMAT A22
COL customer_name FORMAT A22
COL description FORMAT A30
COL variant_name FORMAT A36
COL sku FORMAT A24
COL email FORMAT A28
CONNECT lapstore/LapStore_2026@//localhost:1521/LAPTOP

PROMPT
PROMPT === C.T1. Don hang dang cho xu ly (NEW, CONFIRMED) ===
SELECT order_code, channel, status, customer_name, total_amount, placed_at
FROM customer_order
WHERE status IN ('NEW', 'CONFIRMED')
ORDER BY placed_at DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === C.T2. Khach hang dung email @example.com (LIKE) ===
SELECT full_name, phone, email
FROM customer
WHERE email LIKE '%@example.com'
ORDER BY full_name
FETCH FIRST 10 ROWS ONLY;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === C.T3. Voucher dang hieu luc ===
SELECT code, name, discount_type, discount_value, total_limit, used_count
FROM voucher
WHERE status = 'ACTIVE' AND end_at > CURRENT_TIMESTAMP
ORDER BY code;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === C.T4. Doanh thu don hoan tat theo kenh ban (GROUP BY) ===
SELECT channel, COUNT(*) AS so_don, SUM(total_amount) AS doanh_thu
FROM customer_order
WHERE status = 'COMPLETED'
GROUP BY channel
ORDER BY doanh_thu DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === C.T5. Thanh toan theo phuong thuc (GROUP BY) ===
SELECT method, COUNT(*) AS so_giao_dich, SUM(amount) AS tong_tien
FROM payment
WHERE status = 'PAID'
GROUP BY method
ORDER BY tong_tien DESC;
PAUSE >> Enter de sang cau tiep theo <<

