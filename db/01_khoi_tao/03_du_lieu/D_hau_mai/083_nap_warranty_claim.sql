-- Dữ liệu cho bảng warranty_claim (module D). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 083.
SET DEFINE OFF
SET SQLBLANKLINES ON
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

