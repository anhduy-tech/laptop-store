-- Module A - Danh mục, thông số và giá | TRUY VAN THUONG (mot bang, loc, sap xep, gom nhom) | De thi muc 3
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
PROMPT === A.T1. Thuong hieu dang hoat dong ===
SELECT id, name
FROM brand
WHERE is_active = TRUE
ORDER BY name;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === A.T2. San pham phat hanh tu nam 2024, moi nhat truoc ===
SELECT name, series, release_year
FROM product
WHERE release_year >= 2024 AND status = 'ACTIVE'
ORDER BY release_year DESC, name;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === A.T3. Cau hinh RAM tu 16 GB va SSD tu 512 GB, sap theo gia ===
SELECT sku, variant_name, ram_gb, storage_gb, current_price
FROM product_variant
WHERE ram_gb >= 16 AND storage_gb >= 512
ORDER BY current_price;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === A.T4. So cau hinh va gia trung binh theo muc RAM (GROUP BY) ===
SELECT ram_gb, COUNT(*) AS so_cau_hinh, ROUND(AVG(current_price)) AS gia_tb
FROM product_variant
GROUP BY ram_gb
ORDER BY ram_gb;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === A.T5. Danh muc san pham theo thu tu hien thi ===
SELECT name, slug, sort_order
FROM category
ORDER BY sort_order;
PAUSE >> Enter de sang cau tiep theo <<

