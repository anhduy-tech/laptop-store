# Danh mục ảnh giao diện Lapstore

Bộ ảnh được chụp từ ứng dụng chạy local bằng Chromium ở kích thước desktop, chiều rộng 1440 px. Màn hình dài được chụp toàn trang; các ảnh được lưu ngay trong thư mục này. Các route nội bộ yêu cầu đăng nhập được mở bằng tài khoản demo cục bộ.

Ảnh thể hiện dữ liệu hiện có trong môi trường local (có thể gồm tên, email hoặc số điện thoại demo). Trước khi phát hành tài liệu ra bên ngoài, hãy kiểm tra và ẩn thông tin định danh nếu dữ liệu local không phải dữ liệu giả.

## Cổng Cửa hàng — port 8080

| Ảnh | Màn hình | Route |
|---|---|---|
| [01-cua-hang-trang-chu.png](./01-cua-hang-trang-chu.png) | Mua sắm | `/shop` |
| [02-cua-hang-chi-tiet-san-pham.png](./02-cua-hang-chi-tiet-san-pham.png) | Chi tiết sản phẩm | `/shop/products/3` |
| [03-cua-hang-gio-hang.png](./03-cua-hang-gio-hang.png) | Giỏ hàng (rỗng) | `/shop/cart` |
| [05-cua-hang-tra-cuu-don-hang.png](./05-cua-hang-tra-cuu-don-hang.png) | Tra cứu đơn hàng | `/shop/orders/lookup` |
| [06-cua-hang-doi-tra.png](./06-cua-hang-doi-tra.png) | Yêu cầu đổi trả | `/shop/returns` |
| [07-cua-hang-bao-hanh.png](./07-cua-hang-bao-hanh.png) | Tra cứu bảo hành | `/shop/warranty` |

**Chưa chụp:** Thanh toán (`/shop/checkout`) chuyển về Giỏ hàng do phiên chụp không có sản phẩm. Không tạo đơn hay ghi dữ liệu chỉ để tạo trạng thái chụp.

## Cổng Bán hàng — port 8081

| Ảnh | Màn hình | Route |
|---|---|---|
| [08-ban-hang-dang-nhap.png](./08-ban-hang-dang-nhap.png) | Đăng nhập nhân viên | `/staff/login` |
| [09-ban-hang-tai-quay.png](./09-ban-hang-tai-quay.png) | Bán tại quầy | `/staff/sales/counter` |
| [10-ban-hang-danh-sach-don.png](./10-ban-hang-danh-sach-don.png) | Danh sách đơn | `/staff/sales/orders` |
| [11-ban-hang-chi-tiet-don.png](./11-ban-hang-chi-tiet-don.png) | Chi tiết đơn | `/staff/sales/orders/22` |
| [12-ban-hang-doi-tra.png](./12-ban-hang-doi-tra.png) | Đổi trả | `/staff/sales/returns` |
| [13-ban-hang-bao-hanh.png](./13-ban-hang-bao-hanh.png) | Bảo hành | `/staff/sales/warranty` |
| [14-ban-hang-giao-ca.png](./14-ban-hang-giao-ca.png) | Giao ca và chấm công | `/staff/attendance` |
| [15-ban-hang-tro-ly-ai.png](./15-ban-hang-tro-ly-ai.png) | Trợ lý AI | `/staff/sales/ai` |

## Cổng Tư vấn — port 8082

| Ảnh | Màn hình | Route |
|---|---|---|
| [16-tu-van-phien-tu-van.png](./16-tu-van-phien-tu-van.png) | Phiên tư vấn | `/staff/consult` |
| [17-tu-van-chi-tiet-phien.png](./17-tu-van-chi-tiet-phien.png) | Chi tiết phiên tư vấn | `/staff/consult/sessions/41` |
| [18-tu-van-tro-ly-ai.png](./18-tu-van-tro-ly-ai.png) | Trợ lý AI | `/staff/consult/ai` |

## Cổng Kho — port 8083

| Ảnh | Màn hình | Route |
|---|---|---|
| [19-kho-dashboard.png](./19-kho-dashboard.png) | Dashboard kho | `/staff/warehouse` |
| [20-kho-san-pham.png](./20-kho-san-pham.png) | Danh sách sản phẩm | `/staff/warehouse/products` |
| [21-kho-chi-tiet-san-pham.png](./21-kho-chi-tiet-san-pham.png) | Chi tiết sản phẩm | `/staff/warehouse/products/3` |
| [22-kho-chinh-sua-cau-hinh.png](./22-kho-chinh-sua-cau-hinh.png) | Chỉnh sửa cấu hình sản phẩm | `/staff/warehouse/products/21/edit` |
| [23-kho-thuoc-tinh.png](./23-kho-thuoc-tinh.png) | Thuộc tính cấu hình | `/staff/warehouse/attributes` |
| [24-kho-su-dung-thuoc-tinh.png](./24-kho-su-dung-thuoc-tinh.png) | Mức sử dụng thuộc tính | `/staff/warehouse/attributes/1/usage` |
| [25-kho-campaign-voucher.png](./25-kho-campaign-voucher.png) | Campaign và voucher | `/staff/warehouse/campaigns` |
| [26-kho-de-xuat-gia.png](./26-kho-de-xuat-gia.png) | Đề xuất giá | `/staff/warehouse/prices` |
| [27-kho-ton-kho.png](./27-kho-ton-kho.png) | Tồn kho | `/staff/warehouse/stock` |
| [28-kho-serial-ton.png](./28-kho-serial-ton.png) | Serial theo cấu hình/chi nhánh | `/staff/warehouse/stock/21/3` |
| [29-kho-tra-cuu-serial.png](./29-kho-tra-cuu-serial.png) | Tra cứu serial | `/staff/warehouse/serials` |
| [30-kho-nhap-kho.png](./30-kho-nhap-kho.png) | Nhập kho | `/staff/warehouse/receipts` |
| [31-kho-danh-sach-chuyen-kho.png](./31-kho-danh-sach-chuyen-kho.png) | Danh sách chuyển kho | `/staff/warehouse/transfers/list` |
| [32-kho-chi-tiet-chuyen-kho.png](./32-kho-chi-tiet-chuyen-kho.png) | Chi tiết chuyển kho | `/staff/warehouse/transfers/CK2611-005` |
| [33-kho-danh-sach-kiem-ke.png](./33-kho-danh-sach-kiem-ke.png) | Danh sách kiểm kê | `/staff/warehouse/stocktakes` |
| [34-kho-tao-phien-kiem-ke.png](./34-kho-tao-phien-kiem-ke.png) | Tạo phiên kiểm kê | `/staff/warehouse/stocktakes/new` |
| [35-kho-chi-tiet-kiem-ke.png](./35-kho-chi-tiet-kiem-ke.png) | Chi tiết kiểm kê | `/staff/warehouse/stocktakes/KK2611-005` |
| [36-kho-tro-ly-ai.png](./36-kho-tro-ly-ai.png) | Trợ lý AI | `/staff/warehouse/ai` |

## Cổng Quản trị — port 8084

| Ảnh | Màn hình | Route |
|---|---|---|
| [37-quan-tri-dang-nhap.png](./37-quan-tri-dang-nhap.png) | Đăng nhập quản trị | `/admin/login` |
| [38-quan-tri-dashboard.png](./38-quan-tri-dashboard.png) | Dashboard | `/admin` |
| [39-quan-tri-nhan-vien.png](./39-quan-tri-nhan-vien.png) | Danh sách nhân viên | `/admin/users` |
| [40-quan-tri-them-nhan-vien.png](./40-quan-tri-them-nhan-vien.png) | Thêm nhân viên | `/admin/users/new` |
| [41-quan-tri-sua-nhan-vien.png](./41-quan-tri-sua-nhan-vien.png) | Sửa nhân viên | `/admin/users/5` |
| [42-quan-tri-xep-ca.png](./42-quan-tri-xep-ca.png) | Xếp ca | `/admin/shifts` |
| [43-quan-tri-duyet-gia.png](./43-quan-tri-duyet-gia.png) | Duyệt giá | `/admin/prices` |
| [44-quan-tri-bao-cao.png](./44-quan-tri-bao-cao.png) | Báo cáo doanh thu | `/admin/reports` |
| [45-quan-tri-tro-ly-ai.png](./45-quan-tri-tro-ly-ai.png) | Trợ lý AI | `/admin/ai` |

## Ảnh cũ được giữ lại

Hai ảnh có sẵn trước đợt chụp này vẫn được giữ nguyên, không thuộc bộ đánh số mới:

- [01-cua-hang.png](./01-cua-hang.png)
- [02-ban-tai-quay.png](./02-ban-tai-quay.png)

