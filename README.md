# Hôm Nay Ăn Gì? 🍽️

Ứng dụng Flutter/Dart offline dùng **SQLite (`sqflite`)** giúp bạn quyết định nhanh hôm nay ăn món gì với **Vòng Quay May Mắn**.

## Tính năng chính
- **Vòng Quay May Mắn** sinh động + chế độ **Chọn nhanh**.
- **Kho món ăn sẵn có (45+ món)** chia theo 7 danh mục:
  - 🍜 Món ăn sáng Việt Nam
  - 🍔 Đồ ăn nhanh
  - 🔥 Món trend giới trẻ
  - 🍛 Cơm & Món chính
  - 🍣 Món Hàn - Nhật - Thái
  - 🍡 Ăn vặt & Tráng miệng
  - 🥗 Healthy & Eat Clean
- **Quản lý món ăn & danh mục cá nhân**: Thêm / sửa / xóa món ăn, tự tạo danh mục mới với emoji & màu sắc riêng, đánh dấu món yêu thích.
- **Bộ lọc thông minh**: Lọc theo danh mục, bữa ăn (Sáng / Trưa / Tối / Ăn vặt), mức giá (< 40k, 40k - 100k, > 100k) và danh sách yêu thích.
- **Lịch sử & tránh lặp món**: Lưu lại các món đã chốt và tự động tránh lặp lại 3 / 5 / 7 món vừa ăn gần nhất.

## Chạy & Build
```bash
flutter pub get
flutter test
flutter build apk --release
```
File APK release sẽ được tạo tại `build/app/outputs/flutter-apk/app-release.apk`.
