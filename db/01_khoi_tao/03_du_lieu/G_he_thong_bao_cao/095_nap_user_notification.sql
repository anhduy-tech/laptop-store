-- Dữ liệu cho bảng user_notification (module G). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 095.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO user_notification (user_id, type, title, body, ref_type, ref_id, is_read, read_at)
SELECT u.id, m.tp, m.ttl, m.bd, m.rt, m.rid, m.rd, CASE WHEN m.rd THEN SYSTIMESTAMP - NUMTODSINTERVAL(2, 'HOUR') END
FROM (
    SELECT 'sales01' AS un, 'NEW_ORDER' AS tp, 'Đơn online mới' AS ttl, 'Có đơn LS2611-0007 chờ xác nhận' AS bd, 'ORDER' AS rt, 22 AS rid, FALSE AS rd FROM dual
    UNION ALL SELECT 'sales02', 'LOW_STOCK', 'Sắp hết hàng', 'Cấu hình KATANA15-I5-8-512 còn dưới ngưỡng', 'VARIANT', 3, FALSE FROM dual
    UNION ALL SELECT 'kho01', 'TRANSFER_IN', 'Có phiếu chuyển kho', 'Phiếu CK2611-002 đang vận chuyển', 'TRANSFER', 2, TRUE FROM dual
    UNION ALL SELECT 'admin', 'PRICE_REQUEST', 'Đề xuất giá chờ duyệt', 'Có 1 đề xuất giá mới', 'PRICE', 5, FALSE FROM dual
    UNION ALL SELECT 'consult01', 'NEW_CHAT', 'Khách mới nhắn tin', 'Khách Phúc cần tư vấn', 'CHAT', 4, TRUE FROM dual
) m JOIN app_user u ON u.username = m.un;

