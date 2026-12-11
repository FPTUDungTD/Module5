USE master;
GO

-- Xóa database cũ nếu đã tồn tại để tạo mới sạch sẽ
IF DB_ID('FurnitureShop') IS NOT NULL
BEGIN
    ALTER DATABASE FurnitureShop SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE FurnitureShop;
END
GO

CREATE DATABASE FurnitureShop;
GO

USE FurnitureShop;
GO

-- =============================================
-- 1. BẢNG NGƯỜI DÙNG (Users)
-- =============================================
CREATE TABLE Users (
    userId INT IDENTITY(1,1) PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    fullName NVARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NULL,
    address NVARCHAR(255) NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'CUSTOMER'
        CHECK (role IN ('ADMIN', 'CUSTOMER')),
    status BIT NOT NULL DEFAULT 1, -- 1: Hoạt động, 0: Bị khóa
    createdAt DATETIME NOT NULL DEFAULT GETDATE()
);
GO

-- =============================================
-- 2. BẢNG DANH MỤC SẢN PHẨM (Categories)
-- =============================================
CREATE TABLE Categories (
    categoryId INT IDENTITY(1,1) PRIMARY KEY,
    categoryName NVARCHAR(100) NOT NULL UNIQUE,
    description NVARCHAR(255) NULL
);
GO

-- =============================================
-- 3. BẢNG SẢN PHẨM NỘI THẤT (Products)
-- =============================================
CREATE TABLE Products (
    productId INT IDENTITY(1,1) PRIMARY KEY,
    categoryId INT NOT NULL,
    productName NVARCHAR(150) NOT NULL,
    description NVARCHAR(MAX) NULL,
    price DECIMAL(18, 2) NOT NULL CHECK (price >= 0),
    stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
    imageUrl VARCHAR(255) NULL,
    material NVARCHAR(100) NULL,
    dimensions NVARCHAR(100) NULL,
    status BIT NOT NULL DEFAULT 1, -- 1: Đang bán, 0: Ngừng kinh doanh
    createdAt DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (categoryId)
        REFERENCES Categories(categoryId)
);
GO

-- =============================================
-- 4. BẢNG ĐƠN HÀNG (Orders)
-- =============================================
CREATE TABLE Orders (
    orderId INT IDENTITY(1,1) PRIMARY KEY,
    userId INT NOT NULL,
    fullName NVARCHAR(100) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    shippingAddress NVARCHAR(255) NOT NULL,
    note NVARCHAR(500) NULL,
    totalAmount DECIMAL(18, 2) NOT NULL CHECK (totalAmount >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
        CHECK (status IN ('PENDING', 'CONFIRMED', 'SHIPPING', 'COMPLETED', 'CANCELLED')),
    orderDate DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Orders_Users FOREIGN KEY (userId)
        REFERENCES Users(userId)
);
GO

-- =============================================
-- 5. BẢNG CHI TIẾT ĐƠN HÀNG (OrderDetails)
-- =============================================
CREATE TABLE OrderDetails (
    orderDetailId INT IDENTITY(1,1) PRIMARY KEY,
    orderId INT NOT NULL,
    productId INT NOT NULL,
    price DECIMAL(18, 2) NOT NULL CHECK (price >= 0),
    quantity INT NOT NULL CHECK (quantity > 0),
    CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (orderId)
        REFERENCES Orders(orderId) ON DELETE CASCADE,
    CONSTRAINT FK_OrderDetails_Products FOREIGN KEY (productId)
        REFERENCES Products(productId),
    CONSTRAINT UQ_Order_Product UNIQUE (orderId, productId)
);
GO

-- =============================================
-- CHỈ MỤC TỐI ƯU TRUY VẤN THỐNG KÊ (INDEXES)
-- =============================================
CREATE INDEX IX_Products_Status_Stock ON Products(status, stock) INCLUDE (productName, price, categoryId);
CREATE INDEX IX_Orders_Status ON Orders(status) INCLUDE (totalAmount, orderDate);
CREATE INDEX IX_OrderDetails_ProductId ON OrderDetails(productId) INCLUDE (quantity, price);
GO

-- =============================================
-- DỮ LIỆU MẪU (SAMPLE DATA)
-- =============================================

-- 1. Thêm tài khoản mẫu (1 Admin, 3 Khách hàng hoạt động, 1 Khách hàng bị khóa)
INSERT INTO Users (username, password, fullName, email, phone, address, role, status) VALUES
('admin',      '123456', N'Quản Trị Viên',    'admin@furnitureshop.vn', '0901000001', N'Khu CNC Hòa Lạc, Thạch Thất, Hà Nội', 'ADMIN',    1),
('quannd',     '123456', N'Nguyễn Danh Quân', 'quannd@gmail.com',       '0912345678', N'Tân Xã, Thạch Thất, Hà Nội',          'CUSTOMER', 1),
('minhnt',     '123456', N'Nguyễn Thị Minh',  'minhnt@gmail.com',       '0987654321', N'Cầu Giấy, Hà Nội',                    'CUSTOMER', 1),
('dungtd',     '123456', N'Tạ Đức Dũng',      'dungtd@gmail.com',       '0978112233', N'Nam Từ Liêm, Hà Nội',                 'CUSTOMER', 1),
('lockeduser', '123456', N'Lê Văn Khóa',      'locked@gmail.com',       '0909999888', N'Thanh Xuân, Hà Nội',                  'CUSTOMER', 0);
GO

-- 2. Thêm 5 danh mục nội thất
INSERT INTO Categories (categoryName, description) VALUES
(N'Sofa & Ghế thư giãn', N'Sofa băng, sofa góc, ghế bành phòng khách hiện đại'),
(N'Bàn ăn & Bàn trà',    N'Bàn trà phòng khách, bộ bàn ăn gỗ tự nhiên và mặt đá'),
(N'Giường ngủ',          N'Giường gỗ sồi, giường bọc nỉ phong cách tối giản'),
(N'Tủ & Kệ lưu trữ',     N'Tủ quần áo, kệ tivi, kệ sách đa năng'),
(N'Bàn ghế làm việc',    N'Bàn làm việc tại nhà, ghế công thái học');
GO

-- 3. Thêm 12 sản phẩm nội thất (11 đang bán status=1, 1 ngừng kinh doanh status=0;
--    trong đó có 4 sản phẩm đang bán sắp hết hàng với stock <= 5: ID 10(0), ID 4(2), ID 1(4), ID 5(5))
INSERT INTO Products (categoryId, productName, description, price, stock, imageUrl, material, dimensions, status) VALUES
(1, N'Sofa băng Bắc Âu 3 chỗ Oslo',            N'Thiết kế tối giản phong cách Scandinavian, đệm mút D40 chống xẹp lún.', 12500000,  4, 'images/products/sofa-oslo.jpg',       N'Vải nỉ bố, khung gỗ sồi',              N'210 x 85 x 80 cm',   1),
(1, N'Ghế bành thư giãn kèm đôn Eames',        N'Ghế thư giãn bọc da êm ái, phù hợp đọc sách và nghỉ ngơi.',              6800000, 10, 'images/products/ghe-eames.jpg',       N'Da PU cao cấp, gỗ veneer',             N'82 x 80 x 84 cm',    1),
(2, N'Bàn trà gỗ sồi tròn đôi Nordic',         N'Bộ 2 bàn trà lồng ghép linh hoạt, bề mặt phủ sơn chống thấm.',           3200000, 25, 'images/products/ban-tra-nordic.jpg',  N'Gỗ sồi Nga tự nhiên',                  N'70x45 cm & 50x38 cm',1),
(2, N'Bộ bàn ăn 4 ghế mặt đá Ceramic',         N'Mặt đá chống trầy xước, chịu nhiệt tốt kèm 4 ghế bọc nệm.',              8900000,  2, 'images/products/ban-an-ceramic.jpg',  N'Đá Ceramic, chân thép sơn tĩnh điện',  N'140 x 80 x 75 cm',   1),
(3, N'Giường ngủ gỗ sồi tự nhiên 1m8',         N'Kết cấu mộng gỗ chắc chắn, đầu giường bo tròn an toàn.',                 9800000,  5, 'images/products/giuong-soi-1m8.jpg',  N'Gỗ sồi tự nhiên 100%',                 N'180 x 200 x 95 cm',  1),
(3, N'Giường ngủ bọc nỉ đầu cao Milan',        N'Đầu giường bọc nệm dày tạo tựa lưng thoải mái khi đọc sách.',           11200000, 10, 'images/products/giuong-milan.jpg',    N'Khung gỗ thông, vải nhung nỉ',         N'160 x 200 x 105 cm', 1),
(4, N'Kệ tivi gỗ công nghiệp phối trắng',      N'Tích hợp 3 ngăn kéo rộng rãi giấu dây điện gọn gàng.',                   3600000, 20, 'images/products/ke-tivi.jpg',         N'Gỗ MDF lõi xanh chống ẩm',             N'180 x 40 x 45 cm',   1),
(4, N'Kệ sách đứng 5 tầng khung sắt',          N'Thiết kế thoáng hiện đại, chịu lực tốt cho sách và đồ decor.',           2150000, 30, 'images/products/ke-sach-5-tang.jpg',  N'Gỗ MDF phủ Melamine, sắt hộp',         N'80 x 30 x 175 cm',   1),
(5, N'Bàn làm việc gỗ sồi chân chữ U',         N'Mặt bàn rộng rãi đủ đặt 2 màn hình, có lỗ luồn dây tiện lợi.',           2850000, 18, 'images/products/ban-lam-viec.jpg',    N'Gỗ sồi ghép thanh, thép sơn tĩnh điện',N'140 x 60 x 75 cm',   1),
(5, N'Ghế công thái học lưới đen ErgoPro',     N'Tựa lưng thắt lưng điều chỉnh đa điểm, kê tay 3D giảm mỏi cổ vai.',      3450000,  0, 'images/products/ghe-ergopro.jpg',     N'Lưới thoáng khí, chân hợp kim',        N'65 x 65 x 118 cm',   1),
(4, N'Tủ quần áo 3 cánh gỗ MDF chống ẩm',      N'Thiết kế hiện đại với khoang treo đồ rộng và 2 ngăn kéo dưới.',          7500000, 14, 'images/products/tu-quan-ao-3-canh.jpg',N'Gỗ MDF lõi xanh phủ Melamine',        N'160 x 55 x 200 cm',  1),
(1, N'Sofa góc chữ L phiên bản cũ (Ngừng bán)',N'Mẫu sofa góc cũ đã ngừng sản xuất, dùng để kiểm thử lọc status = 1.',  15000000,  1, 'images/products/sofa-goc-cu.jpg',     N'Da công nghiệp, khung gỗ thông',       N'260 x 160 x 85 cm',  0);
GO

-- 4. Thêm 8 đơn hàng mẫu phủ đủ cả 5 trạng thái (4 COMPLETED, 1 PENDING, 1 CONFIRMED, 1 SHIPPING, 1 CANCELLED)
--    Tổng doanh thu COMPLETED = 18.900.000 + 25.950.000 + 39.900.000 + 20.900.000 = 105.650.000 VNĐ
--    Tổng số lượng sản phẩm đã bán (COMPLETED) = 3 + 9 + 6 + 5 = 23 sản phẩm
INSERT INTO Orders (userId, fullName, phone, shippingAddress, note, totalAmount, status, orderDate) VALUES
(2, N'Nguyễn Danh Quân', '0912345678', N'Số 12, Thôn 3, Tân Xã, Thạch Thất, Hà Nội', N'Giao giờ hành chính giúp mình',    18900000, 'COMPLETED', DATEADD(DAY, -15, GETDATE())),
(2, N'Nguyễn Danh Quân', '0912345678', N'Số 12, Thôn 3, Tân Xã, Thạch Thất, Hà Nội', N'Gọi trước 15 phút khi tới nơi',     6300000, 'PENDING',   GETDATE()),
(3, N'Nguyễn Thị Minh',  '0987654321', N'Ngõ 68 Cầu Giấy, Hà Nội',                   NULL,                                 9800000, 'SHIPPING',  DATEADD(DAY, -2,  GETDATE())),
(3, N'Nguyễn Thị Minh',  '0987654321', N'Ngõ 68 Cầu Giấy, Hà Nội',                   N'Lắp đặt giúp ghế tại phòng làm việc',25950000, 'COMPLETED', DATEADD(DAY, -10, GETDATE())),
(4, N'Tạ Đức Dũng',      '0978112233', N'Số 25 Lê Đức Thọ, Nam Từ Liêm, Hà Nội',     N'Giao buổi sáng cuối tuần',          39900000, 'COMPLETED', DATEADD(DAY, -7,  GETDATE())),
(2, N'Nguyễn Danh Quân', '0912345678', N'Số 12, Thôn 3, Tân Xã, Thạch Thất, Hà Nội', NULL,                                 20900000, 'COMPLETED', DATEADD(DAY, -3,  GETDATE())),
(4, N'Tạ Đức Dũng',      '0978112233', N'Số 25 Lê Đức Thọ, Nam Từ Liêm, Hà Nội',     N'Kiểm tra kỹ bề mặt gỗ trước khi giao',18700000, 'CONFIRMED', DATEADD(DAY, -1,  GETDATE())),
(3, N'Nguyễn Thị Minh',  '0987654321', N'Ngõ 68 Cầu Giấy, Hà Nội',                   N'Khách đổi ý chọn mẫu sofa khác',    25000000, 'CANCELLED', DATEADD(DAY, -4,  GETDATE()));
GO

-- 5. Thêm chi tiết đơn hàng tương ứng (totalAmount ở bảng Orders khớp chính xác với SUM(price * quantity))
INSERT INTO OrderDetails (orderId, productId, price, quantity) VALUES
-- Đơn 1 (COMPLETED): Sofa Oslo (12.500.000 x 1) + Bàn trà Nordic (3.200.000 x 2) = 18.900.000
(1,  1, 12500000, 1),
(1,  3,  3200000, 2),

-- Đơn 2 (PENDING - dùng test Hủy đơn / Xác nhận đơn): Bàn làm việc (2.850.000 x 1) + Ghế ErgoPro (3.450.000 x 1) = 6.300.000
(2,  9,  2850000, 1),
(2, 10,  3450000, 1),

-- Đơn 3 (SHIPPING): Giường gỗ sồi 1m8 (9.800.000 x 1) = 9.800.000
(3,  5,  9800000, 1),

-- Đơn 4 (COMPLETED): Ghế ErgoPro (3.450.000 x 4) + Bàn làm việc (2.850.000 x 2) + Kệ sách 5 tầng (2.150.000 x 3) = 25.950.000
(4, 10,  3450000, 4),
(4,  9,  2850000, 2),
(4,  8,  2150000, 3),

-- Đơn 5 (COMPLETED): Bàn trà Nordic (3.200.000 x 3) + Bộ bàn ăn Ceramic (8.900.000 x 2) + Sofa Oslo (12.500.000 x 1) = 39.900.000
(5,  3,  3200000, 3),
(5,  4,  8900000, 2),
(5,  1, 12500000, 1),

-- Đơn 6 (COMPLETED): Ghế ErgoPro (3.450.000 x 2) + Kệ tivi (3.600.000 x 2) + Ghế Eames (6.800.000 x 1) = 20.900.000
(6, 10,  3450000, 2),
(6,  7,  3600000, 2),
(6,  2,  6800000, 1),

-- Đơn 7 (CONFIRMED): Giường Milan (11.200.000 x 1) + Tủ quần áo 3 cánh (7.500.000 x 1) = 18.700.000
(7,  6, 11200000, 1),
(7, 11,  7500000, 1),

-- Đơn 8 (CANCELLED - kiểm chứng KHÔNG cộng vào doanh thu & số đã bán): Sofa Oslo (12.500.000 x 2) = 25.000.000
(8,  1, 12500000, 2);
GO
