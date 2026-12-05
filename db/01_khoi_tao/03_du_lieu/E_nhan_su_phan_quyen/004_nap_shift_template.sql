-- Dữ liệu cho bảng shift_template (module E). Nguồn gốc: V1__initial_schema.sql. Thứ tự chạy toàn cục: 004.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Ca làm dùng chung (branch_id rỗng)
INSERT INTO shift_template (branch_id, name, start_time, end_time, is_active) VALUES (NULL, 'Ca sáng',  '08:00', '12:00', TRUE);

INSERT INTO shift_template (branch_id, name, start_time, end_time, is_active) VALUES (NULL, 'Ca chiều', '13:00', '17:30', TRUE);

INSERT INTO shift_template (branch_id, name, start_time, end_time, is_active) VALUES (NULL, 'Ca tối',   '17:30', '21:30', TRUE);

