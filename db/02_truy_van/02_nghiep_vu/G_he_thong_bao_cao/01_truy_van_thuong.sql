-- Module G - Hệ thống và báo cáo | TRUY VAN THUONG (mot bang, loc, sap xep, gom nhom) | De thi muc 3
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
PROMPT === G.T1. Cau hinh he thong ===
SELECT setting_key, setting_value, value_type
FROM system_setting
ORDER BY setting_key;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === G.T2. Thong bao chua doc ===
SELECT user_id, type, title
FROM user_notification
WHERE is_read = FALSE
ORDER BY id;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === G.T3. Thong bao gui loi hoac dang cho ===
SELECT channel, recipient, template_code, status, retry_count
FROM notification_log
WHERE status <> 'SENT'
ORDER BY id;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === G.T4. Cong viec nhap/xuat du lieu theo trang thai (GROUP BY) ===
SELECT job_type, status, COUNT(*) AS so_job, SUM(total_rows) AS tong_dong
FROM data_transfer_job
GROUP BY job_type, status
ORDER BY job_type, status;
PAUSE >> Enter de sang cau tiep theo <<

