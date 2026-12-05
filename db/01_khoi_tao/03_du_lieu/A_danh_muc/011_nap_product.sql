-- Dữ liệu cho bảng product (module A). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 011.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Sản phẩm
INSERT INTO product (brand_id, category_id, name, slug, series, release_year, description, status)
SELECT b.id, c.id, x.pname, x.pslug, x.series, x.yr, x.descr, 'ACTIVE'
FROM (
    SELECT 'ASUS ROG Strix G16 (2025)' AS pname, 'asus-rog-strix-g16-2025' AS pslug, 'ROG Strix' AS series, 2025 AS yr, 'Laptop gaming màn hình 16 inch 165Hz, tản nhiệt kép, bàn phím RGB. Phù hợp chơi game, đồ họa và làm việc nặng.' AS descr, 'ASUS' AS brand, 'laptop-gaming' AS cat FROM dual
    UNION ALL SELECT 'MSI Katana 15', 'msi-katana-15', 'Katana', 2024, 'Gaming tầm trung, hiệu năng ổn định, bàn phím đèn nền bốn vùng.', 'MSI', 'laptop-gaming' FROM dual
    UNION ALL SELECT 'Acer Nitro V 15', 'acer-nitro-v-15', 'Nitro', 2024, 'Gaming giá tốt cho học sinh, sinh viên, tản nhiệt hiệu quả.', 'Acer', 'laptop-gaming' FROM dual
    UNION ALL SELECT 'MacBook Air 13 M3', 'apple-macbook-air-13-m3', 'MacBook Air', 2024, 'Mỏng nhẹ, pin cả ngày, chip M3 mạnh mẽ và không quạt.', 'Apple', 'laptop-mong-nhe' FROM dual
    UNION ALL SELECT 'Dell XPS 13 Plus', 'dell-xps-13-plus', 'XPS', 2024, 'Thiết kế liền khối cao cấp, màn hình viền mỏng, bàn phím phẳng.', 'Dell', 'laptop-mong-nhe' FROM dual
    UNION ALL SELECT 'HP Spectre x360 14', 'hp-spectre-x360-14', 'Spectre', 2024, '2-trong-1 màn OLED cảm ứng, bút đi kèm, vỏ nhôm sang trọng.', 'HP', 'laptop-mong-nhe' FROM dual
    UNION ALL SELECT 'Acer Swift Go 14', 'acer-swift-go-14', 'Swift', 2024, 'Mỏng nhẹ 1.3 kg, màn OLED 2.8K, giá dễ tiếp cận.', 'Acer', 'laptop-mong-nhe' FROM dual
    UNION ALL SELECT 'ASUS Zenbook 14 OLED', 'asus-zenbook-14-oled', 'Zenbook', 2024, 'Màn OLED 3K 120Hz, chuẩn quân đội, pin bền.', 'ASUS', 'laptop-mong-nhe' FROM dual
    UNION ALL SELECT 'Lenovo ThinkPad X1 Carbon Gen 12', 'lenovo-thinkpad-x1-carbon-gen12', 'ThinkPad X1', 2024, 'Dòng doanh nhân siêu nhẹ, bàn phím tốt nhất phân khúc, bảo mật vân tay.', 'Lenovo', 'laptop-van-phong' FROM dual
    UNION ALL SELECT 'Lenovo ThinkPad E14 Gen 6', 'lenovo-thinkpad-e14-gen6', 'ThinkPad E', 2024, 'Bền bỉ cho văn phòng, nhiều cổng kết nối, dễ nâng cấp RAM và SSD.', 'Lenovo', 'laptop-van-phong' FROM dual
    UNION ALL SELECT 'HP EliteBook 840 G11', 'hp-elitebook-840-g11', 'EliteBook', 2024, 'Doanh nghiệp cao cấp, quản lý từ xa, vỏ magie.', 'HP', 'laptop-van-phong' FROM dual
    UNION ALL SELECT 'Dell Latitude 5450', 'dell-latitude-5450', 'Latitude', 2024, 'Ổn định cho doanh nghiệp, bảo hành tận nơi.', 'Dell', 'laptop-van-phong' FROM dual
    UNION ALL SELECT 'ASUS ProArt Studiobook 16', 'asus-proart-studiobook-16', 'ProArt', 2024, 'Máy trạm di động cho đồ họa 3D và dựng phim, màn hình 3.2K chuẩn màu.', 'ASUS', 'laptop-do-hoa' FROM dual
) x JOIN brand b ON b.name = x.brand JOIN category c ON c.slug = x.cat;

