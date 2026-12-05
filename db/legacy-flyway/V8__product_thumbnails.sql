-- Ảnh minh hoạ cho sản phẩm mẫu (SVG trong static/img/laptops). Admin có thể thay bằng ảnh thật ở form sản phẩm.
UPDATE product
SET thumbnail_url = '/img/laptops/' || slug || '.svg'
WHERE thumbnail_url IS NULL
  AND slug IN (
    'asus-rog-strix-g16-2025', 'msi-katana-15', 'acer-nitro-v-15', 'apple-macbook-air-13-m3',
    'dell-xps-13-plus', 'hp-spectre-x360-14', 'acer-swift-go-14', 'asus-zenbook-14-oled',
    'lenovo-thinkpad-x1-carbon-gen12', 'lenovo-thinkpad-e14-gen6', 'hp-elitebook-840-g11',
    'dell-latitude-5450', 'asus-proart-studiobook-16');
