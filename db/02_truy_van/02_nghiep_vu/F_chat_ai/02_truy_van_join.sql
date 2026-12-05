-- Module F - Chat và AI | TRUY VAN JOIN (nhieu bang) | De thi muc 3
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
PROMPT === F.J1. Phien chat kem nhan vien phu trach (LEFT JOIN) ===
SELECT s.session_token, s.chat_type, s.guest_name, u.full_name AS nhan_vien, s.status
FROM chat_session s
LEFT JOIN app_user u ON u.id = s.assigned_staff_id
ORDER BY s.id;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === F.J2. So tin nhan moi phien chat ===
SELECT s.guest_name, s.status, COUNT(m.id) AS so_tin_nhan
FROM chat_session s
LEFT JOIN chat_message m ON m.session_id = s.id
GROUP BY s.guest_name, s.status
ORDER BY so_tin_nhan DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === F.J3. Yeu cau tu van kem cau hinh may ===
SELECT c.customer_name, v.sku, p.name AS san_pham, c.status
FROM consultation_request c
JOIN product_variant v ON v.id = c.variant_id
JOIN product p ON p.id = v.product_id
ORDER BY c.id;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === F.J4. Log cong cu AI kem phien chat ===
SELECT s.guest_name, l.tool_name, l.status, l.latency_ms
FROM ai_tool_call_log l
JOIN chat_session s ON s.id = l.chat_session_id
ORDER BY l.id;
PAUSE >> Enter de sang cau tiep theo <<

