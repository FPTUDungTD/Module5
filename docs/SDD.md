# TÀI LIỆU THIẾT KẾ PHẦN MỀM (SDD)
## Hệ thống Quản lý & Bán hàng Nội thất — FurnitureShop (PRJ301)

| Thông tin | Chi tiết |
| :--- | :--- |
| **Tên dự án** | FurnitureShop — Website Bán Đồ Nội Thất |
| **Môn học** | PRJ301 — Java Web Application Development |
| **Phạm vi tài liệu** | Thiết kế tổng thể hệ thống & Thiết kế chi tiết **Module 5: Thống kê và Tài liệu (Màn 11)** |
| **Người thực hiện** | Tạ Đức Dũng (Module 5) |
| **Phiên bản** | 1.0 |

---

## 1. Giới thiệu tổng quan

### 1.1 Mục đích hệ thống
**FurnitureShop** là ứng dụng web thương mại điện tử chuyên kinh doanh các sản phẩm nội thất gia đình và văn phòng (Sofa, bàn ăn, giường ngủ, tủ kệ, bàn ghế làm việc). Hệ thống phục vụ hai nhóm người dùng chính:
- **Khách hàng (`CUSTOMER`)**: Duyệt danh mục sản phẩm, xem chi tiết, quản lý giỏ hàng, đặt hàng, theo dõi và hủy đơn hàng ở trạng thái chờ xác nhận.
- **Quản trị viên (`ADMIN`)**: Quản lý danh mục/sản phẩm, xử lý vòng đời đơn hàng và theo dõi **Dashboard thống kê kinh doanh** (Màn 11) theo thời gian thực.

### 1.2 Công nghệ & Môi trường triển khai
- **Ngôn ngữ & Runtime**: Java 17 (JDK 17)
- **Web Framework / API**: Jakarta Servlet 6.0, JSP, JSTL 2.0 (`jakarta.servlet.jsp.jstl-2.0.0.jar`)
- **Application Server**: Apache Tomcat 10.1
- **Cơ sở dữ liệu**: Microsoft SQL Server (`mssql-jdbc-13.2.0.jre11.jar`)
- **Giao diện (Frontend)**: HTML5, CSS3, Bootstrap 5.3.3, Bootstrap Icons 1.11.3
- **IDE & Build**: NetBeans 17 (Apache Ant)

---

## 2. Kiến trúc hệ thống

### 2.1 Kiến trúc MVC 3 tầng kết hợp Servlet Filter
Hệ thống áp dụng mô hình **MVC (Model – View – Controller)** kết hợp tầng **Filter** xử lý tập trung mã hóa UTF-8, xác thực và phân quyền:

```mermaid
flowchart TD
    Client["Trình duyệt người dùng (Customer / Admin)"] --> Enc["EncodingFilter (/* - UTF-8)"]
    Enc --> Auth["AuthFilter (/checkout, /orders, /order-detail)"]
    Enc --> AdminF["AdminFilter (/admin/* - role = ADMIN)"]
    Enc --> Public["Public Servlets (/home, /login, /logout, /products, /cart)"]

    AdminF -->|"Chưa đăng nhập"| Login["/login (LoginServlet)"]
    AdminF -->|"role != ADMIN"| Err403["HTTP 403 Forbidden"]
    AdminF -->|"role == ADMIN"| DashCtrl["DashboardServlet (/admin/dashboard)"]

    DashCtrl --> DashDAO["DashboardDAO"]
    DashDAO --> DBUtils["DBUtils (JDBC SQL Server)"]
    DBUtils --> SQLDB[("SQL Server: FurnitureShop")]

    DashCtrl -->|"Forward + Attributes"| DashView["/admin/dashboard.jsp (Bootstrap 5 + JSTL)"]
    DashView --> Client
```

### 2.2 Cấu trúc gói mã nguồn (`src/java` & `web`)
| Thư mục / Gói | Trách nhiệm | Các thành phần tiêu biểu |
| :--- | :--- | :--- |
| `controller` | Tiếp nhận HTTP Request, điều phối nghiệp vụ, chuyển tiếp sang JSP | `HomeServlet`, `LoginServlet`, `LogoutServlet`, **`DashboardServlet`** |
| `dao` | Giao tiếp SQL Server qua JDBC `PreparedStatement`, ánh xạ `ResultSet` sang DTO | `UserDAO`, **`DashboardDAO`** |
| `dto` | Đối tượng truyền dữ liệu (Data Transfer Objects) giữa DAO, Controller và View | `User`, **`TopProductDTO`**, **`LowStockProductDTO`**, **`CategoryRevenueDTO`** |
| `filter` | Chặn lọc request dùng chung (không tự ý sửa đổi ngoài nhóm) | `EncodingFilter`, `AuthFilter`, `AdminFilter` |
| `utils` | Tiện ích kết nối CSDL và hằng số nghiệp vụ | `DBUtils`, `OrderStatus` |
| `web/admin` | Giao diện khu vực quản trị | **`dashboard.jsp`** |
| `database` | Kịch bản khởi tạo CSDL, ràng buộc, chỉ mục và dữ liệu mẫu | **`script.sql`** |

### 2.3 Quy tắc phân quyền truy cập
- **`/*` (`EncodingFilter`)**: Thiết lập `UTF-8` cho cả request và response để hiển thị tiếng Việt có dấu chính xác.
- **`/checkout`, `/orders`, `/order-detail` (`AuthFilter`)**: Yêu cầu đã đăng nhập (`sessionScope.user != null`). Nếu chưa, lưu URL đích vào `redirectAfterLogin` và chuyển hướng `/login`.
- **`/admin/*` (`AdminFilter`)**:
  - Chưa đăng nhập → chuyển hướng `/login`.
  - Đã đăng nhập nhưng `role != "ADMIN"` → trả về mã lỗi **HTTP 403 Forbidden**.
  - Hợp lệ (`role == "ADMIN"`) → cho phép truy cập `/admin/dashboard` và các trang quản trị khác.

---

## 3. Thiết kế Cơ sở dữ liệu

### 3.1 Sơ đồ thực thể liên kết (ERD)

```mermaid
erDiagram
    Users ||--o{ Orders : "places (userId)"
    Categories ||--o{ Products : "contains (categoryId)"
    Orders ||--|{ OrderDetails : "includes (orderId)"
    Products ||--o{ OrderDetails : "referenced_in (productId)"

    Users {
        INT userId PK
        VARCHAR username UK
        VARCHAR password
        NVARCHAR fullName
        VARCHAR email UK
        VARCHAR phone
        NVARCHAR address
        VARCHAR role "ADMIN | CUSTOMER"
        BIT status "1: Active, 0: Locked"
        DATETIME createdAt
    }

    Categories {
        INT categoryId PK
        NVARCHAR categoryName UK
        NVARCHAR description
    }

    Products {
        INT productId PK
        INT categoryId FK
        NVARCHAR productName
        NVARCHAR description
        DECIMAL price ">= 0"
        INT stock ">= 0"
        VARCHAR imageUrl
        NVARCHAR material
        NVARCHAR dimensions
        BIT status "1: Active, 0: Discontinued"
        DATETIME createdAt
    }

    Orders {
        INT orderId PK
        INT userId FK
        NVARCHAR fullName
        VARCHAR phone
        NVARCHAR shippingAddress
        NVARCHAR note
        DECIMAL totalAmount ">= 0"
        VARCHAR status "PENDING|CONFIRMED|SHIPPING|COMPLETED|CANCELLED"
        DATETIME orderDate
    }

    OrderDetails {
        INT orderDetailId PK
        INT orderId FK
        INT productId FK
        DECIMAL price ">= 0"
        INT quantity "> 0"
    }
```

### 3.2 Đặc tả chi tiết các bảng dữ liệu

#### Bảng 1: `Users`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `userId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã người dùng |
| `username` | `VARCHAR(50)` | `NOT NULL, UNIQUE` | Tên đăng nhập |
| `password` | `VARCHAR(255)` | `NOT NULL` | Mật khẩu đăng nhập |
| `fullName` | `NVARCHAR(100)` | `NOT NULL` | Họ và tên |
| `email` | `VARCHAR(100)` | `NOT NULL, UNIQUE` | Địa chỉ email |
| `phone` | `VARCHAR(15)` | `NULL` | Số điện thoại |
| `address` | `NVARCHAR(255)` | `NULL` | Địa chỉ mặc định |
| `role` | `VARCHAR(20)` | `NOT NULL, DEFAULT 'CUSTOMER', CHECK IN ('ADMIN','CUSTOMER')` | Vai trò người dùng |
| `status` | `BIT` | `NOT NULL, DEFAULT 1` | `1`: Hoạt động, `0`: Bị khóa |
| `createdAt` | `DATETIME` | `NOT NULL, DEFAULT GETDATE()` | Thời điểm tạo tài khoản |

#### Bảng 2: `Categories`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `categoryId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã danh mục |
| `categoryName` | `NVARCHAR(100)` | `NOT NULL, UNIQUE` | Tên danh mục sản phẩm |
| `description` | `NVARCHAR(255)` | `NULL` | Mô tả ngắn về danh mục |

#### Bảng 3: `Products`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `productId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã sản phẩm |
| `categoryId` | `INT` | `NOT NULL, FK -> Categories(categoryId)` | Mã danh mục |
| `productName` | `NVARCHAR(150)` | `NOT NULL` | Tên sản phẩm |
| `description` | `NVARCHAR(MAX)` | `NULL` | Mô tả chi tiết |
| `price` | `DECIMAL(18,2)` | `NOT NULL, CHECK (price >= 0)` | Đơn giá bán hiện tại (VNĐ) |
| `stock` | `INT` | `NOT NULL, DEFAULT 0, CHECK (stock >= 0)` | Số lượng tồn kho |
| `imageUrl` | `VARCHAR(255)` | `NULL` | Đường dẫn ảnh sản phẩm |
| `material` | `NVARCHAR(100)` | `NULL` | Chất liệu |
| `dimensions` | `NVARCHAR(100)` | `NULL` | Kích thước |
| `status` | `BIT` | `NOT NULL, DEFAULT 1` | `1`: Đang kinh doanh, `0`: Ngừng bán |
| `createdAt` | `DATETIME` | `NOT NULL, DEFAULT GETDATE()` | Ngày tạo sản phẩm |

#### Bảng 4: `Orders`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `orderId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã đơn hàng |
| `userId` | `INT` | `NOT NULL, FK -> Users(userId)` | Mã khách đặt hàng |
| `fullName` | `NVARCHAR(100)` | `NOT NULL` | Tên người nhận hàng |
| `phone` | `VARCHAR(15)` | `NOT NULL` | SĐT người nhận |
| `shippingAddress` | `NVARCHAR(255)` | `NOT NULL` | Địa chỉ giao hàng |
| `note` | `NVARCHAR(500)` | `NULL` | Ghi chú đơn hàng |
| `totalAmount` | `DECIMAL(18,2)` | `NOT NULL, CHECK (totalAmount >= 0)` | Tổng tiền đơn hàng (VNĐ) |
| `status` | `VARCHAR(20)` | `NOT NULL, DEFAULT 'PENDING', CHECK (5 trạng thái)` | Trạng thái đơn hàng |
| `orderDate` | `DATETIME` | `NOT NULL, DEFAULT GETDATE()` | Thời điểm đặt hàng |

#### Bảng 5: `OrderDetails`
| Cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
| :--- | :--- | :--- | :--- |
| `orderDetailId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã dòng chi tiết |
| `orderId` | `INT` | `NOT NULL, FK -> Orders(orderId) ON DELETE CASCADE` | Mã đơn hàng |
| `productId` | `INT` | `NOT NULL, FK -> Products(productId)` | Mã sản phẩm |
| `price` | `DECIMAL(18,2)` | `NOT NULL, CHECK (price >= 0)` | Đơn giá tại thời điểm mua (snapshot) |
| `quantity` | `INT` | `NOT NULL, CHECK (quantity > 0)` | Số lượng mua |
| *(Unique)* | `(orderId, productId)` | `CONSTRAINT UQ_Order_Product` | Không trùng sản phẩm trong cùng 1 đơn |

### 3.3 Chỉ mục tối ưu truy vấn báo cáo (`database/script.sql`)
- `IX_Products_Status_Stock` trên `Products(status, stock) INCLUDE (productName, price, categoryId)`: Tối ưu đếm tổng sản phẩm đang bán và lọc sản phẩm sắp hết hàng (`status = 1 AND stock <= 5`).
- `IX_Orders_Status` trên `Orders(status) INCLUDE (totalAmount, orderDate)`: Tối ưu tính tổng doanh thu đơn `COMPLETED` và đếm đơn theo trạng thái.
- `IX_OrderDetails_ProductId` trên `OrderDetails(productId) INCLUDE (quantity, price)`: Tối ưu phép nối `JOIN` và tổng hợp Top bán chạy / Doanh thu theo danh mục.

### 3.4 Vòng đời trạng thái đơn hàng & Quy tắc ghi nhận doanh thu

```mermaid
stateDiagram-v2
    [*] --> PENDING : Khách đặt hàng
    PENDING --> CONFIRMED : Admin xác nhận
    PENDING --> CANCELLED : Khách/Admin hủy
    CONFIRMED --> SHIPPING : Bàn giao vận chuyển
    CONFIRMED --> CANCELLED : Admin hủy
    SHIPPING --> COMPLETED : Giao thành công (Ghi nhận doanh thu)
    COMPLETED --> [*]
    CANCELLED --> [*]
```

> **Quy tắc nghiệp vụ cốt lõi (Business Rule):**
> Chỉ các đơn hàng ở trạng thái **`COMPLETED`** mới được tính vào:
> 1. Tổng số lượng sản phẩm đã bán (`totalSold`)
> 2. Tổng doanh thu (`totalRevenue`)
> 3. Bảng xếp hạng Top 5 sản phẩm bán chạy (`topProducts`)
> 4. Báo cáo doanh thu theo danh mục (`categoryRevenues`)
>
> Các đơn ở trạng thái `PENDING`, `CONFIRMED`, `SHIPPING`, `CANCELLED` tuyệt đối **không** được cộng vào doanh thu hay số lượng đã bán.

---

## 4. Thiết kế chi tiết Module 5 — Màn 11: Dashboard Thống Kê

### 4.1 Biểu đồ lớp (Class Diagram)

```mermaid
classDiagram
    class DashboardServlet {
        +doGet(HttpServletRequest, HttpServletResponse)
        +doPost(HttpServletRequest, HttpServletResponse)
    }

    class DashboardDAO {
        +int DEFAULT_TOP_LIMIT = 5
        +int DEFAULT_LOW_STOCK_THRESHOLD = 5
        +getTotalProducts() int
        +getTotalSold() int
        +getTotalRevenue() BigDecimal
        +getTopSellingProducts() List~TopProductDTO~
        +getTopSellingProducts(int limit) List~TopProductDTO~
        +getLowStockProducts() List~LowStockProductDTO~
        +getLowStockProducts(int threshold) List~LowStockProductDTO~
        +getOrderCountsByStatus() Map~String, Integer~
        +getRevenueByCategory() List~CategoryRevenueDTO~
    }

    class TopProductDTO {
        -int productId
        -String productName
        -String categoryName
        -BigDecimal price
        -int totalSold
        -BigDecimal revenue
    }

    class LowStockProductDTO {
        -int productId
        -String productName
        -String categoryName
        -int stock
        -BigDecimal price
    }

    class CategoryRevenueDTO {
        -int categoryId
        -String categoryName
        -int totalSold
        -BigDecimal revenue
    }

    class OrderStatus {
        +String PENDING
        +String CONFIRMED
        +String SHIPPING
        +String COMPLETED
        +String CANCELLED
    }

    DashboardServlet --> DashboardDAO : calls
    DashboardDAO --> TopProductDTO : returns
    DashboardDAO --> LowStockProductDTO : returns
    DashboardDAO --> CategoryRevenueDTO : returns
    DashboardDAO --> OrderStatus : uses constants
```

### 4.2 Biểu đồ tuần tự (Sequence Diagram) — `GET /admin/dashboard`

```mermaid
sequenceDiagram
    actor Admin
    participant Filter as AdminFilter
    participant Servlet as DashboardServlet
    participant DAO as DashboardDAO
    participant DB as SQL Server (FurnitureShop)
    participant JSP as /admin/dashboard.jsp

    Admin->>Filter: GET /admin/dashboard
    Filter->>Filter: Kiểm tra sessionScope.user & role == "ADMIN"
    alt Chưa đăng nhập
        Filter-->>Admin: 302 Redirect -> /login
    else Không phải ADMIN
        Filter-->>Admin: 403 Forbidden
    else Hợp lệ (ADMIN)
        Filter->>Servlet: chain.doFilter()
        Servlet->>DAO: getTotalProducts()
        DAO->>DB: SELECT COUNT(*) FROM Products WHERE status = 1
        DB-->>DAO: 11

        Servlet->>DAO: getTotalSold()
        DAO->>DB: SELECT ISNULL(SUM(od.quantity), 0) ... WHERE o.status = 'COMPLETED'
        DB-->>DAO: 23

        Servlet->>DAO: getTotalRevenue()
        DAO->>DB: SELECT ISNULL(SUM(totalAmount), 0) FROM Orders WHERE status = 'COMPLETED'
        DB-->>DAO: 105650000.00

        Servlet->>DAO: getTopSellingProducts()
        DAO->>DB: SELECT TOP 5 ... GROUP BY ... ORDER BY totalSold DESC, revenue DESC
        DB-->>DAO: List<TopProductDTO> (5 bản ghi)

        Servlet->>DAO: getLowStockProducts()
        DAO->>DB: SELECT ... WHERE p.status = 1 AND p.stock <= 5 ORDER BY stock ASC
        DB-->>DAO: List<LowStockProductDTO> (4 bản ghi)

        Servlet->>DAO: getOrderCountsByStatus()
        DAO->>DB: SELECT status, COUNT(*) FROM Orders GROUP BY status
        DB-->>DAO: Map (5 trạng thái)

        Servlet->>DAO: getRevenueByCategory()
        DAO->>DB: SELECT c.categoryId, ... LEFT JOIN ... GROUP BY ...
        DB-->>DAO: List<CategoryRevenueDTO> (5 danh mục)

        Servlet->>JSP: setAttribute(...) & forward("/admin/dashboard.jsp")
        JSP-->>Admin: HTML Dashboard Thống Kê
    end
```

### 4.3 Đặc tả chi tiết 7 câu truy vấn SQL tổng hợp báo cáo (`DashboardDAO`)

#### Truy vấn 1: Tổng số sản phẩm đang kinh doanh
```sql
SELECT COUNT(*)
FROM Products
WHERE status = 1;
```
- **Mục đích**: Đếm tổng số mặt hàng đang mở bán, tự động loại trừ các sản phẩm đã ngừng kinh doanh (`status = 0`).

#### Truy vấn 2: Tổng số lượng sản phẩm đã bán (đơn `COMPLETED`)
```sql
SELECT ISNULL(SUM(od.quantity), 0)
FROM OrderDetails od
JOIN Orders o ON od.orderId = o.orderId
WHERE o.status = ?; -- OrderStatus.COMPLETED
```
- **Mục đích**: Tính tổng số đơn vị hàng hóa đã giao thành công. Sử dụng `ISNULL(..., 0)` để tránh trả về `NULL` khi hệ thống chưa có đơn hoàn thành nào.

#### Truy vấn 3: Tổng doanh thu hoàn thành (đơn `COMPLETED`)
```sql
SELECT ISNULL(SUM(totalAmount), 0)
FROM Orders
WHERE status = ?; -- OrderStatus.COMPLETED
```
- **Mục đích**: Tổng hợp doanh thu thực tế bằng kiểu `BigDecimal` (tránh sai số dấu phẩy động của `float`/`double`).

#### Truy vấn 4: Top 5 sản phẩm bán chạy nhất
```sql
SELECT TOP (?) p.productId, p.productName, c.categoryName, p.price,
       SUM(od.quantity) AS totalSold,
       SUM(od.quantity * od.price) AS revenue
FROM OrderDetails od
JOIN Orders o ON od.orderId = o.orderId
JOIN Products p ON od.productId = p.productId
JOIN Categories c ON p.categoryId = c.categoryId
WHERE o.status = ?
GROUP BY p.productId, p.productName, c.categoryName, p.price
ORDER BY totalSold DESC, revenue DESC, p.productId ASC;
```
- **Điểm kỹ thuật nổi bật**:
  - Doanh thu sản phẩm tính theo `od.price` (giá lịch sử tại thời điểm mua) thay vì `p.price` (giá hiện tại), đảm bảo số liệu lịch sử không bị sai lệch nếu cửa hàng điều chỉnh giá sau này.
  - Quy tắc sắp xếp phụ (**tie-breaker**): Khi nhiều sản phẩm có cùng số lượng bán `totalSold`, sản phẩm có doanh thu `revenue` cao hơn sẽ đứng trên, sau đó tới `productId ASC`.

#### Truy vấn 5: Danh sách sản phẩm sắp hết hàng (`stock <= 5`)
```sql
SELECT p.productId, p.productName, c.categoryName, p.stock, p.price
FROM Products p
JOIN Categories c ON p.categoryId = c.categoryId
WHERE p.status = 1 AND p.stock <= ?
ORDER BY p.stock ASC, p.productId ASC;
```
- **Mục đích**: Cảnh báo quản trị viên nhập thêm hàng cho các sản phẩm đang bán có tồn kho nhỏ hơn hoặc bằng ngưỡng `5`. Sản phẩm hết hàng (`stock = 0`) được đẩy lên đầu danh sách. Sản phẩm ngừng bán (`status = 0`) bị loại trừ.

#### Truy vấn 6: Phân bổ số lượng đơn hàng theo trạng thái
```sql
SELECT status, COUNT(*) AS orderCount
FROM Orders
GROUP BY status;
```
- **Mục đích**: Giúp Admin thấy bức tranh toàn cảnh 5 trạng thái (`PENDING`, `CONFIRMED`, `SHIPPING`, `COMPLETED`, `CANCELLED`). Trong Java, `LinkedHashMap` được khởi tạo sẵn giá trị `0` cho cả 5 trạng thái để giao diện không bao giờ bị trống hoặc `null`.

#### Truy vấn 7: Doanh thu theo danh mục sản phẩm
```sql
SELECT c.categoryId, c.categoryName,
       ISNULL(SUM(CASE WHEN o.status = ? THEN od.quantity ELSE 0 END), 0) AS totalSold,
       ISNULL(SUM(CASE WHEN o.status = ? THEN od.quantity * od.price ELSE 0 END), 0) AS revenue
FROM Categories c
LEFT JOIN Products p ON c.categoryId = p.categoryId
LEFT JOIN OrderDetails od ON p.productId = od.productId
LEFT JOIN Orders o ON od.orderId = o.orderId
GROUP BY c.categoryId, c.categoryName
ORDER BY revenue DESC, totalSold DESC, c.categoryId ASC;
```
- **Điểm kỹ thuật nổi bật**: Sử dụng `LEFT JOIN` kết hợp tổng hợp có điều kiện `SUM(CASE WHEN o.status = 'COMPLETED' ...)` giúp vẫn hiển thị đầy đủ các danh mục chưa có đơn hoàn thành (ví dụ `Giường ngủ` hiển thị `0 ₫`), đồng thời tránh lỗi lọc mất dòng khi đặt điều kiện vào mệnh đề `WHERE`.

---

## 5. Thiết kế Giao diện & Bảo mật (Màn 11: `web/admin/dashboard.jsp`)

### 5.1 Bố cục giao diện
1. **Thanh điều hướng Admin (`navbar`)**: Logo `FurnitureShop Admin`, tên quản trị viên đang đăng nhập, nút chuyển nhanh `Trang chủ Shop` (`/home`) và `Đăng xuất` (`/logout`).
2. **Tiêu đề & Nút làm mới**: Nút `Làm mới số liệu` tải lại dữ liệu mới nhất từ SQL Server.
3. **Hàng 1 — 4 Thẻ KPI Cards**:
   - *Sản phẩm đang bán* (`totalProducts`)
   - *Tổng SP đã bán* (`totalSold`, ghi chú số đơn `COMPLETED`)
   - *Doanh thu hoàn thành* (`totalRevenue`, định dạng tiền tệ Việt Nam `#,##0 ₫`)
   - *Sắp hết hàng* (`lowStockCount` trên tổng số `totalOrders` đơn)
4. **Hàng 2 — Thanh phân bổ trạng thái đơn hàng**: Hiển thị trực quan 5 ô trạng thái (`PENDING`, `CONFIRMED`, `SHIPPING`, `COMPLETED`, `CANCELLED`).
5. **Hàng 3 — Hai bảng thống kê chính**:
   - *Bên trái (`col-lg-7`)*: **Top 5 sản phẩm bán chạy nhất** (Huy hiệu `#1` vàng, `#2` xám, `#3` đỏ, `#4-#5` viền; hiển thị tên sản phẩm, danh mục, đơn giá, số lượng đã bán, doanh thu).
   - *Bên phải (`col-lg-5`)*: **Cảnh báo sắp hết hàng** (Badge đỏ `Hết hàng (0)` cho `stock == 0`, đỏ `Còn X` cho `stock <= 2`, vàng `Còn X` cho `3 <= stock <= 5`).
6. **Hàng 4 — Bảng Doanh thu theo danh mục**: Hiển thị số lượng đã bán, doanh thu và thanh tiến trình (`progress-bar`) thể hiện tỷ trọng % doanh thu từng danh mục.

### 5.2 Thiết kế An toàn & Bảo mật
- **Chống SQL Injection**: Toàn bộ câu truy vấn có tham số trong `DashboardDAO` đều sử dụng `PreparedStatement` và hằng số `OrderStatus.COMPLETED`.
- **Chống XSS (Cross-Site Scripting)**: Mọi dữ liệu chuỗi hiển thị từ CSDL hoặc Session trong `dashboard.jsp` (`productName`, `categoryName`, `sessionScope.user.fullName`) đều được bọc trong thẻ `<c:out value="..."/>` của JSTL.
- **Quản lý tài nguyên kết nối**: Sử dụng `try-with-resources` cho `Connection`, `PreparedStatement`, `ResultSet` để đảm bảo đóng kết nối ngay cả khi có ngoại lệ, tránh rò rỉ connection pool.
- **Kiểm soát truy cập (RBAC)**: Bảo vệ chặt chẽ qua `AdminFilter` gắn trên URL pattern `/admin/*`.

---

## 6. Tóm tắt bộ dữ liệu mẫu chuẩn (`database/script.sql`)

| Thành phần | Số lượng | Chi tiết thiết kế kiểm thử |
| :--- | :---: | :--- |
| **Users** | 5 | 1 `ADMIN` (`admin`), 3 `CUSTOMER` hoạt động (`quannd`, `minhnt`, `dungtd`), 1 `CUSTOMER` bị khóa (`lockeduser`, `status=0`). Mật khẩu chung: `123456`. |
| **Categories** | 5 | Sofa & Ghế thư giãn; Bàn ăn & Bàn trà; Giường ngủ; Tủ & Kệ lưu trữ; Bàn ghế làm việc. |
| **Products** | 12 | 11 đang bán (`status=1`), 1 ngừng bán (`status=0`, ID 12, `stock=1`). Có 4 SP đang bán sắp hết hàng: ID 10 (`stock=0`), ID 4 (`stock=2`), ID 1 (`stock=4`), ID 5 (`stock=5`). |
| **Orders** | 8 | Phủ đủ cả 5 trạng thái: **4 `COMPLETED`**, 1 `PENDING`, 1 `CONFIRMED`, 1 `SHIPPING`, 1 `CANCELLED`. |
| **OrderDetails** | 17 | `SUM(price * quantity)` của mọi đơn khớp 100% với `Orders.totalAmount`. Tổng doanh thu `COMPLETED` = **105.650.000 ₫**, tổng đã bán = **23** sản phẩm. |
