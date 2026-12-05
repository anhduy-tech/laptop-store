-- Module G - Hệ thống và báo cáo | TRUY VAN JOIN (nhieu bang) | De thi muc 3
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
PROMPT === G.J1. Nhat ky thao tac kem nguoi dung ===
SELECT a.action, a.entity_type, u.username, a.portal, a.ip_address
FROM audit_log a
JOIN app_user u ON u.id = a.user_id
ORDER BY a.id;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === G.J2. Doanh thu tung ngay theo chi nhanh ===
SELECT s.report_date, b.name AS chi_nhanh, s.total_orders, s.net_revenue, s.profit
FROM daily_sales_summary s
JOIN branch b ON b.id = s.branch_id
ORDER BY s.report_date, b.name;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === G.J3. Cau hinh ban chay (SUM units_sold) ===
SELECT p.name AS san_pham, v.sku, SUM(d.units_sold) AS da_ban, SUM(d.revenue) AS doanh_thu
FROM daily_variant_sales d
JOIN product_variant v ON v.id = d.variant_id
JOIN product p ON p.id = v.product_id
GROUP BY p.name, v.sku
ORDER BY da_ban DESC
FETCH FIRST 10 ROWS ONLY;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === G.J4. Cong viec nhap/xuat kem cac dong loi ===
SELECT j.file_name, j.status, r.row_no, r.status AS trang_thai_dong, r.message
FROM data_transfer_job j
JOIN data_transfer_job_row r ON r.job_id = j.id
ORDER BY j.file_name, r.row_no;
PAUSE >> Enter de sang cau tiep theo <<

