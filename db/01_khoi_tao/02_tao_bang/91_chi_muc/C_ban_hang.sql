-- Chỉ mục (index) của các bảng module C (Bán hàng, giảm giá, thanh toán, giao hàng).
SET DEFINE OFF
SET SQLBLANKLINES ON
CREATE INDEX ix_customer_address_customer_id ON customer_address (customer_id);
CREATE INDEX ix_cart_customer_id ON cart (customer_id);
CREATE INDEX ix_cart_item_variant_id ON cart_item (variant_id);
CREATE INDEX ix_customer_order_order_code_customer_phone ON customer_order (order_code, customer_phone);
CREATE INDEX ix_customer_order_customer_id ON customer_order (customer_id);
CREATE INDEX ix_customer_order_fulfill_branch_id ON customer_order (fulfill_branch_id);
CREATE INDEX ix_customer_order_created_by ON customer_order (created_by);
CREATE INDEX ix_customer_order_handled_by ON customer_order (handled_by);
CREATE INDEX ix_customer_order_confirmed_by ON customer_order (confirmed_by);
CREATE INDEX ix_customer_order_shift_assignment_id ON customer_order (shift_assignment_id);
CREATE INDEX ix_order_item_order_id ON order_item (order_id);
CREATE INDEX ix_order_item_variant_id ON order_item (variant_id);
CREATE INDEX ix_order_item_price_history_id ON order_item (price_history_id);
CREATE INDEX ix_order_status_history_order_id ON order_status_history (order_id);
CREATE INDEX ix_order_status_history_changed_by ON order_status_history (changed_by);
CREATE INDEX ix_campaign_created_by ON campaign (created_by);
CREATE INDEX ix_campaign_approved_by ON campaign (approved_by);
CREATE INDEX ix_voucher_customer_customer_id ON voucher_customer (customer_id);
CREATE INDEX ix_voucher_customer_assigned_by ON voucher_customer (assigned_by);
CREATE INDEX ix_voucher_redemption_order_id ON voucher_redemption (order_id);
CREATE INDEX ix_voucher_redemption_customer_id ON voucher_redemption (customer_id);
CREATE INDEX ix_order_discount_line_order_id ON order_discount_line (order_id);
CREATE INDEX ix_order_discount_line_order_item_id ON order_discount_line (order_item_id);
CREATE INDEX ix_order_discount_line_created_by ON order_discount_line (created_by);
CREATE INDEX ix_order_discount_line_approved_by ON order_discount_line (approved_by);
CREATE INDEX ix_payment_order_id ON payment (order_id);
CREATE INDEX ix_payment_received_by ON payment (received_by);
CREATE INDEX ix_refund_payment_id ON refund (payment_id);
CREATE INDEX ix_refund_order_id ON refund (order_id);
CREATE INDEX ix_refund_return_request_id ON refund (return_request_id);
CREATE INDEX ix_refund_approved_by ON refund (approved_by);
CREATE INDEX ix_delivery_handled_by ON delivery (handled_by);
CREATE INDEX ix_invoice_order_id ON invoice (order_id);
CREATE INDEX ix_invoice_issued_by ON invoice (issued_by);
