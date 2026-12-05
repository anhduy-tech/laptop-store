-- Dữ liệu cho bảng attendance (module E). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 088.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- ---------- Nhân sự: chấm công, bàn giao ca, nghỉ phép ----------
INSERT INTO attendance (assignment_id, check_in, check_out, late_minutes, note)
SELECT a.id,
       CAST(a.work_date AS TIMESTAMP) + NUMTODSINTERVAL(8, 'HOUR') + NUMTODSINTERVAL(MOD(a.rn, 4) * 5, 'MINUTE'),
       CAST(a.work_date AS TIMESTAMP) + NUMTODSINTERVAL(17, 'HOUR'),
       MOD(a.rn, 4) * 5,
       CASE WHEN MOD(a.rn, 4) > 0 THEN 'Đi muộn' END
FROM (SELECT id, work_date, ROW_NUMBER() OVER (ORDER BY work_date, id) AS rn
      FROM shift_assignment WHERE status = 'COMPLETED') a
WHERE a.rn <= 8;

