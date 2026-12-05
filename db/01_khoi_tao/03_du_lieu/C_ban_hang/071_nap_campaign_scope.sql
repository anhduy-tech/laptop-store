-- Dữ liệu cho bảng campaign_scope (module C). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 071.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO campaign_scope (owner_type, owner_id, scope_type, is_exclude)
SELECT 'CAMPAIGN', c.id, 'ALL', FALSE FROM campaign c WHERE c.code = 'TET27';

INSERT INTO campaign_scope (owner_type, owner_id, scope_type, target_id, is_exclude)
SELECT 'CAMPAIGN', c.id, 'CATEGORY', g.id, FALSE FROM campaign c, category g
WHERE c.code = 'GAMING500' AND g.slug = 'laptop-gaming';

