-- Dữ liệu cho bảng ai_tool_call_log (module F). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 069.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO ai_tool_call_log (chat_session_id, tool_name, arguments, result_summary, status, latency_ms)
SELECT s.id, m.tool, m.args, m.res, m.st, m.ms
FROM (
    SELECT 'search_products' AS tool, '{"budget":20000000,"purpose":"lap trinh"}' AS args, 'Tra ve 4 cau hinh phu hop' AS res, 'OK' AS st, 420 AS ms FROM dual
    UNION ALL SELECT 'check_stock', '{"sku":"SWIFTGO14-I5-16-512"}', 'Con 5 may tai Ha Dong', 'OK', 180 FROM dual
    UNION ALL SELECT 'compare_variants', '{"skus":["MBA13-M3-8-256","MBA13-M3-16-512"]}', 'So sanh RAM va o cung', 'OK', 510 FROM dual
    UNION ALL SELECT 'get_order_status', '{"order_code":"LS2611-0005"}', 'Don dang giao', 'OK', 95 FROM dual
    UNION ALL SELECT 'recommend_laptop', '{"purpose":"do hoa"}', 'Khong tim thay ngan sach', 'ERROR', 1200 FROM dual
) m
JOIN chat_session s ON s.session_token = '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9002';

