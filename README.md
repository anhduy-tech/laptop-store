# Lapstore – Sàn bán laptop theo serial

Hệ thống quản lý và bán laptop cho cửa hàng/chuỗi nhỏ, bán **tại quầy** và **online**. Điểm khác với một web bán hàng thông thường: mỗi chiếc máy là một **serial (SN/IMEI)** riêng, nên hệ thống phải bảo đảm một máy không bao giờ bị bán cho hai người, giá trên đơn không bị "trôi" khi đổi giá sau đó, và voucher không bị dùng vượt hạn mức.

![Java](https://img.shields.io/badge/Java-25-orange)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-4.1-6DB33F)
![Oracle](https://img.shields.io/badge/Oracle-26ai%20Free-F80000)
![Tailwind](https://img.shields.io/badge/Tailwind%20CSS-4-38BDF8)
![Status](https://img.shields.io/badge/status-in%20development-yellow)

> **Cập nhật CSDL:** Flyway đã **tắt** (`spring.flyway.enabled=false`). CSDL được dựng bằng script SQL*Plus trong [`db/`](db/README.md) chia 3 phần: khởi tạo, truy vấn, quản trị. Mỗi cổng của ứng dụng có thể dùng tài khoản Oracle riêng, xem [bảo mật CSDL theo cổng](docs/BAO_MAT_DB_THEO_VAI_TRO.md); kịch bản bảo vệ môn Công nghệ Oracle ở [docs/KICH_BAN_BAO_VE.md](docs/KICH_BAN_BAO_VE.md). Các hướng dẫn về Flyway và `CREATE PLUGGABLE DATABASE LAPTOP ... laptop_admin` ở phần dưới là bản cũ.

> **Tình trạng hiện tại:** giao diện, schema CSDL (68 bảng), entity, controller và hầu hết tầng service đã cài đặt. Chat realtime và AI qua OpenRouter đã được bổ sung, có kiểm thử tích hợp với Oracle và model giả lập; chất lượng model thực tế cần đánh giá sau khi cấu hình key. Xem [Tiến độ & Danh sách công việc](#tiến-độ--danh-sách-công-việc).
>
---

## Chat tư vấn AI qua OpenRouter

Widget `/shop` hỗ trợ AI tư vấn bằng dữ liệu sản phẩm, giá đã duyệt, tồn khả dụng và campaign hiện tại. Model mặc định là `openai/gpt-oss-20b`. Nút **Gặp nhân viên** chuyển cùng phiên và toàn bộ lịch sử tới hàng đợi `/staff/consult`.

1. Copy `.env.example` thành `.env` tại thư mục gốc dự án nếu file chưa có.
2. Điền key ở dòng dưới trong `.env` (file này được Git bỏ qua); không bọc key trong dấu nháy và không thêm tiền tố `export`:

   ```properties
   OPENROUTER_API_KEY=dan_key_cua_ban_vao_day
   ```

3. Khởi động lại Spring Boot từ thư mục gốc dự án để đọc `.env`. Nếu chạy IDE, đặt working directory về thư mục dự án. Có thể dùng environment variable `OPENROUTER_API_KEY` thay cho file. Các cấu hình khác (model, bật/tắt AI, DB routing) vẫn đặt trong `application-local.properties`, theo mẫu `application-local.properties.example`. Không giữ dòng `app.chat.ai.api-key` trong file local vì nó sẽ ghi đè giá trị lấy từ `.env`.
4. Mở `/shop`, chọn **Chat tư vấn**, tạo cuộc trò chuyện mới và thử: “Tôi có 20 triệu, cần laptop lập trình, RAM từ 16GB”.

Khi key trống hoặc `CHAT_AI_ENABLED=false`, phiên mới dùng nhân viên và không gọi OpenRouter. Khi API lỗi/timeout/hết hạn mức hoặc hàng đợi đầy, phiên AI được chuyển sang nhân viên; phản hồi AI tới muộn không được đăng vào phiên đã chuyển giao/đóng. Key hoặc model đổi cần khởi động lại ứng dụng. Phiên HUMAN cũ vẫn là HUMAN; tạo phiên mới để thử AI sau khi thêm key.

Backend thực thi công cụ tra cứu có tham số, không nhận SQL do model sinh. Giá ước tính cho một máy dùng cùng `PricingEngine` với checkout, chưa tính voucher và phí giao hàng. Lịch sử gửi model được giới hạn; thông tin liên hệ phổ biến được che trước khi gửi. Công cụ không đọc khách hàng, tài khoản hay đơn hàng. DB routing mặc định bật: các công cụ AI tra cứu sản phẩm, giá, tồn kho và khuyến mãi dùng `LAP_APP_SHOP` (role `LAP_R_SHOP`, schema `LAPSTORE`). Worker dùng ngữ cảnh CONSULT để lưu hội thoại và log, rồi chuyển tạm sang SHOP trước khi mở transaction tra cứu. Script phân quyền hiện có đã đủ quyền, không cần cấp thêm quyền hay thay đổi schema. Có thể tắt routing bằng `DB_ROUTING_ENABLED=false` nếu không có cấu hình local ghi đè trực tiếp `app.db.routing.enabled`.

Các giới hạn nằm ở `app.chat.ai` trong `application.yml`: mặc định 2 worker, hàng đợi 16, 90 giây/lượt (gồm thời gian xếp hàng), 25 giây/request, tối đa 2 lần gọi model để hiểu yêu cầu (lần hai chỉ khi kết quả đầu không hợp lệ), 16 tin lịch sử được đọc và 100 tin khách/phiên. Giới hạn IP: 5 phiên/10 phút, 20 thao tác gửi/chuyển/kết thúc mỗi phút. Phạm vi triển khai hiện tại là một JVM; nếu chạy nhiều instance cần bổ sung cơ chế điều phối và giới hạn dùng chung.

Khách hỏi bằng ngôn ngữ tự nhiên, không cần nhập bộ lọc hay theo mẫu câu. `AdvisorPlanner` dùng model để hiểu yêu cầu mới trong ngữ cảnh rồi chọn hành động và các điều kiện tra cứu; backend không bắt từ khóa hoặc ghi đè tham số bằng regex. Ngữ cảnh gồm yêu cầu đã hiểu trước đó, các tin khách gần đây và danh sách máy đã hiển thị theo đúng thứ tự. Vì vậy khi khách nhắc chiếc thứ hai, backend lấy đúng product/variant đã hiển thị, không để model đoán ID. Danh sách máy này được lưu trong `ai_tool_call_log` dưới tên `recommendation_context`, cùng transaction với câu trả lời.

Giá, cấu hình, tồn kho, thông tin giảm giá và link trong câu trả lời sản phẩm được `AdvisorReplyFormatter` dựng trực tiếp từ kết quả tra cứu. Model không viết thêm màn hình, pin, trọng lượng, khả năng nâng cấp hay quà tặng ngoài DB. Model vẫn được dùng để hỏi làm rõ và giải thích kiến thức chung. Công cụ hỗ trợ giá tăng/giảm và số kết quả từ 1 đến 5; backend kiểm tra kiểu/giới hạn tham số, lọc và xếp theo giá sau campaign cho một máy (trước voucher/phí giao hàng), rồi mới lấy số kết quả yêu cầu. Chất lượng hiểu ngôn ngữ vẫn phụ thuộc model; cần kiểm thử các cách nói thực tế, đặc biệt câu thiếu dấu hoặc mơ hồ.

Kiểm thử không dùng API trả phí:

```powershell
node --test src/test/js/chat-widget.test.js src/test/js/workspace.test.js src/test/js/receipt.test.js
.\mvnw.cmd "-Dtest=*Test,!LaptopStoreApplicationTests" test
# Tích hợp với Oracle đã dựng schema/mẫu: model được giả lập, chỉ dọn các phiên do bài test tạo.
.\mvnw.cmd "-Dtest=ChatOracleIT" test
```

Đã có client OpenRouter, worker và công cụ; chất lượng trả lời thực tế của model cần kiểm chứng sau khi nhập key. Tài liệu giao thức: [OpenRouter tool calling](https://openrouter.ai/docs/guides/features/tool-calling), [model GPT-OSS 20B](https://openrouter.ai/openai/gpt-oss-20b).

## Trợ lý AI nội bộ cho staff và admin

Mỗi cổng có mục **Trợ lý AI** riêng tại `/staff/sales/ai`, `/staff/consult/ai`, `/staff/warehouse/ai`, `/admin/ai`. Hỗ trợ tra sản phẩm, tồn kho, bán hàng và báo cáo theo quyền đăng nhập. Dùng các tài khoản Oracle `LAP_AI_*` chỉ có SELECT; không ghi lịch sử chat vào DB. Chạy `python scripts/setup-internal-ai-db.py` để chuẩn bị view/user và mật khẩu trong `.env`, rồi khởi động lại Spring. Xem [hướng dẫn AI nội bộ](docs/AI_NOI_BO.md) để biết quyền, cách tính, API và bộ kiểm thử.

## Mục lục

- [Bài toán nghiệp vụ](#bài-toán-nghiệp-vụ)
- [Tính năng](#tính-năng)
- [Kiến trúc](#kiến-trúc)
- [Công nghệ](#công-nghệ)
- [Bắt đầu nhanh](#bắt-đầu-nhanh)
- [Cấu trúc thư mục](#cấu-trúc-thư-mục)
- [Bản đồ route](#bản-đồ-route)
- [Quy tắc nghiệp vụ cốt lõi](#quy-tắc-nghiệp-vụ-cốt-lõi)
- [Tiến độ & Danh sách công việc](#tiến-độ--danh-sách-công-việc)
- [Tài liệu dự án](#tài-liệu-dự-án)
- [Quy ước làm việc nhóm](#quy-ước-làm-việc-nhóm)

---

## Bài toán nghiệp vụ

Cửa hàng bán laptop qua hai kênh:

- **Tại quầy:** nhân viên giữ đúng chiếc máy thật, thu tiền, xuất hóa đơn.
- **Online:** khách đặt trên web, cửa hàng xác nhận, gán serial thật rồi giao hoặc cho nhận tại shop.

Năm mục tiêu hệ thống phải đạt:

| # | Mục tiêu | Cách kiểm chứng |
|---|---|---|
| G1 | Không bán trùng serial | Không có hai đơn `COMPLETED` cùng `serial_id` |
| G2 | Giá đơn không đổi khi đổi giá sau đó | `order_item` lưu snapshot giá |
| G3 | Voucher không vượt hạn mức | `used + reserved ≤ total_limit` |
| G4 | Nhân viên chỉ làm đúng việc của mình | Phân quyền RBAC theo permission |
| G5 | Khách tự phục vụ cơ bản | Xem máy, đặt hàng, tra cứu đơn không cần đăng nhập |

## Tính năng

Hệ thống gồm **5 phân hệ**, mỗi phân hệ chạy ở một cổng riêng:

| Cổng | Phân hệ | Đối tượng | Đăng nhập | Chức năng chính |
|---|---|---|---|---|
| `8080` | **Shop** `/shop` | Khách | Không | Duyệt máy, giỏ hàng, checkout, tra cứu đơn, yêu cầu đổi trả |
| `8081` | **Sales** `/staff/sales` | Nhân viên bán hàng | Có | Bán quầy, giữ serial, xử lý đơn online, in hóa đơn |
| `8082` | **Consult** `/staff/consult` | Nhân viên tư vấn | Có | Chat với khách, hỗ trợ chọn máy |
| `8083` | **Warehouse** `/staff/warehouse` | Nhân viên kho/khuyến mãi | Có | Nhập kho, chuyển kho, campaign & voucher, đề xuất giá |
| `8084` | **Admin** `/admin` | Quản trị | Có | Quản lý user, xếp ca, duyệt giá, báo cáo doanh thu |

Một người có thể giữ nhiều vai trò. Quyền được kiểm tra theo permission chứ không chỉ theo tên vai trò.

## Kiến trúc

Ứng dụng là một **modular monolith**: một Spring Boot duy nhất, chia package theo module rõ ranh giới (không phải microservices). Một process mở nhiều cổng Tomcat, `PortGuardFilter` chặn các đường dẫn đi nhầm cổng.

```mermaid
flowchart LR
    subgraph Browser
        K[Khách]
        NV[Nhân viên]
        AD[Admin]
    end

    K -->|8080| Shop
    NV -->|8081 / 8082 / 8083| Staff
    AD -->|8084| Admin

    subgraph App[Spring Boot - 1 process, 5 cổng]
        Shop[web.shop]
        Staff[web.sales / consult / warehouse]
        Admin[web.admin]
        Svc[Service layer<br/>transaction · khóa · quy tắc nghiệp vụ]
        Repo[Repository / JPA]
        Shop --> Svc
        Staff --> Svc
        Admin --> Svc
        Svc --> Repo
    end

    Repo --> DB[(Oracle 26ai<br/>68 bảng · Flyway)]
```

**Luật phụ thuộc:** controller chỉ nằm ở `com.lapstore.web.<portal>`, chỉ gọi `*.service` và trả tên view. Controller và giao diện **không** gọi repository trực tiếp.

## Công nghệ

| Lớp | Công nghệ |
|---|---|
| Ngôn ngữ / Framework | Java 25, Spring Boot 4.1 (Web MVC, Data JPA, Security, Validation, Actuator, WebSocket, Mail) |
| Giao diện | Thymeleaf, Tailwind CSS 4 |
| CSDL | Oracle AI Database 26ai Free, Flyway |
| Xuất file | Apache POI (Excel), OpenPDF (hóa đơn PDF) |
| AI tư vấn | OpenRouter Chat Completions, GPT-OSS 20B, công cụ tra cứu sản phẩm có kiểm soát |
| Kiểm thử | JUnit 5, Spring Boot Test, ArchUnit |
| Build | Maven Wrapper, npm (chỉ để build CSS) |

## Bắt đầu nhanh

### Yêu cầu

- JDK 25
- Docker (để chạy Oracle)
- Node.js 20+ (để build Tailwind CSS)

### 1. Chạy Oracle bằng Docker

```bash
docker run -d --name oracle26ai -p 1521:1521 \
  -e ORACLE_PWD='ChangeMe_123' \
  -v oracle26ai-data:/opt/oracle/oradata \
  container-registry.oracle.com/database/free:latest

docker logs -f oracle26ai   # đợi báo database sẵn sàng rồi Ctrl+C
```

### 2. Tạo PDB và user

Kết nối bằng `SYS` rồi chạy:

```sql
CREATE PLUGGABLE DATABASE LAPTOP
  ADMIN USER LAPTOP_ADMIN IDENTIFIED BY "<mat_khau_cua_ban>"
  FILE_NAME_CONVERT = ('/opt/oracle/oradata/FREE/pdbseed/', '/opt/oracle/oradata/FREE/laptop/');
ALTER PLUGGABLE DATABASE LAPTOP OPEN;
ALTER PLUGGABLE DATABASE LAPTOP SAVE STATE;

ALTER SESSION SET CONTAINER = LAPTOP;
CREATE TABLESPACE users DATAFILE '/opt/oracle/oradata/FREE/laptop/users01.dbf'
  SIZE 200M AUTOEXTEND ON NEXT 100M MAXSIZE UNLIMITED;
ALTER USER laptop_admin DEFAULT TABLESPACE users QUOTA UNLIMITED ON users;
GRANT CREATE SESSION, CREATE TABLE, CREATE SEQUENCE, CREATE VIEW,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE TYPE TO laptop_admin;
```

> Gặp `ORA-01109: database not open` sau khi restart container? Mở lại PDB: `ALTER PLUGGABLE DATABASE LAPTOP OPEN;`

### 3. Cấu hình

Mật khẩu DB lấy từ biến môi trường, **không ghi cứng vào mã nguồn**:

```bash
export DB_PASSWORD='<mat_khau_cua_ban>'
# Chỉ cần khi dùng trợ lý AI (hoặc điền vào .env):
export OPENROUTER_API_KEY='<api_key>'
```

Các cấu hình chính nằm ở `src/main/resources/application.yml`: URL JDBC (`jdbc:oracle:thin:@//localhost:1521/LAPTOP`), danh sách cổng (`app.ports`) và thời gian giữ máy (`app.hold.*`).

### 4. Build CSS và chạy ứng dụng

```bash
npm install
npm run css:build        # hoặc `npm run css:watch` khi đang sửa giao diện

./mvnw spring-boot:run   # Windows: mvnw.cmd spring-boot:run
```

Flyway sẽ tự tạo 68 bảng từ `db/migration/V1__initial_schema.sql` ở lần chạy đầu. Hibernate chạy `ddl-auto: validate`, nghĩa là schema do Flyway quản lý, không phải Hibernate.

### 5. Mở ứng dụng

| Phân hệ | URL |
|---|---|
| Shop | http://localhost:8080/shop |
| Sales | http://localhost:8081/staff/login |
| Consult | http://localhost:8082/staff/login |
| Warehouse | http://localhost:8083/staff/login |
| Admin | http://localhost:8084/admin/login |
| Xem trước toàn bộ UI | http://localhost:8080/shop/_ui |

> Trang `/shop/_ui` cho xem nhanh các màn hình giao diện mà không cần service chạy thật, tiện cho việc làm frontend song song.

### Chạy kiểm thử

```bash
./mvnw verify
```

## Cấu trúc thư mục

```
laptop-store/
├── src/main/java/com/lapstore/
│   ├── web/            # Controller theo cổng: shop, sales, consult, warehouse, admin
│   ├── catalog/        # Hãng, sản phẩm, variant, thuộc tính, lịch sử giá
│   ├── inventory/      # Serial, tồn kho, giữ máy (stock_hold), nhập/chuyển kho
│   ├── sales/          # Giỏ, đơn, thanh toán, campaign, voucher
│   ├── aftersales/     # Đổi trả, bảo hành
│   ├── staff/          # User, role, permission, ca làm, chấm công
│   ├── chat/           # Phiên chat, tin nhắn, AI tool call
│   ├── reporting/      # Báo cáo ngày, audit, thông báo
│   ├── common/         # Exception, lock, tiện ích dùng chung
│   └── config/         # Security, chia cổng, PortGuardFilter, stub service
├── src/main/resources/
│   ├── templates/      # Thymeleaf: layout, shop, sales, consult, warehouse, admin, error
│   ├── static/         # css (output Tailwind), js
│   └── db/migration/   # Flyway: V1__initial_schema.sql
├── src/main/frontend/  # input.css – nguồn Tailwind
└── pom.xml
```

Mỗi module nghiệp vụ có cùng bố cục `domain/` (entity) · `dto/` · `repo/` · `service/`.

## Bản đồ route

Hiện có **53 route** trên 19 controller. Tóm tắt theo phân hệ (bản đầy đủ xem [`CONTROLLERS.md`](CONTROLLERS.md)):

| Phân hệ | Route chính |
|---|---|
| Shop | `GET /shop` · `GET /shop/products/{id}` · `/shop/cart` · `/shop/checkout` · `/shop/orders/lookup` · `/shop/returns` |
| Sales | `/staff/sales/counter` (mở / giữ / hoàn tất) · `/staff/sales/orders` (danh sách, chi tiết, gán serial, xác nhận, hoàn tất, hủy, hóa đơn PDF) |
| Consult | `/staff/consult` · `/staff/consult/sessions/{id}` (xem, gửi tin) |
| Warehouse | `/staff/warehouse/receipts` · `/transfers` · `/campaigns` · `/prices` |
| Admin | `/admin/users` · `/admin/shifts` · `/admin/prices` (duyệt / từ chối) · `/admin/reports` (+ xuất Excel) |

## Quy tắc nghiệp vụ cốt lõi

Đây là những quy tắc mà mọi đoạn code nghiệp vụ phải tuân theo. Danh sách đầy đủ ở [Tài liệu BA](docs/Tai_lieu_BA_Lapstore.html).

| Mã | Quy tắc |
|---|---|
| BR-01 | Mỗi `serial_number` là duy nhất trong toàn hệ thống |
| BR-02 | Chỉ bán serial ở trạng thái `IN_STOCK`. Việc "giữ" nằm ở `stock_hold`, không dùng trạng thái `RESERVED` trên serial |
| BR-03 | Tại một thời điểm, một serial chỉ có tối đa một hold `ACTIVE` |
| BR-04 | Hold có `expires_at`; job nền đánh dấu `EXPIRED` và nhả tài nguyên |
| BR-05 | Giá trên đơn là snapshot, không join lại bảng giá khi in lại hóa đơn |
| BR-06 | Chỉ giá `APPROVED` và đang hiệu lực mới được dùng để bán |
| BR-07 | `used_count + reserved_count ≤ total_limit` với mọi voucher có hạn mức |
| BR-08 | Tra cứu đơn online bắt buộc khớp **mã đơn + số điện thoại** |
| BR-09 | Nhân viên chỉ thao tác khi có permission tương ứng |
| BR-10 | Đơn quầy gắn chi nhánh và (nếu bật chính sách) ca làm của nhân viên |
| BR-11 | Hủy đơn hoặc hết hạn thì nhả hold, không để tồn "treo" |
| BR-12 | Đổi trả chỉ với đơn đủ điều kiện; serial cập nhật theo quyết định `RESTOCK` / `WARRANTY`... |

---

## Tiến độ & Danh sách công việc

Thứ tự bên dưới bám theo **12 bước dựng dự án** và thứ tự ưu tiên MVP trong tài liệu BA. Mục nào có dòng *"Xong khi…"* là điều kiện để tick.

**Phạm vi:** bước 1–9 và 11 là bắt buộc. Bước 10 (realtime, chat, AI) và phần hậu mãi là điểm cộng, nếu chậm tiến độ thì cắt các phần này trước, không cắt kiểm thử.

### Đã hoàn thành

- [x] Thiết kế tài liệu BA, tài liệu hệ thống, thiết kế CSDL 68 bảng, thiết kế 26 màn hình
- [x] Migration `V1__initial_schema.sql` (68 bảng, 7 module)
- [x] Entity JPA cho các module: catalog, inventory, sales, aftersales, staff, chat, reporting
- [x] Giao diện Thymeleaf + Tailwind cho 26 màn hình (2 layout, fragment alerts, 3 trang lỗi)
- [x] Trang xem trước giao diện `/shop/_ui`
- [x] 19 controller cơ bản, 53 route (shop, sales, consult, warehouse, admin)
- [x] Cấu hình bảo mật 3 chain: admin / staff / shop, mật khẩu BCrypt
- [x] Chia 5 cổng Tomcat + `PortGuardFilter`
- [x] Xử lý lỗi tập trung (`GlobalExceptionHandler`, `BusinessException`, `NotFoundException`)
- [x] Khai báo interface service và stub tạm (`ServiceNotReadyException`)

### Bước 1–2 · Môi trường & khung dự án

- [ ] Cả nhóm cài đúng môi trường: JDK 25, Docker, Oracle, user `laptop_admin`
  *Xong khi: `java -version` ra 25, kết nối được PDB `LAPTOP`.*
- [ ] Bỏ mật khẩu mặc định trong `application.yml`, bắt buộc đọc từ `DB_PASSWORD`
- [x] Thêm `ArchitectureTest` (ArchUnit) để khóa luật phụ thuộc controller -> service -> repo
- [x] Viết `.env.example` / hướng dẫn biến môi trường cho thành viên mới

### Bước 3–4 · Nền tảng & bảo mật

- [ ] Xác nhận Flyway chạy sạch trên máy mọi thành viên
  *Xong khi: `flyway_schema_history` thành công, đủ bảng.*
- [x] Seed dữ liệu ban đầu: role, permission, chi nhánh, ca mẫu
- [x] `AdminBootstrap`: tự tạo tài khoản admin đầu tiên
- [x] `AppUserDetailsService`: nạp user và gán authority (`ADMIN_ACCESS`, `PORTAL_SALES`, `PORTAL_CONSULT`, `PORTAL_WAREHOUSE`)
  *Xong khi: đăng nhập admin vào được `/admin`; chưa đăng nhập vào `/staff` bị chuyển về trang login; `/shop` vào tự do.*
- [x] Redirect sau đăng nhập đúng theo cổng/vai trò

### Bước 5 · Danh mục & giá

- [x] Repository cho catalog: product, variant, price_history, tìm kiếm có phân trang và lọc theo hãng, giá, CPU/GPU, RAM/ổ cứng, tồn kho
- [x] `CatalogService`: danh sách có lọc/phân trang, chi tiết sản phẩm, chọn variant (UC-C01)
- [x] `PriceHistoryService`: đề xuất giá `PENDING` -> duyệt -> đóng `effective_to` bản cũ (BR-06)
- [x] Từ chối đề xuất giá có khoảng hiệu lực chồng nhau
  *Xong khi: đổi giá tạo dòng `price_history` mới, dòng cũ có `effective_to`.*
- [x] Kết nối màn Duyệt giá (admin) và Đề xuất giá (warehouse)

### Bước 6 · Kho & serial

- [x] Repository cho inventory (serial, balance, hold, receipt, transfer)
- [x] `InventoryService.createReceipt` (chưa chạy thử với Oracle): phiếu nhập -> sinh `serial_item IN_STOCK`, cập nhật `inventory_balance`, từ chối trùng serial (BR-01)
  *Xong khi: nhập 5 serial -> `on_hand = 5`, `held_qty = 0`, có 5 dòng `serial_status_history`.*
- [x] `InventoryService.transfer` + `receiveTransfer`: `IN_TRANSIT` -> nhận tại chi nhánh đích -> `IN_STOCK` (chưa chạy thử; màn hình nhận hàng chưa có, mới có endpoint `POST /staff/warehouse/transfers/{code}/receive`)
- [ ] Nhập/xuất danh sách serial bằng Excel (Apache POI)
- [ ] Kiểm kê (`stocktake`)

### Bước 7 · Giữ máy tại quầy

- [x] `KeyedLock` trong `common/lock` (khóa theo `serial:ID`, bọc ngoài transaction)
- [x] `StockHoldService.hold` / `release` (BR-02, BR-03)
- [x] Ràng buộc unique "một hold ACTIVE cho một serial" ở mức DB
- [x] Job `@Scheduled` hết hạn hold (BR-04, BR-11): `HoldExpiryJob` + `HoldTx.expire`, chu kỳ `app.hold.expiry-interval-ms` (mặc định 30s) *(chưa chạy thử)*
- [ ] Test tranh chấp: hai quầy cùng giữ một serial
  *Xong khi: đúng một luồng thành công, luồng còn lại nhận lỗi nghiệp vụ rõ ràng.*

### Bước 8 · Đơn hàng

- [x] `CounterCheckoutService`: mở đơn nháp quầy (mỗi nhân viên tối đa 5 đơn mở cùng lúc (tab), không bắt buộc chấm công), thu tiền (tiền mặt có khách đưa/tiền thối, chuyển khoản, quẹt thẻ; cần chấm công trước khi chốt), chọn khách, voucher + khuyến mãi, popup chọn sản phẩm theo cấu hình, xem trước hóa đơn, hold -> `CONVERTED`, serial -> `SOLD`, chốt giá snapshot từ `price_history` APPROVED đang hiệu lực, bảo hành, trừ `on_hand`/`held_qty`, `order_status_history` *(chưa chạy thử)*
- [x] `CartService` và giỏ hàng khách (session) *(chưa chạy thử)*
- [x] `OnlineOrderService`: checkout không cần đăng nhập, chọn chi nhánh nhận đủ tồn, giữ số lượng, snapshot giá từng dòng; COD hoặc ngân hàng giả lập thành công/thất bại *(không có giao dịch thật)*
- [x] `OrderService`: xác nhận · gán serial · hoàn tất · hủy (kèm lý do), ghi `order_status_history` *(chưa chạy thử)*
- [x] `OrderQueryService`: danh sách đơn, chi tiết, tra cứu theo mã đơn + SĐT và lịch sử trạng thái (BR-08)
- [x] Hóa đơn PDF (`/staff/sales/orders/{id}/invoice.pdf`) bằng OpenPDF, font DejaVu nhúng ở `resources/fonts` (đơn COMPLETED) *(chưa chạy thử)*
- [ ] Test tranh chấp: nhiều đơn online cùng tranh vài máy cuối
  *Xong khi: đặt online 1 máy -> `held_qty` +1; nhân viên xác nhận và gán serial -> serial `SOLD`, lịch sử trạng thái đủ dòng.*

### Bước 9 · Khuyến mãi & voucher

- [x] `CampaignService`: tạo campaign theo phạm vi tất cả/hãng/danh mục, tạo voucher có hạn mức và thời hạn, tạm dừng/bật lại *(chưa chạy thử)*
- [x] `PricingEngine`: tính giảm giá campaign (%, số tiền, đồng giá, trần, cộng dồn, loại trừ) + voucher + gợi ý voucher tốt nhất; có `PricingEngineTest`
- [x] Giữ lượt voucher nguyên tử: reserve -> commit -> release (BR-07) — đã nối vào bán quầy *(chưa chạy thử; chưa nối vào đơn online)*
- [ ] Test tranh chấp: voucher giới hạn 3 lượt, 10 người dùng cùng lúc
  *Xong khi: đúng 3 người thành công.*

### Bước 10 · Realtime, chat, AI *(điểm cộng)*

- [x] `ChatService` (phía nhân viên): danh sách phiên, xem tin, trả lời; ai trả lời trước thì nhận phiên *(chưa chạy thử; chưa có phía khách để tạo phiên)*
- [x] Chat tư vấn realtime bằng WebSocket thuần (`/ws/chat` cho khách, `/staff/consult/ws` cho nhân viên, gửi qua REST + nhận qua socket, tin chỉ đẩy sau commit) + widget chat phía khách *(chưa chạy thử)*
- [x] Cập nhật tồn/"đang giữ" theo thời gian thực: `StockChanged` → `StockLiveHub` (gom 150 ms, đọc số thật ở luồng nền) → WebSocket `/staff/warehouse/ws/stock` (kho) và `/staff/sales/ws/stock` (quầy); trang tồn kho, danh sách/chi tiết sản phẩm và popup chọn máy ở quầy tự đổi số, có huy hiệu "Trực tiếp". Chưa live: huy hiệu "Đang giữ" từng serial và "Sắp hết" *(chưa chạy thử)*
- [ ] Trợ lý AI dùng tool calling (chỉ trả giá/tồn đọc từ DB, không tự bịa), ghi `ai_tool_call_log`
- [ ] Chuyển qua lại AI ↔ HUMAN

### Bước 11 · Nhân sự, báo cáo, thông báo

- [x] `StaffService`: tạo/khóa user, gán role, băm mật khẩu BCrypt (UC-A01)
- [x] Xếp ca, chặn trùng khung giờ (UC-A02) — hiện ném `BusinessException`, chưa có lớp `ShiftConflictException` riêng
- [x] Chấm công vào/ra theo ca, đối soát tiền đầu ca/doanh thu tiền mặt và xác nhận giao ca; cần chấm công vào ca trước khi chốt đơn quầy (BR-10)
- [x] `ReportingService`: báo cáo doanh thu/lãi ước tính theo ngày và chi nhánh, tính trực tiếp từ đơn COMPLETED theo giờ Việt Nam (lãi = doanh thu − giá vốn serial) *(chưa chạy thử)*
- [x] Job tổng hợp `daily_sales_summary` / `daily_variant_sales` (`DailySummaryService` + `DailySummaryJob` chạy 00:10 giờ VN, idempotent, có test); màn báo cáo vẫn tính trực tiếp từ đơn, chưa đọc hai bảng này; `cancelled_orders` chưa tổng hợp
- [x] Dashboard admin hiển thị KPI thật (`DashboardKpiService`, có test)
- [x] Xuất báo cáo Excel (`/admin/reports/export.xlsx`) + nút "Xuất Excel" trên màn báo cáo *(chưa chạy thử)*
- [ ] Gửi email bất đồng bộ (`@Async`) và thông báo trong hệ thống, chỉ gửi sau commit

### Bước 12 · Hậu mãi, kiểm thử, hoàn thiện

- [x] `AftersalesService`: khách tạo yêu cầu (khớp mã đơn + SĐT + serial, đơn COMPLETED, trong `app.aftersales.return-window-days` = 7 ngày, serial thuộc đúng đơn, chưa có yêu cầu đang mở); nhân viên duyệt → nhận máy → chốt `RESTOCK`/`WARRANTY`/`DEFECTIVE` và cập nhật serial + tồn kho (BR-12). Có `AftersalesServiceImplTest` cho phần tạo yêu cầu *(chưa chạy thử với Oracle; mới ghi số tiền hoàn vào `refund_amount`, chưa tạo bản ghi `Refund`)*
- [x] Bảo hành cơ bản (`warranty_claim`): khách tra cứu serial + SĐT tại `/shop/warranty` và tạo phiếu; nhân viên xử lý tại `/staff/sales/warranty` theo luồng RECEIVED → DIAGNOSING → REPAIRING ⇄ WAITING_PARTS → DONE → RETURNED (hoặc REJECTED), có `WarrantyServiceImplTest`
- [x] Xử lý yêu cầu đổi trả ở phía nhân viên: `/staff/sales/returns`, mục menu "Đổi trả", quyền `ORDER_FULFILL` *(chưa chạy thử trên trình duyệt)*
- [ ] Rà soát bảo mật: CSRF trên mọi form POST, không lộ dữ liệu đơn khác, kiểm tra quyền từng route
- [ ] `./mvnw verify` chạy xanh
- [ ] Chuẩn bị và chạy thử kịch bản demo

### Việc phát sinh / cải thiện thêm

- [x] Trang đăng nhập admin riêng (`admin-login.html`, AU-02), tách khỏi đăng nhập nhân viên
- [x] Sidebar theo từng phân hệ (mục con theo quyền, tô sáng mục đang xem) + khối "Chuyển phân hệ"
- [x] WH-05 Sản phẩm: bảng cấu hình kèm tồn kho (`/staff/warehouse/products`), sửa thông tin (`/{variantId}/edit`), quyền mới `PRODUCT_MANAGE` (migration V3). Giá vẫn đi qua đề xuất → duyệt (BR-06) *(chưa chạy thử)*
- [x] Nhập kho làm lại (WH-01): bỏ JSON; chọn hoặc tạo sản phẩm, tick màu/CPU/GPU (không bắt buộc)/RAM/ổ cứng từ danh mục để nhân tổ hợp biến thể (VD 2 màu × 3 RAM × 3 ổ cứng = 18 dòng); thuộc tính chọn từ danh sách, thêm mới có kiểm tra trùng, mỗi dòng có giá vốn, giá bán (biến thể mới) và serial. Tạo sản phẩm/biến thể và nhập serial trong một transaction. Biến thể mới ở trạng thái INACTIVE kèm đề xuất giá PENDING, admin duyệt xong tự mở bán *(chưa chạy thử)*
- [x] WH-06 Tồn kho theo chi nhánh (`/staff/warehouse/stock`) và danh sách serial từng cấu hình *(chưa chạy thử)*
- [x] WH-07 Thuộc tính (`/staff/warehouse/attributes`): quản lý CPU/GPU/RAM/ổ cứng trên bảng `attribute_definition` + `attribute_option` có sẵn (không thêm bảng, không migration): xem số sản phẩm/biến thể đang dùng, thêm (chống trùng), sửa tên CPU/GPU (cập nhật luôn sản phẩm đang dùng), xóa khi không còn sản phẩm nào dùng *(chưa chạy thử)*
- [x] WH-05b Chi tiết sản phẩm (`/staff/warehouse/products/{productId}`): thông tin chung, mọi biến thể kèm tồn kho; form sửa chọn CPU/GPU/RAM/ổ cứng từ danh sách *(chưa chạy thử)*
- [x] Giao diện nhân viên: sidebar cố định, thu gọn/mở được và menu kéo trên điện thoại; bỏ mục cài đặt và thanh tìm kiếm sản phẩm toàn cục
- [x] Web bar tìm kiếm theo bảng, modal lọc cột và bộ lọc trang; bảng có STT, lựa chọn trạng thái nhận từ dữ liệu của trang và trạng thái biểu mẫu được lưu trong session khi điều hướng từ sidebar
- [x] Bảng đẹp hơn và phân trang 12 dòng (serial 15 dòng) cho mọi danh sách; tìm kiếm trong Thuộc tính; form nhập chia section
- [x] Migration V4: cho phép hai biến thể chỉ khác GPU (đổi ràng buộc unique, không thêm bảng/cột)
- [x] Xem danh sách sản phẩm/biến thể đang dùng một giá trị thuộc tính (`/staff/warehouse/attributes/{id}/usage`, bấm vào số ở màn Thuộc tính) *(chưa chạy thử)*
- [x] Nhận hàng chuyển kho: danh sách phiếu (`/staff/warehouse/transfers/list`, mặc định "đang vận chuyển") và chi tiết phiếu kèm nút "Đã nhận đủ hàng" (`/staff/warehouse/transfers/{code}`) *(chưa chạy thử)*
- [x] Trang chi tiết/sửa sản phẩm ghi rõ tên sản phẩm/SKU; điều hướng qua sidebar giữ trạng thái trang trước để có thể quay lại mà không dùng thanh tab
- [x] Nhập/xuất Excel bằng Apache POI: nút "Nhập từ Excel" đọc serial (nhập kho từng dòng biến thể, chuyển kho, kiểm kê; tự nhận cột theo tiêu đề, bỏ trùng/dòng trống, giữ số dài), tải file mẫu, xuất tồn kho / serial của một cấu hình (cột giá vốn theo quyền COST_VIEW) / kết quả kiểm kê *(chưa chạy thử)*
- [x] Kiểm kê (WH-08, `/staff/warehouse/stocktakes`): tạo phiên theo chi nhánh (chụp danh sách máy hệ thống ghi đang còn hàng) → quét serial nhiều lần → đóng (chưa quét = Thiếu, máy ngoài danh sách = Dư) → áp dụng điều chỉnh (dư ở chi nhánh khác chuyển về; thiếu chuyển DEFECTIVE và trừ tồn vì schema chưa có trạng thái "mất"); quyền `STOCK_STOCKTAKE` (V5) *(chưa chạy thử)*
- [x] Nhả giữ máy thủ công (`/staff/warehouse/serials/view` → nút "Nhả giữ máy", `POST /serials/release`): kho nhả hold ACTIVE của một serial khi nhân viên lỡ đóng trang lúc lên đơn quầy; `SerialHoldAdminService` lấy KeyedLock `serial:SN` rồi gọi `HoldTx.forceRelease`; chỉ nhả hold của đơn DRAFT hoặc hold không gắn đơn; quyền `STOCK_HOLD_RELEASE` (V6); danh sách `/serials` có nhãn "Đang giữ" và nút "Nhả" ngay trên dòng (quay lại đúng trang tìm kiếm) *(chưa chạy thử)*
- [x] POS: thay emoji/ký tự bằng icon SVG (`fragments/ui :: icon`: plus, user-plus, bulb, clock, unlock, refresh, receipt, ticket…)
- [x] Bộ kịch bản thử nhập kho/Excel/chuyển kho/kiểm kê kèm dữ liệu và file Excel mẫu: `docs/test-nhap-kho/`
- [x] Tra cứu serial (WH-09): trang `/staff/warehouse/serials` (tìm một phần serial, lọc trạng thái, phân trang) và hồ sơ máy `/staff/warehouse/serials/view?sn=` (vị trí, cấu hình, phiếu nhập/NCC, đơn đã bán + hạn bảo hành, hold đang giữ, dòng thời gian trạng thái, phiếu chuyển, kiểm kê). Ô kính lúp tìm gộp sản phẩm + serial và quét đúng nguyên một serial thì vào thẳng hồ sơ máy; Tồn kho và Sản phẩm cũng tìm được theo serial *(chưa chạy thử)*
- [ ] Danh sách phiếu nhập kho, ràng buộc chỉ chi nhánh đích mới được nhận hàng, trạng thái "mất" cho serial, upload ảnh sản phẩm, thêm màu/danh mục mới, màn nhận hàng chuyển kho, danh sách phiếu nhập/chuyển, nhập serial bằng Excel
- [ ] Đưa WH-05 và AU-02 vào `/shop/_ui` và tài liệu thiết kế UI (hiện thiết kế gốc chỉ có 26 màn, thiếu hai màn này)

- [x] Gỡ stub trong `ServiceStubConfig` (đã xoá file, mọi service đều có bản cài đặt thật)
- [ ] Bổ sung `LICENSE`
- [ ] Thiết lập CI (GitHub Actions: build + test)
- [ ] Ảnh chụp màn hình các phân hệ đưa vào README

## Tài liệu dự án

Thư mục `docs/` chứa bộ tài liệu thiết kế của dự án:

| Tài liệu | Nội dung | Dành cho |
|---|---|---|
| [Tài liệu BA](docs/Tai_lieu_BA_Lapstore.html) | Actor, use case, luồng nghiệp vụ, quy tắc, MVP | BA, PM, Tester |
| [Tài liệu hệ thống](docs/Tai_lieu_he_thong_Lapstore.html) | Kiến trúc, từng tiến trình kỹ thuật, 12 bước dựng, kiểm thử tranh chấp | Developer |
| [Thiết kế CSDL](docs/Thiet_ke_CSDL_Lapstore_68bang.html) | 68 bảng, quan hệ, ràng buộc | BA, Developer |
| [Thiết kế UI](docs/Thiet_ke_UI_26_man_hinh_Lapstore.html) | 26 màn hình, hướng dẫn frontend, ánh xạ file ↔ controller | Frontend, Tester |
| [Bản đồ route](CONTROLLERS.md) | Route ↔ controller | Developer |

## Quy ước làm việc nhóm

- **Một module, một người chịu trách nhiệm**, nhưng ai viết code thì người đó viết test cho phần của mình.
- **Nhánh:** `main` luôn chạy được. Làm việc trên `feature/<module>-<mô-tả>`, mở Pull Request và nhờ ít nhất một người xem trước khi merge.
- **Commit:** viết ngắn, nói rõ làm gì, ví dụ `feat(inventory): hold serial theo KeyedLock`, `fix(shop): lỗi phân trang`.
- **Schema:** không sửa file Flyway đã chạy. Muốn đổi bảng thì thêm file mới `V2__...`, `V3__...`.
- **Business rule nằm ở service**, không nhúng vào HTML hay controller.
- **Không commit** mật khẩu, API key hay file cấu hình riêng của máy cá nhân.
- Tên bảng, class, biến, API dùng tiếng Anh; thông báo hiển thị cho người dùng dùng tiếng Việt.

---

<sub>Lapstore · Spring Boot · Oracle · Thymeleaf · Tailwind CSS</sub>
