# TASC Travel - Flutter practical exam

Ứng dụng Flutter dựng Home theo ảnh đề thi, lấy danh sách địa điểm từ Spring Boot qua API `getAllPlace`.

## Chức năng

- Header tím gradient, ô tìm kiếm, Hotels / Flights / All và bottom navigation.
- Popular Destinations dạng lưới hai cột cuộn dọc; ảnh, tên và rating đều lấy từ API.
- Loading, danh sách rỗng, ảnh lỗi, lỗi kết nối và thử lại/refresh.
- Tìm theo tên có dấu, không phân biệt hoa/thường. Lưu/bỏ lưu bằng biểu tượng tim; tab Saved lọc các mục đã lưu trong phiên chạy.
- Hotels / Flights / Profile hiển thị thông báo; đề chưa yêu cầu màn hình hoặc nghiệp vụ tương ứng.

## Yêu cầu môi trường

- Flutter 3.50.1 / Dart 3.14 hoặc bản tương thích với `mobile/pubspec.lock`.
- JDK 17+; đã kiểm tra bằng JDK 21. Spring Boot 3.5.7.
- Maven Wrapper được đóng gói trong `backend/`, không cần cài Maven toàn hệ thống.
- Android: SDK Platform 36 và toolchain/giấy phép Android hợp lệ, hoặc Chrome để chạy bản web demo.

SDK Flutter cục bộ của workspace này nằm trong `.tools/flutter`. Thư mục `.tools/` chứa SDK/cache, không cần nộp cùng mã nguồn. Script PowerShell tự tìm Flutter trong PATH hoặc vị trí cục bộ này và JDK trong JAVA_HOME hoặc Android Studio.

## Chạy nhanh trên Windows

Mở terminal thứ nhất tại thư mục gốc:

```powershell
./scripts/run-backend.ps1
```

Mở terminal thứ hai:

```powershell
./scripts/run-mobile.ps1
```

Script mobile mặc định mở Chrome tại http://localhost:8090. Backend chạy ở http://localhost:8080. Lần chạy đầu cần mạng để tải dependency.

Để chạy Android Emulator, khởi động emulator trong Android Studio, lấy ID bằng `flutter devices`, sau đó:

```powershell
./scripts/run-mobile.ps1 -Device emulator-5554
```

Android Emulator mặc định dùng `http://10.0.2.2:8080`; web và desktop dùng `http://localhost:8080`. Điện thoại thật cần cùng LAN với máy chạy backend, cho phép cổng 8080 qua firewall và truyền IP máy tính:

```powershell
./scripts/run-mobile.ps1 -Device DEVICE_ID -ApiBaseUrl http://192.168.1.10:8080
```

HTTP local được cho phép trong cấu hình Android debug/profile. Bản release cần backend HTTPS và cấu hình API_BASE_URL tương ứng. CORS chỉ cho phép web development từ localhost/127.0.0.1.

## Chạy bằng CLI chuẩn

```powershell
# Terminal 1, JAVA_HOME trỏ tới JDK 17+
cd backend
./mvnw.cmd spring-boot:run

# Terminal 2, flutter có trong PATH
cd mobile
flutter pub get
flutter run -d chrome --web-port=8090
```

## API contract

`GET /api/places/getAllPlace` trả HTTP 200 với JSON array:

```json
[
  {
    "id": 1,
    "name": "Hội An",
    "imageUrl": "/images/hoi-an.jpg",
    "rating": 4.0
  }
]
```

Ảnh được backend phục vụ từ `/images/**`. Mobile resolve đường dẫn ảnh theo origin của API_BASE_URL. Không có dữ liệu trả `[]`.

Repository seed sáu địa điểm trong bộ nhớ, không cần database. Đề không yêu cầu lưu trữ lâu dài hoặc CRUD. Đổi dữ liệu tại `backend/src/main/java/com/tasc/travel/repository/PlaceRepository.java`, khởi động lại backend, nhấn Refresh trên Home để kiểm tra dữ liệu động.

## Cấu trúc

```text
backend/src/main/java/com/tasc/travel/
  controller/ -> service/ -> repository/
  model/Place.java
backend/src/main/resources/static/images/
mobile/lib/
  core/config/   API base URL
  models/        Parse dữ liệu
  services/      HTTP, timeout, lỗi và URL ảnh
  pages/         Home, trạng thái, tìm kiếm và lưu địa điểm
  widgets/       Header, category và destination card
scripts/         Lệnh chạy Windows
```

## Kiểm tra và build

```powershell
cd backend
./mvnw.cmd verify

cd ../mobile
flutter analyze
flutter test
flutter build apk --debug
flutter build web --release
```

- Backend test: contract JSON/UTF-8, sáu ảnh và CORS cho API/ảnh.
- Flutter test: parse UTF-8, số nguyên/thực của rating, lỗi HTTP/JSON/kết nối, dữ liệu rỗng, tải một lần, cuộn đến cuối, search, favorites, retry và màn hình nhỏ khi mở bàn phím.
- Nghiệm thu thủ công: dừng backend rồi Refresh để thấy lỗi; bật lại rồi Try again; đổi tên/rating backend để thấy dữ liệu mới; cuộn tới Đà Lạt.
- APK debug sau build: `mobile/build/app/outputs/flutter-apk/app-debug.apk`.
- JAR sau build: `backend/target/travel-api-1.0.0.jar`.

## Ảnh và giấy phép

Sáu ảnh lấy từ Wikimedia Commons, giữ thông tin tác giả, URL bản gốc và giấy phép Creative Commons tại `backend/src/main/resources/static/images/credits.json`. Các file là thumbnail 960 px do Wikimedia cung cấp; giao diện dùng crop hiển thị để vừa card. Giấy phép ảnh độc lập với mã nguồn ứng dụng.
