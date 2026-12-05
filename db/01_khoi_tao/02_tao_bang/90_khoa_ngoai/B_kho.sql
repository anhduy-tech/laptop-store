-- Khóa ngoại của các bảng module B (Kho và phân phối). Chạy SAU KHI đã tạo đủ bảng.
SET DEFINE OFF
SET SQLBLANKLINES ON
ALTER TABLE goods_receipt ADD CONSTRAINT fk_goods_receipt_supplier_id FOREIGN KEY (supplier_id) REFERENCES supplier (id);

ALTER TABLE goods_receipt ADD CONSTRAINT fk_goods_receipt_branch_id FOREIGN KEY (branch_id) REFERENCES branch (id);

ALTER TABLE goods_receipt ADD CONSTRAINT fk_goods_receipt_received_by FOREIGN KEY (received_by) REFERENCES app_user (id);

ALTER TABLE goods_receipt_item ADD CONSTRAINT fk_goods_receipt_item_receipt_id FOREIGN KEY (receipt_id) REFERENCES goods_receipt (id);

ALTER TABLE goods_receipt_item ADD CONSTRAINT fk_goods_receipt_item_variant_id FOREIGN KEY (variant_id) REFERENCES product_variant (id);

ALTER TABLE serial_item ADD CONSTRAINT fk_serial_item_variant_id FOREIGN KEY (variant_id) REFERENCES product_variant (id);

ALTER TABLE serial_item ADD CONSTRAINT fk_serial_item_branch_id FOREIGN KEY (branch_id) REFERENCES branch (id);

ALTER TABLE serial_item ADD CONSTRAINT fk_serial_item_goods_receipt_item_id FOREIGN KEY (goods_receipt_item_id) REFERENCES goods_receipt_item (id);

ALTER TABLE serial_item ADD CONSTRAINT fk_serial_item_order_item_id FOREIGN KEY (order_item_id) REFERENCES order_item (id);

ALTER TABLE serial_status_history ADD CONSTRAINT fk_serial_status_history_serial_id FOREIGN KEY (serial_id) REFERENCES serial_item (id);

ALTER TABLE serial_status_history ADD CONSTRAINT fk_serial_status_history_from_branch_id FOREIGN KEY (from_branch_id) REFERENCES branch (id);

ALTER TABLE serial_status_history ADD CONSTRAINT fk_serial_status_history_to_branch_id FOREIGN KEY (to_branch_id) REFERENCES branch (id);

ALTER TABLE serial_status_history ADD CONSTRAINT fk_serial_status_history_changed_by FOREIGN KEY (changed_by) REFERENCES app_user (id);

ALTER TABLE inventory_balance ADD CONSTRAINT fk_inventory_balance_variant_id FOREIGN KEY (variant_id) REFERENCES product_variant (id);

ALTER TABLE inventory_balance ADD CONSTRAINT fk_inventory_balance_branch_id FOREIGN KEY (branch_id) REFERENCES branch (id);

ALTER TABLE stock_hold ADD CONSTRAINT fk_stock_hold_order_id FOREIGN KEY (order_id) REFERENCES customer_order (id);

ALTER TABLE stock_hold ADD CONSTRAINT fk_stock_hold_order_item_id FOREIGN KEY (order_item_id) REFERENCES order_item (id);

ALTER TABLE stock_hold ADD CONSTRAINT fk_stock_hold_variant_id FOREIGN KEY (variant_id) REFERENCES product_variant (id);

ALTER TABLE stock_hold ADD CONSTRAINT fk_stock_hold_branch_id FOREIGN KEY (branch_id) REFERENCES branch (id);

ALTER TABLE stock_hold ADD CONSTRAINT fk_stock_hold_serial_id FOREIGN KEY (serial_id) REFERENCES serial_item (id);

ALTER TABLE stock_hold ADD CONSTRAINT fk_stock_hold_held_by FOREIGN KEY (held_by) REFERENCES app_user (id);

ALTER TABLE stock_transfer ADD CONSTRAINT fk_stock_transfer_from_branch_id FOREIGN KEY (from_branch_id) REFERENCES branch (id);

ALTER TABLE stock_transfer ADD CONSTRAINT fk_stock_transfer_to_branch_id FOREIGN KEY (to_branch_id) REFERENCES branch (id);

ALTER TABLE stock_transfer ADD CONSTRAINT fk_stock_transfer_created_by FOREIGN KEY (created_by) REFERENCES app_user (id);

ALTER TABLE stock_transfer ADD CONSTRAINT fk_stock_transfer_shipped_by FOREIGN KEY (shipped_by) REFERENCES app_user (id);

ALTER TABLE stock_transfer ADD CONSTRAINT fk_stock_transfer_received_by FOREIGN KEY (received_by) REFERENCES app_user (id);

ALTER TABLE stock_transfer_item ADD CONSTRAINT fk_stock_transfer_item_transfer_id FOREIGN KEY (transfer_id) REFERENCES stock_transfer (id);

ALTER TABLE stock_transfer_item ADD CONSTRAINT fk_stock_transfer_item_serial_id FOREIGN KEY (serial_id) REFERENCES serial_item (id);

ALTER TABLE stocktake ADD CONSTRAINT fk_stocktake_branch_id FOREIGN KEY (branch_id) REFERENCES branch (id);

ALTER TABLE stocktake ADD CONSTRAINT fk_stocktake_started_by FOREIGN KEY (started_by) REFERENCES app_user (id);

ALTER TABLE stocktake ADD CONSTRAINT fk_stocktake_closed_by FOREIGN KEY (closed_by) REFERENCES app_user (id);

ALTER TABLE stocktake_item ADD CONSTRAINT fk_stocktake_item_stocktake_id FOREIGN KEY (stocktake_id) REFERENCES stocktake (id);

ALTER TABLE stocktake_item ADD CONSTRAINT fk_stocktake_item_serial_id FOREIGN KEY (serial_id) REFERENCES serial_item (id);

ALTER TABLE stocktake_item ADD CONSTRAINT fk_stocktake_item_variant_id FOREIGN KEY (variant_id) REFERENCES product_variant (id);

ALTER TABLE stocktake_item ADD CONSTRAINT fk_stocktake_item_scanned_by FOREIGN KEY (scanned_by) REFERENCES app_user (id);

ALTER TABLE stocktake_item ADD CONSTRAINT fk_stocktake_item_adjusted_by FOREIGN KEY (adjusted_by) REFERENCES app_user (id);
