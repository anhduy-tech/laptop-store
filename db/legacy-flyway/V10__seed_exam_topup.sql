-- =====================================================================
-- V10__seed_exam_topup.sql : bổ sung dữ liệu mẫu để MỖI BẢNG có tối thiểu 5 bản ghi
-- (yêu cầu mục 2 của đề thi Công nghệ Oracle). Chạy sau V1..V9, không sửa dữ liệu cũ.
-- Quy ước: tra cứu khóa ngoại bằng khóa tự nhiên (mã đơn, SKU, username, tên chi nhánh)
-- nên không phụ thuộc giá trị id. Không có khối PL/SQL, Flyway tách lệnh theo dấu chấm phẩy.
-- =====================================================================

-- ---------- Danh mục nền ----------
INSERT INTO branch (name, address, phone, branch_type)
SELECT 'Lapstore Thanh Xuân', '210 Nguyễn Trãi, Thanh Xuân, Hà Nội', '0243 111 0004', 'STORE' FROM dual
    UNION ALL SELECT 'Lapstore Đống Đa', '55 Tây Sơn, Đống Đa, Hà Nội', '0243 111 0005', 'STORE' FROM dual;

INSERT INTO supplier (name, tax_code, contact_name, phone, address)
SELECT 'HACOM', '0100000004', 'Phạm Minh Đức', '0243110004', 'Hà Nội' FROM dual
    UNION ALL SELECT 'Phong Vũ', '0100000005', 'Đỗ Thu Trang', '0281110005', 'TP. Hồ Chí Minh' FROM dual;

INSERT INTO color (name, hex_code) VALUES ('Vàng đồng', '#B08D57');

INSERT INTO role (code, name, description, is_system)
VALUES ('BRANCH_MANAGER', 'Quản lý chi nhánh', 'Theo dõi doanh thu, tồn kho và nhân sự của một chi nhánh', FALSE);

INSERT INTO shift_template (branch_id, name, start_time, end_time)
SELECT NULL, 'Ca tối', '17:00', '22:00' FROM dual
    UNION ALL SELECT NULL, 'Ca hành chính', '08:00', '17:00' FROM dual;

-- ---------- Thuộc tính sản phẩm ----------
INSERT INTO attribute_group (name, sort_order)
SELECT 'Cấu hình máy', 1 FROM dual
    UNION ALL SELECT 'Màn hình', 2 FROM dual
    UNION ALL SELECT 'Pin và trọng lượng', 3 FROM dual
    UNION ALL SELECT 'Hệ điều hành', 4 FROM dual
    UNION ALL SELECT 'Kết nối và cổng', 5 FROM dual;

INSERT INTO attribute_definition (group_id, code, name, data_type, unit, applies_to, is_filterable, is_comparable, sort_order)
SELECT g.id, d.code, d.name, d.dt, d.unit, d.ap, d.flt, d.cmp, d.so
FROM (
    SELECT 'Cấu hình máy' AS grp, 'cpu' AS code, 'CPU' AS name, 'TEXT' AS dt, '-' AS unit, 'VARIANT' AS ap, TRUE AS flt, TRUE AS cmp, 1 AS so FROM dual
    UNION ALL SELECT 'Cấu hình máy', 'gpu', 'GPU', 'TEXT', '-', 'VARIANT', TRUE, TRUE, 2 FROM dual
    UNION ALL SELECT 'Cấu hình máy', 'ram', 'RAM', 'NUMBER', 'GB', 'VARIANT', TRUE, TRUE, 3 FROM dual
    UNION ALL SELECT 'Cấu hình máy', 'storage', 'Ổ cứng', 'NUMBER', 'GB', 'VARIANT', TRUE, TRUE, 4 FROM dual
    UNION ALL SELECT 'Màn hình', 'screen_size', 'Kích thước màn hình', 'NUMBER', 'inch', 'PRODUCT', TRUE, TRUE, 5 FROM dual
    UNION ALL SELECT 'Màn hình', 'refresh_rate', 'Tần số quét', 'NUMBER', 'Hz', 'PRODUCT', TRUE, TRUE, 6 FROM dual
    UNION ALL SELECT 'Pin và trọng lượng', 'weight', 'Trọng lượng', 'NUMBER', 'kg', 'PRODUCT', FALSE, TRUE, 7 FROM dual
    UNION ALL SELECT 'Pin và trọng lượng', 'battery', 'Dung lượng pin', 'NUMBER', 'Wh', 'PRODUCT', FALSE, TRUE, 8 FROM dual
    UNION ALL SELECT 'Hệ điều hành', 'os', 'Hệ điều hành', 'TEXT', '-', 'PRODUCT', TRUE, TRUE, 9 FROM dual
) d JOIN attribute_group g ON g.name = d.grp;

UPDATE attribute_definition SET unit = NULL WHERE unit = '-';

INSERT INTO attribute_option (attribute_id, value, display_name)
SELECT d.id, x.cpu, x.cpu
FROM (SELECT DISTINCT cpu FROM product_variant WHERE cpu IS NOT NULL) x
JOIN attribute_definition d ON d.code = 'cpu';

INSERT INTO attribute_option (attribute_id, value, display_name)
SELECT d.id, x.gpu, x.gpu
FROM (SELECT DISTINCT gpu FROM product_variant WHERE gpu IS NOT NULL) x
JOIN attribute_definition d ON d.code = 'gpu';

INSERT INTO attribute_option (attribute_id, value, display_name, sort_order)
SELECT d.id, x.ram_gb || '', x.ram_gb || ' GB', x.ram_gb
FROM (SELECT DISTINCT ram_gb FROM product_variant WHERE ram_gb IS NOT NULL) x
JOIN attribute_definition d ON d.code = 'ram';

INSERT INTO attribute_option (attribute_id, value, display_name, sort_order)
SELECT d.id, x.storage_gb || '',
       CASE WHEN x.storage_gb >= 1024 THEN (x.storage_gb / 1024) || ' TB' ELSE x.storage_gb || ' GB' END,
       x.storage_gb
FROM (SELECT DISTINCT storage_gb FROM product_variant WHERE storage_gb IS NOT NULL) x
JOIN attribute_definition d ON d.code = 'storage';

INSERT INTO product_attribute_value (product_id, attribute_id, value_number)
SELECT p.id, d.id,
       CASE WHEN p.name LIKE '%16%' THEN 16 WHEN p.name LIKE '%15%' THEN 15.6
            WHEN p.name LIKE '%13%' THEN 13.6 ELSE 14 END
FROM product p JOIN attribute_definition d ON d.code = 'screen_size';

INSERT INTO product_attribute_value (product_id, attribute_id, value_text)
SELECT p.id, d.id, CASE WHEN p.name LIKE 'MacBook%' THEN 'macOS' ELSE 'Windows 11' END
FROM product p JOIN attribute_definition d ON d.code = 'os';

INSERT INTO variant_attribute_value (variant_id, attribute_id, value_number)
SELECT v.id, d.id, v.ram_gb FROM product_variant v JOIN attribute_definition d ON d.code = 'ram' WHERE v.ram_gb IS NOT NULL;

INSERT INTO variant_attribute_value (variant_id, attribute_id, value_number)
SELECT v.id, d.id, v.storage_gb FROM product_variant v JOIN attribute_definition d ON d.code = 'storage' WHERE v.storage_gb IS NOT NULL;

INSERT INTO variant_attribute_value (variant_id, attribute_id, value_text)
SELECT v.id, d.id, v.cpu FROM product_variant v JOIN attribute_definition d ON d.code = 'cpu' WHERE v.cpu IS NOT NULL;

-- ---------- Nhóm sản phẩm và ảnh ----------
INSERT INTO product_group (name, description)
SELECT 'Laptop gaming', 'Máy hiệu năng cao cho chơi game' FROM dual
    UNION ALL SELECT 'Mỏng nhẹ', 'Máy di động, pin tốt cho sinh viên' FROM dual
    UNION ALL SELECT 'Văn phòng - doanh nhân', 'Máy bền bỉ, bảo mật cho doanh nghiệp' FROM dual
    UNION ALL SELECT 'Đồ họa - kỹ thuật', 'Máy trạm cho dựng phim và thiết kế 3D' FROM dual
    UNION ALL SELECT 'Thương hiệu ASUS', 'Toàn bộ sản phẩm ASUS đang bán' FROM dual;

INSERT INTO product_group_item (group_id, product_id)
SELECT g.id, p.id
FROM (
    SELECT 'Laptop gaming' AS gname, 'laptop-gaming' AS slug FROM dual
    UNION ALL SELECT 'Mỏng nhẹ', 'laptop-mong-nhe' FROM dual
    UNION ALL SELECT 'Văn phòng - doanh nhân', 'laptop-van-phong' FROM dual
    UNION ALL SELECT 'Đồ họa - kỹ thuật', 'laptop-do-hoa' FROM dual
) m
JOIN product_group g ON g.name = m.gname
JOIN category c ON c.slug = m.slug
JOIN product p ON p.category_id = c.id;

INSERT INTO product_group_item (group_id, product_id)
SELECT g.id, p.id
FROM product_group g JOIN brand b ON b.name = 'ASUS' JOIN product p ON p.brand_id = b.id
WHERE g.name = 'Thương hiệu ASUS';

INSERT INTO product_image (product_id, url, is_primary, sort_order)
SELECT x.id, 'data:image/svg+xml;utf8,<svg xmlns=''http://www.w3.org/2000/svg'' viewBox=''0 0 4 3''><rect width=''4'' height=''3'' fill=''%23e2e8f0''/></svg>', TRUE, 0
FROM (SELECT id, ROW_NUMBER() OVER (ORDER BY id) AS rn FROM product) x
WHERE x.rn <= 6;

-- ---------- Giỏ hàng, địa chỉ khách ----------
INSERT INTO cart (cart_token, customer_id, status, expires_at)
SELECT m.tok, c.id, m.st, SYSTIMESTAMP + NUMTODSINTERVAL(m.d, 'DAY')
FROM (
    SELECT '8a1f0000-0000-4000-8000-000000000001' AS tok, '0901234567' AS phone, 'ACTIVE' AS st, 7 AS d FROM dual
    UNION ALL SELECT '8a1f0000-0000-4000-8000-000000000002', '0912345678', 'ACTIVE', 7 FROM dual
    UNION ALL SELECT '8a1f0000-0000-4000-8000-000000000003', '0933456789', 'ORDERED', 7 FROM dual
    UNION ALL SELECT '8a1f0000-0000-4000-8000-000000000004', '0944567890', 'ACTIVE', 3 FROM dual
    UNION ALL SELECT '8a1f0000-0000-4000-8000-000000000005', '-', 'ACTIVE', 1 FROM dual
) m LEFT JOIN customer c ON c.phone = NULLIF(m.phone, '-');

INSERT INTO cart_item (cart_id, variant_id, quantity)
SELECT ct.id, v.id, m.q
FROM (
    SELECT '8a1f0000-0000-4000-8000-000000000001' AS tok, 'ROG-G16-I7-16-1T' AS sku, 1 AS q FROM dual
    UNION ALL SELECT '8a1f0000-0000-4000-8000-000000000001', 'MBA13-M3-8-256', 1 FROM dual
    UNION ALL SELECT '8a1f0000-0000-4000-8000-000000000002', 'SWIFTGO14-I5-16-512', 1 FROM dual
    UNION ALL SELECT '8a1f0000-0000-4000-8000-000000000003', 'XPS13-U7-16-512', 1 FROM dual
    UNION ALL SELECT '8a1f0000-0000-4000-8000-000000000004', 'KATANA15-I5-8-512', 2 FROM dual
    UNION ALL SELECT '8a1f0000-0000-4000-8000-000000000004', 'E14G6-U5-16-512', 1 FROM dual
    UNION ALL SELECT '8a1f0000-0000-4000-8000-000000000005', 'MBA13-M3-16-512', 1 FROM dual
) m
JOIN cart ct ON ct.cart_token = m.tok
JOIN product_variant v ON v.sku = m.sku;

INSERT INTO customer_address (customer_id, receiver_name, receiver_phone, province_code, district_code, ward_code, address_line, is_default)
SELECT c.id, c.full_name, c.phone, '01', '268', '09709', 'Số ' || c.id || ' ngõ 12 đường Láng, Hà Nội', TRUE
FROM customer c;

-- ---------- Chat, tư vấn, AI ----------
INSERT INTO chat_session (session_token, chat_type, guest_name, guest_phone, assigned_staff_id, status)
SELECT c.tok, c.ct, c.gn, c.gp, u.id, c.st
FROM (
    SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9004' AS tok, 'HUMAN' AS ct, 'Khách Phúc' AS gn, '0905554444' AS gp, 'consult01' AS staff, 'OPEN' AS st FROM dual
    UNION ALL SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9005', 'AI', 'Khách Quỳnh', '0905555555', '-', 'WAITING' FROM dual
) c LEFT JOIN app_user u ON u.username = NULLIF(c.staff, '-');

INSERT INTO consultation_request (customer_name, phone, variant_id, question, status, assigned_to)
SELECT m.cn, m.ph, v.id, m.q, m.st, u.id
FROM (
    SELECT 'Khách Phúc' AS cn, '0905554444' AS ph, 'LAT5450-U5-16-512' AS sku, 'Cần máy văn phòng bền, bảo hành tại nhà.' AS q, 'ASSIGNED' AS st, 'consult01' AS staff FROM dual
    UNION ALL SELECT 'Khách Quỳnh', '0905555555', 'MBA13-M3-8-256', 'Sinh viên thiết kế, máy này có đủ dùng không?', 'NEW', '-' FROM dual
    UNION ALL SELECT 'Khách Sơn', '0905556666', 'ROG-G16-I7-16-512', 'Có trả góp 0% cho máy gaming không?', 'CLOSED', 'consult01' FROM dual
) m
JOIN product_variant v ON v.sku = m.sku
LEFT JOIN app_user u ON u.username = NULLIF(m.staff, '-');

INSERT INTO ai_tool_call_log (chat_session_id, tool_name, arguments, result_summary, status, latency_ms)
SELECT s.id, m.tool, m.args, m.res, m.st, m.ms
FROM (
    SELECT 'search_products' AS tool, '{"budget":20000000,"purpose":"lap trinh"}' AS args, 'Tra ve 4 cau hinh phu hop' AS res, 'OK' AS st, 420 AS ms FROM dual
    UNION ALL SELECT 'check_stock', '{"sku":"SWIFTGO14-I5-16-512"}', 'Con 5 may tai Ha Dong', 'OK', 180 FROM dual
    UNION ALL SELECT 'compare_variants', '{"skus":["MBA13-M3-8-256","MBA13-M3-16-512"]}', 'So sanh RAM va o cung', 'OK', 510 FROM dual
    UNION ALL SELECT 'get_order_status', '{"order_code":"LS2611-0005"}', 'Don dang giao', 'OK', 95 FROM dual
    UNION ALL SELECT 'recommend_laptop', '{"purpose":"do hoa"}', 'Khong tim thay ngan sach', 'ERROR', 1200 FROM dual
) m
JOIN chat_session s ON s.session_token = '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9002';

-- ---------- Khuyến mãi, voucher ----------
INSERT INTO campaign (code, name, discount_type, discount_value, max_discount, min_order_value, priority, is_stackable, status, start_at, end_at, approved_by)
SELECT 'TET27', 'Mua sắm Tết 2027', 'PERCENT', 5, 1500000, 12000000, 15, FALSE, 'SCHEDULED',
       SYSTIMESTAMP + NUMTODSINTERVAL(60, 'DAY'), SYSTIMESTAMP + NUMTODSINTERVAL(75, 'DAY'), a.id
FROM app_user a WHERE a.username = 'admin';

INSERT INTO campaign (code, name, discount_type, discount_value, max_discount, min_order_value, priority, is_stackable, status, start_at, end_at, approved_by)
SELECT 'GAMING500', 'Gaming giảm 500.000đ', 'AMOUNT', 500000, NULL, 20000000, 12, TRUE, 'ACTIVE',
       SYSTIMESTAMP - NUMTODSINTERVAL(5, 'DAY'), SYSTIMESTAMP + NUMTODSINTERVAL(25, 'DAY'), a.id
FROM app_user a WHERE a.username = 'admin';

INSERT INTO campaign_scope (owner_type, owner_id, scope_type, is_exclude)
SELECT 'CAMPAIGN', c.id, 'ALL', FALSE FROM campaign c WHERE c.code = 'TET27';

INSERT INTO campaign_scope (owner_type, owner_id, scope_type, target_id, is_exclude)
SELECT 'CAMPAIGN', c.id, 'CATEGORY', g.id, FALSE FROM campaign c, category g
WHERE c.code = 'GAMING500' AND g.slug = 'laptop-gaming';

INSERT INTO voucher (code, name, audience, discount_type, discount_value, max_discount, min_order, total_limit, per_customer_limit, used_count, reserved_count, stackable_with_campaign, start_at, end_at, status)
VALUES ('STUDENT5', 'Sinh viên giảm 5%', 'PERSONAL', 'PERCENT', 5, 1000000, 8000000, 50, 1, 1, 0, FALSE,
        SYSTIMESTAMP - NUMTODSINTERVAL(10, 'DAY'), SYSTIMESTAMP + NUMTODSINTERVAL(90, 'DAY'), 'ACTIVE');

INSERT INTO voucher (code, name, audience, discount_type, discount_value, max_discount, min_order, total_limit, per_customer_limit, used_count, reserved_count, stackable_with_campaign, start_at, end_at, status)
VALUES ('FREESHIP', 'Miễn phí vận chuyển', 'PUBLIC', 'AMOUNT', 30000, NULL, 5000000, 200, 2, 0, 0, TRUE,
        SYSTIMESTAMP - NUMTODSINTERVAL(2, 'DAY'), SYSTIMESTAMP + NUMTODSINTERVAL(45, 'DAY'), 'ACTIVE');

INSERT INTO voucher_customer (voucher_id, customer_id, assigned_by, assigned_at, expires_at, status)
SELECT v.id, c.id, a.id, SYSTIMESTAMP - NUMTODSINTERVAL(3, 'DAY'), SYSTIMESTAMP + NUMTODSINTERVAL(60, 'DAY'),
       CASE WHEN c.phone = '0901234567' THEN 'USED' ELSE 'ASSIGNED' END
FROM voucher v, app_user a,
     (SELECT id, phone, ROW_NUMBER() OVER (ORDER BY id) AS rn FROM customer) c
WHERE v.code = 'STUDENT5' AND a.username = 'admin' AND c.rn <= 5;

INSERT INTO voucher_redemption (voucher_id, order_id, customer_id, customer_phone, status, discount_amount, reserved_at, used_at)
SELECT v.id, o.id, o.customer_id, o.customer_phone, m.st, m.amt, o.placed_at,
       CASE WHEN m.st = 'USED' THEN o.completed_at END
FROM (
    SELECT 'NEWUSER' AS vcode, 'CT2611-0001' AS code, 'USED' AS st, 500000 AS amt FROM dual
    UNION ALL SELECT 'NEWUSER', 'CT2611-0002', 'USED', 500000 FROM dual
    UNION ALL SELECT 'FREESHIP', 'LS2611-0002', 'RESERVED', 30000 FROM dual
) m
JOIN voucher v ON v.code = m.vcode
JOIN customer_order o ON o.order_code = m.code;

INSERT INTO order_discount_line (order_id, source_type, source_id, name_snapshot, amount, reason)
SELECT o.id, m.stype, COALESCE(v.id, c.id), m.nm, m.amt, m.rs
FROM (
    SELECT 'CT2611-0001' AS code, 'VOUCHER' AS stype, 'NEWUSER' AS ref, 'NEWUSER' AS nm, 500000 AS amt, 'Voucher khách mới' AS rs FROM dual
    UNION ALL SELECT 'CT2611-0002', 'VOUCHER', 'NEWUSER', 'NEWUSER', 500000, 'Voucher khách mới' FROM dual
    UNION ALL SELECT 'LS2611-0002', 'VOUCHER', 'FREESHIP', 'FREESHIP', 30000, 'Miễn phí vận chuyển' FROM dual
) m
JOIN customer_order o ON o.order_code = m.code
LEFT JOIN voucher v ON v.code = m.ref
LEFT JOIN campaign c ON c.code = m.ref AND v.id IS NULL;

-- ---------- Giao hàng, nhập kho ----------
INSERT INTO delivery (order_id, carrier_code, tracking_code, status, receiver_name, receiver_phone, receiver_address, shipping_fee, shipping_fee_source, cod_amount, expected_delivery_at, handled_by)
SELECT o.id, m.carrier, m.trk, m.st, o.customer_name, o.customer_phone, o.ship_address_line, o.shipping_fee, 'MANUAL', o.total_amount,
       SYSTIMESTAMP + NUMTODSINTERVAL(3, 'DAY'), a.id
FROM (
    SELECT 'LS2611-0001' AS code, 'GHN' AS carrier, 'GHN2612001' AS trk, 'PREPARING' AS st FROM dual
    UNION ALL SELECT 'LS2611-0004', 'GHTK', 'GHTK2612004', 'CANCELLED' FROM dual
    UNION ALL SELECT 'LS2611-0007', 'GHN', 'GHN2612007', 'PREPARING' FROM dual
) m
JOIN customer_order o ON o.order_code = m.code
JOIN app_user a ON a.username = 'sales01';

INSERT INTO goods_receipt (code, supplier_id, branch_id, received_by, received_at, status, note)
SELECT r.code, s.id, b.id, a.id, SYSTIMESTAMP - NUMTODSINTERVAL(2, 'DAY'), 'DRAFT', r.note
FROM (
    SELECT 'PN2612-001' AS code, 'HACOM' AS sup, 'Lapstore Thanh Xuân' AS br, 'Phiếu nhập nháp cho cửa hàng Thanh Xuân' AS note FROM dual
    UNION ALL SELECT 'PN2612-002', 'Phong Vũ', 'Lapstore Đống Đa', 'Phiếu nhập nháp cho cửa hàng Đống Đa' FROM dual
) r
JOIN supplier s ON s.name = r.sup
JOIN branch b ON b.name = r.br
JOIN app_user a ON a.username = 'admin';

INSERT INTO goods_receipt_item (receipt_id, variant_id, quantity, unit_cost)
SELECT g.id, v.id, m.q, m.cost
FROM (
    SELECT 'PN2612-001' AS code, 'KATANA15-I5-8-512' AS sku, 3 AS q, 17500000 AS cost FROM dual
    UNION ALL SELECT 'PN2612-001', 'SWIFTGO14-I5-16-512', 2, 16800000 FROM dual
    UNION ALL SELECT 'PN2612-002', 'E14G6-U5-16-512', 4, 17200000 FROM dual
    UNION ALL SELECT 'PN2612-002', 'LAT5450-U5-16-512', 2, 18500000 FROM dual
) m
JOIN goods_receipt g ON g.code = m.code
JOIN product_variant v ON v.sku = m.sku;

-- ---------- Hóa đơn, đổi trả, hoàn tiền, bảo hành ----------
INSERT INTO invoice (invoice_no, order_id, issued_at, issued_by, buyer_name, buyer_address, total_amount, status)
SELECT 'HD2611-' || LPAD(x.rn, 4, '0'), x.id, x.completed_at, a.id, x.customer_name, 'Hà Nội', x.total_amount, 'ISSUED'
FROM (SELECT id, completed_at, customer_name, total_amount,
             ROW_NUMBER() OVER (ORDER BY id) AS rn
      FROM customer_order WHERE status = 'COMPLETED') x
JOIN app_user a ON a.username = 'admin'
WHERE x.rn <= 6;

INSERT INTO return_request (code, order_id, customer_id, request_type, reason, status, requested_at, approved_by, resolved_at, resolution_note)
SELECT m.code, o.id, o.customer_id, m.rt, m.rs, m.st, SYSTIMESTAMP - NUMTODSINTERVAL(m.ago, 'HOUR'),
       CASE WHEN m.st <> 'REQUESTED' THEN a.id END,
       CASE WHEN m.st IN ('COMPLETED', 'REJECTED') THEN SYSTIMESTAMP - NUMTODSINTERVAL(m.ago - 6, 'HOUR') END,
       m.note
FROM (
    SELECT 'RT2611-0002' AS code, 'CT2611-0001' AS ord, 'RETURN' AS rt, 'Máy nóng và quạt kêu to' AS rs, 'APPROVED' AS st, 72 AS ago, 'Đã duyệt, chờ khách gửi máy' AS note FROM dual
    UNION ALL SELECT 'RT2611-0003', 'CT2611-0002', 'EXCHANGE', 'Muốn đổi sang bản RAM 16 GB', 'COMPLETED', 96, 'Đã đổi máy, thu chênh lệch' FROM dual
    UNION ALL SELECT 'RT2611-0004', 'CT2611-0003', 'RETURN', 'Khách đổi ý sau 20 ngày', 'REJECTED', 60, 'Quá thời hạn đổi trả 7 ngày' FROM dual
    UNION ALL SELECT 'RT2611-0005', 'CT2611-0004', 'RETURN', 'Màn hình có điểm chết', 'RECEIVED', 48, 'Đã nhận máy, đang kiểm tra' FROM dual
) m
JOIN customer_order o ON o.order_code = m.ord
JOIN app_user a ON a.username = 'admin';

INSERT INTO return_request_item (return_request_id, serial_id, order_item_id, condition, restock_decision, refund_amount)
SELECT x.rid, x.sid, x.oiid, x.cond, x.rest, x.amt
FROM (
    SELECT rr.id AS rid, s.id AS sid, oi.id AS oiid,
           CASE rr.status WHEN 'COMPLETED' THEN 'GOOD' WHEN 'RECEIVED' THEN 'DAMAGED' ELSE 'UNCHECKED' END AS cond,
           CASE rr.status WHEN 'COMPLETED' THEN 'RESTOCK' WHEN 'RECEIVED' THEN 'DEFECTIVE' END AS rest,
           oi.unit_price AS amt,
           ROW_NUMBER() OVER (PARTITION BY rr.id ORDER BY s.id) AS rn
    FROM return_request rr
    JOIN order_item oi ON oi.order_id = rr.order_id
    JOIN serial_item s ON s.order_item_id = oi.id
) x
WHERE x.rn = 1;

INSERT INTO refund (payment_id, order_id, return_request_id, amount, method, status, reason, approved_by, processed_at)
SELECT x.pid, x.oid, x.rid, ROUND(x.pamt / 2), x.method,
       CASE x.rstatus WHEN 'COMPLETED' THEN 'COMPLETED' WHEN 'REJECTED' THEN 'REJECTED' ELSE 'PENDING' END,
       'Hoàn tiền theo yêu cầu ' || x.code, a.id,
       CASE WHEN x.rstatus = 'COMPLETED' THEN SYSTIMESTAMP - NUMTODSINTERVAL(12, 'HOUR') END
FROM (
    SELECT rr.id AS rid, rr.code, rr.status AS rstatus, rr.order_id AS oid, pm.id AS pid, pm.amount AS pamt, pm.method AS method,
           ROW_NUMBER() OVER (PARTITION BY rr.id ORDER BY pm.id) AS rn
    FROM return_request rr JOIN payment pm ON pm.order_id = rr.order_id
) x
JOIN app_user a ON a.username = 'admin'
WHERE x.rn = 1;

INSERT INTO warranty_claim (code, serial_id, customer_id, issue_description, received_at, in_warranty, status, handled_by, resolution, repair_cost, completed_at)
SELECT 'BH2611-' || LPAD(x.rn, 4, '0'), x.sid, x.cid,
       CASE x.rn WHEN 1 THEN 'Máy không lên nguồn sau khi sạc' WHEN 2 THEN 'Bàn phím liệt một số phím'
                 WHEN 3 THEN 'Pin chai nhanh, dùng dưới 1 giờ' WHEN 4 THEN 'Màn hình sọc ngang' ELSE 'Loa rè khi mở to' END,
       SYSTIMESTAMP - NUMTODSINTERVAL(x.rn * 24, 'HOUR'), TRUE,
       CASE x.rn WHEN 1 THEN 'RECEIVED' WHEN 2 THEN 'DIAGNOSING' WHEN 3 THEN 'REPAIRING' WHEN 4 THEN 'DONE' ELSE 'RETURNED' END,
       a.id,
       CASE WHEN x.rn >= 4 THEN 'Đã thay linh kiện chính hãng' END,
       CASE WHEN x.rn >= 4 THEN 0 END,
       CASE WHEN x.rn >= 4 THEN SYSTIMESTAMP - NUMTODSINTERVAL(x.rn * 2, 'HOUR') END
FROM (SELECT s.id AS sid, o.customer_id AS cid, ROW_NUMBER() OVER (ORDER BY s.id) AS rn
      FROM serial_item s
      JOIN order_item oi ON oi.id = s.order_item_id
      JOIN customer_order o ON o.id = oi.order_id
      WHERE s.status = 'SOLD') x
JOIN app_user a ON a.username = 'sales01'
WHERE x.rn <= 5;

-- ---------- Chuyển kho, kiểm kê ----------
INSERT INTO stock_transfer (code, from_branch_id, to_branch_id, status, shipped_by, received_by, shipped_at, received_at, note)
SELECT m.code, f.id, t.id, m.st,
       CASE WHEN m.st IN ('IN_TRANSIT', 'RECEIVED') THEN k.id END,
       CASE WHEN m.st = 'RECEIVED' THEN s.id END,
       CASE WHEN m.st IN ('IN_TRANSIT', 'RECEIVED') THEN SYSTIMESTAMP - NUMTODSINTERVAL(30, 'HOUR') END,
       CASE WHEN m.st = 'RECEIVED' THEN SYSTIMESTAMP - NUMTODSINTERVAL(6, 'HOUR') END,
       m.note
FROM (
    SELECT 'CK2611-001' AS code, 'Lapstore Hà Đông' AS dest, 'DRAFT' AS st, 'Phiếu nháp bổ sung hàng gaming' AS note FROM dual
    UNION ALL SELECT 'CK2611-002', 'Lapstore Cầu Giấy', 'IN_TRANSIT', 'Đang vận chuyển lô văn phòng' FROM dual
    UNION ALL SELECT 'CK2611-003', 'Lapstore Thanh Xuân', 'RECEIVED', 'Đã nhận đủ hàng' FROM dual
    UNION ALL SELECT 'CK2611-004', 'Lapstore Đống Đa', 'RECEIVED', 'Đã nhận đủ hàng' FROM dual
    UNION ALL SELECT 'CK2611-005', 'Lapstore Hà Đông', 'CANCELLED', 'Hủy do trùng phiếu' FROM dual
) m
JOIN branch f ON f.name = 'Kho tổng Long Biên'
JOIN branch t ON t.name = m.dest
JOIN app_user k ON k.username = 'kho01'
JOIN app_user s ON s.username = 'sales01';

INSERT INTO stock_transfer_item (transfer_id, serial_id, received_ok, receive_note)
SELECT t.id, x.sid, CASE WHEN t.status = 'RECEIVED' THEN TRUE END,
       CASE WHEN t.status = 'RECEIVED' THEN 'Đủ hàng, nguyên seal' END
FROM (SELECT s.id AS sid, ROW_NUMBER() OVER (ORDER BY s.id) AS rn
      FROM serial_item s WHERE s.status = 'IN_STOCK') x
JOIN (SELECT id, status, ROW_NUMBER() OVER (ORDER BY code) AS tn FROM stock_transfer) t
  ON t.tn = FLOOR((x.rn - 1) / 2) + 1
WHERE x.rn <= 10;

INSERT INTO stocktake (code, branch_id, status, scope, started_by, closed_by, started_at, closed_at)
SELECT m.code, b.id, m.st, m.scope, u.id,
       CASE WHEN m.st = 'CLOSED' THEN u.id END,
       SYSTIMESTAMP - NUMTODSINTERVAL(m.ago, 'HOUR'),
       CASE WHEN m.st = 'CLOSED' THEN SYSTIMESTAMP - NUMTODSINTERVAL(m.ago - 2, 'HOUR') END
FROM (
    SELECT 'KK2611-001' AS code, 'Kho tổng Long Biên' AS br, 'CLOSED' AS st, 'Toàn kho' AS scope, 120 AS ago FROM dual
    UNION ALL SELECT 'KK2611-002', 'Lapstore Hà Đông', 'CLOSED', 'Máy gaming', 96 FROM dual
    UNION ALL SELECT 'KK2611-003', 'Lapstore Cầu Giấy', 'CLOSED', 'Toàn cửa hàng', 72 FROM dual
    UNION ALL SELECT 'KK2611-004', 'Lapstore Thanh Xuân', 'OPEN', 'Máy mỏng nhẹ', 24 FROM dual
    UNION ALL SELECT 'KK2611-005', 'Lapstore Đống Đa', 'CANCELLED', 'Toàn cửa hàng', 12 FROM dual
) m
JOIN branch b ON b.name = m.br
JOIN app_user u ON u.username = 'kho01';

INSERT INTO stocktake_item (stocktake_id, serial_id, variant_id, expected, scanned_at, result, note)
SELECT k.id, x.sid, x.vid,
       CASE WHEN x.rn <= 6 THEN TRUE WHEN x.rn = 7 THEN TRUE ELSE FALSE END,
       CASE WHEN x.rn <> 7 THEN SYSTIMESTAMP - NUMTODSINTERVAL(100, 'HOUR') END,
       CASE WHEN x.rn <= 6 THEN 'MATCHED' WHEN x.rn = 7 THEN 'MISSING' ELSE 'UNEXPECTED' END,
       CASE WHEN x.rn = 7 THEN 'Không tìm thấy khi quét' WHEN x.rn = 8 THEN 'Máy ngoài danh sách hệ thống' END
FROM (SELECT s.id AS sid, s.variant_id AS vid, ROW_NUMBER() OVER (ORDER BY s.id) AS rn
      FROM serial_item s WHERE s.status = 'IN_STOCK') x
JOIN stocktake k ON k.code = 'KK2611-001'
WHERE x.rn <= 8;

-- ---------- Nhân sự: chấm công, bàn giao ca, nghỉ phép ----------
INSERT INTO attendance (assignment_id, check_in, check_out, late_minutes, note)
SELECT a.id,
       CAST(a.work_date AS TIMESTAMP) + NUMTODSINTERVAL(8, 'HOUR') + NUMTODSINTERVAL(MOD(a.rn, 4) * 5, 'MINUTE'),
       CAST(a.work_date AS TIMESTAMP) + NUMTODSINTERVAL(17, 'HOUR'),
       MOD(a.rn, 4) * 5,
       CASE WHEN MOD(a.rn, 4) > 0 THEN 'Đi muộn' END
FROM (SELECT id, work_date, ROW_NUMBER() OVER (ORDER BY work_date, id) AS rn
      FROM shift_assignment WHERE status = 'COMPLETED') a
WHERE a.rn <= 8;

INSERT INTO shift_handover (assignment_id, receiver_id, expected_cash, handed_cash, cash_variance, received_cash, receive_variance, note, status, confirmed_by, confirmed_at)
SELECT a.id, r.id, 5000000 + a.rn * 1000000, 5000000 + a.rn * 1000000 - MOD(a.rn, 3) * 50000, 0 - MOD(a.rn, 3) * 50000,
       CASE WHEN a.rn >= 2 THEN 5000000 + a.rn * 1000000 - MOD(a.rn, 3) * 50000 END,
       CASE WHEN a.rn >= 2 THEN 0 END,
       CASE WHEN MOD(a.rn, 3) > 0 THEN 'Thiếu tiền lẻ, đã giải trình' END,
       CASE WHEN a.rn = 1 THEN 'PENDING' WHEN a.rn <= 3 THEN 'CONFIRMED' ELSE 'CLOSED' END,
       CASE WHEN a.rn >= 2 THEN ad.id END,
       CASE WHEN a.rn >= 2 THEN SYSTIMESTAMP - NUMTODSINTERVAL(a.rn, 'HOUR') END
FROM (SELECT id, ROW_NUMBER() OVER (ORDER BY work_date, id) AS rn
      FROM shift_assignment WHERE status = 'COMPLETED') a
JOIN app_user r ON r.username = 'sales02'
JOIN app_user ad ON ad.username = 'admin'
WHERE a.rn <= 5;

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

-- ---------- Nhập/xuất dữ liệu, nhật ký, thông báo, OTP ----------
INSERT INTO data_transfer_job (job_type, entity_type, file_name, status, total_rows, success_rows, error_rows, branch_id, finished_at, created_by)
SELECT m.jt, m.et, m.fn, m.st, m.tot, m.ok, m.err, b.id, SYSTIMESTAMP - NUMTODSINTERVAL(m.ago, 'HOUR'), ad.id
FROM (
    SELECT 'IMPORT' AS jt, 'PRODUCT' AS et, 'san_pham_thang_11.xlsx' AS fn, 'DONE' AS st, 20 AS tot, 20 AS ok, 0 AS err, 'Kho tổng Long Biên' AS br, 200 AS ago FROM dual
    UNION ALL SELECT 'IMPORT', 'STOCK', 'ton_kho_cau_giay.xlsx', 'PARTIAL', 10, 8, 2, 'Lapstore Cầu Giấy', 150 FROM dual
    UNION ALL SELECT 'EXPORT', 'ORDER', 'don_hang_thang_11.xlsx', 'DONE', 22, 22, 0, 'Lapstore Hà Đông', 100 FROM dual
    UNION ALL SELECT 'IMPORT', 'CUSTOMER', 'khach_hang.csv', 'FAILED', 5, 0, 5, 'Lapstore Hà Đông', 60 FROM dual
    UNION ALL SELECT 'EXPORT', 'REPORT', 'doanh_thu_ngay.xlsx', 'DONE', 14, 14, 0, 'Lapstore Cầu Giấy', 10 FROM dual
) m JOIN branch b ON b.name = m.br
JOIN app_user ad ON ad.username = 'admin';

INSERT INTO data_transfer_job_row (job_id, row_no, status, message, raw_data)
SELECT j.id, m.rn, m.st, m.msg, m.raw_payload
FROM (
    SELECT 'ton_kho_cau_giay.xlsx' AS fn, 3 AS rn, 'ERROR' AS st, 'Không tìm thấy SKU' AS msg, '{"sku":"UNKNOWN-01","qty":2}' AS raw_payload FROM dual
    UNION ALL SELECT 'ton_kho_cau_giay.xlsx', 7, 'ERROR', 'Số lượng âm', '{"sku":"ROG-G16-I7-16-1T","qty":-1}' FROM dual
    UNION ALL SELECT 'ton_kho_cau_giay.xlsx', 1, 'OK', 'Đã nhập', '{"sku":"SWIFTGO14-I5-16-512","qty":3}' FROM dual
    UNION ALL SELECT 'khach_hang.csv', 1, 'ERROR', 'Sai định dạng số điện thoại', '{"phone":"123"}' FROM dual
    UNION ALL SELECT 'khach_hang.csv', 2, 'ERROR', 'Thiếu họ tên', '{"phone":"0911111111"}' FROM dual
) m JOIN data_transfer_job j ON j.file_name = m.fn;

INSERT INTO audit_log (user_id, portal, action, entity_type, entity_id, old_value, new_value, ip_address)
SELECT u.id, m.portal, m.act, m.et, m.eid, m.ov, m.nv, m.ip
FROM (
    SELECT 'admin' AS un, 'ADMIN' AS portal, 'LOGIN' AS act, 'APP_USER' AS et, 1 AS eid, NULL AS ov, NULL AS nv, '192.168.1.10' AS ip FROM dual
    UNION ALL SELECT 'admin', 'ADMIN', 'APPROVE_PRICE', 'PRICE_HISTORY', 5, '{"status":"PENDING"}', '{"status":"APPROVED"}', '192.168.1.10' FROM dual
    UNION ALL SELECT 'kho01', 'WAREHOUSE', 'CREATE_RECEIPT', 'GOODS_RECEIPT', 4, NULL, '{"code":"PN2612-001"}', '192.168.1.21' FROM dual
    UNION ALL SELECT 'sales01', 'SALES', 'CONFIRM_ORDER', 'CUSTOMER_ORDER', 16, '{"status":"NEW"}', '{"status":"CONFIRMED"}', '192.168.1.31' FROM dual
    UNION ALL SELECT 'sales02', 'SALES', 'CANCEL_ORDER', 'CUSTOMER_ORDER', 19, '{"status":"NEW"}', '{"status":"CANCELLED"}', '192.168.1.32' FROM dual
    UNION ALL SELECT 'consult01', 'CONSULT', 'CLOSE_CHAT', 'CHAT_SESSION', 3, '{"status":"OPEN"}', '{"status":"CLOSED"}', '192.168.1.41' FROM dual
) m JOIN app_user u ON u.username = m.un;

INSERT INTO notification_log (channel, recipient, template_code, ref_type, ref_id, status, retry_count, error_message, sent_at)
SELECT m.ch, m.rcp, m.tpl, m.rt, m.rid, m.st, m.rc, m.err, CASE WHEN m.st = 'SENT' THEN SYSTIMESTAMP - NUMTODSINTERVAL(5, 'HOUR') END
FROM (
    SELECT 'EMAIL' AS ch, 'an.nguyen@example.com' AS rcp, 'ORDER_CONFIRMED' AS tpl, 'ORDER' AS rt, 16 AS rid, 'SENT' AS st, 0 AS rc, CAST(NULL AS VARCHAR2(10)) AS err FROM dual
    UNION ALL SELECT 'SMS', '0912345678', 'OTP_CODE', 'OTP', 1, 'SENT', 0, NULL FROM dual
    UNION ALL SELECT 'IN_APP', 'sales01', 'NEW_ONLINE_ORDER', 'ORDER', 22, 'SENT', 0, NULL FROM dual
    UNION ALL SELECT 'EMAIL', 'linh.dang@example.com', 'ORDER_SHIPPED', 'ORDER', 20, 'FAILED', 3, 'Hộp thư đầy' FROM dual
    UNION ALL SELECT 'SMS', '0988901234', 'DELIVERY_REMINDER', 'ORDER', 22, 'PENDING', 0, NULL FROM dual
) m;

INSERT INTO user_notification (user_id, type, title, body, ref_type, ref_id, is_read, read_at)
SELECT u.id, m.tp, m.ttl, m.bd, m.rt, m.rid, m.rd, CASE WHEN m.rd THEN SYSTIMESTAMP - NUMTODSINTERVAL(2, 'HOUR') END
FROM (
    SELECT 'sales01' AS un, 'NEW_ORDER' AS tp, 'Đơn online mới' AS ttl, 'Có đơn LS2611-0007 chờ xác nhận' AS bd, 'ORDER' AS rt, 22 AS rid, FALSE AS rd FROM dual
    UNION ALL SELECT 'sales02', 'LOW_STOCK', 'Sắp hết hàng', 'Cấu hình KATANA15-I5-8-512 còn dưới ngưỡng', 'VARIANT', 3, FALSE FROM dual
    UNION ALL SELECT 'kho01', 'TRANSFER_IN', 'Có phiếu chuyển kho', 'Phiếu CK2611-002 đang vận chuyển', 'TRANSFER', 2, TRUE FROM dual
    UNION ALL SELECT 'admin', 'PRICE_REQUEST', 'Đề xuất giá chờ duyệt', 'Có 1 đề xuất giá mới', 'PRICE', 5, FALSE FROM dual
    UNION ALL SELECT 'consult01', 'NEW_CHAT', 'Khách mới nhắn tin', 'Khách Phúc cần tư vấn', 'CHAT', 4, TRUE FROM dual
) m JOIN app_user u ON u.username = m.un;

INSERT INTO otp_verification (phone, purpose, code_hash, attempts, expires_at, verified_at, ip_address)
SELECT m.ph, m.pp, m.h, m.att, SYSTIMESTAMP + NUMTODSINTERVAL(m.exp, 'MINUTE'), CASE WHEN m.ver = 1 THEN SYSTIMESTAMP - NUMTODSINTERVAL(1, 'MINUTE') END, m.ip
FROM (
    SELECT '0901234567' AS ph, 'REGISTER' AS pp, 'a1b2c3d4e5f60718293a4b5c6d7e8f90' AS h, 1 AS att, 5 AS exp, 1 AS ver, '10.0.0.11' AS ip FROM dual
    UNION ALL SELECT '0912345678', 'LOGIN', 'b2c3d4e5f60718293a4b5c6d7e8f90a1', 0, 5, 0, '10.0.0.12' FROM dual
    UNION ALL SELECT '0933456789', 'ORDER', 'c3d4e5f60718293a4b5c6d7e8f90a1b2', 2, 3, 1, '10.0.0.13' FROM dual
    UNION ALL SELECT '0944567890', 'LOGIN', 'd4e5f60718293a4b5c6d7e8f90a1b2c3', 3, 0, 0, '10.0.0.14' FROM dual
    UNION ALL SELECT '0955678901', 'REGISTER', 'e5f60718293a4b5c6d7e8f90a1b2c3d4', 0, 5, 0, '10.0.0.15' FROM dual
) m;
