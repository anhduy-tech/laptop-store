-- Khóa ngoại của các bảng module A (Danh mục, thông số và giá). Chạy SAU KHI đã tạo đủ bảng.
SET DEFINE OFF
SET SQLBLANKLINES ON
ALTER TABLE category ADD CONSTRAINT fk_category_parent_id FOREIGN KEY (parent_id) REFERENCES category (id);

ALTER TABLE product ADD CONSTRAINT fk_product_brand_id FOREIGN KEY (brand_id) REFERENCES brand (id);

ALTER TABLE product ADD CONSTRAINT fk_product_category_id FOREIGN KEY (category_id) REFERENCES category (id);

ALTER TABLE product_variant ADD CONSTRAINT fk_product_variant_product_id FOREIGN KEY (product_id) REFERENCES product (id);

ALTER TABLE product_variant ADD CONSTRAINT fk_product_variant_color_id FOREIGN KEY (color_id) REFERENCES color (id);

ALTER TABLE product_image ADD CONSTRAINT fk_product_image_product_id FOREIGN KEY (product_id) REFERENCES product (id);

ALTER TABLE product_image ADD CONSTRAINT fk_product_image_variant_id FOREIGN KEY (variant_id) REFERENCES product_variant (id);

ALTER TABLE attribute_definition ADD CONSTRAINT fk_attribute_definition_group_id FOREIGN KEY (group_id) REFERENCES attribute_group (id);

ALTER TABLE attribute_option ADD CONSTRAINT fk_attribute_option_attribute_id FOREIGN KEY (attribute_id) REFERENCES attribute_definition (id);

ALTER TABLE product_attribute_value ADD CONSTRAINT fk_product_attribute_value_product_id FOREIGN KEY (product_id) REFERENCES product (id);

ALTER TABLE product_attribute_value ADD CONSTRAINT fk_product_attribute_value_attribute_id FOREIGN KEY (attribute_id) REFERENCES attribute_definition (id);

ALTER TABLE variant_attribute_value ADD CONSTRAINT fk_variant_attribute_value_variant_id FOREIGN KEY (variant_id) REFERENCES product_variant (id);

ALTER TABLE variant_attribute_value ADD CONSTRAINT fk_variant_attribute_value_attribute_id FOREIGN KEY (attribute_id) REFERENCES attribute_definition (id);

ALTER TABLE price_history ADD CONSTRAINT fk_price_history_variant_id FOREIGN KEY (variant_id) REFERENCES product_variant (id);

ALTER TABLE price_history ADD CONSTRAINT fk_price_history_created_by FOREIGN KEY (created_by) REFERENCES app_user (id);

ALTER TABLE price_history ADD CONSTRAINT fk_price_history_approved_by FOREIGN KEY (approved_by) REFERENCES app_user (id);

ALTER TABLE product_group_item ADD CONSTRAINT fk_product_group_item_group_id FOREIGN KEY (group_id) REFERENCES product_group (id);

ALTER TABLE product_group_item ADD CONSTRAINT fk_product_group_item_product_id FOREIGN KEY (product_id) REFERENCES product (id);

ALTER TABLE product_group_item ADD CONSTRAINT fk_product_group_item_variant_id FOREIGN KEY (variant_id) REFERENCES product_variant (id);
