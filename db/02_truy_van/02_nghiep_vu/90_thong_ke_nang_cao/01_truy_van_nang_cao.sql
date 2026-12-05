-- Truy van NANG CAO: long nhau, nhom, ham thong ke (RANK, ROW_NUMBER, ROLLUP, SUM OVER...) | De thi muc 3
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
PROMPT ################ NHOM: CO BAN ################
PROMPT
PROMPT === Q1. San pham dang kinh doanh, moi nhat truoc ===
SELECT id, name, series, release_year
FROM product
WHERE status = 'ACTIVE'
ORDER BY release_year DESC, name;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q2. Cau hinh gia 20-40 trieu, RAM tu 16 GB tro len ===
SELECT sku, variant_name, cpu, ram_gb, storage_gb, current_price
FROM product_variant
WHERE current_price BETWEEN 20000000 AND 40000000
  AND ram_gb >= 16
ORDER BY current_price;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q3. Khach hang dung email @example.com (LIKE), 10 nguoi dau ===
SELECT full_name, phone, email
FROM customer
WHERE email LIKE '%@example.com'
ORDER BY full_name
FETCH FIRST 10 ROWS ONLY;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT ################ NHOM: JOIN ################
PROMPT
PROMPT === Q4. San pham kem thuong hieu va danh muc (JOIN 3 bang) ===
SELECT p.name AS san_pham, b.name AS thuong_hieu, c.name AS danh_muc, p.release_year
FROM product p
JOIN brand b ON b.id = p.brand_id
JOIN category c ON c.id = p.category_id
ORDER BY b.name, p.name;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q5. Chi tiet don hang da hoan tat (JOIN 4 bang) ===
SELECT o.order_code, o.customer_name, p.name AS san_pham, oi.quantity, oi.line_total
FROM customer_order o
JOIN order_item oi ON oi.order_id = o.id
JOIN product_variant v ON v.id = oi.variant_id
JOIN product p ON p.id = v.product_id
WHERE o.status = 'COMPLETED'
ORDER BY o.order_code;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q6. Cau hinh chua tung duoc ban (LEFT JOIN ... IS NULL) ===
SELECT v.sku, p.name AS san_pham, v.current_price
FROM product_variant v
JOIN product p ON p.id = v.product_id
LEFT JOIN order_item oi ON oi.variant_id = v.id
WHERE oi.id IS NULL
ORDER BY p.name, v.sku;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT ################ NHOM: NHOM ################
PROMPT
PROMPT === Q7. So don va doanh thu theo trang thai don (GROUP BY) ===
SELECT status, COUNT(*) AS so_don, SUM(total_amount) AS doanh_thu
FROM customer_order
GROUP BY status
ORDER BY so_don DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q8. Doanh thu theo chi nhanh, chi lay chi nhanh tren 100 trieu (GROUP BY + HAVING) ===
SELECT b.name AS chi_nhanh, COUNT(*) AS so_don, SUM(o.total_amount) AS doanh_thu
FROM customer_order o
JOIN branch b ON b.id = o.fulfill_branch_id
WHERE o.status = 'COMPLETED'
GROUP BY b.name
HAVING SUM(o.total_amount) > 100000000
ORDER BY doanh_thu DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q9. So may ban ra theo thuong hieu (bo don huy) ===
SELECT b.name AS thuong_hieu, SUM(oi.quantity) AS so_may_ban
FROM order_item oi
JOIN customer_order o ON o.id = oi.order_id
JOIN product_variant v ON v.id = oi.variant_id
JOIN product p ON p.id = v.product_id
JOIN brand b ON b.id = p.brand_id
WHERE o.status <> 'CANCELLED'
GROUP BY b.name
ORDER BY so_may_ban DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT ################ NHOM: LONG ################
PROMPT
PROMPT === Q10. Cau hinh co gia cao hon gia trung binh toan cua hang (subquery vo huong) ===
SELECT sku, variant_name, current_price
FROM product_variant
WHERE current_price > (SELECT AVG(current_price) FROM product_variant)
ORDER BY current_price DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q11. Cau hinh dat hon gia trung binh cua CUNG thuong hieu (subquery tuong quan) ===
SELECT v.sku, p.name, v.current_price
FROM product_variant v
JOIN product p ON p.id = v.product_id
WHERE v.current_price > (SELECT AVG(v2.current_price)
                         FROM product_variant v2
                         JOIN product p2 ON p2.id = v2.product_id
                         WHERE p2.brand_id = p.brand_id)
ORDER BY p.name, v.current_price DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q12. Khach hang da mua may thuong hieu ASUS (IN + subquery long nhieu tang) ===
SELECT c.full_name, c.phone
FROM customer c
WHERE c.id IN (SELECT o.customer_id
               FROM customer_order o
               JOIN order_item oi ON oi.order_id = o.id
               JOIN product_variant v ON v.id = oi.variant_id
               JOIN product p ON p.id = v.product_id
               JOIN brand b ON b.id = p.brand_id
               WHERE b.name = 'ASUS')
ORDER BY c.full_name;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q13. San pham chua co don hang nao (NOT EXISTS) ===
SELECT p.id, p.name
FROM product p
WHERE NOT EXISTS (SELECT 1
                  FROM product_variant v
                  JOIN order_item oi ON oi.variant_id = v.id
                  WHERE v.product_id = p.id)
ORDER BY p.name;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT ################ NHOM: THONG KE ################
PROMPT
PROMPT === Q14. Thong ke gia theo thuong hieu: dem, nho nhat, lon nhat, trung binh, do lech chuan ===
SELECT b.name AS thuong_hieu,
       COUNT(*) AS so_cau_hinh,
       MIN(v.current_price) AS gia_min,
       MAX(v.current_price) AS gia_max,
       ROUND(AVG(v.current_price)) AS gia_tb,
       ROUND(STDDEV(v.current_price)) AS do_lech_chuan
FROM product_variant v
JOIN product p ON p.id = v.product_id
JOIN brand b ON b.id = p.brand_id
GROUP BY b.name
ORDER BY gia_tb DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q15. Xep hang khach hang theo tong chi tieu (RANK) ===
SELECT customer_name,
       SUM(total_amount) AS tong_chi_tieu,
       RANK() OVER (ORDER BY SUM(total_amount) DESC) AS xep_hang
FROM customer_order
WHERE status = 'COMPLETED'
GROUP BY customer_name
ORDER BY xep_hang;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q16. May doanh thu cao nhat cua tung thuong hieu (ROW_NUMBER + PARTITION BY) ===
SELECT thuong_hieu, san_pham, doanh_thu
FROM (SELECT b.name AS thuong_hieu, p.name AS san_pham,
             SUM(oi.line_total) AS doanh_thu,
             ROW_NUMBER() OVER (PARTITION BY b.name ORDER BY SUM(oi.line_total) DESC) AS rn
      FROM order_item oi
      JOIN customer_order o ON o.id = oi.order_id
      JOIN product_variant v ON v.id = oi.variant_id
      JOIN product p ON p.id = v.product_id
      JOIN brand b ON b.id = p.brand_id
      WHERE o.status = 'COMPLETED'
      GROUP BY b.name, p.name)
WHERE rn = 1
ORDER BY doanh_thu DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q17. Doanh thu theo chi nhanh va kenh ban, co dong tong (ROLLUP) ===
SELECT NVL(b.name, 'TONG CONG') AS chi_nhanh,
       CASE WHEN b.name IS NOT NULL AND o.channel IS NULL THEN 'Cong chi nhanh'
            ELSE NVL(o.channel, '-') END AS kenh,
       SUM(o.total_amount) AS doanh_thu
FROM customer_order o
JOIN branch b ON b.id = o.fulfill_branch_id
WHERE o.status = 'COMPLETED'
GROUP BY ROLLUP (b.name, o.channel)
ORDER BY b.name, o.channel;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q18. Doanh thu theo thang va luy ke (TRUNC + SUM OVER) ===
SELECT TRUNC(placed_at, 'MM') AS thang,
       SUM(total_amount) AS doanh_thu,
       SUM(SUM(total_amount)) OVER (ORDER BY TRUNC(placed_at, 'MM')) AS luy_ke
FROM customer_order
WHERE status = 'COMPLETED'
GROUP BY TRUNC(placed_at, 'MM')
ORDER BY thang;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q19. Phan khuc gia: Pho thong / Tam trung / Cao cap (CASE) ===
SELECT phan_khuc, COUNT(*) AS so_cau_hinh
FROM (SELECT CASE WHEN current_price < 20000000 THEN 'Pho thong'
                  WHEN current_price < 35000000 THEN 'Tam trung'
                  ELSE 'Cao cap' END AS phan_khuc
      FROM product_variant)
GROUP BY phan_khuc
ORDER BY so_cau_hinh DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === Q20. Ton kho serial theo chi nhanh va trang thai (dem co dieu kien) ===
SELECT b.name AS chi_nhanh,
       COUNT(CASE WHEN s.status = 'IN_STOCK' THEN 1 END) AS con_hang,
       COUNT(CASE WHEN s.status = 'SOLD' THEN 1 END) AS da_ban,
       COUNT(CASE WHEN s.status = 'IN_TRANSIT' THEN 1 END) AS dang_chuyen,
       COUNT(*) AS tong_serial
FROM serial_item s
JOIN branch b ON b.id = s.branch_id
GROUP BY b.name
ORDER BY b.name;
PAUSE >> Enter de sang cau tiep theo <<

