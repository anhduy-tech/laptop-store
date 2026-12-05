-- Dữ liệu cho bảng goods_receipt (module B). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 077.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO goods_receipt (code, supplier_id, branch_id, received_by, received_at, status, note)
SELECT r.code, s.id, b.id, a.id, SYSTIMESTAMP - NUMTODSINTERVAL(2, 'DAY'), 'DRAFT', r.note
FROM (
    SELECT 'PN2612-001' AS code, 'HACOM' AS sup, 'Lapstore Thanh Xuân' AS br, 'Phiếu nhập nháp cho cửa hàng Thanh Xuân' AS note FROM dual
    UNION ALL SELECT 'PN2612-002', 'Phong Vũ', 'Lapstore Đống Đa', 'Phiếu nhập nháp cho cửa hàng Đống Đa' FROM dual
) r
JOIN supplier s ON s.name = r.sup
JOIN branch b ON b.name = r.br
JOIN app_user a ON a.username = 'admin';

