-- Dữ liệu cho bảng system_setting (module G). Nguồn gốc: V1__initial_schema.sql. Thứ tự chạy toàn cục: 005.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Cấu hình hệ thống (updated_by/updated_at để trống khi seed)
INSERT INTO system_setting (setting_key, setting_value, value_type, description) VALUES ('hold.counter.minutes',  '10', 'INT', 'Thời hạn giữ máy ở quầy, gia hạn bằng heartbeat');

INSERT INTO system_setting (setting_key, setting_value, value_type, description) VALUES ('hold.online.minutes',   '30', 'INT', 'Thời hạn giữ số lượng cho đơn online chưa xác nhận');

INSERT INTO system_setting (setting_key, setting_value, value_type, description) VALUES ('voucher.reserve.minutes','15', 'INT', 'Thời hạn giữ lượt voucher RESERVED');

INSERT INTO system_setting (setting_key, setting_value, value_type, description) VALUES ('return.window.days',    '7',  'INT', 'Số ngày đổi trả mặc định khi variant không đặt riêng');

INSERT INTO system_setting (setting_key, setting_value, value_type, description) VALUES ('shift.max.hours.week',  '48', 'INT', 'Giới hạn giờ làm mỗi tuần khi xếp ca (ShiftConflictException)');

INSERT INTO system_setting (setting_key, setting_value, value_type, description) VALUES ('login.max.failures',    '5',  'INT', 'Số lần đăng nhập sai trước khi khóa tạm');

INSERT INTO system_setting (setting_key, setting_value, value_type, description) VALUES ('login.lock.minutes',    '15', 'INT', 'Thời gian khóa tạm tài khoản');

INSERT INTO system_setting (setting_key, setting_value, value_type, description) VALUES ('ai.rate.per.hour',      '20', 'INT', 'Số câu hỏi AI mỗi IP mỗi giờ');

