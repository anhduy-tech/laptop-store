-- Khóa ngoại của các bảng module C (Bán hàng, giảm giá, thanh toán, giao hàng). Chạy SAU KHI đã tạo đủ bảng.
SET DEFINE OFF
SET SQLBLANKLINES ON
ALTER TABLE customer_address ADD CONSTRAINT fk_customer_address_customer_id FOREIGN KEY (customer_id) REFERENCES customer (id);

ALTER TABLE cart ADD CONSTRAINT fk_cart_customer_id FOREIGN KEY (customer_id) REFERENCES customer (id);

ALTER TABLE cart_item ADD CONSTRAINT fk_cart_item_cart_id FOREIGN KEY (cart_id) REFERENCES cart (id);

ALTER TABLE cart_item ADD CONSTRAINT fk_cart_item_variant_id FOREIGN KEY (variant_id) REFERENCES product_variant (id);

ALTER TABLE customer_order ADD CONSTRAINT fk_customer_order_customer_id FOREIGN KEY (customer_id) REFERENCES customer (id);

ALTER TABLE customer_order ADD CONSTRAINT fk_customer_order_fulfill_branch_id FOREIGN KEY (fulfill_branch_id) REFERENCES branch (id);

ALTER TABLE customer_order ADD CONSTRAINT fk_customer_order_created_by FOREIGN KEY (created_by) REFERENCES app_user (id);

ALTER TABLE customer_order ADD CONSTRAINT fk_customer_order_handled_by FOREIGN KEY (handled_by) REFERENCES app_user (id);

ALTER TABLE customer_order ADD CONSTRAINT fk_customer_order_confirmed_by FOREIGN KEY (confirmed_by) REFERENCES app_user (id);

ALTER TABLE customer_order ADD CONSTRAINT fk_customer_order_shift_assignment_id FOREIGN KEY (shift_assignment_id) REFERENCES shift_assignment (id);

ALTER TABLE order_item ADD CONSTRAINT fk_order_item_order_id FOREIGN KEY (order_id) REFERENCES customer_order (id);

ALTER TABLE order_item ADD CONSTRAINT fk_order_item_variant_id FOREIGN KEY (variant_id) REFERENCES product_variant (id);

ALTER TABLE order_item ADD CONSTRAINT fk_order_item_price_history_id FOREIGN KEY (price_history_id) REFERENCES price_history (id);

ALTER TABLE order_status_history ADD CONSTRAINT fk_order_status_history_order_id FOREIGN KEY (order_id) REFERENCES customer_order (id);

ALTER TABLE order_status_history ADD CONSTRAINT fk_order_status_history_changed_by FOREIGN KEY (changed_by) REFERENCES app_user (id);

ALTER TABLE campaign ADD CONSTRAINT fk_campaign_created_by FOREIGN KEY (created_by) REFERENCES app_user (id);

ALTER TABLE campaign ADD CONSTRAINT fk_campaign_approved_by FOREIGN KEY (approved_by) REFERENCES app_user (id);

ALTER TABLE voucher_customer ADD CONSTRAINT fk_voucher_customer_voucher_id FOREIGN KEY (voucher_id) REFERENCES voucher (id);

ALTER TABLE voucher_customer ADD CONSTRAINT fk_voucher_customer_customer_id FOREIGN KEY (customer_id) REFERENCES customer (id);

ALTER TABLE voucher_customer ADD CONSTRAINT fk_voucher_customer_assigned_by FOREIGN KEY (assigned_by) REFERENCES app_user (id);

ALTER TABLE voucher_redemption ADD CONSTRAINT fk_voucher_redemption_voucher_id FOREIGN KEY (voucher_id) REFERENCES voucher (id);

ALTER TABLE voucher_redemption ADD CONSTRAINT fk_voucher_redemption_order_id FOREIGN KEY (order_id) REFERENCES customer_order (id);

ALTER TABLE voucher_redemption ADD CONSTRAINT fk_voucher_redemption_customer_id FOREIGN KEY (customer_id) REFERENCES customer (id);

ALTER TABLE order_discount_line ADD CONSTRAINT fk_order_discount_line_order_id FOREIGN KEY (order_id) REFERENCES customer_order (id);

ALTER TABLE order_discount_line ADD CONSTRAINT fk_order_discount_line_order_item_id FOREIGN KEY (order_item_id) REFERENCES order_item (id);

ALTER TABLE order_discount_line ADD CONSTRAINT fk_order_discount_line_created_by FOREIGN KEY (created_by) REFERENCES app_user (id);

ALTER TABLE order_discount_line ADD CONSTRAINT fk_order_discount_line_approved_by FOREIGN KEY (approved_by) REFERENCES app_user (id);

ALTER TABLE payment ADD CONSTRAINT fk_payment_order_id FOREIGN KEY (order_id) REFERENCES customer_order (id);

ALTER TABLE payment ADD CONSTRAINT fk_payment_received_by FOREIGN KEY (received_by) REFERENCES app_user (id);

ALTER TABLE refund ADD CONSTRAINT fk_refund_payment_id FOREIGN KEY (payment_id) REFERENCES payment (id);

ALTER TABLE refund ADD CONSTRAINT fk_refund_order_id FOREIGN KEY (order_id) REFERENCES customer_order (id);

ALTER TABLE refund ADD CONSTRAINT fk_refund_return_request_id FOREIGN KEY (return_request_id) REFERENCES return_request (id);

ALTER TABLE refund ADD CONSTRAINT fk_refund_approved_by FOREIGN KEY (approved_by) REFERENCES app_user (id);

ALTER TABLE delivery ADD CONSTRAINT fk_delivery_order_id FOREIGN KEY (order_id) REFERENCES customer_order (id);

ALTER TABLE delivery ADD CONSTRAINT fk_delivery_handled_by FOREIGN KEY (handled_by) REFERENCES app_user (id);

ALTER TABLE invoice ADD CONSTRAINT fk_invoice_order_id FOREIGN KEY (order_id) REFERENCES customer_order (id);

ALTER TABLE invoice ADD CONSTRAINT fk_invoice_issued_by FOREIGN KEY (issued_by) REFERENCES app_user (id);
