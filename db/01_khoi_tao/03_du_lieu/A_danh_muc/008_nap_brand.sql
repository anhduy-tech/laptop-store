-- Dữ liệu cho bảng brand (module A). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 008.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Thương hiệu
INSERT INTO brand (name)
SELECT 'ASUS' FROM dual
    UNION ALL SELECT 'Apple' FROM dual
    UNION ALL SELECT 'Dell' FROM dual
    UNION ALL SELECT 'Lenovo' FROM dual
    UNION ALL SELECT 'HP' FROM dual
    UNION ALL SELECT 'Acer' FROM dual
    UNION ALL SELECT 'MSI' FROM dual;

