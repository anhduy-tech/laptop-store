-- Dữ liệu cho bảng data_transfer_job_row (module G). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 092.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO data_transfer_job_row (job_id, row_no, status, message, raw_data)
SELECT j.id, m.rn, m.st, m.msg, m.raw_payload
FROM (
    SELECT 'ton_kho_cau_giay.xlsx' AS fn, 3 AS rn, 'ERROR' AS st, 'Không tìm thấy SKU' AS msg, '{"sku":"UNKNOWN-01","qty":2}' AS raw_payload FROM dual
    UNION ALL SELECT 'ton_kho_cau_giay.xlsx', 7, 'ERROR', 'Số lượng âm', '{"sku":"ROG-G16-I7-16-1T","qty":-1}' FROM dual
    UNION ALL SELECT 'ton_kho_cau_giay.xlsx', 1, 'OK', 'Đã nhập', '{"sku":"SWIFTGO14-I5-16-512","qty":3}' FROM dual
    UNION ALL SELECT 'khach_hang.csv', 1, 'ERROR', 'Sai định dạng số điện thoại', '{"phone":"123"}' FROM dual
    UNION ALL SELECT 'khach_hang.csv', 2, 'ERROR', 'Thiếu họ tên', '{"phone":"0911111111"}' FROM dual
) m JOIN data_transfer_job j ON j.file_name = m.fn;

