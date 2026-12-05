-- Dữ liệu cho bảng inventory_balance (module B). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 029.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Tồn kho theo (variant, chi nhánh)
INSERT INTO inventory_balance (variant_id, branch_id, on_hand, held_qty)
SELECT variant_id, branch_id, COUNT(*), 0 FROM serial_item WHERE status = 'IN_STOCK' GROUP BY variant_id, branch_id;

