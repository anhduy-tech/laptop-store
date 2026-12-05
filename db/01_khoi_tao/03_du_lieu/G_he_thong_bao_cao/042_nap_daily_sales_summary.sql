-- Dữ liệu cho bảng daily_sales_summary (module G). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 042.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Tổng hợp doanh thu theo ngày và chi nhánh
INSERT INTO daily_sales_summary (report_date, branch_id, total_orders, cancelled_orders, returned_orders, total_units, gross_revenue, discount_total, refund_total, net_revenue, cost, profit, generated_at)
SELECT a.d, a.b, a.n, 0, 0, c.units, a.gross, a.disc, 0, a.net, c.cost, a.net - c.cost, SYSTIMESTAMP
FROM (SELECT TRUNC(o.completed_at) AS d, o.fulfill_branch_id AS b, COUNT(*) AS n, SUM(o.subtotal) AS gross, SUM(o.discount_total) AS disc, SUM(o.total_amount) AS net
      FROM customer_order o WHERE o.status = 'COMPLETED' GROUP BY TRUNC(o.completed_at), o.fulfill_branch_id) a
JOIN (SELECT TRUNC(o.completed_at) AS d, o.fulfill_branch_id AS b, COUNT(s.id) AS units, SUM(s.cost_price) AS cost
      FROM customer_order o JOIN order_item oi ON oi.order_id = o.id JOIN serial_item s ON s.order_item_id = oi.id
      WHERE o.status = 'COMPLETED' GROUP BY TRUNC(o.completed_at), o.fulfill_branch_id) c ON c.d = a.d AND c.b = a.b;

