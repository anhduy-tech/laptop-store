-- Dữ liệu cho bảng product_group (module A). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 061.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- ---------- Nhóm sản phẩm và ảnh ----------
INSERT INTO product_group (name, description)
SELECT 'Laptop gaming', 'Máy hiệu năng cao cho chơi game' FROM dual
    UNION ALL SELECT 'Mỏng nhẹ', 'Máy di động, pin tốt cho sinh viên' FROM dual
    UNION ALL SELECT 'Văn phòng - doanh nhân', 'Máy bền bỉ, bảo mật cho doanh nghiệp' FROM dual
    UNION ALL SELECT 'Đồ họa - kỹ thuật', 'Máy trạm cho dựng phim và thiết kế 3D' FROM dual
    UNION ALL SELECT 'Thương hiệu ASUS', 'Toàn bộ sản phẩm ASUS đang bán' FROM dual;

