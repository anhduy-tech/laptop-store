-- Dữ liệu cho bảng return_request_item (module D). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 081.
SET DEFINE OFF
SET SQLBLANKLINES ON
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

