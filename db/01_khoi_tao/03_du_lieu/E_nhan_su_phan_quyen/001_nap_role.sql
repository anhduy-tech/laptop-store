-- Dữ liệu cho bảng role (module E). Nguồn gốc: V1__initial_schema.sql. Thứ tự chạy toàn cục: 001.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- =====================================================================
INSERT INTO role (code, name, description, is_system) VALUES ('SALES',          'Bán hàng',           'Lên đơn quầy, xử lý đơn online',          TRUE);

INSERT INTO role (code, name, description, is_system) VALUES ('CONSULTANT',     'Tư vấn',             'Trả lời chat, nhận yêu cầu tư vấn',       TRUE);

INSERT INTO role (code, name, description, is_system) VALUES ('WAREHOUSE_PROMO','Kho và giảm giá',    'Nhập kho, chuyển kho, đợt giảm giá, voucher', TRUE);

INSERT INTO role (code, name, description, is_system) VALUES ('ADMIN',          'Quản trị',           'Toàn quyền, duyệt giá, ca làm, báo cáo',  TRUE);

