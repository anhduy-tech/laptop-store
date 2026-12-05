-- Dữ liệu cho bảng goods_receipt (module B). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 017.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Phiếu nhập kho (CONFIRMED)
INSERT INTO goods_receipt (code, supplier_id, branch_id, received_by, received_at, status, note)
SELECT r.code, s.id, b.id, a.id, SYSTIMESTAMP - NUMTODSINTERVAL(20, 'DAY'), 'CONFIRMED', r.note
FROM (
    SELECT 'PN2611-001' AS code, 'FPT Trading' AS sup, 'Lapstore Hà Đông' AS br, 'Nhập lô đầu tháng 11 cho cửa hàng Hà Đông' AS note FROM dual
    UNION ALL SELECT 'PN2611-002', 'Synnex FPT', 'Lapstore Cầu Giấy', 'Nhập lô đầu tháng 11 cho cửa hàng Cầu Giấy' FROM dual
    UNION ALL SELECT 'PN2611-003', 'Digiworld', 'Kho tổng Long Biên', 'Nhập kho tổng' FROM dual
) r JOIN supplier s ON s.name = r.sup JOIN branch b ON b.name = r.br JOIN app_user a ON a.username = 'admin';

