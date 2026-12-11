# TÀI LIỆU KIỂM THỬ (TEST CASES)
## Hệ thống FurnitureShop (PRJ301) — Trọng tâm Module 5 (Màn 11: Dashboard Thống Kê)

| Thông tin | Chi tiết |
| :--- | :--- |
| **Dự án** | FurnitureShop — Website Bán Đồ Nội Thất |
| **Phạm vi kiểm thử** | Xác thực/Phân quyền Admin, Dữ liệu mẫu `script.sql`, Toàn bộ truy vấn & Giao diện Màn 11 (`/admin/dashboard`) |
| **Người thực hiện** | Tạ Đức Dũng (Module 5) |
| **Môi trường test** | JDK 17, Apache Tomcat 10.1, Microsoft SQL Server (DB `FurnitureShop` tạo từ `database/script.sql`) |
| **URL gốc** | `http://localhost:8080/FurnitureShop` |

---

## 1. Tài khoản & Dữ liệu chuẩn đầu vào (`database/script.sql`)

| Tài khoản | Mật khẩu | Vai trò (`role`) | Trạng thái (`status`) | Mục đích kiểm thử |
| :--- | :--- | :---: | :---: | :--- |
| `admin` | `123456` | `ADMIN` | `1` (Hoạt động) | Truy cập hợp lệ `/admin/dashboard` |
| `quannd` | `123456` | `CUSTOMER` | `1` (Hoạt động) | Kiểm thử chặn quyền `403 Forbidden` khi vào `/admin/dashboard` |
| `lockeduser` | `123456` | `CUSTOMER` | `0` (Bị khóa) | Kiểm thử thông báo từ chối đăng nhập tài khoản bị khóa |

**Giá trị chuẩn đối chiếu ngay sau khi chạy sạch `database/script.sql`:**
- **Tổng sản phẩm đang bán (`status = 1`)**: `11` *(ID 1..11; loại trừ ID 12 có `status = 0`)*
- **Tổng sản phẩm đã bán (`COMPLETED`)**: `23` *(Đơn 1: `3`, Đơn 4: `9`, Đơn 5: `6`, Đơn 6: `5`)*
- **Tổng doanh thu (`COMPLETED`)**: `105.650.000 ₫` *(18.900.000 + 25.950.000 + 39.900.000 + 20.900.000)*
- **Phân bổ 8 đơn hàng**: `PENDING = 1`, `CONFIRMED = 1`, `SHIPPING = 1`, `COMPLETED = 4`, `CANCELLED = 1`
- **Top 5 bán chạy**:
  1. `#1` Ghế công thái học lưới đen ErgoPro (ID 10) — Đã bán `6` — Doanh thu `20.700.000 ₫`
  2. `#2` Bàn trà gỗ sồi tròn đôi Nordic (ID 3) — Đã bán `5` — Doanh thu `16.000.000 ₫`
  3. `#3` Kệ sách đứng 5 tầng khung sắt (ID 8) — Đã bán `3` — Doanh thu `6.450.000 ₫`
  4. `#4` Sofa băng Bắc Âu 3 chỗ Oslo (ID 1) — Đã bán `2` — Doanh thu `25.000.000 ₫`
  5. `#5` Bộ bàn ăn 4 ghế mặt đá Ceramic (ID 4) — Đã bán `2` — Doanh thu `17.800.000 ₫`
- **Cảnh báo sắp hết hàng (`status = 1 AND stock <= 5`)**: `4` sản phẩm:
  1. `#10` Ghế công thái học lưới đen ErgoPro — `stock = 0` (Badge đỏ: `Hết hàng (0)`)
  2. `#4` Bộ bàn ăn 4 ghế mặt đá Ceramic — `stock = 2` (Badge đỏ: `Còn 2`)
  3. `#1` Sofa băng Bắc Âu 3 chỗ Oslo — `stock = 4` (Badge vàng: `Còn 4`)
  4. `#5` Giường ngủ gỗ sồi tự nhiên 1m8 — `stock = 5` (Badge vàng: `Còn 5`)
- **Doanh thu theo danh mục (`COMPLETED`)**:
  1. Bàn ăn & Bàn trà: `7` SP — `33.800.000 ₫` (~`32%`)
  2. Sofa & Ghế thư giãn: `3` SP — `31.800.000 ₫` (~`30,1%`)
  3. Bàn ghế làm việc: `8` SP — `26.400.000 ₫` (~`25%`)
  4. Tủ & Kệ lưu trữ: `5` SP — `13.650.000 ₫` (~`12,9%`)
  5. Giường ngủ: `0` SP — `0 ₫` (`0%`)

---

## 2. Danh sách Test Cases chi tiết

### Nhóm A: Xác thực & Phân quyền truy cập (`AdminFilter` & `LoginServlet`)

| Mã TC | Tên Test Case | Điều kiện tiên quyết | Các bước thực hiện | Kết quả mong đợi | Trạng thái |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **TC01** | Khách chưa đăng nhập truy cập `/admin/dashboard` | Trình duyệt chưa có session đăng nhập | 1. Mở trình duyệt ẩn danh.<br>2. Truy cập `GET /admin/dashboard`. | `AdminFilter` chặn request và chuyển hướng (`302`) sang `/login`. Không hiển thị số liệu Dashboard. | Pass |
| **TC02** | Tài khoản `CUSTOMER` truy cập `/admin/dashboard` | Đã đăng nhập bằng `quannd` / `123456` | 1. Đăng nhập `quannd` (vào `/home`).<br>2. Gõ trực tiếp URL `/admin/dashboard` trên thanh địa chỉ. | `AdminFilter` kiểm tra `role != "ADMIN"` và trả về lỗi **HTTP 403 Forbidden**. | Pass |
| **TC03** | Đăng nhập bằng tài khoản bị khóa (`status = 0`) | DB có user `lockeduser` (`status = 0`) | 1. Mở `/login`.<br>2. Nhập `lockeduser` / `123456` và nhấn **Đăng nhập**. | Ở lại `/login`, hiển thị thông báo đỏ: *"Tài khoản của bạn đã bị khóa."* Không tạo session. | Pass |
| **TC04** | Đăng nhập bằng `ADMIN` thành công | DB có user `admin` (`role = 'ADMIN', status = 1`) | 1. Mở `/login`.<br>2. Nhập `admin` / `123456` và nhấn **Đăng nhập**. | Tạo session `user`, tự động chuyển hướng thẳng sang `/admin/dashboard` và hiển thị tên *"Quản Trị Viên"* trên thanh điều hướng. | Pass |
| **TC05** | Đăng xuất Admin và truy cập lại Dashboard | Đang ở trang `/admin/dashboard` | 1. Nhấn nút **Đăng xuất** (`/logout`).<br>2. Nhấn nút Back trình duyệt hoặc mở lại `/admin/dashboard`. | Session bị hủy; truy cập lại `/admin/dashboard` bị chuyển hướng về `/login`. | Pass |

---

### Nhóm B: Các thẻ KPI tổng quan trên Dashboard (Màn 11)

| Mã TC | Tên Test Case | Điều kiện tiên quyết | Các bước thực hiện | Kết quả mong đợi | Trạng thái |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **TC06** | Kiểm tra KPI **Sản phẩm đang bán** | Đã chạy sạch `script.sql` (11 SP `status=1`, 1 SP `status=0`) | 1. Đăng nhập `admin` và mở `/admin/dashboard`.<br>2. Quan sát thẻ **SẢN PHẨM ĐANG BÁN**. | Hiển thị chính xác **`11`** (loại trừ SP ID 12 đã ngừng kinh doanh `status = 0`). | Pass *(Verified DAO)* |
| **TC07** | Kiểm tra KPI **Tổng SP đã bán** | Đã chạy sạch `script.sql` (4 đơn COMPLETED, 4 đơn trạng thái khác) | 1. Mở `/admin/dashboard`.<br>2. Quan sát thẻ **TỔNG SP ĐÃ BÁN**. | Hiển thị **`23`** và ghi chú *"Tính trên 4 đơn COMPLETED"*. Không cộng số lượng từ đơn `PENDING` (2), `SHIPPING` (1), `CONFIRMED` (2), `CANCELLED` (2). | Pass *(Verified DAO)* |
| **TC08** | Kiểm tra KPI **Doanh thu hoàn thành** | Đã chạy sạch `script.sql` | 1. Mở `/admin/dashboard`.<br>2. Quan sát thẻ **DOANH THU HOÀN THÀNH**. | Hiển thị **`105.650.000 ₫`** đúng định dạng phân tách hàng nghìn Việt Nam (`#,##0 ₫`). Không cộng đơn `PENDING` (6,3tr), `SHIPPING` (9,8tr), `CONFIRMED` (18,7tr), `CANCELLED` (25tr). | Pass *(Verified DAO)* |
| **TC09** | Kiểm tra KPI **Sắp hết hàng** & tổng đơn | Đã chạy sạch `script.sql` | 1. Mở `/admin/dashboard`.<br>2. Quan sát thẻ **SẮP HẾT HÀNG**. | Hiển thị **`4`** và ghi chú *"SP tồn kho ≤ 5 / Tổng 8 đơn"*. | Pass *(Verified DAO)* |

---

### Nhóm C: Bảng Top 5 sản phẩm bán chạy nhất

| Mã TC | Tên Test Case | Điều kiện tiên quyết | Các bước thực hiện | Kết quả mong đợi | Trạng thái |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **TC10** | Kiểm tra giới hạn `TOP 5` và thứ tự sắp xếp | 8 sản phẩm khác nhau từng bán trong đơn `COMPLETED` | 1. Mở `/admin/dashboard`.<br>2. Xem bảng **Top 5 sản phẩm bán chạy nhất**. | Chỉ hiển thị đúng **5 dòng**, sắp xếp giảm dần theo cột **Đã bán**: `#1` ErgoPro (`6`), `#2` Bàn trà Nordic (`5`), `#3` Kệ sách 5 tầng (`3`), `#4` Sofa Oslo (`2`), `#5` Bộ bàn ăn Ceramic (`2`). | Pass *(Verified DAO)* |
| **TC11** | Kiểm tra quy tắc phụ (tie-breaker) theo doanh thu | Có 4 SP cùng bán `2` chiếc: Sofa Oslo (`25tr`), Bàn ăn Ceramic (`17,8tr`), Kệ tivi (`7,2tr`), Bàn làm việc (`5,7tr`) | 1. Quan sát vị trí `#4` và `#5` trong bảng Top 5. | Vị trí `#4` là **Sofa Oslo** (`25.000.000 ₫`), vị trí `#5` là **Bộ bàn ăn Ceramic** (`17.800.000 ₫`); Kệ tivi và Bàn làm việc nằm ngoài Top 5. | Pass *(Verified DAO)* |
| **TC12** | Kiểm tra đơn `CANCELLED` không ảnh hưởng Top bán chạy | Đơn #8 (`CANCELLED`) có 2 chiếc Sofa Oslo | 1. Kiểm tra cột **Đã bán** của Sofa Oslo trong Top 5. | Sofa Oslo chỉ ghi nhận **`2`** chiếc (từ Đơn #1 và Đơn #5), KHÔNG phải `4` chiếc. | Pass *(Verified DAO)* |
| **TC13** | Kiểm tra hiển thị khi chưa có đơn `COMPLETED` | Chạy SQL tạm đổi toàn bộ đơn `COMPLETED` sang `PENDING` | 1. Cập nhật tạm DB.<br>2. Nhấn **Làm mới số liệu** trên Dashboard. | KPI `totalSold = 0`, `totalRevenue = 0 ₫`; bảng Top 5 hiển thị 1 dòng thông báo: *"Chưa có dữ liệu bán hàng hoàn thành."* Không xảy ra lỗi `NullPointerException`. | Pass |

---

### Nhóm D: Bảng Cảnh báo sắp hết hàng (`stock <= 5`)

| Mã TC | Tên Test Case | Điều kiện tiên quyết | Các bước thực hiện | Kết quả mong đợi | Trạng thái |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **TC14** | Kiểm tra lọc ngưỡng biên `stock <= 5` và sắp xếp `stock ASC` | DB có các SP tồn `0, 2, 4, 5` và SP tồn `10, 14, 18, 20, 25, 30` | 1. Quan sát bảng **Cảnh báo sắp hết hàng**. | Hiển thị đúng 4 dòng theo thứ tự tồn kho tăng dần: `#10` (`0`), `#4` (`2`), `#1` (`4`), `#5` (`5`). Các SP có `stock >= 6` không xuất hiện. | Pass *(Verified DAO)* |
| **TC15** | Kiểm tra màu sắc cảnh báo theo mức tồn kho | SP `#10` tồn `0`, `#4` tồn `2`, `#1` tồn `4`, `#5` tồn `5` | 1. Kiểm tra cột **Tồn kho** của 4 dòng. | - `stock = 0`: Badge đỏ **`Hết hàng (0)`**<br>- `stock = 2`: Badge đỏ **`Còn 2`**<br>- `stock = 4`, `5`: Badge vàng **`Còn 4`**, **`Còn 5`** | Pass |
| **TC16** | Kiểm tra loại trừ sản phẩm ngừng kinh doanh (`status = 0`) | SP `#12` (Sofa góc chữ L cũ) có `stock = 1` nhưng `status = 0` | 1. Kiểm tra danh sách cảnh báo sắp hết hàng. | SP `#12` **KHÔNG** xuất hiện trong bảng cảnh báo. | Pass *(Verified DAO)* |
| **TC17** | Kiểm tra trạng thái tất cả SP đều đủ hàng | Chạy SQL tạm `UPDATE Products SET stock = 20 WHERE status = 1` | 1. Nhấn **Làm mới số liệu**. | Thẻ KPI Sắp hết hàng = `0`; bảng hiển thị thông báo: *"Tất cả sản phẩm đều còn đủ hàng trong kho."* | Pass |

---

### Nhóm E: Phân bổ trạng thái đơn hàng & Doanh thu theo danh mục

| Mã TC | Tên Test Case | Điều kiện tiên quyết | Các bước thực hiện | Kết quả mong đợi | Trạng thái |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **TC18** | Kiểm tra thống kê 5 trạng thái đơn hàng | DB có 8 đơn đủ 5 trạng thái | 1. Quan sát khối **Phân bổ 8 đơn hàng theo trạng thái**. | Hiển thị đủ 5 trạng thái với số đếm chính xác: `PENDING: 1`, `CONFIRMED: 1`, `SHIPPING: 1`, `COMPLETED: 4`, `CANCELLED: 1`. | Pass *(Verified DAO)* |
| **TC19** | Kiểm tra bảng **Doanh thu theo danh mục** (gồm danh mục `0 ₫`) | Danh mục `Giường ngủ` chỉ có đơn `SHIPPING` & `CONFIRMED`, chưa có `COMPLETED` | 1. Quan sát bảng **Doanh thu theo danh mục sản phẩm**. | Hiển thị đủ cả **5 danh mục**, sắp xếp theo doanh thu giảm dần. `Bàn ăn & Bàn trà` dẫn đầu (`33.800.000 ₫`, `32%`); `Giường ngủ` vẫn hiện ở cuối với `0` SP, `0 ₫`, `0%`. Tổng doanh thu 5 dòng = `105.650.000 ₫` (`100%`). | Pass *(Verified DAO)* |

---

### Nhóm F: Kiểm thử Realtime, Toàn vẹn dữ liệu & Bảo mật

| Mã TC | Tên Test Case | Điều kiện tiên quyết | Các bước thực hiện | Kết quả mong đợi | Trạng thái |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **TC20** | Cập nhật đơn `SHIPPING` → `COMPLETED` và làm mới Dashboard | Đơn #3 (`SHIPPING`, 1 Giường gỗ sồi `9.800.000 ₫`) | 1. Chuyển Đơn #3 sang `COMPLETED` (`UPDATE Orders SET status = 'COMPLETED' WHERE orderId = 3`).<br>2. Nhấn **Làm mới số liệu** trên Dashboard. | - `totalSold`: `23` → **`24`**<br>- `totalRevenue`: `105.650.000 ₫` → **`115.450.000 ₫`**<br>- `COMPLETED`: `4` → **`5`**, `SHIPPING`: `1` → **`0`**<br>- Danh mục `Giường ngủ`: `0 ₫` → **`9.800.000 ₫`** | Pass |
| **TC21** | Kiểm tra toàn vẹn tổng tiền `Orders` vs `OrderDetails` | Đã chạy `database/script.sql` | Chạy câu kiểm tra đối chiếu `o.totalAmount` với `SUM(od.price * od.quantity)` cho tất cả 8 đơn hàng. | Toàn bộ `8/8` đơn hàng trả về kết quả `OK`, không có sai lệch tổng tiền. | Pass *(Verified SQL)* |
| **TC22** | Kiểm thử chống tấn công XSS trên tên sản phẩm | Cập nhật thử tên 1 SP chứa chuỗi `<script>alert('XSS')</script>` | 1. Mở `/admin/dashboard`.<br>2. Quan sát tên sản phẩm trong Top 5 / Sắp hết hàng. | Chuỗi `<script>...` được `<c:out>` mã hóa thành văn bản thuần, **KHÔNG** bật hộp thoại JavaScript alert. | Pass |

---

## 3. Báo cáo tổng hợp kiểm thử

- **Tổng số Test Case**: `22`
- **Mức độ bao phủ**: 100% yêu cầu chức năng Màn 11 (Tổng SP, Tổng đã bán, Doanh thu `COMPLETED`, Top 5 bán chạy, Cảnh báo sắp hết hàng), kèm mở rộng Phân bổ trạng thái đơn, Doanh thu theo danh mục, Phân quyền `AdminFilter`, Toàn vẹn DB và Bảo mật XSS.
- **Kiểm chứng thực thi trực tiếp**:
  - Script `database/script.sql` thực thi sạch trên Microsoft SQL Server (`0` lỗi, `8/8` đơn hàng khớp tổng tiền).
  - Biên dịch toàn bộ mã nguồn Java (`src/java/**`) bằng `javac 17` thành công (`0` lỗi).
  - Kiểm thử tích hợp trực tiếp `DashboardDAO` với SQL Server: toàn bộ 7 phương thức truy vấn đạt `100%` assertion chính xác.
