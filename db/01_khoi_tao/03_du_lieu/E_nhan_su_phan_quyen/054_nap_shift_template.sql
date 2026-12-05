-- Dữ liệu cho bảng shift_template (module E). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 054.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO shift_template (branch_id, name, start_time, end_time)
SELECT NULL, 'Ca tối', '17:00', '22:00' FROM dual
    UNION ALL SELECT NULL, 'Ca hành chính', '08:00', '17:00' FROM dual;

