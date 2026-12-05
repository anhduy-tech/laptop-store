-- Dữ liệu cho bảng chat_message (module F). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 039.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Tin nhắn chat
INSERT INTO chat_message (session_id, sender_type, sender_id, content, sent_at)
SELECT s.id, m.st, CASE WHEN m.st = 'STAFF' THEN s.assigned_staff_id END, m.txt, SYSTIMESTAMP - NUMTODSINTERVAL(m.mins, 'MINUTE')
FROM (
    SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9001' AS tok, 'GUEST' AS st, 'Chào shop, mình cần laptop học lập trình tầm 20 triệu.' AS txt, 30 AS mins FROM dual
    UNION ALL SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9001', 'AI', 'Xin chào! Bạn ưu tiên pin lâu hay hiệu năng cao ạ?', 29 FROM dual
    UNION ALL SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9001', 'STAFF', 'Mình là Trang bên tư vấn. Acer Swift Go 14 đang rất hợp ngân sách của bạn.', 20 FROM dual
    UNION ALL SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9002', 'GUEST', 'Cho mình hỏi MacBook Air M3 còn hàng không?', 15 FROM dual
    UNION ALL SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9002', 'AI', 'MacBook Air M3 hiện còn tại Lapstore Cầu Giấy. Bạn muốn xem cấu hình nào ạ?', 14 FROM dual
    UNION ALL SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9003', 'GUEST', 'Máy mình mua tuần trước bị nóng khi chơi game.', 1500 FROM dual
    UNION ALL SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9003', 'STAFF', 'Bạn thử cập nhật BIOS và vệ sinh quạt, nếu vẫn nóng hãy mang máy đến cửa hàng nhé.', 1480 FROM dual
    UNION ALL SELECT '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9003', 'SYSTEM', 'Phiên chat đã được đóng.', 1200 FROM dual
) m JOIN chat_session s ON s.session_token = m.tok;

