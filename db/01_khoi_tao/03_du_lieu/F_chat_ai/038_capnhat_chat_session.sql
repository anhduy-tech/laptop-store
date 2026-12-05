-- Dữ liệu cho bảng chat_session (module F). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 038.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Đánh dấu phiên được chuyển từ AI
UPDATE chat_session SET handed_over_from_ai = TRUE WHERE session_token = '5f0c2d3a-1b7e-4f6a-9c11-2a8e4b7d9003';

