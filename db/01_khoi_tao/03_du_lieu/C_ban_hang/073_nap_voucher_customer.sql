-- Dữ liệu cho bảng voucher_customer (module C). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 073.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO voucher_customer (voucher_id, customer_id, assigned_by, assigned_at, expires_at, status)
SELECT v.id, c.id, a.id, SYSTIMESTAMP - NUMTODSINTERVAL(3, 'DAY'), SYSTIMESTAMP + NUMTODSINTERVAL(60, 'DAY'),
       CASE WHEN c.phone = '0901234567' THEN 'USED' ELSE 'ASSIGNED' END
FROM voucher v, app_user a,
     (SELECT id, phone, ROW_NUMBER() OVER (ORDER BY id) AS rn FROM customer) c
WHERE v.code = 'STUDENT5' AND a.username = 'admin' AND c.rn <= 5;

