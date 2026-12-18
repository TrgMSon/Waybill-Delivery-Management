# Chạy Flyway migration lên Supabase

Hướng dẫn này dùng Flyway để áp dụng các migration chưa chạy trong backend lên cơ sở dữ liệu Supabase. Lệnh `migrate` **không sao chép dữ liệu đang có trong database local**.

## Chuẩn bị

- Mở PowerShell tại thư mục `backend` của project.
- Đảm bảo đã có quyền truy cập database Supabase và lấy đúng thông tin kết nối cơ sở dữ liệu trong Supabase Dashboard.
- Xem lại các migration trong `src/main/resources/db/migration` trước khi chạy. Các migration chưa được áp dụng sẽ thay đổi schema trên database cloud.

Không dùng hoặc chia sẻ mật khẩu thật trong tài liệu, mã nguồn hay Git.

## Các bước

### 1. Khai báo thông tin kết nối

Cập nhật các biến môi trường dưới đây bằng thông tin kết nối cơ sở dữ liệu của dự án Supabase:

```powershell
$env:SB_URL = "URL_DB_SUPABASE"
$env:SB_USER = "USERNAME_DB_SUPABASE"
$env:SB_PASS = "MAT_KHAU_SUPABASE_CUA_BAN"
```

### 2. Tạo file cấu hình Flyway tạm thời

Chạy nguyên khối lệnh sau trong PowerShell. Dòng `@"` và `"@` phải đứng riêng như bên dưới:

```powershell
@"
flyway.url=$($env:SB_URL)
flyway.user=$($env:SB_USER)
flyway.password=$($env:SB_PASS)
flyway.locations=classpath:db/migration
"@ | Out-File -FilePath .\flyway-supabase.conf -Encoding utf8
```

File cấu hình chứa thông tin đăng nhập nên không được commit hoặc chia sẻ.

### 3. Kiểm tra trạng thái migration

```powershell
.\mvnw.cmd flyway:info "-Dflyway.configFiles=flyway-supabase.conf"
```

Kiểm tra output để chắc chắn Flyway đang kết nối đúng project Supabase và danh sách migration cần chạy là dự kiến.

### 4. Áp dụng migration

Chỉ chạy sau khi đã kiểm tra kết quả ở bước 3:

```powershell
.\mvnw.cmd flyway:migrate "-Dflyway.configFiles=flyway-supabase.conf"
```

### 5. Xóa cấu hình tạm và biến môi trường

Sau khi chạy xong, kể cả khi lệnh migrate báo lỗi, xóa file cấu hình và các biến môi trường khỏi phiên PowerShell:

```powershell
Remove-Item .\flyway-supabase.conf -Force -ErrorAction SilentlyContinue
Remove-Item Env:SB_URL, Env:SB_USER, Env:SB_PASS -ErrorAction SilentlyContinue
```
