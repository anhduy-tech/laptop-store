-- Dữ liệu cho bảng shift_assignment (module E). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 036.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Phân ca 10 ngày (3 ngày trước đến 6 ngày sau, nghỉ mỗi 7 ngày)
INSERT INTO shift_assignment (staff_id, shift_template_id, branch_id, work_date, status, assigned_by)
SELECT u.id, t.id, b.id, d.work_date,
       CASE WHEN d.work_date < TRUNC(SYSDATE) THEN 'COMPLETED' ELSE 'SCHEDULED' END, (SELECT a.id FROM app_user a WHERE a.username = 'admin')
FROM (SELECT TRUNC(SYSDATE) + LEVEL - 4 AS work_date, LEVEL AS lv FROM dual CONNECT BY LEVEL <= 10) d
JOIN (
    SELECT 'sales01' AS un, 'Ca sáng' AS shift, 'Lapstore Hà Đông' AS br FROM dual
    UNION ALL SELECT 'sales02', 'Ca chiều', 'Lapstore Cầu Giấy' FROM dual
    UNION ALL SELECT 'consult01', 'Ca sáng', 'Lapstore Hà Đông' FROM dual
    UNION ALL SELECT 'kho01', 'Ca chiều', 'Kho tổng Long Biên' FROM dual
) m ON MOD(d.lv, 7) <> 0
JOIN app_user u ON u.username = m.un
JOIN shift_template t ON t.name = m.shift
JOIN branch b ON b.name = m.br;

