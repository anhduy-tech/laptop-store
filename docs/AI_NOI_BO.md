# Trợ lý AI nội bộ

Mục **Trợ lý AI** trong sidebar mở trang chat riêng tại:

| Cổng | Đường dẫn | Tra cứu được |
|---|---|---|
| Bán hàng, 8081 | `/staff/sales/ai` | Danh mục, giá, khuyến mãi, lượng có thể bán; đơn và khách theo đơn. Bảo hành/đổi trả cần `ORDER_FULFILL`. |
| Tư vấn, 8082 | `/staff/consult/ai` | Danh mục, giá, khuyến mãi và lượng có thể bán theo chi nhánh. |
| Kho, 8083 | `/staff/warehouse/ai` | Thêm tồn thực tế, đang giữ, sắp hết, serial, phiếu nhập và phiếu chuyển. |
| Quản trị, 8084 | `/admin/ai` | Toàn bộ nhóm trên; doanh thu, giá vốn, lãi ước tính, so sánh kỳ và sản phẩm bán chạy. |

Quyền được kiểm tra ở backend theo tài khoản đăng nhập và cổng đang mở, không theo lời model. Nhân viên có nhiều quyền vẫn chỉ dùng nhóm công cụ của cổng hiện tại. Dữ liệu đang áp dụng phạm vi mọi chi nhánh như các màn hiện có, không tự giới hạn về chi nhánh nhân viên.

## Chuẩn bị Oracle và key

Sau khi dựng schema và bảo mật ứng dụng thông thường, chạy từ thư mục gốc với Docker Oracle `oracle26ai` đang hoạt động:

```powershell
python scripts/setup-internal-ai-db.py
```

Script tạo/cập nhật các view `LAPSTORE.AI_*`, tạo bốn user `LAP_AI_SALES`, `LAP_AI_CONSULT`, `LAP_AI_WAREHOUSE`, `LAP_AI_ADMIN` và cấp `CREATE SESSION`, `SELECT` đúng các view. Không cấp role nghiệp vụ, quyền ghi, quyền tạo đối tượng hoặc quyền SELECT trực tiếp toàn schema. Các user không sở hữu bảng.

Mật khẩu ngẫu nhiên được lưu vào `.env` đã được Git bỏ qua, không in ra màn hình. Key `OPENROUTER_API_KEY` hiện có được giữ nguyên. Chạy lại script dùng lại mật khẩu và không thay dữ liệu nghiệp vụ. Nếu user Oracle đã tồn tại nhưng mật khẩu không khớp `.env`, phải đồng bộ mật khẩu bằng quản trị Oracle; script không tự đổi mật khẩu tài khoản đã có.

Các biến trong `.env.example`:

```properties
OPENROUTER_API_KEY=
INTERNAL_AI_ENABLED=true
INTERNAL_AI_MODEL=openai/gpt-oss-20b
AI_DB_PWD_SALES=
AI_DB_PWD_CONSULT=
AI_DB_PWD_WAREHOUSE=
AI_DB_PWD_ADMIN=
```

Khởi động lại Spring sau khi thay `.env`. Model nội bộ có cấu hình riêng, dùng chung key và HTTP client OpenRouter. Khi thiếu key hoặc mật khẩu DB, không thực hiện tra cứu; không dùng tài khoản ứng dụng có quyền ghi để thay thế. Cấu hình kết nối lấy URL/schema từ `app.db.routing` ngay cả khi routing nghiệp vụ bị tắt.

Nếu triển khai ngoài Docker local, quản trị viên chạy `db/01_khoi_tao/04_bao_mat_ung_dung/04_ai_noi_bo_chi_doc.sql` bằng SYS trong PDB đích, định nghĩa bốn biến SQL*Plus `AI_PWD_SALES`, `AI_PWD_CONSULT`, `AI_PWD_WAREHOUSE`, `AI_PWD_ADMIN` trước khi chạy. Script dùng schema `LAPSTORE`; không chạy ở CDB root.

## Cách hỏi và cách tính

- “Có bao nhiêu mẫu và bao nhiêu cấu hình?”: phân biệt mẫu có cấu hình, cấu hình và tổng máy có thể bán. Tổng không lấy từ 20 dòng đang hiển thị.
- “Dell còn bao nhiêu máy ở Hà Đông?”, “con thứ hai ở Cầu Giấy thì sao?”: tra theo chi nhánh và ID cấu hình thực của danh sách trước. Địa danh không dấu được đối chiếu với danh mục chi nhánh; nhiều kết quả thì hỏi lại.
- “Laptop trên 30 triệu, đắt nhất trước”: giá đã duyệt còn hiệu lực, sau campaign cho một máy; dùng chung `PricingEngine`, chưa áp voucher/phí giao hàng. Không loại cấu hình chỉ vì thiếu bảng giá khi câu hỏi không có bộ lọc giá.
- “Máy nào sắp hết?”: lượng có thể bán không vượt ngưỡng cảnh báo từng cấu hình tại từng chi nhánh. Tồn thực tế và đang giữ hiển thị riêng.
- “Kiểm tra đơn …”, “đơn đầu tiên thanh toán và giao hàng đến đâu?”: tra đơn không phải DRAFT, chi tiết dòng, lịch sử, khoản thanh toán và vận chuyển. Khách hàng được tìm từ thông tin trên đơn, không phải danh bạ khách chưa mua hàng.
- “Doanh thu tháng này so với tháng trước”: ngày theo giờ Việt Nam, chỉ đơn COMPLETED, theo ngày hoàn tất. Doanh thu bằng tổng tiền đơn; giá vốn bằng tổng giá nhập serial gắn với đơn; lãi ước tính bằng doanh thu trừ giá vốn, chưa trừ chi phí vận hành. Cùng công thức với báo cáo quản trị hiện tại.
- “Sản phẩm bán chạy tuần này”: xếp theo số máy trên dòng đơn hoàn tất. Thành tiền dòng chưa phân bổ giảm giá cấp đơn/phí giao hàng, được ghi rõ trong kết quả.

Ngày đầu và cuối đều bao gồm; báo cáo không nêu kỳ mặc định hôm nay; mỗi kỳ tối đa 366 ngày. Bảng tối đa 20 dòng/trang, hỏi “xem tiếp” để chuyển trang. Mỗi kết quả có thời điểm tra cứu, số tồn có thể thay đổi ngay sau đó.

## Chỉ đọc và dữ liệu hội thoại

Model chỉ sinh kế hoạch có kiểu và tham số. Backend kiểm tra quyền, dùng SQL cố định với bind parameters, mở giao dịch `SET TRANSACTION READ ONLY`, dựng bảng và tính tổng tại local. Không có công cụ chạy SQL tự do hoặc công cụ ghi dữ liệu.

Các kết quả DB, tên khách, điện thoại, giá trị đơn, serial và số liệu báo cáo không được gửi trở lại model. Model chỉ nhận câu hỏi người dùng, yêu cầu trước đã hiểu, quyền theo cổng và vị trí/loại các dòng đã hiển thị. Vị trí đó được backend ánh xạ về ID thực. Nội dung người dùng tự nhập vẫn được gửi sang OpenRouter để hiểu câu hỏi. Không ghi prompt, key, mật khẩu, SQL parameters hoặc kết quả nghiệp vụ vào log.

Không ghi `chat_session`, `chat_message`, `ai_tool_call_log` hoặc `audit_log`. Mỗi phiên đăng nhập/cổng có tối đa một hội thoại, lưu RAM; hết đăng nhập, đóng hội thoại, không hoạt động 30 phút hoặc khởi động lại Spring thì mất lịch sử. Trình duyệt chỉ lưu ID hội thoại trong sessionStorage. Luồng đăng nhập thông thường vẫn ghi nhận lần đăng nhập như chức năng sẵn có; việc đó tách khỏi các tài khoản DB AI chỉ đọc.

Một JVM: tối đa 512 hội thoại, 2 worker và hàng đợi 16, một lượt đang xử lý/hội thoại, 2 giây giữa hai câu hỏi, 2.000 ký tự/câu hỏi, 100 tin/hội thoại. Model timeout 25 giây/request, tối đa hai lần phân tích khi tham số sai; lượt xử lý tối đa 90 giây, JDBC timeout 12 giây/câu truy vấn. Chưa hỗ trợ nhiều instance chia sẻ hội thoại.

API có cùng cấu trúc dưới mỗi đường dẫn trang `/ai`:

| Method | Đường dẫn con | Mục đích |
|---|---|---|
| POST | `/conversations` | Tạo phiên, thay phiên cũ cùng tài khoản/cổng |
| GET | `/conversations/{id}` | Lấy trạng thái OPEN/WAITING và các tin nhắn |
| POST | `/conversations/{id}/messages` | Body `{requestId, content}`; gửi lại cùng ID/nội dung không tạo lượt mới |
| POST | `/conversations/{id}/end` | Xóa hội thoại khỏi RAM |

POST cần CSRF; mọi endpoint cần đúng tài khoản, phiên HTTP và cổng. Kết quả có `title`, `summary`, `columns`, `rows`, `total`, `page`, `checkedAt`; tin nhắn có thể là văn bản hỏi lại hoặc bảng kết quả. UI dùng text nodes, không chèn HTML do model/DB cung cấp.

## Kiểm thử

```powershell
.\mvnw.cmd "-Dtest=*Test,!LaptopStoreApplicationTests" test
.\mvnw.cmd "-Dtest=InternalAiOracleIT" test
node --test src/test/js/internal-ai.test.js src/test/js/chat-widget.test.js
# Tùy chọn, có gọi OpenRouter trả phí; chỉ câu hỏi giả, không kết nối DB:
.\mvnw.cmd "-Dtest=InternalAiLanguageIT" "-DinternalAi.languageTest=true" test
```

Suite Oracle xác minh danh tính kết nối, quyền SELECT, chặn ghi, công cụ theo vai trò, giá sau campaign, số tổng, chi nhánh và tham chiếu cấu hình. GPT-OSS 20B vẫn có thể hiểu sai câu mơ hồ; backend từ chối kế hoạch không hợp lệ hoặc hỏi lại, không tự bịa số liệu khi truy vấn lỗi.
