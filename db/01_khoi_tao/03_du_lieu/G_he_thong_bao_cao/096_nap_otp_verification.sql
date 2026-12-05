-- Dữ liệu cho bảng otp_verification (module G). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 096.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO otp_verification (phone, purpose, code_hash, attempts, expires_at, verified_at, ip_address)
SELECT m.ph, m.pp, m.h, m.att, SYSTIMESTAMP + NUMTODSINTERVAL(m.exp, 'MINUTE'), CASE WHEN m.ver = 1 THEN SYSTIMESTAMP - NUMTODSINTERVAL(1, 'MINUTE') END, m.ip
FROM (
    SELECT '0901234567' AS ph, 'REGISTER' AS pp, 'a1b2c3d4e5f60718293a4b5c6d7e8f90' AS h, 1 AS att, 5 AS exp, 1 AS ver, '10.0.0.11' AS ip FROM dual
    UNION ALL SELECT '0912345678', 'LOGIN', 'b2c3d4e5f60718293a4b5c6d7e8f90a1', 0, 5, 0, '10.0.0.12' FROM dual
    UNION ALL SELECT '0933456789', 'ORDER', 'c3d4e5f60718293a4b5c6d7e8f90a1b2', 2, 3, 1, '10.0.0.13' FROM dual
    UNION ALL SELECT '0944567890', 'LOGIN', 'd4e5f60718293a4b5c6d7e8f90a1b2c3', 3, 0, 0, '10.0.0.14' FROM dual
    UNION ALL SELECT '0955678901', 'REGISTER', 'e5f60718293a4b5c6d7e8f90a1b2c3d4', 0, 5, 0, '10.0.0.15' FROM dual
) m;

