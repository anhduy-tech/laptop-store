-- Khóa ngoại của các bảng module D (Hậu mãi). Chạy SAU KHI đã tạo đủ bảng.
SET DEFINE OFF
SET SQLBLANKLINES ON
ALTER TABLE return_request ADD CONSTRAINT fk_return_request_order_id FOREIGN KEY (order_id) REFERENCES customer_order (id);

ALTER TABLE return_request ADD CONSTRAINT fk_return_request_customer_id FOREIGN KEY (customer_id) REFERENCES customer (id);

ALTER TABLE return_request ADD CONSTRAINT fk_return_request_approved_by FOREIGN KEY (approved_by) REFERENCES app_user (id);

ALTER TABLE return_request_item ADD CONSTRAINT fk_return_request_item_return_request_id FOREIGN KEY (return_request_id) REFERENCES return_request (id);

ALTER TABLE return_request_item ADD CONSTRAINT fk_return_request_item_serial_id FOREIGN KEY (serial_id) REFERENCES serial_item (id);

ALTER TABLE return_request_item ADD CONSTRAINT fk_return_request_item_order_item_id FOREIGN KEY (order_item_id) REFERENCES order_item (id);

ALTER TABLE warranty_claim ADD CONSTRAINT fk_warranty_claim_serial_id FOREIGN KEY (serial_id) REFERENCES serial_item (id);

ALTER TABLE warranty_claim ADD CONSTRAINT fk_warranty_claim_customer_id FOREIGN KEY (customer_id) REFERENCES customer (id);

ALTER TABLE warranty_claim ADD CONSTRAINT fk_warranty_claim_handled_by FOREIGN KEY (handled_by) REFERENCES app_user (id);
