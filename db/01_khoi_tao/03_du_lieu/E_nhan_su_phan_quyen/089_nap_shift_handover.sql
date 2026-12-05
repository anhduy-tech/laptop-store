-- Dữ liệu cho bảng shift_handover (module E). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 089.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO shift_handover (assignment_id, receiver_id, expected_cash, handed_cash, cash_variance, received_cash, receive_variance, note, status, confirmed_by, confirmed_at)
SELECT a.id, r.id, 5000000 + a.rn * 1000000, 5000000 + a.rn * 1000000 - MOD(a.rn, 3) * 50000, 0 - MOD(a.rn, 3) * 50000,
       CASE WHEN a.rn >= 2 THEN 5000000 + a.rn * 1000000 - MOD(a.rn, 3) * 50000 END,
       CASE WHEN a.rn >= 2 THEN 0 END,
       CASE WHEN MOD(a.rn, 3) > 0 THEN 'Thiếu tiền lẻ, đã giải trình' END,
       CASE WHEN a.rn = 1 THEN 'PENDING' WHEN a.rn <= 3 THEN 'CONFIRMED' ELSE 'CLOSED' END,
       CASE WHEN a.rn >= 2 THEN ad.id END,
       CASE WHEN a.rn >= 2 THEN SYSTIMESTAMP - NUMTODSINTERVAL(a.rn, 'HOUR') END
FROM (SELECT id, ROW_NUMBER() OVER (ORDER BY work_date, id) AS rn
      FROM shift_assignment WHERE status = 'COMPLETED') a
JOIN app_user r ON r.username = 'sales02'
JOIN app_user ad ON ad.username = 'admin'
WHERE a.rn <= 5;

