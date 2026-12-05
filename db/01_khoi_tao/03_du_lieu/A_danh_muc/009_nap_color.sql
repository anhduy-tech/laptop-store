-- Dữ liệu cho bảng color (module A). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 009.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Màu sắc
INSERT INTO color (name, hex_code)
SELECT 'Bạc', '#C0C0C0' FROM dual
    UNION ALL SELECT 'Đen', '#1F1F1F' FROM dual
    UNION ALL SELECT 'Xám không gian', '#6B7280' FROM dual
    UNION ALL SELECT 'Xanh đêm', '#1E3A5F' FROM dual;

