-- Dữ liệu cho bảng attribute_definition (module A). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 056.
SET DEFINE OFF
SET SQLBLANKLINES ON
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

