-- Dữ liệu cho bảng attribute_group (module A). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 055.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- ---------- Thuộc tính sản phẩm ----------
INSERT INTO attribute_group (name, sort_order)
SELECT 'Cấu hình máy', 1 FROM dual
    UNION ALL SELECT 'Màn hình', 2 FROM dual
    UNION ALL SELECT 'Pin và trọng lượng', 3 FROM dual
    UNION ALL SELECT 'Hệ điều hành', 4 FROM dual
    UNION ALL SELECT 'Kết nối và cổng', 5 FROM dual;

