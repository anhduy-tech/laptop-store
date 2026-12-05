-- Dữ liệu cho bảng leave_request (module E). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 090.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO leave_request (staff_id, date_from, date_to, reason, status, approved_by)
SELECT u.id, TRUNC(SYSDATE) + m.d1, TRUNC(SYSDATE) + m.d2, m.rs, m.st,
       CASE WHEN m.st <> 'PENDING' THEN a.id END
FROM (
    SELECT 'sales01' AS un, 3 AS d1, 3 AS d2, 'Việc gia đình' AS rs, 'APPROVED' AS st FROM dual
    UNION ALL SELECT 'sales02', 5, 6, 'Khám sức khỏe định kỳ', 'PENDING' FROM dual
    UNION ALL SELECT 'consult01', 8, 8, 'Đi thi chứng chỉ', 'APPROVED' FROM dual
    UNION ALL SELECT 'kho01', 2, 4, 'Nghỉ ốm', 'REJECTED' FROM dual
    UNION ALL SELECT 'sales01', 10, 12, 'Nghỉ phép năm', 'PENDING' FROM dual
) m
JOIN app_user u ON u.username = m.un
JOIN app_user a ON a.username = 'admin';

