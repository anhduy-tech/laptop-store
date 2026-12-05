-- Dữ liệu cho bảng serial_item (module B). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 023.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Đánh dấu serial đã bán (SOLD)
MERGE INTO serial_item s
USING (
  SELECT m.sn, oi.id AS oi_id, o.completed_at AS done_at
  FROM (
    SELECT 'ROG-G16-I7-16-1T-001' AS sn, 'CT2611-0001' AS code FROM dual
    UNION ALL SELECT 'MBA13-M3-8-256-001', 'CT2611-0002' FROM dual
    UNION ALL SELECT 'KATANA15-I5-8-512-001', 'CT2611-0003' FROM dual
    UNION ALL SELECT 'SWIFTGO14-I5-16-512-001', 'CT2611-0004' FROM dual
    UNION ALL SELECT 'E14G6-U5-16-512-001', 'CT2611-0005' FROM dual
    UNION ALL SELECT 'XPS13-U7-16-512-001', 'CT2611-0006' FROM dual
    UNION ALL SELECT 'NITROV15-I5-16-512-001', 'CT2611-0007' FROM dual
    UNION ALL SELECT 'NITROV15-I5-16-512-002', 'CT2611-0007' FROM dual
    UNION ALL SELECT 'ZENBOOK14-U5-16-512-001', 'CT2611-0008' FROM dual
    UNION ALL SELECT 'X1C12-U5-16-512-001', 'CT2611-0009' FROM dual
    UNION ALL SELECT 'MBA13-M3-16-512-001', 'CT2611-0010' FROM dual
    UNION ALL SELECT 'ROG-G16-I7-16-512-001', 'CT2611-0011' FROM dual
    UNION ALL SELECT 'SPECTRE14-U7-16-1T-001', 'CT2611-0012' FROM dual
    UNION ALL SELECT 'LAT5450-U5-16-512-001', 'CT2611-0013' FROM dual
    UNION ALL SELECT 'SWIFTGO14-I7-16-1T-001', 'CT2611-0014' FROM dual
    UNION ALL SELECT 'E14G6-U5-16-512-002', 'LS2611-0003' FROM dual
    UNION ALL SELECT 'ROG-G16-I7-16-512-002', 'LS2611-0006' FROM dual
  ) m JOIN customer_order o ON o.order_code = m.code
  JOIN order_item oi ON oi.order_id = o.id
) x ON (s.serial_number = x.sn)
WHEN MATCHED THEN UPDATE SET s.status = 'SOLD', s.order_item_id = x.oi_id, s.sold_at = x.done_at,
  s.warranty_start = TRUNC(x.done_at), s.warranty_end = ADD_MONTHS(TRUNC(x.done_at), 12);

