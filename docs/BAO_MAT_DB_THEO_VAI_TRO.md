# Bảo mật CSDL theo cổng: mỗi cổng một tài khoản Oracle

## 1. Hiện trạng và rủi ro
Ứng dụng có 5 cổng (shop 8080, bán hàng 8081, tư vấn 8082, kho/khuyến mãi 8083, quản trị 8084). Hiện routing mặc định bật, mỗi cổng dùng một user DB riêng. Trước khi bật routing, mọi cổng dùng chung tài khoản DB (trước đây `laptop_admin`, là admin của PDB), dẫn tới các rủi ro:
- Một lỗ hổng ở cổng công khai (shop) như SQL injection hay lỗi logic cho phép đọc/ghi/xóa **mọi bảng**, gồm mật khẩu băm của nhân viên, hóa đơn, giá vốn.
- Tài khoản dùng chung còn có quyền DDL (`DROP TABLE`) nếu là chủ sở hữu schema.
- Kiểm soát quyền chỉ nằm trong mã ứng dụng; không có lớp bảo vệ thứ hai.

## 2. Có cần tạo user DB riêng không? Có
Nguyên tắc *quyền tối thiểu* và *phòng thủ nhiều lớp*: nếu lớp ứng dụng thất bại, DB vẫn giới hạn thiệt hại. Chi phí thấp vì chỉ cần 5 user và 5 role. Cách này còn khớp trực tiếp với đề thi mục 4 (quản trị người dùng, phân quyền, chức danh = role).

## 3. Thiết kế đã làm sẵn (`db/01_khoi_tao/04_bao_mat_ung_dung`)
| Lớp | Đối tượng | Quyền |
|---|---|---|
| Chủ sở hữu | `LAPSTORE` | sở hữu 69 bảng, có DDL. **Không dùng khi ứng dụng chạy** |
| Chức danh (role) | `LAP_R_SHOP`, `LAP_R_SALES`, `LAP_R_CONSULT`, `LAP_R_WAREHOUSE`, `LAP_R_ADMIN` | `SELECT/INSERT/UPDATE/DELETE` trên từng bảng theo ma trận `docs/MA_TRAN_PHAN_QUYEN_DB.md` |
| Tài khoản ứng dụng | `LAP_APP_SHOP`, `LAP_APP_SALES`, `LAP_APP_CONSULT`, `LAP_APP_WAREHOUSE`, `LAP_APP_ADMIN` | chỉ `CREATE SESSION` + một role; quota 0 nên không tạo được đối tượng; profile `LAP_APP_PROFILE` |

Ví dụ ma trận: cổng shop không thấy bảng `app_user` (ORA-00942), không xóa được `product` (ORA-01031); cổng bán hàng không sửa được giá (`product_variant` chỉ SELECT); cổng kho không xem được `refund`; kể cả `LAP_APP_ADMIN` cũng không `DROP TABLE` được. Demo từng trường hợp bằng `04_bao_mat_ung_dung/03_kiem_tra_phan_quyen.sql`.

## 4. Làm sao để mỗi lần đăng nhập dùng một user DB khác nhau?
Có ba mức, tăng dần độ chi tiết và độ phức tạp:

**Mức 1 – theo cổng .** Ứng dụng lắng nghe 5 cổng TCP. Bộ lọc `PortalContextFilter` đọc `request.getLocalPort()`, đổi ra `Portal` (cùng cơ chế `Portal.byPort` đã có trong `SecurityConfig`), đặt vào `PortalContext` (ThreadLocal). `PortalRoutingDataSourceConfig` dựng 5 connection pool Hikari, mỗi pool một tài khoản Oracle; `AbstractRoutingDataSource` chọn pool theo `PortalContext`. Nhân viên đăng nhập vào cổng nào thì mọi câu SQL của phiên đó chạy bằng tài khoản DB của cổng đó, kể cả bước đăng nhập (đọc `app_user`).

```
Trình duyệt ─ cổng 8081 ─► PortalContextFilter ─► PortalContext = SALES
                                   │
          Hibernate/JPA ─► LazyConnectionDataSourceProxy ─► AbstractRoutingDataSource
                                   │
                          pool "lap-sales" ─► Oracle user LAP_APP_SALES (role LAP_R_SALES)
```
Vì sao theo cổng chứ không theo vai trò của tài khoản? Lúc đăng nhập, ứng dụng chưa biết vai trò (phải đọc bảng người dùng trước), còn cổng đã biết ngay. Ứng dụng đã chặn nhân viên đăng nhập sai cổng (`PortGuardFilter`), nên cổng và vai trò gắn chặt với nhau.

**Mức 2 – theo vai trò của tài khoản.** Chọn pool theo quyền của người dùng đã xác thực trong `SecurityContext` (ví dụ tài khoản vừa bán hàng vừa tư vấn). Cần bảng ánh xạ vai trò → pool và xử lý bước trước khi đăng nhập. Chỉ nên làm nếu thực sự có tài khoản đa vai trò.

**Mức 3 – theo từng tài khoản nhân viên.** Mỗi nhân viên một user Oracle, hoặc dùng *proxy authentication* (`ALTER USER sales01 GRANT CONNECT THROUGH lap_proxy`, JDBC `openProxySession`). Ưu điểm: nhật ký DB biết đúng người. Nhược điểm: số user DB bằng số nhân viên, thêm/xóa nhân viên phải tạo/xóa user DB, khó dùng với connection pool. **Không khuyến nghị cho dự án này.** Thay vào đó, nếu cần truy vết theo người, ghi `username` vào bảng `audit_log` (đã có) hoặc đặt `DBMS_SESSION.SET_IDENTIFIER` khi lấy kết nối.

Về "quyền được ghi trên DB": quyền ghi của từng cổng nằm trong ma trận; lớp ứng dụng (`role_permission` và các quyền `@PreAuthorize`) vẫn quyết định *người nào* trong cổng được làm *việc gì*, còn DB quyết định *cổng nào* được ghi *bảng nào*.

## 5. Bật và kiểm thử
1. Chạy `00_chay_bao_mat.sql` (hoặc `00_CHAY_KHOI_TAO_TOAN_BO.sql`) để có role, user và quyền.
2. Chạy `03_kiem_tra_phan_quyen.sql` để chứng minh DB chặn đúng.
3. Routing mặc định `true`; cấu hình local hiện đặt `app.db.routing.enabled=true`. Muốn tắt, đổi cấu hình local thành `false`; nếu không có ghi đè trực tiếp trong file local thì dùng `DB_ROUTING_ENABLED=false`.
4. Đi qua từng màn hình của từng cổng. Nếu log báo `ORA-01031` (thiếu quyền ghi) hoặc `ORA-00942` (thiếu quyền xem), thêm dòng `GRANT` tương ứng vào `02_cap_quyen_theo_vai_tro.sql` rồi chạy lại. Ma trận được thiết kế theo nghiệp vụ, **chưa kiểm thử với từng màn hình**, nên bước này là bắt buộc trước khi bật cho thi/triển khai.

## 6. Giới hạn cần biết
- Luồng không đặt `PortalContext` (khởi động, các scheduler thông thường) dùng pool `ADMIN`. Chat WebSocket của khách đặt `SHOP`, của nhân viên đặt `CONSULT`. Worker AI dùng `CONSULT` cho hội thoại/log và chuyển tạm sang `SHOP` trước khi mở transaction tra cứu danh mục, giá, tồn và khuyến mãi; các truy vấn này kết nối bằng `LAP_APP_SHOP` và đọc schema `LAPSTORE`.
- Khách mua hàng không có tài khoản DB riêng; cổng shop là tài khoản dùng chung, quyền hẹp nhất có thể.
- Mật khẩu mẫu chỉ để demo. Dùng biến môi trường (`DB_PWD_SHOP`...) hoặc kho bí mật khi triển khai thật.
- Quyền nhận qua role không dùng được trong PL/SQL chạy theo quyền người định nghĩa; ứng dụng hiện chỉ dùng SQL thuần nên không ảnh hưởng.
- Hibernate `ddl-auto: validate` cần tài khoản lúc khởi động nhìn thấy cả 69 bảng; pool mặc định là `ADMIN` nên đủ quyền.

## 7. Cô lập đăng nhập giữa các cổng trên cùng trình duyệt
- Các cổng cùng host vẫn có thể dùng chung HTTP session để giữ giỏ hàng và dữ liệu phiên khác. Tuy nhiên, Spring Security lưu `SecurityContext` dưới khóa session riêng theo cổng, nên đăng nhập ở một cổng không ghi đè người dùng đã đăng nhập ở cổng khác.
- Đăng xuất chỉ xóa context của cổng hiện tại, không vô hiệu hóa toàn bộ HTTP session dùng chung.
