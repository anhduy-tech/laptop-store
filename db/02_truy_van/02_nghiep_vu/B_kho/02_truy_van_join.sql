-- Module B - Kho và phân phối | TRUY VAN JOIN (nhieu bang) | De thi muc 3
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
PROMPT === B.J1. Ton kho theo chi nhanh va cau hinh ===
SELECT b.name AS chi_nhanh, v.sku, i.on_hand, i.held_qty
FROM inventory_balance i
JOIN branch b ON b.id = i.branch_id
JOIN product_variant v ON v.id = i.variant_id
ORDER BY b.name, v.sku;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === B.J2. Phieu nhap kem nha cung cap va chi nhanh ===
SELECT g.code, s.name AS nha_cung_cap, b.name AS chi_nhanh, g.status, g.received_at
FROM goods_receipt g
JOIN supplier s ON s.id = g.supplier_id
JOIN branch b ON b.id = g.branch_id
ORDER BY g.code;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === B.J3. Gia tri tung phieu nhap (SUM quantity * unit_cost) ===
SELECT g.code, SUM(i.quantity) AS so_may, SUM(i.quantity * i.unit_cost) AS gia_tri
FROM goods_receipt g
JOIN goods_receipt_item i ON i.receipt_id = g.id
GROUP BY g.code
ORDER BY gia_tri DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === B.J4. Serial kem cau hinh va chi nhanh ===
SELECT s.serial_number, v.sku, b.name AS chi_nhanh, s.status
FROM serial_item s
JOIN product_variant v ON v.id = s.variant_id
JOIN branch b ON b.id = s.branch_id
ORDER BY s.serial_number
FETCH FIRST 15 ROWS ONLY;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === B.J5. Phieu chuyen kho: kho di, kho den, so serial ===
SELECT t.code, f.name AS kho_di, d.name AS kho_den, t.status, COUNT(i.id) AS so_serial
FROM stock_transfer t
JOIN branch f ON f.id = t.from_branch_id
JOIN branch d ON d.id = t.to_branch_id
LEFT JOIN stock_transfer_item i ON i.transfer_id = t.id
GROUP BY t.code, f.name, d.name, t.status
ORDER BY t.code;
PAUSE >> Enter de sang cau tiep theo <<

