-- Dữ liệu cho bảng product_variant (module A). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 012.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Variant (cấu hình)
INSERT INTO product_variant (product_id, sku, variant_name, color_id, cpu, gpu, ram_gb, storage_gb, current_price, warranty_months, status)
SELECT p.id, v.sku, v.vname, c.id, v.cpu, v.gpu, v.ram, v.ssd, v.price, 12, 'ACTIVE'
FROM (
    SELECT 'ROG-G16-I7-16-512' AS sku, 'asus-rog-strix-g16-2025' AS slug, 'i7 / 16GB / 512GB / RTX 4050' AS vname, 'Đen' AS color, 'Intel Core i7-14650HX' AS cpu, 'RTX 4050 6GB' AS gpu, 16 AS ram, 512 AS ssd, 33990000 AS price FROM dual
    UNION ALL SELECT 'ROG-G16-I7-16-1T', 'asus-rog-strix-g16-2025', 'i7 / 16GB / 1TB / RTX 4060', 'Đen', 'Intel Core i7-14650HX', 'RTX 4060 8GB', 16, 1024, 38990000 FROM dual
    UNION ALL SELECT 'KATANA15-I7-16-512', 'msi-katana-15', 'i7 / 16GB / 512GB / RTX 4050', 'Đen', 'Intel Core i7-13620H', 'RTX 4050 6GB', 16, 512, 26990000 FROM dual
    UNION ALL SELECT 'KATANA15-I5-8-512', 'msi-katana-15', 'i5 / 8GB / 512GB / RTX 3050', 'Đen', 'Intel Core i5-12450H', 'RTX 3050 4GB', 8, 512, 19990000 FROM dual
    UNION ALL SELECT 'NITROV15-I5-16-512', 'acer-nitro-v-15', 'i5 / 16GB / 512GB / RTX 4050', 'Đen', 'Intel Core i5-13420H', 'RTX 4050 6GB', 16, 512, 21990000 FROM dual
    UNION ALL SELECT 'MBA13-M3-8-256', 'apple-macbook-air-13-m3', 'M3 / 8GB / 256GB', 'Bạc', 'Apple M3', '10-core GPU', 8, 256, 27990000 FROM dual
    UNION ALL SELECT 'MBA13-M3-16-512', 'apple-macbook-air-13-m3', 'M3 / 16GB / 512GB', 'Xám không gian', 'Apple M3', '10-core GPU', 16, 512, 35990000 FROM dual
    UNION ALL SELECT 'XPS13-U7-16-512', 'dell-xps-13-plus', 'Ultra 7 / 16GB / 512GB', 'Bạc', 'Intel Core Ultra 7 155H', 'Intel Arc', 16, 512, 32500000 FROM dual
    UNION ALL SELECT 'XPS13-U7-32-1T', 'dell-xps-13-plus', 'Ultra 7 / 32GB / 1TB', 'Bạc', 'Intel Core Ultra 7 155H', 'Intel Arc', 32, 1024, 41500000 FROM dual
    UNION ALL SELECT 'SPECTRE14-U7-16-1T', 'hp-spectre-x360-14', 'Ultra 7 / 16GB / 1TB OLED', 'Xanh đêm', 'Intel Core Ultra 7 155H', 'Intel Arc', 16, 1024, 36900000 FROM dual
    UNION ALL SELECT 'SWIFTGO14-I5-16-512', 'acer-swift-go-14', 'i5 / 16GB / 512GB OLED', 'Bạc', 'Intel Core i5-13500H', 'Intel Iris Xe', 16, 512, 18490000 FROM dual
    UNION ALL SELECT 'SWIFTGO14-I7-16-1T', 'acer-swift-go-14', 'i7 / 16GB / 1TB OLED', 'Bạc', 'Intel Core i7-13700H', 'Intel Iris Xe', 16, 1024, 23490000 FROM dual
    UNION ALL SELECT 'ZENBOOK14-U5-16-512', 'asus-zenbook-14-oled', 'Ultra 5 / 16GB / 512GB', 'Xám không gian', 'Intel Core Ultra 5 125H', 'Intel Arc', 16, 512, 21990000 FROM dual
    UNION ALL SELECT 'ZENBOOK14-U7-32-1T', 'asus-zenbook-14-oled', 'Ultra 7 / 32GB / 1TB', 'Xám không gian', 'Intel Core Ultra 7 155H', 'Intel Arc', 32, 1024, 29990000 FROM dual
    UNION ALL SELECT 'X1C12-U7-32-1T', 'lenovo-thinkpad-x1-carbon-gen12', 'Ultra 7 / 32GB / 1TB', 'Đen', 'Intel Core Ultra 7 165U', 'Intel Graphics', 32, 1024, 44900000 FROM dual
    UNION ALL SELECT 'X1C12-U5-16-512', 'lenovo-thinkpad-x1-carbon-gen12', 'Ultra 5 / 16GB / 512GB', 'Đen', 'Intel Core Ultra 5 135U', 'Intel Graphics', 16, 512, 36900000 FROM dual
    UNION ALL SELECT 'E14G6-U5-16-512', 'lenovo-thinkpad-e14-gen6', 'Ultra 5 / 16GB / 512GB', 'Đen', 'Intel Core Ultra 5 125U', 'Intel Graphics', 16, 512, 20990000 FROM dual
    UNION ALL SELECT 'E14G6-U7-16-1T', 'lenovo-thinkpad-e14-gen6', 'Ultra 7 / 16GB / 1TB', 'Đen', 'Intel Core Ultra 7 155U', 'Intel Graphics', 16, 1024, 25990000 FROM dual
    UNION ALL SELECT 'EB840G11-U5-16-512', 'hp-elitebook-840-g11', 'Ultra 5 / 16GB / 512GB', 'Bạc', 'Intel Core Ultra 5 125U', 'Intel Graphics', 16, 512, 31900000 FROM dual
    UNION ALL SELECT 'LAT5450-U5-16-512', 'dell-latitude-5450', 'Ultra 5 / 16GB / 512GB', 'Xám không gian', 'Intel Core Ultra 5 135U', 'Intel Graphics', 16, 512, 27500000 FROM dual
    UNION ALL SELECT 'PROART16-U9-32-1T', 'asus-proart-studiobook-16', 'Ultra 9 / 32GB / 1TB / RTX 4070', 'Đen', 'Intel Core Ultra 9 185H', 'RTX 4070 8GB', 32, 1024, 62990000 FROM dual
) v JOIN product p ON p.slug = v.slug JOIN color c ON c.name = v.color;

