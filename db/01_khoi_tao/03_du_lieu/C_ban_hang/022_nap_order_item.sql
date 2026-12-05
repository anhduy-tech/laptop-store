-- Dữ liệu cho bảng order_item (module C). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 022.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Dòng đơn hàng
INSERT INTO order_item (order_id, variant_id, quantity, unit_price, price_history_id, priced_at, line_discount, line_total)
SELECT o.id, v.id, x.qty, v.current_price, ph.id, o.placed_at, x.disc, v.current_price * x.qty - x.disc
FROM (
    SELECT 'CT2611-0001' AS code, 'ROG-G16-I7-16-1T' AS sku, 1 AS qty, 0 AS disc FROM dual
    UNION ALL SELECT 'CT2611-0002', 'MBA13-M3-8-256', 1, 0 FROM dual
    UNION ALL SELECT 'CT2611-0003', 'KATANA15-I5-8-512', 1, 0 FROM dual
    UNION ALL SELECT 'CT2611-0004', 'SWIFTGO14-I5-16-512', 1, 0 FROM dual
    UNION ALL SELECT 'CT2611-0005', 'E14G6-U5-16-512', 1, 0 FROM dual
    UNION ALL SELECT 'CT2611-0006', 'XPS13-U7-16-512', 1, 0 FROM dual
    UNION ALL SELECT 'CT2611-0007', 'NITROV15-I5-16-512', 2, 0 FROM dual
    UNION ALL SELECT 'CT2611-0008', 'ZENBOOK14-U5-16-512', 1, 0 FROM dual
    UNION ALL SELECT 'CT2611-0009', 'X1C12-U5-16-512', 1, 0 FROM dual
    UNION ALL SELECT 'CT2611-0010', 'MBA13-M3-16-512', 1, 0 FROM dual
    UNION ALL SELECT 'CT2611-0011', 'ROG-G16-I7-16-512', 1, 0 FROM dual
    UNION ALL SELECT 'CT2611-0012', 'SPECTRE14-U7-16-1T', 1, 0 FROM dual
    UNION ALL SELECT 'CT2611-0013', 'LAT5450-U5-16-512', 1, 0 FROM dual
    UNION ALL SELECT 'CT2611-0014', 'SWIFTGO14-I7-16-1T', 1, 0 FROM dual
    UNION ALL SELECT 'CT2611-0015', 'ROG-G16-I7-16-1T', 1, 0 FROM dual
    UNION ALL SELECT 'LS2611-0001', 'ROG-G16-I7-16-1T', 1, 0 FROM dual
    UNION ALL SELECT 'LS2611-0002', 'XPS13-U7-16-512', 1, 0 FROM dual
    UNION ALL SELECT 'LS2611-0003', 'E14G6-U5-16-512', 1, 2099000 FROM dual
    UNION ALL SELECT 'LS2611-0004', 'SWIFTGO14-I7-16-1T', 1, 0 FROM dual
    UNION ALL SELECT 'LS2611-0005', 'KATANA15-I7-16-512', 1, 0 FROM dual
    UNION ALL SELECT 'LS2611-0006', 'ROG-G16-I7-16-512', 1, 3000000 FROM dual
    UNION ALL SELECT 'LS2611-0007', 'MBA13-M3-16-512', 1, 0 FROM dual
) x JOIN customer_order o ON o.order_code = x.code
JOIN product_variant v ON v.sku = x.sku
JOIN price_history ph ON ph.variant_id = v.id AND ph.status = 'APPROVED' AND ph.effective_to IS NULL;

