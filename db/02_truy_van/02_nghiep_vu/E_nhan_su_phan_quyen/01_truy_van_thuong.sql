-- Module E - Nhân sự và phân quyền | TRUY VAN THUONG (mot bang, loc, sap xep, gom nhom) | De thi muc 3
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
PROMPT === E.T1. Nhan vien dang hoat dong ===
SELECT username, full_name, email, phone
FROM app_user
WHERE is_active = TRUE AND deleted_at IS NULL
ORDER BY username;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === E.T2. Danh sach vai tro (chuc danh cua ung dung) ===
SELECT code, name, is_system
FROM role
ORDER BY code;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === E.T3. So quyen theo cong (GROUP BY portal) ===
SELECT portal, COUNT(*) AS so_quyen
FROM permission
GROUP BY portal
ORDER BY so_quyen DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === E.T4. Don nghi phep dang cho duyet ===
SELECT staff_id, date_from, date_to, reason, status
FROM leave_request
WHERE status = 'PENDING'
ORDER BY date_from;
PAUSE >> Enter de sang cau tiep theo <<

