# MiniMart Management — Nhóm 06 PTIT

Bản mã nguồn nộp kèm báo cáo, gồm React Web, API Gateway, 5 microservices, PostgreSQL (5 database độc lập) và RabbitMQ. Source, migrations, seed, unit tests và pnpm lockfile đầy đủ. Không kèm docs, báo cáo, Git history, node_modules, binary build, dữ liệu máy cũ hoặc secrets đang sử dụng.

## Chạy nhanh bằng Docker (khuyến nghị)

1. Cài và mở Docker Desktop, dùng **Linux containers**. Linux có thể dùng Docker Engine + Compose plugin. Cần Compose **2.20+**, Internet để tải images/dependencies, tối thiểu khoảng 8 GB RAM khả dụng cho Docker và đủ dung lượng build images. Lần build đầu có thể mất vài phút.
2. Giải nén toàn bộ ZIP vào thư mục có quyền ghi, ví dụ `MiniMart`. Mở terminal tại thư mục chứa `compose.yaml`. Không chạy trực tiếp trong trình xem ZIP.
3. Chạy:

**Windows (Command Prompt):**

```bat
start.cmd
```

**macOS / Linux:**

```sh
sh start.sh
```

Script tạo `.env` từ `.env.example` nếu chưa có, build lần lượt để giảm tải RAM, khởi động và chờ 9 container healthy, sau đó seed demo. Script dừng và trả lỗi khi bất kỳ bước nào thất bại. Máy host không cần cài Node, pnpm, PostgreSQL hoặc RabbitMQ.

- Web: http://localhost:3000/login
- Swagger: http://localhost:8080/docs
- OpenAPI JSON: http://localhost:8080/docs-json

| Tài khoản | Mật khẩu demo mặc định | Quyền                                          |
| --------- | ---------------------- | ---------------------------------------------- |
| admin     | 1234567890      | Quản lý tài khoản                              |
| manager   | 1234567890      | Quản lý nghiệp vụ, duyệt nhập/kiểm kê, báo cáo |
| warehouse | 1234567890      | Lập phiếu nhập/kiểm kê, tra cứu kho            |
| cashier   | 1234567890      | Bán hàng, hóa đơn của mình                     |

Đây là cấu hình demo local. Mật khẩu mẫu được công khai có chủ đích trong `.env.example`; file `.env` thực tế không có trong ZIP. Chỉ truy cập bằng `localhost` với HTTP và `COOKIE_SECURE=false`. Không dùng cấu hình mẫu để public Internet.

## Demo từ database mới

Seed tạo tài khoản, danh mục, sản phẩm và nhà cung cấp. **Tồn ban đầu bằng 0**, doanh thu bằng 0; không chép dữ liệu test máy cũ.

1. Đăng nhập `warehouse` hoặc `manager`, tạo phiếu nhập với nhà cung cấp và sản phẩm có sẵn đang ACTIVE (đang bán).
2. Đăng nhập `manager`, xác nhận phiếu để tăng tồn.
3. Đăng nhập `cashier`, thêm sản phẩm vào giỏ, chuẩn bị giao dịch, thanh toán tiền mặt hoặc xác nhận chuyển khoản thủ công.
4. Xem/in hóa đơn. Đăng nhập `manager` xem báo cáo; projection qua RabbitMQ có thể trễ vài giây.

ADMIN chỉ quản lý tài khoản, không tự động có quyền MANAGER. Chuyển khoản không tích hợp ngân hàng thật.

## Nếu cổng bị trùng

Sao chép `.env.example` thành `.env` trước khi chạy. Ví dụ đổi sang Web 3400 và Gateway 18080:

```dotenv
WEB_PORT=3400
GATEWAY_PORT=18080
CORS_ORIGIN=http://localhost:3400
CSRF_ALLOWED_ORIGINS=http://localhost:3400,http://localhost:18080
```

Sau đó chạy lại script và mở đúng cổng mới. Không cần sửa URL nội bộ giữa các service. Project Docker mặc định `minimart-submission`; đặt `COMPOSE_PROJECT_NAME` trong `.env` nếu cần một bộ container/volume khác.

## Các lệnh tương đương

Tạo `.env` từ mẫu (Windows: `copy .env.example .env`; macOS/Linux: `cp .env.example .env`) rồi chạy:

```sh
docker compose config --quiet
docker compose --parallel 1 build
docker compose up -d --wait --wait-timeout 300
docker compose exec -T -e DEMO_SEED_ENABLED=true identity-service pnpm db:seed
docker compose exec -T -e DEMO_SEED_ENABLED=true product-service pnpm db:seed
docker compose exec -T -e DEMO_SEED_ENABLED=true inventory-service pnpm db:seed
```

Trên macOS, nếu Buildx báo `additional privileges requested` khi chạy lệnh Compose trực tiếp trong đường dẫn có dấu tiếng Việt, dùng `sh start.sh` hoặc chỉ định thư mục project đã chuẩn hóa Unicode NFC. Ví dụ, để build và cập nhật riêng Web:

```sh
project_dir=$(pwd | iconv -f UTF-8-MAC -t UTF-8)
docker compose --project-directory "$project_dir" build web
docker compose --project-directory "$project_dir" up -d --wait web
```

Nếu có lỗi Unicode/Bake với đường dẫn, di chuyển bản giải nén sang đường dẫn ngắn không dấu, ví dụ `C:\MiniMart` hoặc `~/MiniMart`. Không dừng các dự án khác để giải phóng cổng; dùng cấu hình cổng ở trên.

## Vận hành và xử lý lỗi

```sh
docker compose ps
docker compose logs --tail 100 identity-service
docker compose logs --tail 100 report-service rabbitmq
docker compose down
# Khởi động lại với dữ liệu đang có:
docker compose up -d --wait --wait-timeout 300
```

`down` giữ dữ liệu trong named volumes. Không thêm `-v` nếu muốn giữ dữ liệu. Đổi mật khẩu PostgreSQL/RabbitMQ trong `.env` không tự đổi mật khẩu đã lưu trong volume cũ. Seed bảo toàn tài khoản đã sửa, không reset mật khẩu/trạng thái. Cấu hình `.env` mới chỉ nên áp dụng với project/volumes mới hoặc quy trình đổi mật khẩu phù hợp.

Nếu build lỗi: kiểm tra Internet, Docker đang chạy ở Linux mode, RAM/dung lượng Docker, chạy lại build và xem thông báo lỗi đầu tiên. Nếu `up --wait` timeout, xem `docker compose ps` và logs của container unhealthy; không xóa volume để thử ngẫu nhiên. Chỉ Web/Gateway publish host ports, database và broker nằm trong private network.

## Kiểm tra mã nguồn (tùy chọn)

Host cần Node **22.22.2**, pnpm **10.32.1** nếu muốn chạy tooling ngoài Docker:

```sh
npm install --global pnpm@10.32.1
pnpm install --frozen-lockfile
pnpm build
pnpm lint
pnpm typecheck
pnpm test
```

Build tự generate Prisma Client cho OS/CPU hiện tại; không tái sử dụng node_modules/generated client từ máy khác. Không cần database đang chạy để build hoặc chạy Jest với mock DB ports.

## Cấu trúc

```text
apps/                 # web, api-gateway, identity/product/inventory/sales/report-service
packages/             # contracts, config, auth, logger
infrastructure/       # PostgreSQL initialization/health, RabbitMQ config
scripts/              # hai helper bắt buộc cho build
compose.yaml          # 9 containers, networks, named volumes
pnpm-lock.yaml        # dependency tree cố định
.env.example          # cấu hình demo, không phải secrets máy cũ
start.sh / start.cmd  # khởi động demo trên OS tương ứng
SUBMISSION-CONTENTS.json  # SHA256 mã nguồn để đối chiếu
VERIFICATION.md       # phạm vi và kết quả kiểm tra bản đóng gói
```

Các versions trong Dockerfile được cố định; Docker build cài dependencies bằng frozen lockfile. Bản ZIP là source distribution, không phải offline image bundle: lần build đầu cần Internet. Kiểm thử local không bảo đảm mọi cấu hình máy/OS hoặc production deployment; xem phạm vi thực tế trong VERIFICATION.md.
