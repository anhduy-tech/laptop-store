-- Dữ liệu cho bảng permission (module E). Nguồn gốc: V6__stock_hold_release_permission.sql. Thứ tự chạy toàn cục: 048.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- V6: quyền nhả giữ máy thủ công (kho). Chỉ thêm dữ liệu, không đổi cấu trúc.
INSERT INTO permission (code, name, module, portal) VALUES ('STOCK_HOLD_RELEASE', 'Nhả giữ máy thủ công', 'inventory', 'warehouse');

