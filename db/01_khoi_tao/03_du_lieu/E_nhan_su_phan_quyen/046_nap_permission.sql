-- Dữ liệu cho bảng permission (module E). Nguồn gốc: V5__stocktake_permission.sql. Thứ tự chạy toàn cục: 046.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- V5: quyền kiểm kê kho (tạo phiên, quét serial, đóng phiên, áp dụng điều chỉnh). Chỉ thêm dữ liệu, không đổi cấu trúc.
INSERT INTO permission (code, name, module, portal) VALUES ('STOCK_STOCKTAKE', 'Kiểm kê kho', 'inventory', 'warehouse');

