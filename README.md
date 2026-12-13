# FPT Telecom Tuy Hòa – Cổng đăng ký & chăm sóc khách hàng

Ứng dụng **Flutter Web** mô phỏng phần "back-end nghiệp vụ" còn thiếu của website đại lý
FPT Telecom Tuy Hòa: đăng ký lắp đặt, báo hỏng – tra cứu trạng thái và bảng điều khiển
quản trị có phân công kỹ thuật viên.

> Đây là sản phẩm phục vụ **báo cáo thực tập**, không phải website chính thức của FPT Telecom.
> Giá cước và khuyến mãi lấy từ bảng giá công khai, chỉ mang tính tham khảo.

---

## 1. Chức năng

### Khách hàng (public)

| Trang | Đường dẫn | Nội dung |
| --- | --- | --- |
| Trang chủ | `/` | Hero thương hiệu, gói nổi bật, quy trình 4 bước, khuyến mãi, lối tắt tra cứu/báo hỏng |
| Gói cước | `/goi-cuoc` | Lọc theo loại gói, so sánh nhiều gói, xem chi tiết quyền lợi |
| Đăng ký lắp đặt | `/dang-ky` | Biểu mẫu 3 bước: chọn gói → thông tin, lịch hẹn & ghim vị trí → xác nhận, sinh mã đơn `LH-YYMM-####` |
| Đăng ký thành công | `/dang-ky/thanh-cong/:code` | Mã đơn, tóm tắt đơn, 3 bước tiếp theo, nút sao chép mã |
| Tra cứu | `/tra-cuu` | Tra cứu đơn `LH-…` hoặc phiếu `BH-…` bằng mã + 4 số cuối điện thoại |
| Báo hỏng | `/bao-hong` | Gửi sự cố (mất mạng, chậm mạng, truyền hình, camera) kèm ghim vị trí, sinh mã `BH-YYMM-####` |
| Liên hệ | `/lien-he` | Địa chỉ, hotline, Zalo, email, giờ làm việc, bản đồ, khuyến mãi, FAQ |

### Quản trị (nội bộ)

| Trang | Đường dẫn | Nội dung |
| --- | --- | --- |
| Đăng nhập | `/admin/login` | Đăng nhập theo tài khoản nhân viên, chặn toàn bộ `/admin/*` nếu chưa đăng nhập |
| Tổng quan | `/admin` | Thẻ thống kê, biểu đồ đơn 7 ngày, danh sách đơn/phiếu gần đây, khôi phục dữ liệu demo |
| Đơn đăng ký | `/admin/don` | Tìm kiếm, lọc theo trạng thái, bảng (desktop) / thẻ (mobile) |
| Chi tiết đơn | `/admin/don/:code` | Cập nhật trạng thái + ghi chú, phân công kỹ thuật viên, xem vị trí đã ghim (mở bản đồ/dẫn đường), lịch sử xử lý |
| Báo hỏng | `/admin/bao-hong` | Lọc/tìm phiếu, xử lý trạng thái, phân công, xem vị trí sự cố, lịch sử |
| Gói cước | `/admin/goi-cuoc` | Thêm/sửa/xoá gói, bật-tắt hiển thị, đánh dấu gói nổi bật |

### Trạng thái nghiệp vụ

- **Đơn lắp đặt:** Mới → Đã liên hệ → Đã hẹn lắp → Đang lắp đặt → Hoàn thành (hoặc Đã huỷ).
- **Phiếu báo hỏng:** Mới → Đang xử lý → Đã xong.
- Mỗi lần đổi trạng thái hoặc phân công đều ghi thêm một mốc vào **lịch sử xử lý**,
  khách hàng thấy được ngay ở trang tra cứu.

---

## 2. Công nghệ

| Thành phần | Lựa chọn |
| --- | --- |
| Framework | Flutter 3.47 / Dart 3.13 (Flutter Web) |
| Điều hướng | `go_router` (route guard cho khu vực admin) |
| Quản lý trạng thái | `provider` + `ChangeNotifier` |
| Lưu trữ cục bộ | `hive_flutter` (IndexedDB trên web), có fallback bộ nhớ tạm |
| Bản đồ & định vị | `flutter_map` + OpenStreetMap, `geolocator` (GPS trình duyệt), Nominatim reverse geocoding (miễn phí, không cần API key) |
| Mở link ngoài | `url_launcher` (gọi điện, Zalo, Google Maps, email) |
| Kiểm thử | `flutter_test` |

Toàn bộ nghiệp vụ nằm trong `lib/data/store.dart` và đi qua lớp trừu tượng
`Storage` (`lib/data/storage.dart`), nên khi chuyển sang Firebase chỉ cần thay
implementation lưu trữ — xem [docs/FIREBASE.md](docs/FIREBASE.md).

---

## 3. Chạy dự án

Yêu cầu: Flutter SDK 3.29+ (đã kiểm thử với 3.47.4), Chrome.

```bash
flutter pub get
flutter run -d chrome
```

Một số lệnh hữu ích:

```bash
flutter analyze                 # kiểm tra mã nguồn
flutter test                    # chạy 26 bài kiểm thử
flutter build web --release     # xuất bản tĩnh vào build/web
```

> Trên Windows, `flutter pub get` có thể cảnh báo *"Building with plugins requires
> symlink support"*. Cảnh báo này không ảnh hưởng đến web; nếu cần chạy Android/iOS
> hãy bật Developer Mode.

### Ghim vị trí trên bản đồ

- Khách có thể ghim vị trí khi đăng ký lắp đặt (`/dang-ky`, bước 2) và khi báo hỏng
  (`/bao-hong`): chạm lên bản đồ hoặc bấm **Vị trí hiện tại**, sau đó bấm **Dùng vị trí này**.
- Tọa độ được lưu cùng đơn/phiếu; địa chỉ do Nominatim gợi ý vẫn **sửa được** thủ công và
  không bắt buộc — khách có thể bỏ trống, chỉ nhập địa chỉ bằng chữ.
- Quản trị viên/kỹ thuật viên thấy tọa độ trong chi tiết đơn và hộp thoại xử lý phiếu, kèm
  nút **Mở bản đồ** và **Dẫn đường** (Google Maps).
- Định vị GPS của trình duyệt chỉ hoạt động trên **HTTPS** hoặc `localhost`; nếu bị từ chối
  quyền, khách vẫn ghim tay trên bản đồ được. Nominatim giới hạn khoảng 1 yêu cầu/giây nên
  app chỉ gọi khi khách chọn/đổi ghim.

---

## 4. Tài khoản demo

| Vai trò | Tên đăng nhập | Mật khẩu |
| --- | --- | --- |
| Quản trị viên | `admin` | `123456` |
| Kỹ thuật viên | `ktv01` | `123456` |
| Kỹ thuật viên | `ktv02` | `123456` |
| Kỹ thuật viên | `ktv03` | `123456` |

Dữ liệu mẫu gồm 5 đơn, 3 phiếu báo hỏng và 11 gói cước. Nút **Khôi phục dữ liệu demo**
trong trang Tổng quan đưa hệ thống về trạng thái ban đầu.

Ví dụ tra cứu sau khi tạo đơn: mã hiển thị ở trang thành công, nhập mã đó + 4 số cuối
số điện thoại vừa đăng ký.

---

## 5. Cấu trúc thư mục

```
lib/
├── main.dart                 # khởi tạo storage/store/router
├── router.dart               # toàn bộ route + guard /admin
├── theme.dart                # theme Material 3 theo nhận diện FPT
├── core/
│   ├── app_info.dart         # hotline, địa chỉ, màu thương hiệu, phường/xã, khung giờ
│   ├── formatters.dart       # tiền tệ, ngày giờ, sinh mã LH/BH
│   ├── validators.dart       # chuẩn hoá & kiểm tra dữ liệu nhập
│   └── links.dart            # mở link ngoài an toàn
├── data/
│   ├── models.dart           # PackageItem, Order, Ticket, Staff, TimelineEvent
│   ├── seed.dart             # dữ liệu mẫu
│   ├── storage.dart          # Storage: Hive / Memory
│   └── store.dart            # toàn bộ nghiệp vụ (ChangeNotifier)
├── shell/                    # PublicShell, AdminShell, AdminBody
├── widgets/                  # UI dùng chung: card, pill, timeline, package grid…
└── pages/
    ├── home_page.dart, packages_page.dart
    ├── register_page.dart, register_success_page.dart
    ├── lookup_page.dart, support_page.dart, contact_page.dart
    └── admin/
        ├── login_page.dart, dashboard_page.dart
        ├── orders_page.dart, order_detail_page.dart
        ├── tickets_page.dart, packages_page.dart
```

---

## 6. Kiểm thử

`test/widget_test.dart` (23 bài đơn vị) và `test/app_smoke_test.dart` (3 bài giao diện):

- Định dạng tiền tệ, ngày giờ, sinh mã `LH-YYMM-####` / `BH-YYMM-####`, tọa độ và link Google Maps.
- Chuẩn hoá số điện thoại (đầu số 84, ký tự lạ) và các validator.
- `Store`: tạo đơn, tra cứu đúng/sai 4 số cuối, chống trùng mã, cập nhật trạng thái
  (có ghi lịch sử), phân công kỹ thuật viên, tạo/tra cứu phiếu, đăng nhập, quản lý gói,
  khôi phục dữ liệu demo, lưu tọa độ và đọc lại qua JSON.
- Smoke test giao diện: mở toàn bộ trang công khai, đăng nhập và mở các trang quản trị,
  kiểm tra bố cục mobile (390×844) không tràn.

```bash
flutter test
```

---

## 7. Triển khai

```bash
flutter build web --release
```

Thư mục `build/web` là site tĩnh, có thể deploy lên Firebase Hosting, Netlify, Vercel
hoặc bất kỳ web server nào. Với Firebase Hosting:

```bash
firebase login
firebase init hosting   # public directory: build/web
firebase deploy --only hosting
```

Lưu ý: app dùng `go_router` với URL sạch (`/goi-cuoc`, `/admin/don`…). Trên hosting
cần cấu hình **rewrite mọi đường dẫn về `index.html`** (Firebase Hosting mặc định đã
hỗ trợ khi chọn SPA). Cấu hình mẫu nằm trong `firebase.json`.

---

## 8. Lộ trình chuyển sang Firebase

Phiên bản hiện tại lưu dữ liệu cục bộ để chạy demo offline. Khi cần nhiều người dùng
thật, xem hướng dẫn chi tiết trong [docs/FIREBASE.md](docs/FIREBASE.md):

- Firestore collections: `packages`, `orders`, `tickets`, `staff`, `settings`.
- Security rules chặn đọc/ghi công khai; tra cứu đi qua Cloud Function callable
  (mã + 4 số cuối) để không lộ dữ liệu khách hàng.
- Các bước thay `Store` cục bộ bằng repository Firestore.

---

## 9. Ghi chú

- Giá cước lấy từ bảng giá tham khảo tại thời điểm xây dựng, có thể thay đổi theo khu vực.
- Ứng dụng không thu tiền trực tuyến; nhân viên liên hệ xác nhận và hướng dẫn thanh toán.
- Địa chỉ, hotline, email là thông tin công khai dùng cho mục đích minh hoạ báo cáo.
