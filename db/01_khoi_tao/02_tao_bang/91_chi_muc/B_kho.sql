-- Chỉ mục (index) của các bảng module B (Kho và phân phối).
SET DEFINE OFF
SET SQLBLANKLINES ON
CREATE INDEX ix_goods_receipt_supplier_id ON goods_receipt (supplier_id);
CREATE INDEX ix_goods_receipt_branch_id ON goods_receipt (branch_id);
CREATE INDEX ix_goods_receipt_received_by ON goods_receipt (received_by);
CREATE INDEX ix_goods_receipt_item_receipt_id ON goods_receipt_item (receipt_id);
CREATE INDEX ix_goods_receipt_item_variant_id ON goods_receipt_item (variant_id);
CREATE INDEX ix_serial_item_variant_id_branch_id_status ON serial_item (variant_id, branch_id, status);
CREATE INDEX ix_serial_item_branch_id ON serial_item (branch_id);
CREATE INDEX ix_serial_item_goods_receipt_item_id ON serial_item (goods_receipt_item_id);
CREATE INDEX ix_serial_item_order_item_id ON serial_item (order_item_id);
CREATE INDEX ix_serial_status_history_serial_id ON serial_status_history (serial_id);
CREATE INDEX ix_serial_status_history_from_branch_id ON serial_status_history (from_branch_id);
CREATE INDEX ix_serial_status_history_to_branch_id ON serial_status_history (to_branch_id);
CREATE INDEX ix_serial_status_history_changed_by ON serial_status_history (changed_by);
CREATE INDEX ix_inventory_balance_branch_id ON inventory_balance (branch_id);
CREATE INDEX ix_stock_hold_order_id ON stock_hold (order_id);
CREATE INDEX ix_stock_hold_order_item_id ON stock_hold (order_item_id);
CREATE INDEX ix_stock_hold_variant_id ON stock_hold (variant_id);
CREATE INDEX ix_stock_hold_branch_id ON stock_hold (branch_id);
CREATE INDEX ix_stock_hold_serial_id ON stock_hold (serial_id);
CREATE INDEX ix_stock_hold_held_by ON stock_hold (held_by);
CREATE UNIQUE INDEX uq_stock_hold_active_serial ON stock_hold (CASE WHEN status = 'ACTIVE' THEN serial_id END);
CREATE INDEX ix_stock_transfer_from_branch_id ON stock_transfer (from_branch_id);
CREATE INDEX ix_stock_transfer_to_branch_id ON stock_transfer (to_branch_id);
CREATE INDEX ix_stock_transfer_created_by ON stock_transfer (created_by);
CREATE INDEX ix_stock_transfer_shipped_by ON stock_transfer (shipped_by);
CREATE INDEX ix_stock_transfer_received_by ON stock_transfer (received_by);
CREATE INDEX ix_stock_transfer_item_serial_id ON stock_transfer_item (serial_id);
CREATE INDEX ix_stocktake_branch_id ON stocktake (branch_id);
CREATE INDEX ix_stocktake_started_by ON stocktake (started_by);
CREATE INDEX ix_stocktake_closed_by ON stocktake (closed_by);
CREATE INDEX ix_stocktake_item_serial_id ON stocktake_item (serial_id);
CREATE INDEX ix_stocktake_item_variant_id ON stocktake_item (variant_id);
CREATE INDEX ix_stocktake_item_scanned_by ON stocktake_item (scanned_by);
CREATE INDEX ix_stocktake_item_adjusted_by ON stocktake_item (adjusted_by);
