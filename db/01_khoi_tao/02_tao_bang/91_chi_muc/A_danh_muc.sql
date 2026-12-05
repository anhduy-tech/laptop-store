-- Chỉ mục (index) của các bảng module A (Danh mục, thông số và giá).
SET DEFINE OFF
SET SQLBLANKLINES ON
CREATE INDEX ix_category_parent_id ON category (parent_id);
CREATE INDEX ix_product_category_id ON product (category_id);
CREATE INDEX ix_product_variant_color_id ON product_variant (color_id);
CREATE INDEX ix_product_image_product_id ON product_image (product_id);
CREATE INDEX ix_product_image_variant_id ON product_image (variant_id);
CREATE INDEX ix_attribute_definition_group_id ON attribute_definition (group_id);
CREATE INDEX ix_product_attribute_value_attribute_id ON product_attribute_value (attribute_id);
CREATE INDEX ix_variant_attribute_value_attribute_id ON variant_attribute_value (attribute_id);
CREATE INDEX ix_price_history_variant_id ON price_history (variant_id);
CREATE INDEX ix_price_history_created_by ON price_history (created_by);
CREATE INDEX ix_price_history_approved_by ON price_history (approved_by);
CREATE INDEX ix_product_group_item_product_id ON product_group_item (product_id);
CREATE INDEX ix_product_group_item_variant_id ON product_group_item (variant_id);
