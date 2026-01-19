#Health-System
## 1. Tổng quan hệ thống
Ứng dụng Chăm sóc Sức khỏe Cá nhân “TK_Case” được xây dựng theo kiến trúc RED-API (RESTful API),
gồm Server sử dụng ASP.NET Core Web API và Client phát triển bằng Flutter trên nền tảng Android.
Kiến trúc này giúp hệ thống dễ mở rộng, bảo trì và phát triển đa nền tảng.

## 2. Kiến trúc Client – Server
Server ASP.NET Core Web API đảm nhiệm xử lý logic nghiệp vụ, quản lý dữ liệu
và cung cấp các API chuẩn REST.
Client Flutter đóng vai trò giao diện người dùng, giao tiếp với server
thông qua HTTP và dữ liệu định dạng JSON.

## 3. Chức năng chính
Hệ thống cho phép người dùng quản lý hồ sơ sức khỏe cá nhân,
theo dõi các chỉ số sức khỏe, đặt lịch hẹn khám,
nhận nhắc nhở và cảnh báo khi chỉ số vượt ngưỡng an toàn.
