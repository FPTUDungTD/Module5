# KỊCH BẢN DEMO & THUYẾT TRÌNH BẢO VỆ ĐỒ ÁN (PRJ301)
## Module 5: Thống kê và Tài liệu — Tạ Đức Dũng

| Thông tin | Chi tiết |
| :--- | :--- |
| **Dự án** | FurnitureShop — Website Bán Đồ Nội Thất (PRJ301) |
| **Người trình bày** | Tạ Đức Dũng |
| **Phạm vi demo** | Script DB & dữ liệu mẫu, Phân quyền Admin, Màn 11 Dashboard Thống kê, Demo cập nhật Realtime, Tài liệu SDD & Test Cases |
| **Thời lượng dự kiến** | **7 – 10 phút** (kèm 2–3 phút Q&A) |

---

## 1. Checklist chuẩn bị trước giờ Demo (5 phút trước khi lên trình bày)

- [ ] **Bước 1 (SQL Server)**: Mở SSMS, chạy mới sạch file `database/script.sql` để reset DB `FurnitureShop` về bộ dữ liệu mẫu chuẩn (`12` sản phẩm, `8` đơn hàng, `5` tài khoản).
- [ ] **Bước 2 (Server & Build)**: Trong NetBeans 17, chạy **Clean and Build** → **Run** trên Apache Tomcat 10.1. Đảm bảo trang `http://localhost:8080/FurnitureShop/` mở thành công.
- [ ] **Bước 3 (Chuẩn bị cửa sổ trình duyệt & SSMS)**:
  - Cửa sổ trình duyệt **ẩn danh** (chưa đăng nhập) mở sẵn `http://localhost:8080/FurnitureShop/home`.
  - Cửa sổ SSMS mở sẵn tab truy vấn phụ (dùng cho Cảnh 4 demo cập nhật đơn hàng realtime).
  - Mở sẵn thư mục `docs/` (`SDD.md`, `TestCases.md`, `DemoScript.md`) để trình bày nhanh tài liệu khi giảng viên yêu cầu.

---

## 2. Kịch bản Demo chi tiết theo từng phân cảnh

### Cảnh 1: Giới thiệu phạm vi Module 5 & Dữ liệu mẫu (1 phút)
- **Lời dẫn gợi ý**:
  > *"Em là Tạ Đức Dũng, phụ trách Module 5: Thống kê và Tài liệu của hệ thống FurnitureShop. Phần việc của em gồm: xây dựng kịch bản CSDL và bộ dữ liệu mẫu chuẩn trong `database/script.sql`, thiết kế và cài đặt Màn 11 — Dashboard Thống kê quản trị với các câu truy vấn tổng hợp báo cáo trong `DashboardDAO`, cùng bộ tài liệu SDD, Test Cases và kịch bản demo."*
- **Thao tác**: Mở nhanh `database/script.sql` (hoặc SSMS) chỉ ra 5 bảng (`Users`, `Categories`, `Products`, `Orders`, `OrderDetails`), 3 non-clustered indexes tối ưu truy vấn báo cáo, và bộ dữ liệu mẫu phủ đủ 5 trạng thái đơn hàng + sản phẩm hết hàng/sắp hết hàng/ngừng bán.

---

### Cảnh 2: Demo Bảo mật & Phân quyền truy cập Admin (1.5 phút)
- **Mục tiêu**: Chứng minh Màn 11 được bảo vệ chặt chẽ bởi `AdminFilter` và `LoginServlet`.
- **Thao tác & Kết quả kỳ vọng**:
  1. **Khách chưa đăng nhập**: Trên trình duyệt ẩn danh, gõ trực tiếp `http://localhost:8080/FurnitureShop/admin/dashboard`.
     - *Kết quả*: Hệ thống tự động chuyển hướng sang `/login`.
  2. **Tài khoản bị khóa**: Đăng nhập `lockeduser` / `123456`.
     - *Kết quả*: Hiện cảnh báo đỏ *"Tài khoản của bạn đã bị khóa."*
  3. **Khách hàng thường (`CUSTOMER`)**: Đăng nhập `quannd` / `123456` → vào `/home`, sau đó gõ trực tiếp `/admin/dashboard`.
     - *Kết quả*: `AdminFilter` chặn và trả về **HTTP 403 Forbidden**.
  4. **Quản trị viên (`ADMIN`)**: Đăng xuất `quannd`, đăng nhập `admin` / `123456`.
     - *Kết quả*: Tự động điều hướng vào thẳng **Màn 11: Dashboard Thống Kê** (`/admin/dashboard`), góc phải trên hiển thị tên *"Quản Trị Viên"*.

---

### Cảnh 3: Trình bày chi tiết Màn 11 — Dashboard Thống Kê (3 phút)
- **Thao tác**: Cuộn trang `/admin/dashboard` từ trên xuống dưới và giải thích từng khối số liệu (đối chiếu trực tiếp với dữ liệu mẫu):

1. **Hàng 1 — 4 Thẻ KPI Tổng quan**:
   - **Sản phẩm đang bán = `11`**: Nhấn mạnh trong DB có `12` sản phẩm, nhưng SP #12 (*Sofa góc chữ L phiên bản cũ*) có `status = 0` nên truy vấn `WHERE status = 1` tự động loại trừ.
   - **Tổng SP đã bán = `23`** *(trên 4 đơn `COMPLETED`)*: Chỉ tính các đơn đã hoàn thành, không tính các đơn `PENDING`, `CONFIRMED`, `SHIPPING`, `CANCELLED`.
   - **Doanh thu hoàn thành = `105.650.000 ₫`**: Định dạng tiền tệ Việt Nam chuẩn bằng JSTL `<fmt:formatNumber>`, dùng kiểu `BigDecimal` chống sai số thập phân.
   - **Sắp hết hàng = `4`** *(trên tổng `8` đơn hàng)*.

2. **Hàng 2 — Thanh Phân bổ 8 đơn hàng theo trạng thái**:
   - Chỉ ra hệ thống đang có đúng: `PENDING: 1`, `CONFIRMED: 1`, `SHIPPING: 1`, `COMPLETED: 4`, `CANCELLED: 1`.
   - Nhấn mạnh Đơn #8 (`CANCELLED`, trị giá `25.000.000 ₫`) được thống kê ở ô Đã hủy nhưng **tuyệt đối không cộng vào doanh thu**.

3. **Hàng 3 — Hai bảng báo cáo trọng tâm**:
   - **Bảng trái — Top 5 sản phẩm bán chạy nhất**:
     - Chỉ rõ 5 vị trí dẫn đầu: `#1 Ghế công thái học ErgoPro (6 SP)`, `#2 Bàn trà Nordic (5 SP)`, `#3 Kệ sách 5 tầng (3 SP)`, `#4 Sofa Oslo (2 SP — 25.000.000 ₫)`, `#5 Bộ bàn ăn Ceramic (2 SP — 17.800.000 ₫)`.
     - **Điểm cộng kỹ thuật**: Giải thích trong DB có `8` sản phẩm từng bán ở đơn `COMPLETED` và có tới `4` sản phẩm cùng bán được `2` chiếc — nhờ điều kiện sắp xếp phụ `ORDER BY totalSold DESC, revenue DESC`, hai sản phẩm doanh thu cao hơn (`Sofa Oslo` và `Bàn ăn Ceramic`) đã được xếp vào vị trí `#4` và `#5`. Đồng thời doanh thu tính theo `od.price` (giá lúc mua) chứ không theo giá hiện tại `p.price`.
   - **Bảng phải — Cảnh báo sắp hết hàng (`stock <= 5`)**:
     - Hiển thị `4` sản phẩm theo thứ tự tồn kho tăng dần: `#10 ErgoPro` (**Hết hàng (0)** - đỏ), `#4 Bàn ăn Ceramic` (**Còn 2** - đỏ), `#1 Sofa Oslo` (**Còn 4** - vàng), `#5 Giường gỗ sồi 1m8` (**Còn 5** - vàng).
     - Nhấn mạnh SP #12 có `stock = 1` nhưng `status = 0` (ngừng bán) nên không gây cảnh báo giả.

4. **Hàng 4 — Doanh thu theo danh mục sản phẩm**:
   - Hiển thị đủ cả `5` danh mục kèm thanh tỷ trọng % (`Bàn ăn & Bàn trà` 32%, `Sofa & Ghế thư giãn` 30,1%, `Bàn ghế làm việc` 25%, `Tủ & Kệ lưu trữ` 12,9%).
   - **Điểm cộng SQL**: Chỉ ra danh mục `Giường ngủ` chưa có đơn `COMPLETED` vẫn xuất hiện với `0 ₫` nhờ kỹ thuật `LEFT JOIN` kết hợp `SUM(CASE WHEN o.status = 'COMPLETED' ...)`.

---

### Cảnh 4: Demo trực tiếp Cập nhật Realtime (1.5 phút)
- **Mục tiêu**: Chứng minh Dashboard truy vấn dữ liệu sống trực tiếp từ SQL Server (không hardcode số liệu).
- **Thao tác**:
  1. Mở SSMS, chạy câu SQL mô phỏng việc giao thành công **Đơn #3** (đang ở trạng thái `SHIPPING`, chứa 1 *Giường ngủ gỗ sồi 1m8* trị giá `9.800.000 ₫`):
     ```sql
     USE FurnitureShop;
     UPDATE Orders SET status = 'COMPLETED' WHERE orderId = 3;
     ```
  2. Quay lại trình duyệt, nhấn nút **"Làm mới số liệu"** trên Dashboard.
  3. **Chỉ cho giảng viên thấy 4 thay đổi tức thì**:
     - **Tổng SP đã bán**: `23` → **`24`**
     - **Doanh thu hoàn thành**: `105.650.000 ₫` → **`115.450.000 ₫`** (tăng đúng `+9.800.000 ₫`)
     - **Phân bổ trạng thái**: `SHIPPING` giảm `1 → 0`, `COMPLETED` tăng `4 → 5`
     - **Doanh thu theo danh mục**: `Giường ngủ` nhảy từ `0 ₫` → **`9.800.000 ₫`** (`8,5%`)!
  4. *(Hoàn tác lại DB ngay sau khi demo xong để dữ liệu luôn sạch)*:
     ```sql
     USE FurnitureShop;
     UPDATE Orders SET status = 'SHIPPING' WHERE orderId = 3;
     ```

---

### Cảnh 5: Giới thiệu nhanh Bộ Tài liệu dự án & Kết thúc (1 phút)
- Mở nhanh 2 tài liệu trong thư mục `docs/`:
  - `docs/SDD.md`: Giới thiệu sơ đồ kiến trúc MVC, ERD 5 bảng, Class Diagram, Sequence Diagram luồng `/admin/dashboard`, và đặc tả 7 câu SQL báo cáo.
  - `docs/TestCases.md`: Giới thiệu 22 Test Cases phủ đầy đủ phân quyền, KPI, giá trị biên (`stock = 0, 2, 5`), dữ liệu rỗng, realtime và bảo mật XSS.
- **Lời kết**:
  > *"Trên đây là toàn bộ phần trình bày Module 5 — Thống kê và Tài liệu của em. Em xin cảm ơn thầy/cô đã lắng nghe và rất mong nhận được câu hỏi và góp ý ạ."*

---

## 3. Bộ câu hỏi Q&A thường gặp & Gợi ý trả lời

| # | Câu hỏi của Hội đồng / Giảng viên | Gợi ý trả lời ngắn gọn, đúng trọng tâm |
| :---: | :--- | :--- |
| **1** | *Tại sao tính doanh thu trong Top bán chạy lại dùng `od.quantity * od.price` thay vì `od.quantity * p.price`?* | Vì `Products.price` là giá niêm yết hiện tại có thể thay đổi theo thời gian hoặc khuyến mãi, còn `OrderDetails.price` lưu giá thực tế tại thời điểm khách đặt hàng. Dùng `od.price` đảm bảo doanh thu lịch sử luôn khớp chính xác với `Orders.totalAmount`. |
| **2** | *Tại sao trong bảng Doanh thu theo danh mục em dùng `SUM(CASE WHEN o.status = ? ...)` thay vì đặt `WHERE o.status = 'COMPLETED'`?* | Vì em dùng `LEFT JOIN` từ bảng `Categories`. Nếu đặt `o.status = 'COMPLETED'` vào mệnh đề `WHERE`, phép `LEFT JOIN` sẽ bị biến thành `INNER JOIN` và làm biến mất các danh mục chưa có đơn hoàn thành (như danh mục *Giường ngủ*). |
| **3** | *Nếu cơ sở dữ liệu chưa có đơn hàng nào thì `SUM(...)` trả về `NULL`, code xử lý thế nào?* | Trong SQL em bọc bằng `ISNULL(SUM(...), 0)`, đồng thời trong `DashboardDAO` em kiểm tra `total != null ? total : BigDecimal.ZERO` và dùng `BigDecimal` thay vì `double` để tránh lỗi `NullPointerException` và sai số dấu phẩy động. |
| **4** | *Khi nhiều sản phẩm bán bằng nhau thì Top 5 chọn sản phẩm nào?* | Em dùng quy tắc sắp xếp 3 cấp: `ORDER BY totalSold DESC, revenue DESC, p.productId ASC`. Sản phẩm có cùng số lượng bán sẽ ưu tiên sản phẩm mang lại doanh thu cao hơn (như Sofa Oslo và Bàn ăn Ceramic trong bộ dữ liệu mẫu). |
| **5** | *Em phòng chống SQL Injection và XSS ở trang Dashboard như thế nào?* | Tầng DAO dùng 100% `PreparedStatement` kèm hằng số `OrderStatus.COMPLETED` chống SQL Injection; tầng View (`dashboard.jsp`) bọc mọi dữ liệu chuỗi động trong thẻ `<c:out value="..."/>` của JSTL để mã hóa HTML, chống XSS; và tầng Filter (`AdminFilter`) chặn toàn bộ truy cập trái phép vào `/admin/*`. |
| **6** | *Dữ liệu lớn lên hàng trăm nghìn đơn hàng thì truy vấn Dashboard có chậm không?* | Trong `database/script.sql` em đã tạo sẵn 3 Non-Clustered Covering Indexes (`IX_Products_Status_Stock`, `IX_Orders_Status`, `IX_OrderDetails_ProductId`) với mệnh đề `INCLUDE` các cột tổng hợp giúp SQL Server dùng Index Seek/Scan thay vì Table Scan toàn bộ bảng. |
