# Furniture Shop (PRJ301)

## Yêu cầu môi trường
- JDK 17, NetBeans 17 (Ant), Apache Tomcat 10.1, SQL Server

## Cài đặt & Chạy thử
1. Chạy `database/script.sql` trong SSMS để tạo DB `FurnitureShop`.
2. Dùng tài khoản SQL Server Authentication: user `sa`, pass `123` (bật TCP/IP port 1433).
3. Clone repo, mở bằng NetBeans (`File > Open Project`). Nếu tên project báo đỏ, chuột phải chọn **Resolve Missing Server Problem...** và trỏ tới Tomcat 10.1 trên máy.
4. **Clean and Build** -> **Run**, mở `http://localhost:8080/FurnitureShop/`.

## Quy tắc Git
- Không push trực tiếp vào `main`.
- Tạo nhánh riêng: `git checkout -b feature/<ten>-<chuc-nang>`
- File dùng chung không tự ý sửa: `filter/*`, `utils/*`, `web/common/*`, `nbproject/project.properties`.
