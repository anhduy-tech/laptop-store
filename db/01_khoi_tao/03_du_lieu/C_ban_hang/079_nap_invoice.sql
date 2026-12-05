-- Dữ liệu cho bảng invoice (module C). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 079.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- ---------- Hóa đơn, đổi trả, hoàn tiền, bảo hành ----------
INSERT INTO invoice (invoice_no, order_id, issued_at, issued_by, buyer_name, buyer_address, total_amount, status)
SELECT 'HD2611-' || LPAD(x.rn, 4, '0'), x.id, x.completed_at, a.id, x.customer_name, 'Hà Nội', x.total_amount, 'ISSUED'
FROM (SELECT id, completed_at, customer_name, total_amount,
             ROW_NUMBER() OVER (ORDER BY id) AS rn
      FROM customer_order WHERE status = 'COMPLETED') x
JOIN app_user a ON a.username = 'admin'
WHERE x.rn <= 6;

