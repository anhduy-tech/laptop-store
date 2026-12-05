-- Dữ liệu cho bảng customer (module C). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 020.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Khách hàng
INSERT INTO customer (phone, full_name, email, registered_at)
SELECT c.ph, c.fn, c.em, SYSTIMESTAMP - NUMTODSINTERVAL(90, 'DAY')
FROM (
    SELECT '0901234567' AS ph, 'Nguyễn Văn An' AS fn, 'an.nguyen@example.com' AS em FROM dual
    UNION ALL SELECT '0912345678', 'Trần Thị Bình', 'binh.tran@example.com' FROM dual
    UNION ALL SELECT '0933456789', 'Lê Minh Châu', 'chau.le@example.com' FROM dual
    UNION ALL SELECT '0944567890', 'Phạm Quốc Dũng', 'dung.pham@example.com' FROM dual
    UNION ALL SELECT '0955678901', 'Hoàng Thu Hà', 'ha.hoang@example.com' FROM dual
    UNION ALL SELECT '0966789012', 'Vũ Đức Khánh', 'khanh.vu@example.com' FROM dual
    UNION ALL SELECT '0977890123', 'Đặng Mai Linh', 'linh.dang@example.com' FROM dual
    UNION ALL SELECT '0988901234', 'Bùi Gia Huy', 'huy.bui@example.com' FROM dual
) c;

