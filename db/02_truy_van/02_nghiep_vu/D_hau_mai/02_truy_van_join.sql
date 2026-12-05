-- Module D - Hậu mãi | TRUY VAN JOIN (nhieu bang) | De thi muc 3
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
PROMPT === D.J1. Yeu cau doi tra kem don hang va khach hang ===
SELECT r.code, o.order_code, c.full_name, r.request_type, r.status
FROM return_request r
JOIN customer_order o ON o.id = r.order_id
LEFT JOIN customer c ON c.id = r.customer_id
ORDER BY r.code;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === D.J2. Chi tiet doi tra kem serial va cau hinh ===
SELECT r.code, s.serial_number, v.sku, ri.condition, ri.restock_decision, ri.refund_amount
FROM return_request_item ri
JOIN return_request r ON r.id = ri.return_request_id
JOIN serial_item s ON s.id = ri.serial_id
JOIN product_variant v ON v.id = s.variant_id
ORDER BY r.code;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === D.J3. Phieu bao hanh kem serial, san pham, khach ===
SELECT w.code, p.name AS san_pham, s.serial_number, c.full_name AS khach, w.status
FROM warranty_claim w
JOIN serial_item s ON s.id = w.serial_id
JOIN product_variant v ON v.id = s.variant_id
JOIN product p ON p.id = v.product_id
LEFT JOIN customer c ON c.id = w.customer_id
ORDER BY w.code;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === D.J4. Hoan tien kem don hang va giao dich thanh toan goc ===
SELECT f.id AS ma_hoan, o.order_code, pm.method, pm.amount AS da_thu, f.amount AS hoan, f.status
FROM refund f
JOIN customer_order o ON o.id = f.order_id
JOIN payment pm ON pm.id = f.payment_id
ORDER BY f.id;
PAUSE >> Enter de sang cau tiep theo <<

