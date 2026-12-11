# Thư mục `db/` – CSDL Oracle của LapStore (thay cho Flyway)

Flyway đã **tắt** (`spring.flyway.enabled=false`). Toàn bộ CSDL được dựng bằng script SQL*Plus chia thành 3 phần đúng yêu cầu đề thi *Công nghệ Oracle*:

```
db/
├── 00_CHAY_KHOI_TAO_TOAN_BO.sql         chạy một lệnh: xóa PDB cũ → dựng lại tất cả
├── 01_khoi_tao/                         PHẦN 1 – KHỞI TẠO
│   ├── 01_setup_moi_truong/             tạo PDB LAPTOP, tablespace, user chủ sở hữu, quota (đề thi mục 2)
│   ├── 02_tao_bang/                     mỗi bảng một file, chia 7 thư mục module A..G; 90_khoa_ngoai; 91_chi_muc
│   ├── 03_du_lieu/                      dữ liệu mẫu chia theo module (≥ 5 bản ghi mỗi bảng)
│   ├── 04_bao_mat_ung_dung/             role + user DB riêng cho từng cổng của ứng dụng
│   └── 05_kiem_tra_sau_khoi_tao.sql     chứng minh tablespace, khóa, ràng buộc, số dòng
├── 02_truy_van/                         PHẦN 2 – TRUY VẤN
│   ├── 01_he_thong/                     user, quyền, role, tablespace, datafile, backup, phiên, Data Pump
│   └── 02_nghiep_vu/                    7 module × (truy vấn thường + truy vấn join) + 90_thong_ke_nang_cao
├── 03_quan_tri/                         PHẦN 3 – QUẢN TRỊ (đề thi mục 4)
│   ├── 01_instance/  02_tablespace_datafile/  03_nguoi_dung_phan_quyen/
│   ├── 04_import_export/  05_backup_recovery/
│   └── 06_reset_demo/                   sao lưu, xóa dữ liệu, nạp lại, làm lại từ đầu
├── legacy-flyway/                       migration cũ, chỉ để tham khảo
└── scripts/                             copy_vao_container / mo_sqlplus (.sh và .ps1)
```

## Module (thư mục tạo bảng và dữ liệu)
| Module | Nội dung | Số bảng |
|---|---|---|
| A_danh_muc | thương hiệu, sản phẩm, cấu hình, thuộc tính, giá | 14 |
| B_kho | chi nhánh, nhà cung cấp, nhập kho, serial, tồn, chuyển kho, kiểm kê | 12 |
| C_ban_hang | khách, giỏ, đơn, khuyến mãi, voucher, thanh toán, giao hàng, hóa đơn | 17 |
| D_hau_mai | đổi trả, bảo hành | 3 |
| E_nhan_su_phan_quyen | tài khoản, vai trò, quyền, ca làm, chấm công, nghỉ phép, bàn giao ca | 10 |
| F_chat_ai | chat, tư vấn, nhật ký gọi công cụ AI | 4 |
| G_he_thong_bao_cao | báo cáo ngày, nhật ký, thông báo, OTP, nhập/xuất dữ liệu | 9 |

Tên file dữ liệu có số thứ tự toàn cục (`001_`, `002_`...) vì bảng module này tham chiếu khóa ngoại sang module khác; runner `00_chay_du_lieu.sql` chạy đúng thứ tự đó.

## Chạy lần đầu (máy mới cài Oracle 26ai Free trong Docker, tên container `oracle26ai`)
```powershell
# từ thư mục gốc của repo (PowerShell). Trên Linux/macOS dùng file .sh cùng tên
./db/scripts/copy_vao_container.ps1
./db/scripts/mo_sqlplus.ps1
```
```sql
SQL> CONNECT / AS SYSDBA
SQL>    
```

Luôn mở SQL*Plus bằng `db/scripts/mo_sqlplus.sh` (hoặc `.ps1`). Launcher đặt client charset
`NLS_LANG=AMERICAN_AMERICA.AL32UTF8`; các runner kiểm tra UTF-8 trước khi xóa PDB hoặc nạp dữ liệu.
Không chạy SQL*Plus trực tiếp nếu chưa đặt `NLS_LANG`, vì tiếng Việt có thể bị lưu thành ký tự `�`.

Các file seed hiện được lưu UTF-8 hợp lệ. Nếu database đã được nạp bằng client sai charset, dữ liệu sai
đã nằm trong các bảng và không tự sửa khi cập nhật script; cần xác nhận trước khi dựng lại PDB vì bước
khởi tạo toàn bộ sẽ xóa PDB `LAPTOP`.

Sau đó chạy ứng dụng: `DB_PASSWORD=LapStore_2026` (mặc định đã đúng) rồi `./mvnw spring-boot:run`.

Muốn chạy từng bước: `01_setup_moi_truong/00_chay_setup.sql` → `02_tao_bang/00_chay_tao_bang.sql` → `03_du_lieu/00_chay_du_lieu.sql` → `04_bao_mat_ung_dung/00_chay_bao_mat.sql`.

Khi cập nhật quyền cho các role trên CSDL đã khởi tạo, chỉ cần chạy lại
`01_khoi_tao/04_bao_mat_ung_dung/02_cap_quyen_theo_vai_tro.sql` trong SQL*Plus
(sau khi chép phiên bản mới nhất của thư mục `db/` vào container). Script chỉ cấp quyền,
không xóa hoặc nạp lại dữ liệu. Khởi động lại ứng dụng sau khi cập nhật quyền để các pool
Oracle mở lại phiên với quyền mới.

## Quy ước tài khoản
| Tài khoản | Vai trò | Mật khẩu mẫu |
|---|---|---|
| `SYS` / `SYSTEM` | quản trị CDB | `ChangeMe_123` (đặt lúc `docker run`) |
| `LAPTOP_ADMIN` | admin của PDB LAPTOP | `LaptopAdmin_2026` |
| `LAPSTORE` | chủ sở hữu schema, **chỉ dùng để tạo cấu trúc** | `LapStore_2026` |
| `LAP_APP_SHOP/SALES/CONSULT/WAREHOUSE/ADMIN` | tài khoản ứng dụng theo cổng | `AppShop_2026`... |

Đổi toàn bộ mật khẩu mẫu trước khi dùng thật; ứng dụng đọc qua biến môi trường (`DB_PASSWORD`, `DB_PWD_SHOP`...).

## Mức độ đã kiểm chứng
- Đã chạy trực tiếp trên Oracle 26ai Free trong Docker: 69 bảng, 990 dòng, 140 khóa ngoại; mọi bảng có ít nhất 5 dòng.
- Đã chạy đủ 81 truy vấn nghiệp vụ và 30 truy vấn hệ thống; đã thực thi các demo quản trị, Data Pump, khôi phục datafile bằng redo/RMAN và các bài kiểm tra phân quyền. Sau các demo phá hủy dữ liệu, PDB `LAPTOP` được dựng lại và kiểm tra ở trạng thái `READ WRITE`.
- Oracle Free không hỗ trợ `ALTER DATABASE MOVE DATAFILE` trực tuyến (ORA-00439); demo di chuyển datafile dùng cách đưa tablespace `OFFLINE`, chuyển file, đổi metadata rồi `ONLINE`.
- Với bộ archived log tồn đọng lớn, backup RMAN được tách thành backup PDB và archive log chưa sao lưu, lưu vào `/tmp` thay vì vùng FRA 10 GB. Khi chạy Data Pump import trên container, các script dùng biến môi trường `ORACLE_PWD` của container cho tài khoản `SYSTEM`.
- Các demo cố tình tạo lỗi như ORA-00942, ORA-01031, ORA-01950 và lỗi thiếu datafile là kết quả kiểm thử dự kiến; cần phân biệt với lỗi ngoài dự kiến khi chạy.
