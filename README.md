# Waybill Delivery Management

Ứng dụng quản lý vận đơn và điều phối giao hàng.

## Công nghệ sử dụng

- Backend: REST API Spring Boot, Java 21 và PostgreSQL.
- Web frontend: React và Vite.
- Mobile: Flutter.

## Mô tả nghiệp vụ

### Quản lý phiên làm việc và phân quyền

- Người dùng đăng nhập bằng email và mật khẩu. Hệ thống xác thực bằng JWT access token; refresh token được lưu băm ở cơ sở dữ liệu và gửi cho trình duyệt bằng cookie `HttpOnly`.
- Hệ thống có hai vai trò: `ADMIN` và `DRIVER`.
- Quản trị viên có quyền quản lý vận đơn; tài xế chỉ truy cập các vận đơn đã được phân công cho tài khoản của mình.
- Tài khoản đăng ký mới qua API được cấp vai trò `DRIVER`. Tài khoản bị khóa không thể đăng nhập hoặc làm mới phiên.
- Người dùng có thể làm mới phiên đăng nhập và đăng xuất; đăng xuất sẽ thu hồi refresh token.

### Quản lý vận đơn

- Quản trị viên tạo vận đơn với mã vận đơn duy nhất, thông tin người gửi, địa chỉ lấy hàng, thông tin người nhận, địa chỉ giao hàng, khối lượng, tiền thu hộ (COD) và phí vận chuyển.
- Mã vận đơn được sinh tự động theo mẫu có tiền tố `TMS`, ngày hiện tại và chuỗi ngẫu nhiên.
- Danh sách vận đơn hỗ trợ phân trang, sắp xếp theo thời gian tạo giảm dần và lọc theo trạng thái.
- Giao diện cho phép tìm kiếm trong trang hiện tại theo mã vận đơn, tên người nhận, số điện thoại người nhận hoặc địa chỉ giao hàng.
- Quản trị viên xem được toàn bộ vận đơn; tài xế chỉ xem chi tiết và danh sách vận đơn được phân công cho tài khoản của mình.
- Giao diện quản trị viên hỗ trợ tạo và chỉnh sửa vận đơn; backend chỉ cho sửa khi vận đơn đang ở trạng thái `CREATED`.
- Hệ thống ghi lại lịch sử mỗi lần thay đổi trạng thái cùng người thực hiện thay đổi.

### Gán vận đơn cho tài xế

- Quản trị viên có thể gán một vận đơn chưa được phân công cho tài xế, đổi sang tài xế khác hoặc thu hồi lượt phân công hiện tại.
- Khi gán hoặc đổi tài xế, hệ thống lưu lượt phân công với trạng thái `OFFERED`, `ACCEPTED`, `REJECTED`, `EXPIRED` hoặc `CANCELLED`.
- Tài xế có thể chấp nhận hoặc từ chối lượt phân công được gửi cho tài khoản của mình. Khi từ chối, tài xế phải cung cấp lý do.
- Sau khi tài xế chấp nhận, lượt phân công chuyển sang trạng thái `ACCEPTED`. Tài xế không thể chấp nhận một lượt phân công đã hết hạn hoặc không thuộc tài khoản của mình.
- Sau khi tài xế từ chối, lượt phân công chuyển sang trạng thái `REJECTED` và vận đơn được đưa về trạng thái `CREATED` để có thể phân công lại.
- Quản trị viên có thể thu hồi lượt phân công đang ở trạng thái `OFFERED` hoặc `ACCEPTED`, kèm lý do tùy chọn. Hệ thống không cho thu hồi khi vận đơn đã chuyển sang `PICKED_UP`.
- Khi thu hồi hoặc tài xế từ chối, vận đơn được đưa về trạng thái `CREATED`.
- Lượt phân công ở trạng thái chờ nhận (`OFFERED`) mà quá thời gian phản hồi sẽ được hệ thống quét định kỳ mỗi phút, chuyển sang `EXPIRED` và đưa vận đơn về `CREATED`.
- Hệ thống lưu lý do thu hồi/từ chối và ghi thời điểm phản hồi khi tài xế từ chối, quản trị viên thu hồi hoặc lượt phân công hết hạn.
- Giao diện điều phối hiển thị danh sách tài xế khả dụng, phân công/đổi tài xế, thu hồi lượt phân công và xem lịch sử.
- Tài xế có màn hình riêng để lọc lời mời, xem thông tin giao hàng, chấp nhận hoặc từ chối kèm lý do.

### Bằng chứng giao hàng (POD)

- POD là bằng chứng cho một lần giao **thành công** đến người nhận, không phải bằng chứng cho lần giao thất bại hay hoàn hàng.
- Chỉ tài xế có lượt phân công `ACCEPTED` mới được ghi nhận POD; vận đơn phải đang ở trạng thái `IN_TRANSIT`.
- Khi giao thành công, tài xế gửi ảnh POD, tên người nhận và ghi chú tùy chọn. Hệ thống lưu POD cùng vận đơn và tài xế thực hiện giao, sau đó vận đơn chuyển sang `DELIVERED`.
- Mỗi vận đơn chỉ có tối đa một POD. Nếu đã có POD thì không tạo bản ghi khác cho cùng vận đơn.
- Nếu giao thất bại, không tạo POD. Ghi lý do thất bại trong lịch sử trạng thái rồi chuyển đơn theo luồng `DELIVERY_FAILED` → `RETURNING` → `RETURNED`; `RETURNED` xác nhận hàng đã về người gửi.
- `CANCELLED` là đơn bị hủy, không đồng nghĩa với đã hoàn hàng. Với hàng đã lấy khỏi người gửi, phải theo dõi quá trình hoàn thay vì chỉ đánh dấu hủy.

### Đối soát COD

- `codAmount` trên vận đơn là số tiền tài xế cần thu hộ từ người nhận. Chỉ COD của vận đơn giao thành công, có POD của tài xế đó, được tính vào đối soát; đơn giao thất bại, đang hoàn, đã hoàn hoặc đã hủy không được tính.
- Tài xế nộp một tổng số tiền cho một ngày đối soát. `expectedAmount` được tính bằng tổng `codAmount` của các POD do tài xế đó lập trong ngày, theo múi giờ `Asia/Ho_Chi_Minh`.
- Hệ thống so sánh `submittedAmount` với `expectedAmount`: bằng nhau thì trạng thái là `MATCHED`, khác nhau thì là `DISCREPANCY`. Không còn trạng thái `OPEN`; bản ghi đối soát chỉ được tạo khi tài xế nộp số tiền.
- Mỗi tài xế chỉ có một bản ghi đối soát cho mỗi ngày. Không cho nộp lại hoặc sửa bản ghi đã tạo; yêu cầu trùng ngày trả HTTP `409`. Không nhận ngày trong tương lai.
- Nếu ngày đó không có POD/COD, tổng kỳ vọng bằng 0; nộp 0 sẽ có trạng thái `MATCHED`.
- Admin có thể xem danh sách đối soát và lọc theo tài xế hoặc ngày. Tài xế chỉ xem lịch sử đối soát của chính mình.

### Luồng trạng thái vận đơn

Hệ thống kiểm tra chuyển trạng thái bằng state machine:

- `CREATED`: có thể chuyển sang `ASSIGNED` hoặc `CANCELLED`.
- `ASSIGNED`: có thể chuyển sang `PICKED_UP`, quay lại `CREATED` hoặc `CANCELLED`.
- `PICKED_UP`: luồng giao hàng thông thường chuyển sang `IN_TRANSIT`; state machine hiện cũng cho phép chuyển trực tiếp sang `DELIVERED` hoặc `DELIVERY_FAILED`.
- `IN_TRANSIT`: có thể chuyển sang `DELIVERED` hoặc `DELIVERY_FAILED`.
- `DELIVERY_FAILED`: chuyển sang `RETURNING` để hoàn hàng về người gửi.
- `RETURNING`: chuyển sang `RETURNED` khi đã hoàn hàng thành công.
- `DELIVERED`, `RETURNED` và `CANCELLED` là các trạng thái kết thúc.

Quy trình POD yêu cầu vận đơn ở `IN_TRANSIT`; khi POD được ghi nhận, backend chuyển sang `DELIVERED`. Trên giao diện, quản trị viên chỉ được chọn các trạng thái kế tiếp hợp lệ của vận đơn đang xem.

### Dữ liệu demo

- Môi trường demo cung cấp tài khoản quản trị và nhiều tài khoản tài xế.
- Dữ liệu seed minh họa các vận đơn ở nhiều giai đoạn: chờ xử lý, đã phân công, đã lấy hàng, đang vận chuyển, đã giao, giao thất bại, hoàn hàng và đã hủy.
- Dữ liệu seed cũng gồm thông tin tài xế, lượt gán vận đơn, xác nhận giao hàng và đối soát COD để hỗ trợ khởi tạo môi trường thử nghiệm.

## Chạy local

1. Khởi động PostgreSQL:

   ```powershell
   docker compose up -d postgres
   ```

2. Chạy backend từ thư mục `backend`:

   ```powershell
   .\mvnw.cmd spring-boot:run
   ```

3. Chạy frontend từ thư mục `frontend`:

   ```powershell
   npm install
   npm run dev
   ```

Mở `http://localhost:5173`. Vite chuyển tiếp `/api` tới backend tại `http://localhost:8080`.

Tài khoản demo (được tạo bởi seed database):

| Vai trò | Email | Mật khẩu |
| --- | --- | --- |
| Quản trị viên | `admin@demo.tms` | `Demo@123` |
| Tài xế | `driver1@demo.tms` | `Demo@123` |

Tài khoản tài xế chỉ xem và phản hồi các vận đơn được phân công; tài khoản quản trị có thể tạo vận đơn, gán hoặc thu hồi phân công và chuyển trạng thái vận đơn.

Frontend hiện kết nối các REST API xác thực, vận đơn, tài xế và phân công. Backend có API cho POD và đối soát COD; giao diện frontend/mobile chưa tích hợp các màn hình nghiệp vụ này.

Để áp dụng các migration Flyway lên database Supabase, xem [hướng dẫn Flyway và Supabase](backend/FLYWAY_SUPABASE.md).

## Xác thực và cấu hình triển khai

- Access token chỉ được giữ trong bộ nhớ của frontend; tải lại trang sẽ gọi API refresh để lấy access token mới.
- Backend lưu refresh token đã băm trong cơ sở dữ liệu và gửi token thô trong cookie `HttpOnly`, `SameSite=Lax`, giới hạn đường dẫn `/api/auth`. Frontend không thể đọc cookie này bằng JavaScript.
- Mặc định local, `AUTH_COOKIE_SECURE=false`; bật HTTPS khi triển khai và đặt `AUTH_COOKIE_SECURE=true` (profile `prod` đã bật mặc định).
- Khi frontend không cùng origin với API, đặt `APP_CORS_ALLOWED_ORIGIN_PATTERNS` thành origin frontend được phép. Cấu hình credential đã được bật ở backend.
- Cookie `SameSite=Lax` phù hợp khi frontend và API cùng site. Nếu triển khai trên hai site khác nhau, cần thiết kế lại cookie/CSRF phù hợp thay vì chỉ đổi `SameSite`.
- Không dùng JWT secret mặc định local trong môi trường triển khai; đặt `JWT_SECRET_KEY` bằng secret mạnh.

Frontend có thể trỏ thẳng tới API bằng biến `VITE_API_BASE_URL`; nếu bỏ trống, các request dùng đường dẫn tương đối và proxy của Vite ở chế độ phát triển.
