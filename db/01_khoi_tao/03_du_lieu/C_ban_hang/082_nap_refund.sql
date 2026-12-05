-- Dữ liệu cho bảng refund (module C). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 082.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO refund (payment_id, order_id, return_request_id, amount, method, status, reason, approved_by, processed_at)
SELECT x.pid, x.oid, x.rid, ROUND(x.pamt / 2), x.method,
       CASE x.rstatus WHEN 'COMPLETED' THEN 'COMPLETED' WHEN 'REJECTED' THEN 'REJECTED' ELSE 'PENDING' END,
       'Hoàn tiền theo yêu cầu ' || x.code, a.id,
       CASE WHEN x.rstatus = 'COMPLETED' THEN SYSTIMESTAMP - NUMTODSINTERVAL(12, 'HOUR') END
FROM (
    SELECT rr.id AS rid, rr.code, rr.status AS rstatus, rr.order_id AS oid, pm.id AS pid, pm.amount AS pamt, pm.method AS method,
           ROW_NUMBER() OVER (PARTITION BY rr.id ORDER BY pm.id) AS rn
    FROM return_request rr JOIN payment pm ON pm.order_id = rr.order_id
) x
JOIN app_user a ON a.username = 'admin'
WHERE x.rn = 1;

