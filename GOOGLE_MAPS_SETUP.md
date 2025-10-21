# 🗺️ Hướng dẫn thiết lập Google Maps API

## 📋 Tổng quan
Để sử dụng đầy đủ tính năng Google Maps trong ứng dụng QuickEats Demo, bạn cần thiết lập Google Maps API key. Đây là hướng dẫn chi tiết.

## 🚀 Các bước thiết lập

### Bước 1: Tạo Google Cloud Project
1. Truy cập [Google Cloud Console](https://console.cloud.google.com/)
2. Tạo project mới hoặc chọn project hiện có
3. Ghi nhớ Project ID

### Bước 2: Bật Google Maps API
1. Trong Google Cloud Console, đi tới **APIs & Services > Library**
2. Tìm và bật các API sau:
   - **Maps SDK for Android**
   - **Maps SDK for iOS** 
   - **Geocoding API** (tùy chọn)
   - **Places API** (tùy chọn)

### Bước 3: Tạo API Key
1. Đi tới **APIs & Services > Credentials**
2. Nhấn **Create Credentials > API Key**
3. Copy API key được tạo

### Bước 4: Hạn chế API Key (Khuyến nghị)
1. Nhấn vào API key vừa tạo
2. Trong **Application restrictions**:
   - Chọn **Android apps**
   - Thêm package name: `com.example.quickeats_demo`
   - Thêm SHA-1 fingerprint (xem hướng dẫn bên dưới)

## 🔧 Cấu hình trong ứng dụng

### Cho Android:

1. **Cách 1: Thay thế trực tiếp trong AndroidManifest.xml**
```xml
<!-- Trong android/app/src/main/AndroidManifest.xml -->
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_ACTUAL_API_KEY_HERE" />
```

2. **Cách 2: Sử dụng file riêng (Khuyến nghị cho production)**
```xml
<!-- Tạo file android/app/src/main/res/values/google_maps_api.xml -->
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="google_maps_key">YOUR_ACTUAL_API_KEY_HERE</string>
</resources>
```

Sau đó trong AndroidManifest.xml:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="@string/google_maps_key" />
```

### Cho iOS:

1. Mở file `ios/Runner/AppDelegate.swift`
2. Thêm import và cấu hình:

```swift
import UIKit
import Flutter
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("YOUR_ACTUAL_API_KEY_HERE")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

## 🔍 Lấy SHA-1 Fingerprint

### Cho Debug Key:
```bash
# Windows
keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android

# macOS/Linux
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

### Cho Release Key:
```bash
keytool -list -v -keystore path/to/your/keystore.jks -alias your_key_alias
```

## 🧪 Test API Key

Sau khi cấu hình xong:

1. **Clean và rebuild project:**
```bash
flutter clean
flutter pub get
flutter run
```

2. **Kiểm tra logs:**
- Nếu thành công: Maps sẽ load bình thường
- Nếu thất bại: Sẽ có thông báo lỗi trong console

## ⚠️ Lưu ý quan trọng

### Bảo mật API Key:
- ❌ **KHÔNG** commit API key vào Git
- ✅ Thêm file chứa API key vào `.gitignore`
- ✅ Sử dụng environment variables cho CI/CD
- ✅ Hạn chế API key theo app signature

### Quản lý chi phí:
- ✅ Thiết lập billing alerts
- ✅ Hạn chế usage quotas
- ✅ Monitor usage thường xuyên

## 🔄 Chạy mà không có API Key

Ứng dụng QuickEats Demo được thiết kế để chạy được ngay cả khi không có API key:

- ✅ Màn hình "Không có Maps" hoạt động bình thường
- ✅ Màn hình "Có Maps" sẽ hiển thị thông báo lỗi thân thiện
- ✅ Dữ liệu mẫu vẫn hiển thị đầy đủ
- ✅ Phù hợp cho demo và development

## 🆘 Troubleshooting

### Lỗi thường gặp:

**1. "Google Maps SDK for Android" not enabled**
- ✅ Kiểm tra API đã được enable chưa
- ✅ Đợi vài phút để API có hiệu lực

**2. "API key not valid"**
- ✅ Kiểm tra API key đã copy đúng chưa
- ✅ Kiểm tra package name và SHA-1 fingerprint

**3. Maps hiển thị màu xám**
- ✅ Kiểm tra internet connection
- ✅ Kiểm tra API key restrictions
- ✅ Kiểm tra billing account

**4. "PERMISSION_DENIED"**
- ✅ Kiểm tra permissions trong AndroidManifest.xml
- ✅ Kiểm tra runtime permissions

## 📞 Hỗ trợ

- [Google Maps Platform Documentation](https://developers.google.com/maps/documentation)
- [Flutter Google Maps Plugin](https://pub.dev/packages/google_maps_flutter)
- [Stack Overflow](https://stackoverflow.com/questions/tagged/google-maps+flutter)

---

**Lưu ý**: Đây là hướng dẫn cho mục đích demo và học tập. Trong môi trường production, hãy tuân thủ các best practices về bảo mật và quản lý API keys.
