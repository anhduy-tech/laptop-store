-- Module B - Kho và phân phối | TRUY VAN THUONG (mot bang, loc, sap xep, gom nhom) | De thi muc 3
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
PROMPT === B.T1. Chi nhanh dang hoat dong ===
SELECT name, branch_type, address
FROM branch
WHERE is_active = TRUE
ORDER BY branch_type, name;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === B.T2. Nha cung cap ===
SELECT name, tax_code, contact_name, phone
FROM supplier
ORDER BY name;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === B.T3. Serial con trong kho co gia von tren 20 trieu ===
SELECT serial_number, cost_price, status
FROM serial_item
WHERE status = 'IN_STOCK' AND cost_price > 20000000
ORDER BY cost_price DESC
FETCH FIRST 10 ROWS ONLY;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === B.T4. Ton kha dung thap (on_hand tru held_qty nho hon hoac bang 4) ===
SELECT variant_id, branch_id, on_hand, held_qty, on_hand - held_qty AS kha_dung
FROM inventory_balance
WHERE on_hand - held_qty <= 4
ORDER BY kha_dung;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === B.T5. So serial theo trang thai (GROUP BY) ===
SELECT status, COUNT(*) AS so_serial
FROM serial_item
GROUP BY status
ORDER BY so_serial DESC;
PAUSE >> Enter de sang cau tiep theo <<

