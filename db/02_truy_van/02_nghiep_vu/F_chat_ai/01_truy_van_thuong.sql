-- Module F - Chat và AI | TRUY VAN THUONG (mot bang, loc, sap xep, gom nhom) | De thi muc 3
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
PROMPT === F.T1. So phien chat theo trang thai (GROUP BY) ===
SELECT status, COUNT(*) AS so_phien
FROM chat_session
GROUP BY status
ORDER BY so_phien DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === F.T2. Yeu cau tu van moi chua phan cong ===
SELECT customer_name, phone, question, status
FROM consultation_request
WHERE status = 'NEW'
ORDER BY id;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === F.T3. Lan goi cong cu AI that bai ===
SELECT tool_name, result_summary, latency_ms
FROM ai_tool_call_log
WHERE status <> 'OK'
ORDER BY latency_ms DESC;
PAUSE >> Enter de sang cau tiep theo <<

