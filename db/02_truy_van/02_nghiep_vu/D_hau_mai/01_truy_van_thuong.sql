-- Module D - Hậu mãi | TRUY VAN THUONG (mot bang, loc, sap xep, gom nhom) | De thi muc 3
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
PROMPT === D.T1. So yeu cau doi tra theo trang thai (GROUP BY) ===
SELECT status, COUNT(*) AS so_yeu_cau
FROM return_request
GROUP BY status
ORDER BY so_yeu_cau DESC;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === D.T2. Phieu bao hanh dang xu ly ===
SELECT code, status, received_at
FROM warranty_claim
WHERE status IN ('RECEIVED', 'DIAGNOSING', 'REPAIRING')
ORDER BY received_at;
PAUSE >> Enter de sang cau tiep theo <<

PROMPT
PROMPT === D.T3. Yeu cau doi tra loai RETURN, moi nhat truoc ===
SELECT code, reason, status, requested_at
FROM return_request
WHERE request_type = 'RETURN'
ORDER BY requested_at DESC;
PAUSE >> Enter de sang cau tiep theo <<

