-- Module A - Danh mục, thông số và giá | TRUY VAN JOIN (nhieu bang) | De thi muc 3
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
PROMPT === A.J1. San pham kem thuong hieu va danh muc ===
SELECT p.name AS san_pham, b.name AS thuong_hieu, c.name AS danh_muc, p.release_year
FROM product p
JOIN brand b ON b.id = p.brand_id
JOIN category c ON c.id = p.category_id
ORDER BY b.name, p.name;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === A.J2. Cau hinh kem san pham va mau sac ===
SELECT v.sku, p.name AS san_pham, co.name AS mau, v.cpu, v.ram_gb, v.storage_gb, v.current_price
FROM product_variant v
JOIN product p ON p.id = v.product_id
JOIN color co ON co.id = v.color_id
ORDER BY p.name, v.current_price;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === A.J3. So cau hinh va khoang gia theo thuong hieu ===
SELECT b.name AS thuong_hieu, COUNT(*) AS so_cau_hinh, MIN(v.current_price) AS gia_min, MAX(v.current_price) AS gia_max
FROM product_variant v
JOIN product p ON p.id = v.product_id
JOIN brand b ON b.id = p.brand_id
GROUP BY b.name
ORDER BY so_cau_hinh DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === A.J4. Gia da duoc duyet trong lich su gia ===
SELECT v.sku, ph.price, ph.effective_from, ph.status
FROM price_history ph
JOIN product_variant v ON v.id = ph.variant_id
WHERE ph.status = 'APPROVED'
ORDER BY v.sku;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === A.J5. Thuoc tinh cau hinh cua tung bien the ===
SELECT v.sku, d.name AS thuoc_tinh, NVL(a.value_text, a.value_number || '') AS gia_tri
FROM variant_attribute_value a
JOIN attribute_definition d ON d.id = a.attribute_id
JOIN product_variant v ON v.id = a.variant_id
ORDER BY v.sku, d.sort_order
FETCH FIRST 20 ROWS ONLY;
PAUSE >> Enter de sang cau tiep theo <<

