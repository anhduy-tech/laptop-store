-- Dữ liệu cho bảng goods_receipt_item (module B). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 078.
SET DEFINE OFF
SET SQLBLANKLINES ON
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

