-- Dữ liệu cho bảng daily_variant_sales (module G). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 043.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Tổng hợp theo variant
INSERT INTO daily_variant_sales (report_date, variant_id, branch_id, units_sold, units_returned, revenue, cost, profit)
SELECT TRUNC(o.completed_at), oi.variant_id, o.fulfill_branch_id, COUNT(s.id), 0, SUM(oi.unit_price), SUM(s.cost_price), SUM(oi.unit_price - s.cost_price)
FROM customer_order o JOIN order_item oi ON oi.order_id = o.id JOIN serial_item s ON s.order_item_id = oi.id
WHERE o.status = 'COMPLETED'
GROUP BY TRUNC(o.completed_at), oi.variant_id, o.fulfill_branch_id;

