-- Dữ liệu cho bảng stock_transfer_item (module B). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 085.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO stock_transfer_item (transfer_id, serial_id, received_ok, receive_note)
SELECT t.id, x.sid, CASE WHEN t.status = 'RECEIVED' THEN TRUE END,
       CASE WHEN t.status = 'RECEIVED' THEN 'Đủ hàng, nguyên seal' END
FROM (SELECT s.id AS sid, ROW_NUMBER() OVER (ORDER BY s.id) AS rn
      FROM serial_item s WHERE s.status = 'IN_STOCK') x
JOIN (SELECT id, status, ROW_NUMBER() OVER (ORDER BY code) AS tn FROM stock_transfer) t
  ON t.tn = FLOOR((x.rn - 1) / 2) + 1
WHERE x.rn <= 10;

