# Lab 9 – Clima

Clima hiển thị thời tiết hiện tại tại Hà Nội khi mở ứng dụng. Bạn có thể tìm thành phố hoặc chọn **Dùng vị trí hiện tại** để xem thời tiết gần mình. Ứng dụng chỉ yêu cầu quyền vị trí khi bạn chọn chức năng này.

## Chạy trên Android

Mở máy ảo trong Android Studio, rồi chạy từ thư mục Lab 9. Hai biến đầu tạm bỏ bước chuẩn bị Windows và Linux trong Terminal này nếu máy chưa hỗ trợ liên kết tượng trưng cho plugin.

```powershell
$env:FLUTTER_WINDOWS = 'false'
$env:FLUTTER_LINUX = 'false'
flutter pub get
flutter run --no-pub -d emulator-5554
```

Dữ liệu thời tiết và tìm kiếm thành phố đến từ [Open-Meteo](https://open-meteo.com/). Ứng dụng bài lab dùng API công khai của Open-Meteo cho mục đích học tập.
