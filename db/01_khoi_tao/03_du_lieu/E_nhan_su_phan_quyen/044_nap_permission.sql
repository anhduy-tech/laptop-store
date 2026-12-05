-- Dữ liệu cho bảng permission (module E). Nguồn gốc: V3__product_manage_permission.sql. Thứ tự chạy toàn cục: 044.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- V3: quyền quản lý thông tin sản phẩm (xem/sửa product + variant, KHÔNG gồm giá: giá đi qua đề xuất -> duyệt, BR-06)
INSERT INTO permission (code, name, module, portal) VALUES ('PRODUCT_MANAGE', 'Sửa thông tin sản phẩm', 'catalog', 'warehouse');

