# Kịch bản bảo vệ: slide chạy song song với demo trên máy

> Thông tin về hình thức bảo vệ (một người demo rồi vấn đáp từng người) **chưa được xác thực**. Kịch bản này chuẩn bị cho cả hai khả năng: nếu chỉ một người trình bày thì người đó điều khiển cả slide lẫn terminal; nếu hỏi đáp từng người thì **mọi thành viên phải hiểu toàn bộ các phần**, không chỉ phần mình phụ trách. Thời lượng buổi bảo vệ chưa biết, nên có hai bản: **đầy đủ (khoảng 30 phút)** và **rút gọn (khoảng 15 phút)**; hỏi lại giảng viên rồi chọn.

## 1. Cách vận hành "slide + demo song song"
- **Người trình bày** (P) nói và chuyển slide. **Người điều khiển** (D) giữ terminal SQL*Plus. Nếu chỉ có một người thì tự đóng cả hai vai bằng Alt+Tab.
- Mỗi slide chứa **ảnh chụp thật** của kết quả (chụp trước khi thi bằng chính các script). Khi P nói xong ý chính, P nói câu hiệu lệnh "mời chạy", D gõ lệnh `@...` trong bảng dưới, **kết quả chạy trực tiếp khớp với ảnh trên slide**.
- Mọi script đều có `PAUSE`: D nhấn Enter để sang câu tiếp theo, nên P kiểm soát được nhịp.
- Một terminal duy nhất, mở sẵn trước giờ thi:

```
docker exec -it -e NLS_LANG=.AL32UTF8 oracle26ai sqlplus /nolog
SQL> @/tmp/laptop-db/<đường dẫn file>
```
(hoặc `db/scripts/mo_sqlplus.ps1`). Trước đó phải chạy `db/scripts/copy_vao_container.ps1` để chép thư mục `db` vào container.

## 2. Chuẩn bị trước ngày thi (làm theo thứ tự)
1. Dựng từ đầu một lần: `@/tmp/laptop-db/00_CHAY_KHOI_TAO_TOAN_BO.sql` (xong thì chạy `01_khoi_tao/05_kiem_tra_sau_khoi_tao.sql`).
2. Bật ARCHIVELOG **một lần** (cần restart, mất vài phút): `@/tmp/laptop-db/03_quan_tri/05_backup_recovery/01_bat_archivelog.sql`. Cần cho phần khôi phục datafile.
3. Sao lưu bản gốc để reset nhanh: `@/tmp/laptop-db/03_quan_tri/06_reset_demo/01_sao_luu_truoc_demo.sql`.
4. **Chạy thử toàn bộ kịch bản ít nhất một lần** trên chính máy mang đi thi. Ghi lại lệnh nào báo lỗi `ORA-`. Chụp ảnh màn hình từng bước cho slide.
5. Chạy ứng dụng, đăng nhập sẵn trên các cổng cần demo, kiểm tra không có tab lỗi.
6. Chuẩn bị phương án dự phòng: ảnh chụp và video quay màn hình các bước chính (nhất là khởi động/tắt instance và khôi phục datafile).
7. Sau mỗi lần diễn tập: reset bằng `06_reset_demo/02_xoa_du_lieu_giu_cau_truc.sql` rồi `03_nap_lai_du_lieu_mau.sql` (hoặc `99_lam_lai_tu_dau_toan_bo.sql` nếu muốn dựng lại cả PDB).

## 3. Phân công gợi ý (nhóm tối đa 5 người, có thể gộp)
| Vai | Phần phụ trách |
|---|---|
| A – dẫn chương trình | giới thiệu đề tài, thực thể, ERD, tổng kết |
| B – CSDL | setup môi trường, tạo bảng, dữ liệu, kiểm tra |
| C – truy vấn | truy vấn nghiệp vụ và truy vấn hệ thống |
| D – quản trị 1 | instance, tablespace, datafile, khôi phục |
| E – quản trị 2 và web | người dùng/quyền/role, Data Pump, web, bảo mật theo cổng |

## 4. Dòng thời gian bản đầy đủ (khoảng 30 phút)
| Phút | Slide | Người | Lệnh demo (trong SQL*Plus) | Đề thi |
|---|---|---|---|---|
| 0-2 | S1 bìa, S2 giới thiệu đề tài | A | không | mục 1 |
| 2-4 | S3 thực thể (7 module), S4 ERD theo module | A | không | mục 1, 2 |
| 4-6 | S5 kiến trúc môi trường (Docker, CDB, PDB LAPTOP), S6 ảnh kết quả setup | B | `@/tmp/laptop-db/02_truy_van/01_he_thong/04_tablespace_datafile.sql` (3 câu đầu) | mục 2 |
| 6-8 | S7 bảng, khóa, ràng buộc, ≥ 5 dòng mỗi bảng | B | `@/tmp/laptop-db/01_khoi_tao/05_kiem_tra_sau_khoi_tao.sql` | mục 2 |
| 8-12 | S8 truy vấn thường và join, S9 truy vấn nâng cao | C | `@/tmp/laptop-db/02_truy_van/02_nghiep_vu/C_ban_hang/02_truy_van_join.sql` rồi `@/tmp/laptop-db/02_truy_van/02_nghiep_vu/90_thong_ke_nang_cao/01_truy_van_nang_cao.sql` | mục 3 |
| 12-14 | S10 truy vấn hệ thống: user, quyền, tablespace, backup | C | `@/tmp/laptop-db/02_truy_van/01_he_thong/03_quyen_he_thong_doi_tuong_role.sql` | mục 4 |
| 14-16 | S11 quản lý instance | D | `@/tmp/laptop-db/03_quan_tri/01_instance/03_pdb_open_close.sql` (nhanh); ảnh của `01_start_shutdown.sql` đã chụp sẵn | mục 4 |
| 16-19 | S12 tablespace và datafile | D | `@/tmp/laptop-db/03_quan_tri/02_tablespace_datafile/01_them_sua_xoa_tablespace.sql` rồi `02_autoextend_di_chuyen_datafile.sql` | mục 4 |
| 19-21 | S13 khôi phục datafile bị mất | D | `@/tmp/laptop-db/03_quan_tri/02_tablespace_datafile/03_khoi_phuc_datafile_bi_mat.sql` | mục 4 |
| 21-24 | S14 người dùng, quyền, chức danh (role) | E | `03_quan_tri/03_nguoi_dung_phan_quyen/01_nguoi_dung_quota_khoa.sql`, `02_quyen_he_thong_va_doi_tuong.sql`, `03_role_chuc_danh.sql` | mục 4 |
| 24-26 | S15 import / export schema | E | `@/tmp/laptop-db/03_quan_tri/04_import_export/01_export_schema_lapstore.sql` rồi `02_import_schema_sang_user_moi.sql` | mục 4 |
| 26-29 | S16 ứng dụng web, S17 bảo mật theo cổng | E | trình duyệt (cổng 8080, 8081, 8084), `@/tmp/laptop-db/01_khoi_tao/04_bao_mat_ung_dung/03_kiem_tra_phan_quyen.sql` | mục 5 |
| 29-30 | S18 tổng kết đối chiếu đề thi, S19 hỏi đáp | A | không | cả đề |

**Bản rút gọn (khoảng 15 phút):** giữ S1-S2 (1 phút), S4 (1), S7 (1.5), S8 chỉ một truy vấn join và một truy vấn nâng cao (2), S11 (1.5), S12 chỉ phần thêm/xóa tablespace và autoextend (2), S13 (2), S14 chỉ role (1.5), S15 chỉ export (1), S16 web 1 phút, S18 (0.5). Phần còn lại chỉ để slide ảnh, không chạy.

## 5. Lời dẫn gợi ý và điểm cần nhấn từng đoạn
**S3-S4 (thực thể).** "Hệ thống quản lý cửa hàng laptop gồm 69 bảng chia 7 module: danh mục sản phẩm, kho, bán hàng, hậu mãi, nhân sự và phân quyền, chat và AI, hệ thống và báo cáo. Quan hệ chủ yếu một-nhiều, có 140 khóa ngoại."

**S5-S7 (môi trường và cấu trúc).** Nhấn ba điểm đề thi yêu cầu: dữ liệu nằm trong **tablespace mới `TS_LAPSTORE`** (PDB tạo từ PDB$SEED nên không dính tablespace `USERS` có sẵn), bảng tạo trong **user mới `LAPSTORE`** có quota, mỗi bảng có **từ 5 bản ghi**. Chỉ vào kết quả `user_tables.tablespace_name`.

**S8-S10 (truy vấn).** Phân loại: truy vấn thường (lọc, sắp xếp, gom nhóm) → join nhiều bảng → lồng nhau (`IN`, `EXISTS`, subquery tương quan) → hàm thống kê (`SUM`, `AVG`, `STDDEV`, `RANK`, `ROW_NUMBER`, `ROLLUP`, `SUM OVER`). Có 81 truy vấn, đề yêu cầu tối thiểu 10; trình bày 3-4 câu tiêu biểu mỗi loại. Truy vấn hệ thống: ai có quyền gì, tablespace nào còn bao nhiêu chỗ, lần backup gần nhất.

**S11 (instance).** Ba giai đoạn khởi động: **NOMOUNT** (đọc spfile, tạo SGA và tiến trình nền) → **MOUNT** (đọc control file) → **OPEN** (mở datafile, redo log). Bốn kiểu tắt: NORMAL, TRANSACTIONAL, IMMEDIATE, ABORT. READ ONLY: ghi dữ liệu báo ORA-16000. RESTRICTED: user thường báo ORA-01035. Giải thích vì sao demo ở mức PDB (nhanh hơn, không tắt cả instance).

**S12 (tablespace/datafile).** Quan hệ **tablespace → datafile**, và segment → extent → block. Thêm, đổi tên, đổi kích thước, READ ONLY (ghi báo lỗi), OFFLINE/ONLINE, xóa kèm file vật lý. Di chuyển datafile hai cách: trực tuyến `ALTER DATABASE MOVE DATAFILE`, cổ điển (OFFLINE, mv, RENAME DATAFILE, ONLINE). AUTOEXTEND bật/tắt.

**S13 (khôi phục).** Điều kiện **ARCHIVELOG**. Theo slide môn học: `ALTER DATABASE CREATE DATAFILE` tạo lại file rỗng rồi `RECOVER DATAFILE` áp dụng redo. Kết quả đủ 150 dòng. Nói thêm cách RMAN (`RESTORE` rồi `RECOVER`) cần có backup. Nếu cách theo slide báo lỗi ở mức PDB, chuyển sang `05_backup_recovery/03_demo_mat_datafile_rman.sql`.

**S14 (người dùng, quyền, chức danh).** Chức danh = **role**. Nhấn ba điều: user cần `CREATE SESSION`; role chỉ bật khi là role mặc định hoặc `SET ROLE`, role có mật khẩu phải nhập mật khẩu; thu hồi **quyền hệ thống `WITH ADMIN OPTION` không lan truyền**, còn thu hồi **quyền đối tượng `WITH GRANT OPTION` có lan truyền** (demo chuỗi A → B → C).

**S15 (import/export).** Data Pump `expdp`/`impdp` qua thư mục `DP_DIR`; nạp vào schema khác bằng `REMAP_SCHEMA`; so sánh số dòng hai schema.

**S16-S17 (web, bảo mật).** Cổng 8080 shop, 8081 bán hàng, 8082 tư vấn, 8083 kho, 8084 quản trị. Mỗi cổng một tài khoản Oracle riêng với role riêng (xem `docs/BAO_MAT_DB_THEO_VAI_TRO.md`). Chạy `07_phien_ket_noi.sql` để chỉ ra mỗi cổng đang dùng user DB nào (nếu đã bật `DB_ROUTING_ENABLED=true`), và `03_kiem_tra_phan_quyen.sql` để cho thấy DB chặn đúng.

## 6. Câu hỏi vấn đáp dự kiến
| Câu hỏi | Ý trả lời |
|---|---|
| Tablespace khác datafile thế nào? | Tablespace là đơn vị lưu trữ logic; datafile là file vật lý thuộc đúng một tablespace; một tablespace có nhiều datafile. |
| Segment, extent, block là gì? | Block là đơn vị nhỏ nhất (8 KB); extent là nhóm block liên tiếp; segment là tập extent của một đối tượng (bảng, index). |
| Khác nhau giữa 4 kiểu SHUTDOWN? | NORMAL chờ mọi phiên thoát; TRANSACTIONAL chờ giao dịch dở xong; IMMEDIATE rollback giao dịch dở rồi tắt; ABORT tắt ngay, lần sau cần instance recovery. |
| NOMOUNT, MOUNT, OPEN làm gì? | NOMOUNT: SGA và tiến trình nền, đọc spfile. MOUNT: đọc control file. OPEN: mở datafile và redo log, cho người dùng vào. |
| Vì sao khôi phục datafile cần ARCHIVELOG? | Để có đủ redo đã lưu, áp dụng lại mọi thay đổi từ lúc tạo/backup datafile tới hiện tại. |
| CDB và PDB khác nhau? | CDB là container gốc chứa nhiều PDB; PDB là CSDL cắm vào được, có user và tablespace riêng; ở đây dùng PDB `LAPTOP`. |
| User common và local? | Common (`C##`) tồn tại ở mọi container; local chỉ trong một PDB. Tạo user không có `C##` ở `CDB$ROOT` báo ORA-65096. |
| Role khác profile? | Role là nhóm quyền; profile là giới hạn tài nguyên và chính sách mật khẩu. |
| Vì sao ứng dụng không dùng chủ sở hữu schema? | Chủ sở hữu có DDL; nếu ứng dụng bị khai thác thì kẻ tấn công xóa được bảng. Mỗi cổng dùng user riêng với quyền tối thiểu. |
| Data Pump hơn `exp/imp` cũ chỗ nào? | Chạy phía server, song song, lọc theo đối tượng, nhanh hơn. |
| Tại sao dữ liệu chèn theo thứ tự lạ? | Do khóa ngoại: bảng cha phải có dữ liệu trước bảng con; tên file có số thứ tự toàn cục. |
| Làm sao reset để demo lại? | `06_reset_demo`: sao lưu, xóa dữ liệu giữ cấu trúc, nạp lại, hoặc dựng lại từ đầu. |

## 7. Phương án dự phòng
- Lệnh lỗi giữa chừng: nói thẳng lỗi `ORA-` là gì, chuyển sang slide có ảnh chụp bước đó, làm tiếp phần sau. Không cố sửa trước mặt giảng viên.
- Khôi phục datafile lỗi: dùng cách RMAN hoặc chiếu video quay sẵn.
- Container không lên: `docker start oracle26ai`, đợi `DATABASE IS READY TO USE!`; nếu mất PDB, chạy `99_lam_lai_tu_dau_toan_bo.sql` (vài phút) hoặc chiếu ảnh.
- Cần reset nhanh giữa các phần: `06_reset_demo/02_xoa_du_lieu_giu_cau_truc.sql` rồi `03_nap_lai_du_lieu_mau.sql`.

## 8. Đối chiếu yêu cầu đề thi
| Yêu cầu của đề | Điểm | Nằm ở |
|---|---|---|
| Giới thiệu đề tài, mô tả thực thể và quan hệ | 0.5 | S2-S4 |
| Tạo bảng, khóa, ràng buộc, lược đồ quan hệ, ≥ 5 bản ghi mỗi bảng, user mới và tablespace mới | 2.5 | `01_khoi_tao`, S4-S7 |
| ≥ 10 truy vấn SQL (cơ bản, lồng, nhóm, thống kê) | 1 | `02_truy_van/02_nghiep_vu` (81 câu), S8-S9 |
| Quản trị: instance, tablespace và datafile (kể cả khôi phục), người dùng/quyền/chức danh, import/export | 5 | `03_quan_tri`, S10-S15 |
| Ứng dụng chạy trên web kết nối Oracle | 1 (+2-3) | ứng dụng Spring Boot, S16-S17 |

**Lược đồ quan hệ (ERD) chưa có trong gói này:** xuất từ SQL Developer (Data Modeler) theo từng module, mỗi module một hình, đưa vào báo cáo và S4.
