-- Dữ liệu cho bảng stocktake_item (module B). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 087.
SET DEFINE OFF
SET SQLBLANKLINES ON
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

