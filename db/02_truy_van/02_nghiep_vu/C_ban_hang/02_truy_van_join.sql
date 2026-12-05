-- Module C - Bán hàng, giảm giá, thanh toán, giao hàng | TRUY VAN JOIN (nhieu bang) | De thi muc 3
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
PROMPT === C.J1. Chi tiet don hang da hoan tat ===
SELECT o.order_code, o.customer_name, p.name AS san_pham, oi.quantity, oi.line_total
FROM customer_order o
JOIN order_item oi ON oi.order_id = o.id
JOIN product_variant v ON v.id = oi.variant_id
JOIN product p ON p.id = v.product_id
WHERE o.status = 'COMPLETED'
ORDER BY o.order_code;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === C.J2. Don hang kem chi nhanh xu ly va khach hang dang ky (LEFT JOIN) ===
SELECT o.order_code, o.status, b.name AS chi_nhanh, c.full_name AS khach_dang_ky, o.total_amount
FROM customer_order o
JOIN branch b ON b.id = o.fulfill_branch_id
LEFT JOIN customer c ON c.id = o.customer_id
ORDER BY o.order_code;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === C.J3. Doanh thu theo chi nhanh (HAVING tren 100 trieu) ===
SELECT b.name AS chi_nhanh, COUNT(*) AS so_don, SUM(o.total_amount) AS doanh_thu
FROM customer_order o
JOIN branch b ON b.id = o.fulfill_branch_id
WHERE o.status = 'COMPLETED'
GROUP BY b.name
HAVING SUM(o.total_amount) > 100000000
ORDER BY doanh_thu DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === C.J4. Luot dung voucher kem don hang ===
SELECT v.code AS voucher, o.order_code, r.status, r.discount_amount
FROM voucher_redemption r
JOIN voucher v ON v.id = r.voucher_id
JOIN customer_order o ON o.id = r.order_id
ORDER BY v.code, o.order_code;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === C.J5. Don giao hang: don vi van chuyen va ma van don ===
SELECT o.order_code, d.carrier_code, d.tracking_code, d.status
FROM delivery d
JOIN customer_order o ON o.id = d.order_id
ORDER BY o.order_code;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === C.J6. Hoa don kem don hang va nguoi lap ===
SELECT i.invoice_no, o.order_code, u.full_name AS nguoi_lap, i.total_amount, i.status
FROM invoice i
JOIN customer_order o ON o.id = i.order_id
JOIN app_user u ON u.id = i.issued_by
ORDER BY i.invoice_no;
PAUSE >> Enter de sang cau tiep theo <<

