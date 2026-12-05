-- Chỉ mục (index) của các bảng module D (Hậu mãi).
SET DEFINE OFF
SET SQLBLANKLINES ON
CREATE INDEX ix_return_request_order_id ON return_request (order_id);
CREATE INDEX ix_return_request_customer_id ON return_request (customer_id);
CREATE INDEX ix_return_request_approved_by ON return_request (approved_by);
CREATE INDEX ix_return_request_item_return_request_id ON return_request_item (return_request_id);
CREATE INDEX ix_return_request_item_serial_id ON return_request_item (serial_id);
CREATE INDEX ix_return_request_item_order_item_id ON return_request_item (order_item_id);
CREATE INDEX ix_warranty_claim_serial_id ON warranty_claim (serial_id);
CREATE INDEX ix_warranty_claim_customer_id ON warranty_claim (customer_id);
CREATE INDEX ix_warranty_claim_handled_by ON warranty_claim (handled_by);
