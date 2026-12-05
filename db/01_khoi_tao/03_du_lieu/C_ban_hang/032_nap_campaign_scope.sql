-- Dữ liệu cho bảng campaign_scope (module C). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 032.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Phạm vi campaign BTS2611: mọi sản phẩm
INSERT INTO campaign_scope (owner_type, owner_id, scope_type, is_exclude)
SELECT 'CAMPAIGN', c.id, 'ALL', FALSE FROM campaign c WHERE c.code = 'BTS2611';

-- Phạm vi campaign BF2611: hãng ASUS
INSERT INTO campaign_scope (owner_type, owner_id, scope_type, target_id, is_exclude)
SELECT 'CAMPAIGN', c.id, 'BRAND', b.id, FALSE FROM campaign c, brand b WHERE c.code = 'BF2611' AND b.name = 'ASUS';

-- Phạm vi campaign SUMMER26: danh mục gaming
INSERT INTO campaign_scope (owner_type, owner_id, scope_type, target_id, is_exclude)
SELECT 'CAMPAIGN', c.id, 'CATEGORY', g.id, FALSE FROM campaign c, category g WHERE c.code = 'SUMMER26' AND g.slug = 'laptop-gaming';

