-- Dữ liệu cho bảng permission (module E). Nguồn gốc: V1__initial_schema.sql. Thứ tự chạy toàn cục: 002.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO permission (code, name, module, portal) VALUES ('PORTAL_SALES',        'Vào phân hệ bán hàng',      'portal',    'sales');

INSERT INTO permission (code, name, module, portal) VALUES ('PORTAL_CONSULT',      'Vào phân hệ tư vấn',        'portal',    'consult');

INSERT INTO permission (code, name, module, portal) VALUES ('PORTAL_WAREHOUSE',    'Vào phân hệ kho và giảm giá','portal',   'warehouse');

INSERT INTO permission (code, name, module, portal) VALUES ('ADMIN_ACCESS',        'Vào phân hệ quản trị',      'portal',    'admin');

INSERT INTO permission (code, name, module, portal) VALUES ('ORDER_COUNTER_CREATE','Mở đơn tại quầy',            'sales',     'sales');

INSERT INTO permission (code, name, module, portal) VALUES ('ORDER_FULFILL',       'Xử lý và gán serial đơn',   'sales',     'sales');

INSERT INTO permission (code, name, module, portal) VALUES ('ORDER_CANCEL',        'Hủy đơn',                   'sales',     'sales');

INSERT INTO permission (code, name, module, portal) VALUES ('DISCOUNT_MANUAL',     'Giảm giá tay',              'sales',     'sales');

INSERT INTO permission (code, name, module, portal) VALUES ('CHAT_REPLY',          'Trả lời chat khách',        'chat',      'consult');

INSERT INTO permission (code, name, module, portal) VALUES ('STOCK_RECEIVE',       'Nhập kho',                  'inventory', 'warehouse');

INSERT INTO permission (code, name, module, portal) VALUES ('STOCK_TRANSFER',      'Chuyển kho',                'inventory', 'warehouse');

INSERT INTO permission (code, name, module, portal) VALUES ('CAMPAIGN_MANAGE',     'Quản lý đợt giảm giá',      'sales',     'warehouse');

INSERT INTO permission (code, name, module, portal) VALUES ('VOUCHER_MANAGE',      'Quản lý voucher',           'sales',     'warehouse');

INSERT INTO permission (code, name, module, portal) VALUES ('PRICE_PROPOSE',       'Đề xuất đổi giá',           'catalog',   'warehouse');

INSERT INTO permission (code, name, module, portal) VALUES ('PRICE_APPROVE',       'Duyệt đổi giá',             'catalog',   'admin');

INSERT INTO permission (code, name, module, portal) VALUES ('COST_VIEW',           'Xem giá vốn',               'catalog',   'admin');

INSERT INTO permission (code, name, module, portal) VALUES ('SHIFT_MANAGE',        'Xếp ca, chỉnh chấm công',   'staff',     'admin');

INSERT INTO permission (code, name, module, portal) VALUES ('REPORT_VIEW',         'Xem và xuất báo cáo',       'reporting', 'admin');

INSERT INTO permission (code, name, module, portal) VALUES ('USER_MANAGE',         'Quản lý tài khoản nhân viên','staff',    'admin');

